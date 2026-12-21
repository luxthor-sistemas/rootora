import React from 'react';
import { AppState, type AppStateStatus } from 'react-native';
import { act, fireEvent, render, screen, waitFor } from '@testing-library/react-native';
import { RootNavigator } from './RootNavigator';
import { hojeISOLocal, paraISOLocal } from '../domain/data';

jest.mock('../hooks/useTutorialStatus');
jest.mock('../hooks/useAuth');
jest.mock('../hooks/useOnboardingStatus');
jest.mock('../hooks/useLocalNotifications');
jest.mock('../hooks/useStreak');
jest.mock('../hooks/useRecoveryState');
jest.mock('../hooks/useReturnAfterPause');
jest.mock('../hooks/useDailyTasks');
jest.mock('../hooks/useRotina');
jest.mock('../hooks/useFeatureTour');
jest.mock('../services/auth');
jest.mock('../hooks/usePerfil');
jest.mock('../hooks/useAccountDeletion');
jest.mock('../hooks/useAcessoUso');
jest.mock('../native/UsoApps');
jest.mock('../services/firestore');
jest.mock('../services/analytics');
jest.mock('../services/crashlytics');
jest.mock('../hooks/useToast');
jest.mock('../screens/splash/SplashScreen', () => ({ SplashScreen: ({ onAnimationEnd }: { onAnimationEnd: () => void }) => { require('react').useEffect(onAnimationEnd, [onAnimationEnd]); return null; } }));

const { useTutorialStatus } = require('../hooks/useTutorialStatus');
const { useAuth } = require('../hooks/useAuth');
const { useOnboardingStatus } = require('../hooks/useOnboardingStatus');
const { useLocalNotifications } = require('../hooks/useLocalNotifications');
const { useStreak } = require('../hooks/useStreak');
const { useRecoveryState } = require('../hooks/useRecoveryState');
const { useDailyTasks } = require('../hooks/useDailyTasks');
const { useRotina } = require('../hooks/useRotina');
const { useFeatureTour } = require('../hooks/useFeatureTour');
const { usePerfil } = require('../hooks/usePerfil');
const { useAccountDeletion } = require('../hooks/useAccountDeletion');
const { useAcessoUso } = require('../hooks/useAcessoUso');
const { useToast } = require('../hooks/useToast');
const firestore = require('../services/firestore');
const usoApps = require('../native/UsoApps');
const authService = require('../services/auth');

afterEach(() => {
  jest.restoreAllMocks();
  jest.clearAllMocks();
});

it.each([false, true])('CT-02, CT-05 e CT-06: onboarding e divulgação com priming %s', async priming => {
  useTutorialStatus.mockReturnValue({ carregando: false, tutorialVisto: true });
  useAuth.mockReturnValue({ carregando: false, user: { uid: 'uid-teste' } });
  useOnboardingStatus.mockImplementation(() => {
    const [completo, setCompleto] = React.useState(false);
    return { carregando: false, completo, marcarComoCompleto: () => setCompleto(true) };
  });
  useLocalNotifications.mockImplementation(() => {
    const [deveExibirPriming, setPriming] = React.useState(priming);
    return { avaliarAlertaRisco: jest.fn(), deveExibirPriming, concluirPriming: () => setPriming(false) };
  });
  useStreak.mockReturnValue({ carregando: false, statusStreak: 'ativo', streakAtual: 0, diasTotaisAtivos: 0 });
  useRecoveryState.mockReturnValue({ deveExibir: false });
  useDailyTasks.mockReturnValue({ tarefas: [], carregando: false, statusDia: 'pendente' });
  useRotina.mockReturnValue({ carregando: false, rotina: null, mostrarConfirmacao: false, perguntarAlternativa: false });
  useFeatureTour.mockReturnValue({ tourAtivo: false });
  usePerfil.mockReturnValue({ carregando: false, notificacoesAtivas: false });
  useAccountDeletion.mockReturnValue({ carregando: false });
  useAcessoUso.mockImplementation(jest.requireActual('../hooks/useAcessoUso').useAcessoUso);
  usoApps.temAcessoUso.mockResolvedValue(false);
  authService.getCurrentUser.mockReturnValue({ uid: 'uid-teste' });
  const agora = new Date();
  const ontem = new Date(agora.getFullYear(), agora.getMonth(), agora.getDate() - 1, 12);
  const inicio = ontem.getTime();
  const inicioJanela = new Date(agora.getFullYear(), agora.getMonth(), agora.getDate() - 6);
  const eventos = [
    { pacote: 'com.instagram.android', classe: 'Main', tipo: 'primeiro_plano', ts: inicio },
    { pacote: 'com.instagram.android', classe: 'Main', tipo: 'segundo_plano', ts: inicio + 30_000 },
    { pacote: 'com.exemplo.fora.da.lista', classe: 'Main', tipo: 'primeiro_plano', ts: inicio + 60_000 },
    { pacote: 'com.exemplo.fora.da.lista', classe: 'Main', tipo: 'segundo_plano', ts: inicio + 90_000 },
  ];
  usoApps.lerEventosUso.mockResolvedValue(eventos);
  firestore.gravarUsoAppsNoDia.mockResolvedValue(undefined);
  const showToast = jest.fn();
  useToast.mockReturnValue({ showToast });
  const ouvintes: Array<(estado: AppStateStatus) => void> = [];
  jest.spyOn(AppState, 'addEventListener').mockImplementation((_evento, ouvinte) => {
    ouvintes.push(ouvinte);
    return { remove: () => { const indice = ouvintes.indexOf(ouvinte); if (indice >= 0) { ouvintes.splice(indice, 1); } } };
  });
  firestore.buscarUsuario.mockResolvedValue({ nome: '', focoProcrastinacao: 'estudos', tempoTelaEstimado: 4, porqueTexto: 'Quero estudar' });
  firestore.marcarOnboardingConcluido.mockResolvedValue(undefined);
  firestore.buscarSystemMessage.mockResolvedValue(null);
  await render(<RootNavigator />);
  await waitFor(() => expect(screen.getByText('Pular por hoje')).toBeTruthy());
  await fireEvent.press(screen.getByText('Pular por hoje'));
  if (priming) {
    await waitFor(() => expect(screen.getByText('Permitir notificações')).toBeTruthy());
    await fireEvent.press(screen.getByText('Agora não'));
  }
  await waitFor(() => expect(screen.getByText('Nada planejado ainda')).toBeTruthy());
  await fireEvent.press(screen.getByLabelText('Perfil, tab, 3 of 3'));
  await waitFor(() => expect(screen.getByText('Rotina noturna')).toBeTruthy());
  expect(screen.queryByText('Bloqueio de apps')).toBeNull();
  await fireEvent.press(screen.getByText('Rotina noturna'));
  await fireEvent.press(screen.getByText('Medir tempo nas redes'));
  await fireEvent.press(screen.getByText('Agora não'));
  expect(screen.getByText('Medir tempo nas redes')).toBeTruthy();
  await fireEvent.press(screen.getByText('Medir tempo nas redes'));
  firestore.registrarConsentimentoAcessoUso.mockRejectedValueOnce(new Error('offline'));
  await fireEvent.press(screen.getByText('Permitir acesso de uso'));
  await waitFor(() => expect(showToast).toHaveBeenCalledWith('Não conseguimos registrar seu consentimento agora. Tente de novo.'));
  expect(usoApps.abrirConfiguracoesAcessoUso).not.toHaveBeenCalled();
  let concluirRegistro = () => {};
  firestore.registrarConsentimentoAcessoUso.mockReturnValueOnce(new Promise<void>(resolve => {
    concluirRegistro = resolve;
  }));
  const concluirClique = fireEvent.press(screen.getByText('Permitir acesso de uso'));
  try {
    expect(firestore.registrarConsentimentoAcessoUso).toHaveBeenLastCalledWith('uid-teste', hojeISOLocal());
    expect(usoApps.abrirConfiguracoesAcessoUso).not.toHaveBeenCalled();
  } finally {
    concluirRegistro();
    await concluirClique;
  }
  expect(usoApps.abrirConfiguracoesAcessoUso).toHaveBeenCalledTimes(1);
  await act(async () => { ouvintes.forEach(ouvinte => ouvinte('active')); });
  await waitFor(() => expect(screen.getByText('O acesso de uso está desligado. Você pode continuar usando o Rootora.')).toBeTruthy());
  expect(screen.getByText('Medir seu tempo nas redes')).toBeTruthy();
  expect(usoApps.lerEventosUso).not.toHaveBeenCalled();
  useRotina.mockReturnValue({ carregando: false, rotina: { confirmadoEm: '2026-09-01', dormirEstimado: '23:00', acordarEstimado: '07:00' }, consentimentoAcessoUso: false, mostrarConfirmacao: false, perguntarAlternativa: false });
  firestore.registrarConsentimentoAcessoUso.mockImplementationOnce(async (_uid: string, data: string) => {
    firestore.buscarUsuario.mockResolvedValue({ consentimentoAcessoUso: data });
  });
  await fireEvent.press(screen.getByText('Permitir acesso de uso'));
  expect(usoApps.abrirConfiguracoesAcessoUso).toHaveBeenCalledTimes(2);
  usoApps.temAcessoUso.mockResolvedValue(true);
  await act(async () => { ouvintes.forEach(ouvinte => ouvinte('active')); });
  expect(screen.queryByText('O acesso de uso está desligado. Você pode continuar usando o Rootora.')).toBeNull();
  expect(usoApps.lerEventosUso).not.toHaveBeenCalled();
  await fireEvent.press(screen.getByText('Agora não'));
  await waitFor(() => expect(screen.getByText('Medir tempo nas redes')).toBeTruthy());
  expect(screen.getByText('AUTOMÁTICO')).toBeTruthy();
  await fireEvent.press(screen.getByLabelText('Hoje, tab, 1 of 3'));
  await waitFor(() => expect(firestore.gravarUsoAppsNoDia).toHaveBeenCalled());
  expect(usoApps.lerEventosUso).toHaveBeenCalledWith(inicioJanela.getTime(), expect.any(Number));
  expect(firestore.gravarUsoAppsNoDia).toHaveBeenCalledWith(
    'uid-teste', paraISOLocal(ontem), { 'com.instagram.android': { segundos: 30, aberturas: 1 } },
    expect.any(Object),
  );
});
