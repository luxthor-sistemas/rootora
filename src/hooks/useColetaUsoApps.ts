import { useEffect, useRef } from 'react';
import { AppState } from 'react-native';
import { agregarUsoPorDia, horariosUsoPorDia } from '../domain/usoApps';
import { buscarUsuario, gravarUsoAppsNoDia } from '../services/firestore';
import { lerEventosUso, temAcessoUso } from '../native/UsoApps';
import { getCurrentUser } from '../services/auth';

// Hoje e os 6 dias anteriores.
const DIAS_RETROATIVOS = 6;

/**
 * Roda ao entrar em Hoje e ao retornar ao app com Hoje em foco (RN-05).
 * Mantém uma coleta por conta, inclusive durante mudanças de foco. Lê os eventos de uso
 * dos últimos 7 dias, agrega por dia e grava `usoApps` em cada dailyLog
 * (HU-02, RN-04). Recalcula a janela inteira, então rodar de novo não muda
 * o resultado.
 *
 * Silencioso de propósito (RN-06): sem consentimentoAcessoUso gravado ou sem
 * o acesso de uso concedido no sistema, não lê nem grava nada, e uma falha
 * é tratada localmente sem interromper a Home.
 */
export function useColetaUsoApps(uid: string, focada = true): void {
  const lotesPorConta = useRef(new Map<string, Promise<void>>()).current;

  useEffect(() => {
    if (!focada) {
      return;
    }
    let cancelado = false;

    const sessaoAtiva = () => !cancelado && getCurrentUser()?.uid === uid;

    async function podeColetar(): Promise<boolean> {
      if (!sessaoAtiva()) {
        return false;
      }
      const usuario = await buscarUsuario(uid);
      if (!sessaoAtiva() || !usuario?.consentimentoAcessoUso) {
        return false;
      }
      return (await temAcessoUso()) && sessaoAtiva();
    }

    async function coletar() {
      try {
        if (!(await podeColetar()) || !sessaoAtiva()) {
          return;
        }

        const agora = new Date();
        const inicioMs = new Date(
          agora.getFullYear(),
          agora.getMonth(),
          agora.getDate() - DIAS_RETROATIVOS,
        ).getTime();
        const fimMs = agora.getTime();

        const eventos = await lerEventosUso(inicioMs, fimMs);
        if (!sessaoAtiva()) {
          return;
        }

        const porDia = agregarUsoPorDia(eventos, inicioMs, fimMs);
        const horarios = horariosUsoPorDia(eventos, inicioMs, fimMs);
        for (const [dia, uso] of Object.entries(porDia)) {
          if (!(await podeColetar()) || !sessaoAtiva()) {
            return;
          }
          await gravarUsoAppsNoDia(uid, dia, uso, horarios[dia]);
        }
      } catch {
        // A falha é silenciosa para preservar os dados da conta.
      }
    }

    const iniciarColeta = () => {
      if (lotesPorConta.has(uid) || !sessaoAtiva()) {
        return;
      }
      const lote = coletar();
      lotesPorConta.set(uid, lote);
      void lote.then(() => lotesPorConta.delete(uid));
    };

    const loteAnterior = lotesPorConta.get(uid);
    if (loteAnterior) {
      void loteAnterior.then(iniciarColeta);
    } else {
      iniciarColeta();
    }
    const assinatura = AppState.addEventListener('change', (estado) => {
      if (estado === 'active') {
        iniciarColeta();
      }
    });

    return () => {
      cancelado = true;
      assinatura.remove();
    };
  }, [uid, focada, lotesPorConta]);
}
