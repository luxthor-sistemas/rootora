import { getAnalytics, logEvent } from '@react-native-firebase/analytics';
import {
  EstadoTravado,
  OrigemSessaoFoco,
  ResultadoSessaoFoco,
  TipoTarefa,
} from '../domain/types';

function analytics() {
  return getAnalytics();
}

/**
 * Uma função por evento — não um `logEvento(nome, params)` genérico
 * espalhado pelo código. Assim erro de digitação no nome do evento ou
 * inconsistência de parâmetro entre features vira erro de TypeScript, não
 * um evento fantasma só descoberto meses depois no Firebase Console.
 */
export function logTarefaCriada(essencial: boolean, tipo: TipoTarefa): void {
  logEvent(analytics(), 'tarefa_criada', { essencial, tipo });
}

/** Só ao marcar como concluída — nunca ao desmarcar (ver useDailyTasks). */
export function logTarefaConcluida(
  essencial: boolean,
  tipo: TipoTarefa,
): void {
  logEvent(analytics(), 'tarefa_concluida', { essencial, tipo });
}

export function logMarcoStreakAtingido(marco: number): void {
  logEvent(analytics(), 'marco_streak_atingido', { marco });
}

export function logDesafioConcluido(tipo: string): void {
  logEvent(analytics(), 'desafio_concluido', { tipo });
}

export function logOnboardingConcluido(criouPrimeiraTarefa: boolean): void {
  logEvent(analytics(), 'onboarding_concluido', { criouPrimeiraTarefa });
}

export function logOnboardingPassoConcluido(passo: number): void {
  logEvent(analytics(), 'onboarding_passo_concluido', { passo });
}

/** Só ao concluir o último slide — não ao pular nos slides anteriores (ver
 * TutorialScreen). */
export function logTutorialConcluido(): void {
  logEvent(analytics(), 'tutorial_concluido');
}

export function logTourFuncionalidadesConcluido(): void {
  logEvent(analytics(), 'tour_funcionalidades_concluido');
}

export function logTourFuncionalidadesPulado(passoQuePulou: number): void {
  logEvent(analytics(), 'tour_funcionalidades_pulado', {
    passo: passoQuePulou,
  });
}

export function logPermissaoNotificacao(concedida: boolean): void {
  logEvent(analytics(), 'permissao_notificacao', { concedida });
}

export function logTravadoAberto(origem: OrigemSessaoFoco): void {
  logEvent(analytics(), 'travado_opened', { origem });
}

/**
 * Chip escolhido no Passo 1 do TravadoFlow. Não é dado sensível em si (só
 * qual categoria, sem texto livre) — a spec (seção 7/10) trata isso junto
 * de `estadoTravado`, então mantemos o evento sem nenhum identificador de
 * usuário, mesmo padrão de todo o resto deste arquivo.
 */
export function logTravadoEstado(estado: EstadoTravado): void {
  logEvent(analytics(), 'travado_state', { estado });
}

export function logFocusSessionEnd(
  duracaoPlanejadaSeg: number,
  resultado: ResultadoSessaoFoco,
): void {
  logEvent(analytics(), 'focus_session_end', {
    duracao_planejada: duracaoPlanejadaSeg,
    resultado,
  });
}

export function logReflexaoSemanalExibida(): void {
  logEvent(analytics(), 'reflexao_semanal_exibida');
}

/**
 * RN12: só a ação de fechamento — nenhum tempo de uso, nome de app ou texto
 * de intenção (dado pessoal) sai desta tela pro Analytics.
 */
export function logReflexaoSemanalFechada(acao: 'entendi' | 'agora_nao'): void {
  logEvent(analytics(), 'reflexao_semanal_fechada', { acao });
}

/** RN18: nunca o horário de dormir/acordar — só se a confirmação veio com ajuste. */
export function logRotinaConfirmada(ajustado: boolean): void {
  logEvent(analytics(), 'rotina_confirmada', { ajustado });
}

/** RN18: nunca o texto da alternativa — só a ação tomada. */
export function logAlternativaNoturnaRespondida(
  acao: 'salvou' | 'agora_nao',
): void {
  logEvent(analytics(), 'alternativa_noturna_respondida', { acao });
}

export function logRotinaRecalculoPedido(): void {
  logEvent(analytics(), 'rotina_recalculo_pedido');
}
