import { inicioDaSemana } from './streak';
import { dataLocalDeISO } from './data';
import { PACOTES_REDES_SOCIAIS, nomeDoApp } from './redesSociais';
import { UsoApps } from './types';

interface LogComUso {
  usoApps?: UsoApps;
}

const MES_ABREV = [
  'jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez',
];

// Indexado por Date#getDay() (0 = domingo) — mesma ordem usada em ProgressoScreen.
const DIA_SEMANA_ABREV = ['dom', 'seg', 'ter', 'qua', 'qui', 'sex', 'sáb'];

/** Quantos dias têm `usoApps` gravado — base para a reflexão semanal. */
export function diasComUsoApps(logs: LogComUso[]): number {
  return logs.filter(log => log.usoApps !== undefined).length;
}

/**
 * Soma segundos das redes sociais nos dias informados — só pacotes da lista
 * curada entram na soma, o que já ignora de saída as chaves irmãs
 * `primeiroUsoDia`/`ultimoUsoAntesPausaLonga` que vivem no mesmo mapa
 * `usoApps` no Firestore (RN02, RN14).
 */
export function somarSegundosRedes(logs: LogComUso[]): number {
  return somarSegundosFiltrado(logs, pacote => PACOTES_REDES_SOCIAIS.includes(pacote));
}

function somarSegundosFiltrado(logs: LogComUso[], estaNaLista: (pacote: string) => boolean): number {
  return logs.reduce((total, log) => {
    if (!log.usoApps) {
      return total;
    }
    return (
      total +
      Object.entries(log.usoApps)
        .filter(([pacote]) => estaNaLista(pacote))
        .reduce((soma, [, uso]) => soma + uso.segundos, 0)
    );
  }, 0);
}

/** Soma aberturas das redes sociais nos dias informados (RN10, total de aberturas da reflexão). */
export function somarAberturasRedes(logs: LogComUso[]): number {
  return logs.reduce((total, log) => {
    if (!log.usoApps) {
      return total;
    }
    return (
      total +
      Object.entries(log.usoApps)
        .filter(([pacote]) => PACOTES_REDES_SOCIAIS.includes(pacote))
        .reduce((soma, [, uso]) => soma + uso.aberturas, 0)
    );
  }, 0);
}

/** Segundos por nome de app (RN08) — agrupa pacotes do mesmo app sob o mesmo nome. */
export function segundosPorNomeApp(logs: LogComUso[]): Record<string, number> {
  return segundosPorNomeFiltrado(logs, pacote => PACOTES_REDES_SOCIAIS.includes(pacote));
}

function segundosPorNomeFiltrado(
  logs: LogComUso[],
  estaNaLista: (pacote: string) => boolean,
): Record<string, number> {
  const porPacote: Record<string, number> = {};
  logs.forEach(log => {
    if (!log.usoApps) {
      return;
    }
    Object.entries(log.usoApps)
      .filter(([pacote]) => estaNaLista(pacote))
      .forEach(([pacote, uso]) => {
        porPacote[pacote] = (porPacote[pacote] ?? 0) + uso.segundos;
      });
  });

  const porNome: Record<string, number> = {};
  Object.entries(porPacote).forEach(([pacote, segundos]) => {
    const nome = nomeDoApp(pacote);
    porNome[nome] = (porNome[nome] ?? 0) + segundos;
  });
  return porNome;
}

export interface AppComTempo {
  nome: string;
  segundos: number;
}

/** Apps ordenados do que mais tempo ocupou pro que menos (RN07, RN10). */
export function appsPorTempoDesc(segundosPorNome: Record<string, number>): AppComTempo[] {
  return Object.entries(segundosPorNome)
    .map(([nome, segundos]) => ({ nome, segundos }))
    .sort((a, b) => b.segundos - a.segundos);
}

/** Formata duração em horas/minutos, arredondado pra baixo (RN05). */
export function formatarDuracao(segundos: number): string {
  if (segundos <= 0) {
    return '0 min';
  }
  if (segundos < 60) {
    return 'menos de 1 min';
  }
  const minutos = Math.floor(segundos / 60);
  const horas = Math.floor(minutos / 60);
  const minutosRestantes = minutos % 60;
  if (horas === 0) {
    return `${minutos} min`;
  }
  if (minutosRestantes === 0) {
    return `${horas}h`;
  }
  return `${horas}h ${minutosRestantes}min`;
}

export interface ReflexaoSemanalDados {
  periodoLabel: string;
  duracaoTotal: string;
  appPrincipalTexto: string | null;
  mediaPorDia: string;
  diaMaisLongoAbreviado: string | null;
  totalAberturas: number;
}

/**
 * Dados da reflexão semanal (RN10) — null sem base de 4 dias de usoApps na
 * semana anterior. Sem comparação com a semana anterior à anterior: o hook
 * só lê os 14 dias do RN01 (semana anterior + atual), não uma terceira
 * semana — "quando houver base" (RN10) nunca teria base nesse recorte.
 */
export function reflexaoSemanal(
  logsSemanaAnterior: Array<{ data: string } & LogComUso>,
  hoje: Date,
): ReflexaoSemanalDados | null {
  const dias = diasComUsoApps(logsSemanaAnterior);
  if (dias < 4) {
    return null;
  }

  const inicioSemanaAtual = inicioDaSemana(hoje);
  const inicioAnterior = new Date(
    inicioSemanaAtual.getFullYear(),
    inicioSemanaAtual.getMonth(),
    inicioSemanaAtual.getDate() - 7,
  );
  const fimAnterior = new Date(
    inicioAnterior.getFullYear(),
    inicioAnterior.getMonth(),
    inicioAnterior.getDate() + 6,
  );
  const periodoLabel = `Semana de ${inicioAnterior.getDate()} a ${fimAnterior.getDate()} de ${
    MES_ABREV[fimAnterior.getMonth()]
  }`;

  const total = somarSegundosRedes(logsSemanaAnterior);
  const apps = appsPorTempoDesc(segundosPorNomeApp(logsSemanaAnterior));
  const principal = apps[0];
  const appPrincipalTexto =
    principal && principal.segundos > 0
      ? principal.segundos > total / 2
        ? `O ${principal.nome} ficou com mais da metade.`
        : `O ${principal.nome} foi o que mais ocupou.`
      : null;

  const diaMaisLongo = logsSemanaAnterior.reduce<{ data: string; segundos: number } | null>(
    (maior, log) => {
      const segundos = somarSegundosRedes([log]);
      return !maior || segundos > maior.segundos ? { data: log.data, segundos } : maior;
    },
    null,
  );

  return {
    periodoLabel,
    duracaoTotal: formatarDuracao(total),
    appPrincipalTexto,
    mediaPorDia: formatarDuracao(Math.round(total / 7)),
    diaMaisLongoAbreviado:
      diaMaisLongo && diaMaisLongo.segundos > 0
        ? DIA_SEMANA_ABREV[dataLocalDeISO(diaMaisLongo.data).getDay()]
        : null,
    totalAberturas: somarAberturasRedes(logsSemanaAnterior),
  };
}
