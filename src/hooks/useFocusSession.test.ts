import { act, renderHook, waitFor } from '@testing-library/react-native';
import { useFocusSession } from './useFocusSession';

jest.mock('../services/firestore');
jest.mock('../services/crashlytics');
jest.mock('../services/analytics');

const { registrarSessaoFocoNoDia } = require('../services/firestore');
const { registrarErro } = require('../services/crashlytics');
const { logFocusSessionEnd } = require('../services/analytics');

/**
 * O timer usa setTimeout recursivo — cada próximo só é agendado depois que
 * o efeito do tick anterior roda — então avança 1s por vez, cada um no seu
 * próprio act().
 */
async function avancarSegundos(segundos: number) {
  for (let i = 0; i < segundos; i++) {
    await act(async () => {
      jest.advanceTimersByTime(1000);
    });
  }
}

describe('useFocusSession', () => {
  beforeEach(() => {
    jest.resetAllMocks();
    jest.useFakeTimers();
    registrarSessaoFocoNoDia.mockResolvedValue(undefined);
  });

  afterEach(() => {
    jest.clearAllTimers();
    jest.useRealTimers();
  });

  it('conta regressivamente a partir da duração inicial até chegar em concluida', async () => {
    const { result } = await renderHook(() =>
      useFocusSession({
        uid: 'uid-1',
        duracaoInicialSeg: 3,
        tarefaId: null,
        origem: 'travado',
        estadoTravado: 'tedio',
      }),
    );

    expect(result.current.fase).toBe('contando');
    expect(result.current.segundosRestantes).toBe(3);

    await avancarSegundos(3);

    expect(result.current.fase).toBe('concluida');
    expect(result.current.segundosRestantes).toBe(0);
  });

  it('registra apenas o tempo decorrido quando a pessoa para antes do prazo', async () => {
    const { result } = await renderHook(() =>
      useFocusSession({ uid: 'uid-1', duracaoInicialSeg: 300, tarefaId: 'tarefa-1',
        origem: 'home', estadoTravado: null }),
    );
    await avancarSegundos(3);
    await act(async () => result.current.pararAqui());
    await waitFor(() => expect(registrarSessaoFocoNoDia).toHaveBeenCalled());
    expect(registrarSessaoFocoNoDia.mock.calls[0][2].duracaoRealSeg).toBe(3);
  });

  it('podeMarcarComoFeita reflete se há tarefaId', async () => {
    const { result: comTarefa } = await renderHook(() =>
      useFocusSession({
        uid: 'uid-1',
        duracaoInicialSeg: 120,
        tarefaId: 'tarefa-1',
        origem: 'travado',
        estadoTravado: 'confusao',
      }),
    );
    expect(comTarefa.current.podeMarcarComoFeita).toBe(true);

    const { result: semTarefa } = await renderHook(() =>
      useFocusSession({
        uid: 'uid-1',
        duracaoInicialSeg: 120,
        tarefaId: null,
        origem: 'travado',
        estadoTravado: 'tedio',
      }),
    );
    expect(semTarefa.current.podeMarcarComoFeita).toBe(false);
  });

  it('pararAqui registra a sessão com resultado "parou" e loga o evento', async () => {
    const { result } = await renderHook(() =>
      useFocusSession({
        uid: 'uid-1',
        duracaoInicialSeg: 300,
        tarefaId: 'tarefa-1',
        origem: 'travado',
        estadoTravado: 'medo',
      }),
    );

    await act(async () => {
      result.current.pararAqui();
    });

    expect(logFocusSessionEnd).toHaveBeenCalledWith(300, 'parou');
    await waitFor(() => expect(registrarSessaoFocoNoDia).toHaveBeenCalled());
    const [uidChamado, dataChamada, sessao] =
      registrarSessaoFocoNoDia.mock.calls[0];
    expect(uidChamado).toBe('uid-1');
    expect(dataChamada).toMatch(/^\d{4}-\d{2}-\d{2}$/);
    expect(sessao).toMatchObject({
      tarefaId: 'tarefa-1',
      origem: 'travado',
      estadoTravado: 'medo',
      duracaoPlanejadaSeg: 300,
      duracaoRealSeg: 0,
      resultado: 'parou',
    });
  });

  it('marcarTarefaComoFeita registra "concluiu_tarefa" e chama onTarefaConcluida', async () => {
    const onTarefaConcluida = jest.fn();
    const { result } = await renderHook(() =>
      useFocusSession({
        uid: 'uid-1',
        duracaoInicialSeg: 120,
        tarefaId: 'tarefa-1',
        origem: 'travado',
        estadoTravado: 'confusao',
        onTarefaConcluida,
      }),
    );

    await act(async () => {
      result.current.marcarTarefaComoFeita();
    });

    expect(onTarefaConcluida).toHaveBeenCalledTimes(1);
    await waitFor(() => expect(registrarSessaoFocoNoDia).toHaveBeenCalled());
    const [, , sessao] = registrarSessaoFocoNoDia.mock.calls[0];
    expect(sessao.resultado).toBe('concluiu_tarefa');
  });

  it('continuarMais10Minutos registra "continuou", reseta pra 10 minutos e volta a contar', async () => {
    const { result } = await renderHook(() =>
      useFocusSession({
        uid: 'uid-1',
        duracaoInicialSeg: 120,
        tarefaId: null,
        origem: 'travado',
        estadoTravado: 'confusao',
      }),
    );

    await act(async () => {
      result.current.continuarMais10Minutos();
    });

    expect(result.current.fase).toBe('contando');
    expect(result.current.duracaoPlanejadaSeg).toBe(600);
    expect(result.current.segundosRestantes).toBe(600);
    await waitFor(() => expect(registrarSessaoFocoNoDia).toHaveBeenCalled());
    const [, , sessao] = registrarSessaoFocoNoDia.mock.calls[0];
    expect(sessao).toMatchObject({
      duracaoPlanejadaSeg: 120,
      resultado: 'continuou',
    });
  });

  it('não duplica o registro em toque duplo na mesma ação', async () => {
    const { result } = await renderHook(() =>
      useFocusSession({
        uid: 'uid-1',
        duracaoInicialSeg: 120,
        tarefaId: null,
        origem: 'travado',
        estadoTravado: 'tedio',
      }),
    );

    await act(async () => {
      result.current.pararAqui();
      result.current.pararAqui();
    });

    await waitFor(() => expect(registrarSessaoFocoNoDia).toHaveBeenCalledTimes(1));
  });

  it('falha ao gravar: não quebra, só registra o erro', async () => {
    registrarSessaoFocoNoDia.mockRejectedValueOnce(new Error('offline'));
    const { result } = await renderHook(() =>
      useFocusSession({
        uid: 'uid-1',
        duracaoInicialSeg: 120,
        tarefaId: null,
        origem: 'travado',
        estadoTravado: 'tedio',
      }),
    );

    await act(async () => {
      result.current.pararAqui();
    });

    await waitFor(() =>
      expect(registrarErro).toHaveBeenCalledWith(
        expect.any(Error),
        'useFocusSession.registrar',
      ),
    );
  });
});
