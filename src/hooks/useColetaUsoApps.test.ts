import { AppState } from 'react-native';
import { act, renderHook, waitFor } from '@testing-library/react-native';
import { useColetaUsoApps } from './useColetaUsoApps';
import { hojeISOLocal, paraISOLocal } from '../domain/data';

jest.mock('../services/firestore');
jest.mock('../services/auth');
jest.mock('../native/UsoApps');
jest.mock('../services/crashlytics');

const { buscarUsuario, gravarUsoAppsNoDia } = require('../services/firestore');
const { temAcessoUso, lerEventosUso } = require('../native/UsoApps');
const { getCurrentUser } = require('../services/auth');
const { registrarErro } = require('../services/crashlytics');

const INSTAGRAM = 'com.instagram.android';

function eventosDeHoje() {
  const agora = new Date();
  const inicio = new Date(agora.getFullYear(), agora.getMonth(), agora.getDate(), 0, 10).getTime();
  const fim = inicio + 20 * 60 * 1000;
  return [
    { pacote: INSTAGRAM, classe: 'Main', tipo: 'primeiro_plano', ts: inicio },
    { pacote: INSTAGRAM, classe: 'Main', tipo: 'segundo_plano', ts: fim },
  ];
}

type Handler = (estado: string) => void;

function capturarAppState() {
  const remove = jest.fn();
  let registrado: Handler | undefined;
  jest.spyOn(AppState, 'addEventListener').mockImplementation(((
    _: string,
    h: Handler,
  ) => {
    registrado = h;
    return { remove };
  }) as never);
  return {
    remove,
    handler: () => {
      if (!registrado) {
        throw new Error('listener de AppState não registrado');
      }
      return registrado;
    },
  };
}

describe('useColetaUsoApps', () => {
  it('CT-06: voltar à tela Hoje dispara nova coleta', async () => {
    const { rerender } = await renderHook(({ focada }: { focada: boolean }) => useColetaUsoApps('uid-1', focada), {
      initialProps: { focada: true },
    });
    await waitFor(() => expect(lerEventosUso).toHaveBeenCalledTimes(1));
    await rerender({ focada: false });
    await rerender({ focada: true });
    await waitFor(() => expect(lerEventosUso).toHaveBeenCalledTimes(2));
  });

  it('CT-07: voltar a Hoje aguarda a gravação do lote anterior', async () => {
    let concluirGravacao = () => {};
    gravarUsoAppsNoDia.mockReturnValueOnce(new Promise<void>(resolve => {
      concluirGravacao = resolve;
    }));

    const { rerender } = await renderHook(
      ({ focada }: { focada: boolean }) => useColetaUsoApps('uid-1', focada),
      { initialProps: { focada: true } },
    );
    await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalledTimes(1));
    await rerender({ focada: false });
    await rerender({ focada: true });
    expect(lerEventosUso).toHaveBeenCalledTimes(1);

    await act(async () => { concluirGravacao(); });
    await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalledTimes(2));
  });
  beforeEach(() => {
    jest.resetAllMocks();
    getCurrentUser.mockReturnValue({ uid: 'uid-1' });
    capturarAppState();
    gravarUsoAppsNoDia.mockResolvedValue(undefined);
    buscarUsuario.mockResolvedValue({ consentimentoAcessoUso: '2026-10-01' });
    temAcessoUso.mockResolvedValue(true);
    lerEventosUso.mockResolvedValue(eventosDeHoje());
  });

  it('CT-08: troca de conta durante leitura impede gravação do lote anterior', async () => {
    lerEventosUso.mockImplementation(async () => {
      getCurrentUser.mockReturnValue({ uid: 'uid-2' });
      return eventosDeHoje();
    });
    await renderHook(() => useColetaUsoApps('uid-1'));
    await waitFor(() => expect(lerEventosUso).toHaveBeenCalled());
    expect(gravarUsoAppsNoDia).not.toHaveBeenCalled();
  });

  it.each([false, true])('CT-08: B inicia lote independente apenas com consentimento %s', async consentiu => {
    let liberarA: (eventos: ReturnType<typeof eventosDeHoje>) => void = () => {};
    lerEventosUso.mockReturnValueOnce(new Promise(resolve => { liberarA = resolve; }));
    buscarUsuario.mockImplementation(async (uid: string) => ({
      consentimentoAcessoUso: uid === 'uid-1' || consentiu ? '2026-10-01' : null,
    }));
    const { rerender } = await renderHook<void, { uid: string }>(({ uid }) => useColetaUsoApps(uid), {
      initialProps: { uid: 'uid-1' },
    });
    await waitFor(() => expect(lerEventosUso).toHaveBeenCalledTimes(1));
    getCurrentUser.mockReturnValue({ uid: 'uid-2' });
    await rerender({ uid: 'uid-2' });
    await waitFor(() => expect(buscarUsuario).toHaveBeenCalledWith('uid-2'));
    await act(async () => { liberarA(eventosDeHoje()); });
    if (consentiu) {
      await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalledTimes(1));
      expect(gravarUsoAppsNoDia.mock.calls[0][0]).toBe('uid-2');
      expect(lerEventosUso).toHaveBeenCalledTimes(2);
    } else {
      expect(lerEventosUso).toHaveBeenCalledTimes(1);
      expect(gravarUsoAppsNoDia).not.toHaveBeenCalled();
    }
  });

  it('CT-07: revogação do consentimento durante a leitura impede gravação', async () => {
    buscarUsuario.mockResolvedValueOnce({ consentimentoAcessoUso: '2026-10-01' })
      .mockResolvedValue({ consentimentoAcessoUso: null });
    await renderHook(() => useColetaUsoApps('uid-1'));
    await waitFor(() => expect(buscarUsuario).toHaveBeenCalledTimes(2));
    expect(gravarUsoAppsNoDia).not.toHaveBeenCalled();
  });

  it('CT-06: agrega apenas pacote da lista na janela autorizada', async () => {
    const eventos = eventosDeHoje();
    lerEventosUso.mockResolvedValue([
      ...eventos,
      { ...eventos[0], pacote: 'org.exemplo.fora', ts: eventos[1].ts + 1 },
      { ...eventos[1], pacote: 'org.exemplo.fora', ts: eventos[1].ts + 1000 },
    ]);
    await renderHook(() => useColetaUsoApps('uid-1'));
    await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalledTimes(1));
    expect(gravarUsoAppsNoDia.mock.calls[0][2]).toEqual({
      [INSTAGRAM]: { segundos: 1200, aberturas: 1 },
    });
  });

  it('CT-07: revogação antes da gravação impede novas escritas', async () => {
    temAcessoUso.mockResolvedValueOnce(true).mockResolvedValue(false);
    await renderHook(() => useColetaUsoApps('uid-1'));
    await waitFor(() => expect(lerEventosUso).toHaveBeenCalled());
    await waitFor(() => expect(temAcessoUso).toHaveBeenCalledTimes(2));
    expect(gravarUsoAppsNoDia).not.toHaveBeenCalled();
  });

  it('CT-07: erro não divulga metadados recebidos', async () => {
    lerEventosUso.mockRejectedValue(new Error('evento sensível'));
    await renderHook(() => useColetaUsoApps('uid-1'));
    await waitFor(() => expect(lerEventosUso).toHaveBeenCalled());
    expect(registrarErro).not.toHaveBeenCalled();
  });

  it('CA-01: com acesso e consentimento a coleta grava usoApps do Instagram de hoje', async () => {
    await renderHook(() => useColetaUsoApps('uid-1'));

    await waitFor(() =>
      expect(gravarUsoAppsNoDia).toHaveBeenCalledWith(
        'uid-1',
        hojeISOLocal(),
        { [INSTAGRAM]: { segundos: 1200, aberturas: 1 } },
        expect.anything(),
      ),
    );
  });

  it('CA-01: a coleta passa o primeiroUsoDia do dia à gravação', async () => {
    await renderHook(() => useColetaUsoApps('uid-1'));

    await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalled());
    const horarios = gravarUsoAppsNoDia.mock.calls[0][3];
    expect(horarios.primeiroUsoDia).toMatch(
      new RegExp(`^${hojeISOLocal()}T00:10`),
    );
  });

  it('CT-06: lê a janela dos últimos 7 dias (hoje e os 6 anteriores)', async () => {
    await renderHook(() => useColetaUsoApps('uid-1'));

    await waitFor(() => expect(lerEventosUso).toHaveBeenCalled());
    const [inicioMs, fimMs] = lerEventosUso.mock.calls[0];
    const hoje = new Date();
    const esperado = new Date(hoje.getFullYear(), hoje.getMonth(), hoje.getDate() - 6).getTime();
    expect(inicioMs).toBe(esperado);
    expect(fimMs).toBeGreaterThanOrEqual(hoje.getTime() - 5000);
  });

  it('CT-07: coletar de novo sem uso novo grava os mesmos valores', async () => {
    await renderHook(() => useColetaUsoApps('uid-1'));
    await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalledTimes(1));
    await renderHook(() => useColetaUsoApps('uid-1'));
    await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalledTimes(2));

    expect(gravarUsoAppsNoDia.mock.calls[1]).toEqual(gravarUsoAppsNoDia.mock.calls[0]);
  });

  it('CT-07: sem acesso de uso concedido a coleta não grava nada', async () => {
    temAcessoUso.mockResolvedValue(false);

    await renderHook(() => useColetaUsoApps('uid-1'));

    await waitFor(() => expect(temAcessoUso).toHaveBeenCalled());
    expect(lerEventosUso).not.toHaveBeenCalled();
    expect(gravarUsoAppsNoDia).not.toHaveBeenCalled();
  });

  it('CT-07: sem consentimentoAcessoUso a coleta não grava nada', async () => {
    buscarUsuario.mockResolvedValue({ consentimentoAcessoUso: undefined });

    await renderHook(() => useColetaUsoApps('uid-1'));

    await waitFor(() => expect(buscarUsuario).toHaveBeenCalled());
    expect(lerEventosUso).not.toHaveBeenCalled();
    expect(gravarUsoAppsNoDia).not.toHaveBeenCalled();
  });

  it('CA-04: eventos de ontem e de hoje geram uma gravação por dia, com a data de ontem', async () => {
    const agora = new Date();
    const ontem = new Date(
      agora.getFullYear(),
      agora.getMonth(),
      agora.getDate() - 1,
      12,
      0,
    );
    const ontemMs = ontem.getTime();
    const hoje = eventosDeHoje();
    lerEventosUso.mockResolvedValue([
      {
        pacote: INSTAGRAM,
        classe: 'Main',
        tipo: 'primeiro_plano',
        ts: ontemMs,
      },
      {
        pacote: INSTAGRAM,
        classe: 'Main',
        tipo: 'segundo_plano',
        ts: ontemMs + 600 * 1000,
      },
      ...hoje,
    ]);

    await renderHook(() => useColetaUsoApps('uid-1'));

    await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalledTimes(2));
    const dias = gravarUsoAppsNoDia.mock.calls
      .map((c: unknown[]) => c[1])
      .sort();
    const ontemISO = paraISOLocal(ontem);
    expect(dias).toEqual([ontemISO, hojeISOLocal()].sort());
    expect(gravarUsoAppsNoDia).toHaveBeenCalledWith(
      'uid-1',
      ontemISO,
      { [INSTAGRAM]: { segundos: 600, aberturas: 1 } },
      expect.anything(),
    );
  });

  it('CA-06: ao voltar ao primeiro plano com acesso concedido a coleta roda de novo', async () => {
    const { handler } = capturarAppState();
    await renderHook(() => useColetaUsoApps('uid-1'));
    await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalledTimes(1));

    await act(async () => {
      handler()('active');
    });

    await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalledTimes(2));
  });

  it('CA-06: ao voltar ao primeiro plano sem acesso nada é gravado', async () => {
    temAcessoUso.mockResolvedValue(false);
    const { handler } = capturarAppState();
    await renderHook(() => useColetaUsoApps('uid-1'));
    await waitFor(() => expect(temAcessoUso).toHaveBeenCalledTimes(1));

    await act(async () => {
      handler()('active');
    });

    await waitFor(() => expect(temAcessoUso).toHaveBeenCalledTimes(2));
    expect(lerEventosUso).not.toHaveBeenCalled();
    expect(gravarUsoAppsNoDia).not.toHaveBeenCalled();
  });

  it('CA-06: estados diferentes de active não disparam coleta', async () => {
    const { handler } = capturarAppState();
    await renderHook(() => useColetaUsoApps('uid-1'));
    await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalledTimes(1));

    await act(async () => {
      handler()('background');
    });

    expect(buscarUsuario).toHaveBeenCalledTimes(2);
  });

  it('CT-07: evento active durante uma coleta em andamento não inicia outra', async () => {
    let liberar: (v: unknown[]) => void = () => {};
    lerEventosUso.mockReturnValue(new Promise(r => (liberar = r)));
    const { handler } = capturarAppState();
    await renderHook(() => useColetaUsoApps('uid-1'));
    await waitFor(() => expect(lerEventosUso).toHaveBeenCalledTimes(1));

    await act(async () => {
      handler()('active');
    });
    liberar(eventosDeHoje());

    await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalledTimes(1));
    expect(buscarUsuario).toHaveBeenCalledTimes(2);
  });

  it('CA-06: ao desmontar remove o listener de AppState', async () => {
    const { remove } = capturarAppState();
    const { unmount } = await renderHook(() => useColetaUsoApps('uid-1'));
    await waitFor(() => expect(gravarUsoAppsNoDia).toHaveBeenCalledTimes(1));

    await unmount();

    expect(remove).toHaveBeenCalled();
  });

  it('CA-06: falha na coleta não propaga nem envia dados da conta', async () => {
    lerEventosUso.mockRejectedValue(new Error('boom'));

    await renderHook(() => useColetaUsoApps('uid-1'));

    await waitFor(() => expect(lerEventosUso).toHaveBeenCalled());
    expect(registrarErro).not.toHaveBeenCalled();
    expect(gravarUsoAppsNoDia).not.toHaveBeenCalled();
  });
});
