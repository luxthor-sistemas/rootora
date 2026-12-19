import { useEffect } from 'react';
import { AppState } from 'react-native';
import { agregarUsoPorDia, horariosUsoPorDia } from '../domain/usoApps';
import { buscarUsuario, gravarUsoAppsNoDia } from '../services/firestore';
import { lerEventosUso, temAcessoUso } from '../native/UsoApps';
import { getCurrentUser } from '../services/auth';
import { registrarErro } from '../services/crashlytics';

// Hoje e os 6 dias anteriores.
const DIAS_RETROATIVOS = 6;

/**
 * Roda na montagem (Home) e a cada vez que o app volta ao primeiro plano —
 * o que cobre voltar das configurações com o acesso recém-concedido
 * (RN-05). Só uma coleta por vez: um evento durante outra é ignorado. Lê os eventos de uso
 * dos últimos 7 dias, agrega por dia e grava `usoApps` em cada dailyLog
 * (HU-02, RN-04). Recalcula a janela inteira, então rodar de novo não muda
 * o resultado.
 *
 * Silencioso de propósito (RN-06): sem consentimentoAcessoUso gravado ou sem
 * o acesso de uso concedido no sistema, não lê nem grava nada, e uma falha
 * gera um erro genérico no Crashlytics sem interromper a Home.
 */
export function useColetaUsoApps(uid: string): void {
  useEffect(() => {
    let cancelado = false;
    let emAndamento = false;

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
      if (emAndamento || !sessaoAtiva()) {
        return;
      }
      emAndamento = true;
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
        registrarErro(new Error('Falha na coleta de uso'), 'useColetaUsoApps');
      } finally {
        emAndamento = false;
      }
    }

    coletar();
    const assinatura = AppState.addEventListener('change', (estado) => {
      if (estado === 'active') {
        coletar();
      }
    });

    return () => {
      cancelado = true;
      assinatura.remove();
    };
  }, [uid]);
}
