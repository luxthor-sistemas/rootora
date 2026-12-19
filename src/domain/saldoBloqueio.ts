/** Tipos dos registros de bloqueio preservados para leitura de dados antigos. */
export interface ConfigBloco {
  duracaoBlocoMin: number;
  /** Legado: a tolerância deixou de existir na máquina; o campo só segue aceito nas regras já salvas. */
  toleranciaMin: number;
  cooldownMin: number;
  /** null = sem limite de sessões por dia. */
  blocosDiarios: number | null;
  blocoPorTarefaExtra: number;
}

export interface ResumoBloqueioDia {
  sessoesUsadas: number;
  intencoes: string[];
  /** Ausentes em dias anteriores à HU-05 (ler como 0). */
  acessosRapidos?: number;
  emergencias?: number;
}
