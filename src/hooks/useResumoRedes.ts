import { useCallback, useEffect, useRef, useState } from 'react';
import {
  ReflexaoSemanalDados,
  reflexaoSemanal,
} from '../domain/resumoRedes';
import { inicioDaSemana } from '../domain/streak';
import { paraISOLocal } from '../domain/data';
import { buscarDailyLogsNoIntervalo, buscarUsuario } from '../services/firestore';
import { registrarErro } from '../services/crashlytics';
import { useToast } from './useToast';
import { useRecarregarAoReganharFoco } from './useRecarregarAoReganharFoco';

const MENSAGEM_FALHA_RECARREGAR =
  'Não conseguimos atualizar agora. Tente de novo.';

interface UseResumoRedesResultado {
  /** Já considera consentimento + base de dados (RN10) — null quando não deve aparecer. */
  reflexao: ReflexaoSemanalDados | null;
  carregando: boolean;
  recarregar: () => Promise<void>;
}

function inicioDaSemanaAnteriorISO(hoje: Date): string {
  const inicioAtual = inicioDaSemana(hoje);
  return paraISOLocal(
    new Date(inicioAtual.getFullYear(), inicioAtual.getMonth(), inicioAtual.getDate() - 7),
  );
}

/**
 * Lê os dailyLogs da segunda da semana anterior até hoje (RN01, no máximo
 * 14 documentos via buscarDailyLogsNoIntervalo) e o consentimento de acesso
 * de uso (users/{uid}.consentimentoAcessoUso — campo gravado, não o status
 * nativo de permissão), e devolve os dados para a reflexão semanal.
 */
export function useResumoRedes(uid: string): UseResumoRedesResultado {
  const { showToast } = useToast();
  const [reflexao, setReflexao] = useState<ReflexaoSemanalDados | null>(null);
  const [carregando, setCarregando] = useState(true);
  const leituraRef = useRef(0);

  const carregar = useCallback(async () => {
    const leitura = ++leituraRef.current;
    const hoje = new Date();
    const inicioAtualISO = paraISOLocal(inicioDaSemana(hoje));
    const inicioAnteriorISO = inicioDaSemanaAnteriorISO(hoje);

    const [logs, usuario] = await Promise.all([
      buscarDailyLogsNoIntervalo(uid, inicioAnteriorISO, paraISOLocal(hoje)),
      buscarUsuario(uid),
    ]);

    if (leituraRef.current !== leitura) {
      return;
    }

    const temConsentimento = !!usuario?.consentimentoAcessoUso;
    const logsSemanaAnterior = logs.filter(log => log.data < inicioAtualISO);

    setReflexao(temConsentimento ? reflexaoSemanal(logsSemanaAnterior, hoje) : null);
    setCarregando(false);
  }, [uid]);

  useEffect(() => {
    carregar();
  }, [carregar]);

  const recarregar = useCallback(async () => {
    try {
      await carregar();
    } catch (erro) {
      registrarErro(erro as Error, 'useResumoRedes.recarregar');
      showToast(MENSAGEM_FALHA_RECARREGAR);
    }
  }, [carregar, showToast]);

  useRecarregarAoReganharFoco(recarregar);

  return { reflexao, carregando, recarregar };
}
