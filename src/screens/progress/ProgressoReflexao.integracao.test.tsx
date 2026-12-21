import React from 'react';
import { act, fireEvent, render, screen, waitFor } from '@testing-library/react-native';
import { SafeAreaProvider } from 'react-native-safe-area-context';
import { ProgressoScreen } from './ProgressoScreen';

jest.mock('../../hooks/useRecarregarAoReganharFoco');
jest.mock('../../hooks/useVoltarParaAbaHoje');
jest.mock('../../hooks/useToast', () => ({ useToast: () => ({ showToast: jest.fn() }) }));
jest.mock('../../services/analytics');
const AsyncStorage = require('@react-native-async-storage/async-storage');
const firestoreMock = require('@react-native-firebase/firestore');

const uid = 'uid-progresso';
const diaAtual = '2026-09-14';
const tituloTarefa = 'Escrever um capítulo';
const legenda = 'Reduza o tempo nas redes';
const legado = {
  id: 'reducao_tempo_redes-2026-09-07',
  titulo: legenda,
  tipo: 'reducao_tempo_redes',
  periodo: 'semanal',
  dataInicio: '2026-09-07',
  dataFim: '2026-09-13',
  meta: 1200,
  progresso: 600,
  status: 'ativo',
};

function abrirProgresso() {
  return render(
    <SafeAreaProvider
      initialMetrics={{
        frame: { x: 0, y: 0, width: 320, height: 640 },
        insets: { top: 0, left: 0, right: 0, bottom: 0 },
      }}
    >
      <ProgressoScreen uid={uid} />
    </SafeAreaProvider>,
  );
}

async function prepararHistorico(consentiu: boolean, dias: number) {
  const db = firestoreMock.getFirestore();
  await firestoreMock.setDoc(firestoreMock.doc(db, 'users', uid), {
    streakAtual: 1,
    diasTotaisAtivos: 4,
    ...(consentiu ? { consentimentoAcessoUso: '2026-09-01' } : {}),
  });
  for (let dia = 7; dia < 7 + dias; dia++) {
    const data = `2026-09-${String(dia).padStart(2, '0')}`;
    await firestoreMock.setDoc(firestoreMock.doc(db, 'users', uid, 'dailyLogs', data), {
      data,
      tarefas: [],
      usoApps: { 'com.instagram.android': { segundos: 600, aberturas: 2 } },
    });
  }
  await firestoreMock.setDoc(firestoreMock.doc(db, 'users', uid, 'dailyLogs', diaAtual), {
    data: diaAtual,
    tarefas: [{ id: 'tarefa', titulo: tituloTarefa, essencial: true, concluida: true }],
    resumoBloqueio: { aberturasBloqueadas: 5 },
  });
  const referencia = firestoreMock.doc(db, 'users', uid, 'challenges', legado.id);
  await firestoreMock.setDoc(referencia, legado);
  return referencia;
}

describe('CT-04: integração da reflexão no Progresso', () => {
  beforeEach(async () => {
    jest.useFakeTimers().setSystemTime(new Date('2026-09-14T12:00:00Z'));
    firestoreMock.__reset();
    await AsyncStorage.clear();
  });

  afterEach(() => jest.useRealTimers());

  it('CT-04: exibe reflexão e tarefas e preserva o desafio antigo após atualizar e voltar', async () => {
    const desafioLegado = await prepararHistorico(true, 4);
    const visita = await abrirProgresso();

    expect(await screen.findByText('Sua semana nas redes')).toBeTruthy();
    expect(screen.queryByText(legenda)).toBeNull();
    await fireEvent.press(screen.getByText('Agora não'));
    expect(await AsyncStorage.getItem('reflexao_semanal_vista')).toBe('"2026-09-14"');

    expect(await screen.findByText('Desafios')).toBeTruthy();
    await fireEvent.press(screen.getByTestId(`day-pill-${diaAtual}`));
    expect(await screen.findByText(tituloTarefa)).toBeTruthy();
    expect(screen.queryByText(/aberturas bloqueadas/i)).toBeNull();
    await fireEvent.press(screen.getByText('Fechar'));

    await act(async () => {
      await screen.getByTestId('progresso-scroll').props.refreshControl.props.onRefresh();
    });
    expect(screen.queryByText('Sua semana nas redes')).toBeNull();
    expect(screen.queryByText(legenda)).toBeNull();
    expect((await firestoreMock.getDoc(desafioLegado)).data()).toEqual(legado);

    await visita.unmount();
    await abrirProgresso();
    expect(await screen.findByText('Desafios')).toBeTruthy();
    expect(screen.queryByText('Sua semana nas redes')).toBeNull();
    expect(screen.queryByText(legenda)).toBeNull();
    expect((await firestoreMock.getDoc(desafioLegado)).data()).toEqual(legado);
  });

  it.each([[false, 4], [true, 3]])(
    'CT-04: não exibe a reflexão com consentimento %s e %i dias de dados',
    async (consentiu, dias) => {
      await prepararHistorico(consentiu, dias);
      await abrirProgresso();
      await waitFor(() => expect(screen.getByText('Desafios')).toBeTruthy());
      expect(screen.queryByText('Sua semana nas redes')).toBeNull();
    },
  );
});
