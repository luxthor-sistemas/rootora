import React, { createRef } from 'react';
import { AppState, View } from 'react-native';
import {
  render as rtlRender,
  screen,
  fireEvent,
  waitFor,
  act,
} from '@testing-library/react-native';
import { SafeAreaProvider } from 'react-native-safe-area-context';
import { NavigationContainer } from '@react-navigation/native';
import { createNativeStackNavigator } from '@react-navigation/native-stack';
import { HomeScreen } from './HomeScreen';
import { DivulgacaoAcessoUsoScreen } from './perfil/DivulgacaoAcessoUsoScreen';
import { hojeISOLocal, paraISOLocal } from '../domain/data';

// TaskItem monta TaskActionsSheet (long-press), que lê useSafeAreaInsets
// pra dar espaço ao "Cancelar" acima da barra de gestos do Android (ver
// TaskActionsSheet.tsx) — precisa do Provider, mesmo nos testes que não
// mexem com o menu de ações.
function render(ui: React.ReactElement) {
  function AreaSegura({ children }: React.PropsWithChildren) {
    return (
      <SafeAreaProvider
        initialMetrics={{
          frame: { x: 0, y: 0, width: 320, height: 640 },
          insets: { top: 0, left: 0, right: 0, bottom: 0 },
        }}
      >
        {children}
      </SafeAreaProvider>
    );
  }
  return rtlRender(ui, { wrapper: AreaSegura });
}

jest.mock('@react-navigation/native', () => ({
  ...jest.requireActual('@react-navigation/native'),
  useIsFocused: () => true,
}));

jest.mock('../utils/taskFeedbackMessages');
const {
  obterMensagemTarefaConcluida,
} = require('../utils/taskFeedbackMessages');

jest.mock('../services/firestore');
const { buscarSystemMessage } = require('../services/firestore');

jest.mock('../hooks/useNomeUsuario');
const { useNomeUsuario } = require('../hooks/useNomeUsuario');

// HU-07, RN07: só interessa aqui que o valor chega ao primeiro chip do
// AddTaskForm — o hook em si tem teste próprio (useAlternativaNoturna.test.ts).
jest.mock('../hooks/useAlternativaNoturna');
const { useAlternativaNoturna } = require('../hooks/useAlternativaNoturna');

// Coleta de uso das redes (HU-02): tem teste próprio; aqui só a chamada.
jest.mock('../services/auth');
jest.mock('../native/UsoApps');
jest.mock('../services/crashlytics');
jest.mock('../hooks/useToast', () => ({ useToast: () => ({ showToast: jest.fn() }) }));
const { getCurrentUser } = require('../services/auth');
const { buscarUsuario, gravarUsoAppsNoDia, registrarConsentimentoAcessoUso } = require('../services/firestore');
const { temAcessoUso, lerEventosUso, abrirConfiguracoesAcessoUso } = require('../native/UsoApps');

// useFeatureTour usa useNavigation/useFocusEffect (precisaria de um
// NavigationContainer, que este arquivo não monta) — mockado e inativo por
// padrão; o comportamento do hook em si tem teste próprio
// (useFeatureTour.test.ts). Aqui só interessa o que a HomeScreen faz com
// tourAtivo/passoAtual.
jest.mock('../hooks/useFeatureTour');
const { useFeatureTour } = require('../hooks/useFeatureTour');

// A lista de tarefas fica vazia nestes cenários de medição.
jest.mock('../hooks/useDailyTasks', () => ({
  useDailyTasks: () => ({ tarefas: [], carregando: false, recarregar: jest.fn() }),
}));

const PROPS_PADRAO = {
  uid: 'uid-teste',
  streakAtual: 4,
  marcoAtingido: null,
  avaliarAlertaRisco: jest.fn(),
  recarregarStreak: jest.fn().mockResolvedValue(undefined),
  progressoTabRef: createRef<React.ComponentRef<typeof View>>(),
  perfilTabRef: createRef<React.ComponentRef<typeof View>>(),
  aoAtualizarTour: jest.fn(),
};

beforeEach(() => {
  PROPS_PADRAO.aoAtualizarTour.mockClear();
  obterMensagemTarefaConcluida.mockClear();
  obterMensagemTarefaConcluida.mockReturnValue('Feito. Isso conta.');
  buscarSystemMessage.mockReset();
  buscarSystemMessage.mockResolvedValue({
    titulo: 'Sete dias seguidos',
    corpo: 'Uma semana inteira sustentando o combinado com você mesmo.',
  });
  useNomeUsuario.mockReturnValue('Ana');
  useAlternativaNoturna.mockReturnValue(null);
  useFeatureTour.mockReturnValue({
    tourAtivo: false,
    passoAtual: 0,
    avancar: jest.fn(),
    pular: jest.fn(),
    reiniciar: jest.fn(),
  });
});

describe('Medição na Home', () => {
  beforeEach(() => {
    jest.restoreAllMocks();
    jest.clearAllMocks();
    jest.spyOn(AppState, 'addEventListener').mockReturnValue({ remove: jest.fn() } as never);
    getCurrentUser.mockReturnValue({ uid: 'uid-teste' });
    buscarUsuario.mockResolvedValue({ consentimentoAcessoUso: '2026-10-01' });
    temAcessoUso.mockResolvedValue(true);
    gravarUsoAppsNoDia.mockResolvedValue(undefined);
    const agora = Date.now();
    lerEventosUso.mockResolvedValue([
      { pacote: 'com.instagram.android', classe: 'Main', tipo: 'primeiro_plano', ts: agora - 60000 },
      { pacote: 'com.instagram.android', classe: 'Main', tipo: 'segundo_plano', ts: agora - 30000 },
    ]);
  });

  it('CT-07: monta Hoje e grava agregados quando as autorizações estão ativas', async () => {
    await render(<HomeScreen {...PROPS_PADRAO} />);
    await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalled());
    expect(gravarUsoAppsNoDia.mock.calls[0][0]).toBe('uid-teste');
    expect(lerEventosUso).toHaveBeenCalled();
  });

  it('CT-07: monta Hoje sem consentimento e não lê eventos', async () => {
    buscarUsuario.mockResolvedValue({ consentimentoAcessoUso: null });
    await render(<HomeScreen {...PROPS_PADRAO} />);
    await waitFor(() => expect(buscarUsuario).toHaveBeenCalledWith('uid-teste'));
    expect(lerEventosUso).not.toHaveBeenCalled();
    expect(gravarUsoAppsNoDia).not.toHaveBeenCalled();
  });
  it('CT-07: retorna ao primeiro plano e não coleta com permissão revogada', async () => {
    const handlers: Array<(estado: string) => void> = [];
    const spy = jest.spyOn(AppState, 'addEventListener').mockImplementation(((_evento: string, handler: (estado: string) => void) => {
      handlers.push(handler);
      return { remove: jest.fn() };
    }) as never);
    await render(<HomeScreen {...PROPS_PADRAO} />);
    await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalled());
    lerEventosUso.mockClear();
    gravarUsoAppsNoDia.mockClear();
    temAcessoUso.mockResolvedValue(false);
    await act(async () => { handlers.forEach(handler => handler('active')); });
    await waitFor(() => expect(temAcessoUso).toHaveBeenCalled());
    expect(lerEventosUso).not.toHaveBeenCalled();
    expect(gravarUsoAppsNoDia).not.toHaveBeenCalled();
    spy.mockRestore();
  });

  it.each([false, true])('CT-08: troca de sessão na Home preserva lote anterior e exige consentimento B %s', async consentiu => {
    let liberarA: (eventos: unknown[]) => void = () => {};
    const eventos = [
      { pacote: 'com.instagram.android', classe: 'Main', tipo: 'primeiro_plano', ts: Date.now() - 60000 },
      { pacote: 'com.instagram.android', classe: 'Main', tipo: 'segundo_plano', ts: Date.now() - 30000 },
    ];
    lerEventosUso.mockReturnValueOnce(new Promise(resolve => { liberarA = resolve; }));
    buscarUsuario.mockImplementation(async (uid: string) => ({
      consentimentoAcessoUso: uid === 'uid-teste' || consentiu ? '2026-10-01' : null,
    }));
    const homeA = await render(<HomeScreen {...PROPS_PADRAO} />);
    await waitFor(() => expect(lerEventosUso).toHaveBeenCalledTimes(1));
    await homeA.unmount();
    getCurrentUser.mockReturnValue({ uid: 'uid-b' });
    await render(<HomeScreen {...PROPS_PADRAO} uid="uid-b" />);
    await waitFor(() => expect(buscarUsuario).toHaveBeenCalledWith('uid-b'));
    await act(async () => { liberarA(eventos); });
    if (consentiu) {
      await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalled());
      expect(gravarUsoAppsNoDia.mock.calls.every((chamada: unknown[]) => chamada[0] === 'uid-b')).toBe(true);
    } else {
      expect(gravarUsoAppsNoDia).not.toHaveBeenCalled();
    }
  });

  // Execute com ROOTORA_TEST_FIREBASE=1 após iniciar os emuladores de firebase.ct08.json.
  if (require('node:process').env.ROOTORA_TEST_FIREBASE === '1') {
    it.each([false, true])(
      'CT-08: troca de conta na Home usa contas do Auth e documentos do Firestore emulados (consentimento B: %s)',
      async consentiu => {
        type Conta = { localId: string; idToken: string };
        const auth = 'http://127.0.0.1:18809/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo';
        const documentos = 'http://127.0.0.1:18810/v1/projects/demo-rootora-001/databases/(default)/documents';
        async function criarConta(): Promise<Conta> {
          const resposta = await fetch(auth, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ returnSecureToken: true }),
          });
          expect(resposta.ok).toBe(true);
          return resposta.json();
        }

        function acessar(caminho: string, conta: Conta | null, fields?: object) {
          const headers = new Headers({ 'Content-Type': 'application/json' });
          if (conta) {
            headers.set('Authorization', `Bearer ${conta.idToken}`);
          }
          return fetch(`${documentos}/${caminho}`, {
            headers,
            method: fields ? 'PATCH' : 'GET',
            body: fields ? JSON.stringify({ fields }) : undefined,
          });
        }

        const [a, b] = await Promise.all([criarConta(), criarConta()]);
        const perfilA = `users/${a.localId}`;
        const perfilB = `users/${b.localId}`;
        const hoje = hojeISOLocal();
        const agora = new Date();
        const ontem = new Date(agora.getFullYear(), agora.getMonth(), agora.getDate() - 1, 12);
        const dataUso = paraISOLocal(ontem);
        const diaA = `${perfilA}/dailyLogs/${dataUso}`;
        const diaB = `${perfilB}/dailyLogs/${dataUso}`;
        const escolha = { consentimentoAcessoUso: { stringValue: hoje } };
        const anterior = { marcador: { stringValue: 'fixture anterior de A' } };
        expect((await acessar(perfilA, a, escolha)).ok).toBe(true);
        expect((await acessar(diaA, a, anterior)).ok).toBe(true);
        expect((await acessar(perfilB, b, consentiu ? escolha : {})).ok).toBe(true);

        let sessao = a;
        getCurrentUser.mockImplementation(() => ({ uid: sessao.localId }));
        buscarUsuario.mockImplementation(async (uid: string) => {
          const resposta = await acessar(`users/${uid}`, sessao);
          if (!resposta.ok) {
            throw new Error('Leitura do perfil falhou no emulador');
          }
          const { fields } = await resposta.json();
          return { consentimentoAcessoUso: fields?.consentimentoAcessoUso?.stringValue };
        });
        gravarUsoAppsNoDia.mockImplementation(async (
          uid: string,
          data: string,
          uso: Record<string, { segundos: number; aberturas: number }>,
        ) => {
          const pacotes = Object.fromEntries(Object.entries(uso).map(([pacote, totais]) => [pacote, {
            mapValue: { fields: {
              segundos: { integerValue: String(totais.segundos) },
              aberturas: { integerValue: String(totais.aberturas) },
            } },
          }]));
          const resposta = await acessar(`users/${uid}/dailyLogs/${data}`, sessao, {
            usoApps: { mapValue: { fields: pacotes } },
          });
          if (!resposta.ok) {
            throw new Error('Gravação de agregados falhou no emulador');
          }
        });

        let resolverLeituraA: (eventos: unknown[]) => void = () => {};
        const eventos = [
          { pacote: 'com.instagram.android', classe: 'Main', tipo: 'primeiro_plano', ts: ontem.getTime() },
          { pacote: 'com.instagram.android', classe: 'Main', tipo: 'segundo_plano', ts: ontem.getTime() + 60_000 },
        ];
        lerEventosUso.mockReturnValueOnce(new Promise(resolve => { resolverLeituraA = resolve; }));
        lerEventosUso.mockResolvedValue(eventos);

        const home = await render(<HomeScreen {...PROPS_PADRAO} uid={a.localId} />);
        await waitFor(() => expect(lerEventosUso).toHaveBeenCalledTimes(1));
        sessao = b;
        await home.rerender(<HomeScreen {...PROPS_PADRAO} uid={b.localId} />);
        await waitFor(() => expect(buscarUsuario).toHaveBeenCalledWith(b.localId));
        await act(async () => {
          resolverLeituraA(eventos);
          await buscarUsuario.mock.results.at(-1)?.value;
        });

        if (consentiu) {
          await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalledTimes(1));
          expect(gravarUsoAppsNoDia.mock.calls[0][0]).toBe(b.localId);
          await gravarUsoAppsNoDia.mock.results[0].value;
          const agregado = await acessar(diaB, b);
          expect(agregado.ok).toBe(true);
          const { fields } = await agregado.json();
          expect(fields.usoApps.mapValue.fields['com.instagram.android'].mapValue.fields).toEqual({
            segundos: { integerValue: '60' },
            aberturas: { integerValue: '1' },
          });
        } else {
          expect(gravarUsoAppsNoDia).not.toHaveBeenCalled();
          expect((await acessar(diaB, b)).status).toBe(404);
        }
        for (const outro of [b, null]) {
          for (const caminho of [perfilA, diaA]) {
            expect((await acessar(caminho, outro)).status).toBe(403);
            expect((await acessar(caminho, outro, anterior)).status).toBe(403);
          }
        }
        expect((await (await acessar(perfilA, a)).json()).fields).toEqual(escolha);
        expect((await (await acessar(diaA, a)).json()).fields).toEqual(anterior);
      },
    );
  }

  it('CT-06: concede na divulgação e retorna a Hoje com coleta autorizada', async () => {
    const Stack = createNativeStackNavigator();
    function Jornada() {
      return (
        <NavigationContainer>
          <Stack.Navigator screenOptions={{ headerShown: false }}>
            <Stack.Screen name="Divulgacao">
              {({ navigation }) => (
                <DivulgacaoAcessoUsoScreen uid="uid-teste" onVoltar={() => navigation.navigate('Hoje')} />
              )}
            </Stack.Screen>
            <Stack.Screen name="Hoje">{() => <HomeScreen {...PROPS_PADRAO} />}</Stack.Screen>
          </Stack.Navigator>
        </NavigationContainer>
      );
    }
    const eventosApp: Array<(estado: string) => void> = [];
    jest.spyOn(AppState, 'addEventListener').mockImplementation(((_evento: string, handler: (estado: string) => void) => {
      eventosApp.push(handler);
      return { remove: jest.fn() };
    }) as never);
    let consentimentoAcessoUso: string | null = null;
    buscarUsuario.mockImplementation(async () => ({ consentimentoAcessoUso }));
    registrarConsentimentoAcessoUso.mockImplementation(async (_uid: string, data: string) => {
      consentimentoAcessoUso = data;
    });
    temAcessoUso.mockResolvedValue(false);
    await render(<Jornada />);
    await fireEvent.press(screen.getByText('Permitir acesso de uso'));
    expect(registrarConsentimentoAcessoUso).toHaveBeenCalledWith('uid-teste', expect.any(String));
    expect(abrirConfiguracoesAcessoUso).toHaveBeenCalled();
    expect(registrarConsentimentoAcessoUso.mock.invocationCallOrder[0]).toBeLessThan(abrirConfiguracoesAcessoUso.mock.invocationCallOrder[0]);
    temAcessoUso.mockResolvedValue(true);
    await act(async () => { eventosApp.forEach(handler => handler('active')); });
    expect(screen.queryByText('O acesso de uso está desligado. Você pode continuar usando o Rootora.')).toBeNull();
    expect(lerEventosUso).not.toHaveBeenCalled();
    await fireEvent.press(screen.getByText('Agora não'));
    await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalled());
    expect(gravarUsoAppsNoDia.mock.calls[0][0]).toBe('uid-teste');
  });

});
