# Rootora 2.0 — Fundamentação científica e governança de conteúdo

Revisão narrativa de referências selecionadas em 14/12/2026. Não é revisão sistemática, validação clínica do Rootora ou protocolo de prescrição. Complementa [health-content.md](health-content.md), [analytics.md](analytics.md) e [especificação funcional](functional-specification.md). As aplicações são hipóteses de produto; os artigos não testaram este aplicativo.

## Evidência e aplicação

| Tema | Evidência selecionada | Aplicação proposta e limite |
|---|---|---|
| Planejamento se–então | Sheeran et al. (2024), meta-análise de 642 testes de intenções de implementação [1] | associar ação a contexto/horário, plano alternativo e lembrete voluntário. Efeitos dependem do objetivo e contexto; não garantir adesão. |
| Formação de hábitos | Lally et al. (2010), estudo longitudinal de comportamentos cotidianos [2] | repetição em contexto estável, metas pequenas, retomada após falha. Não impor prazo universal de formação de hábito. |
| Automonitoramento | Harkin et al. (2016), meta-análise de 138 estudos experimentais, 19.951 participantes [3] | registrar execução e revisar progresso; feedback compreensível e não punitivo. Não confundir registro com resultado de saúde. |
| Uso digital | Pieh et al. (2025), ensaio randomizado não cego de redução de tela por três semanas em estudantes saudáveis [4] | oferecer observação do próprio uso e alternativas voluntárias. População e duração limitam generalização; não prometer melhora mental nem impor teto universal. |
| Movimento | OMS (2020), diretrizes de atividade física e comportamento sedentário [5] | incentivar movimento compatível com capacidade, descanso e disponibilidade; recomendações populacionais não substituem avaliação individual. |
| Treino de força | Currier et al. (2023), revisão sistemática e meta-análise em rede de adultos saudáveis [6]; posição ACSM (2026), síntese de revisões [7] | diferentes programas podem promover força/hipertrofia; adaptar tempo/equipamento dentro de protocolo revisado. Carga, volume e progressão precisam de curadoria profissional; não extrapolar a lesões. |
| Alimentação | Guia Alimentar para a População Brasileira, Ministério da Saúde (2014) [8] | planejamento de refeições, ingredientes e preparo, escolhas culturalmente adequadas. Não prescrever dieta clínica, não inventar composição nutricional. |
| Sono | Watson et al. (2015), consenso AASM/SRS sobre duração do sono em adultos saudáveis [9] | horários e registros voluntários, tendência e regularidade; necessidade individual varia. Ausência de uso do celular não mede sono; não diagnosticar. |
| Hidratação | curadoria específica ainda pendente | registro de volume e meta voluntária; não fixar litros universais ou recomendar ajuste clínico. |

## Tradução para o produto
- F005–009: metas concretas, planejamento contextual, execução e revisão; não exigir sequência perfeita.
- F010/013/014: mensuração observacional de uso, cobertura e foco voluntário, sem bloqueio; validar metodologia de UsageStats separadamente.
- F016–022: catálogo versionado, restrições, revisão profissional, planos editáveis e histórico; nenhuma prescrição clínica automática. Valores quantitativos e licenças precisam de verificação por item.
- F023/024: comparar dados do próprio usuário, período e cobertura; não inferir causalidade de associação, criar nota global de saúde ou afirmar benefício individual não observado.
- IA organiza opções autorizadas; não gera evidência ou fonte fictícia. Sem plano personalizado de treino/alimentação antes de revisão profissional e avaliação jurídica de escopo.

## Avaliação do Rootora
Beta: avaliar aceitabilidade, conclusão do ciclo de rotina, adesão definida em analytics.md, qualidade das propostas, segurança e desistência. Relatar denominadores, cobertura, perdas de seguimento e viés de seleção. Resultados antes/depois sem grupo comparável não demonstram causalidade. Qualquer estudo de eficácia clínica exige desenho, consentimento e avaliação ética apropriados. Não usar dados de saúde para publicidade ou prometer prevenção/tratamento.

## Referências consultadas
[1] Sheeran et al. The when and how of planning: Meta-analysis of the scope and components of implementation intentions in 642 tests. 2024. https://doi.org/10.1080/10463283.2024.2334563
[2] Lally P et al. How are habits formed: Modelling habit formation in the real world. Eur J Soc Psychol. 2010;40:998–1009. https://doi.org/10.1002/ejsp.674
[3] Harkin B et al. Does monitoring goal progress promote goal attainment? Psychological Bulletin. 2016. https://pubmed.ncbi.nlm.nih.gov/26479070/
[4] Pieh C et al. Smartphone screen time reduction improves mental health: a randomized controlled trial. BMC Medicine. 2025;23:107. https://doi.org/10.1186/s12916-025-03944-z
[5] WHO. Guidelines on physical activity and sedentary behaviour. 2020. https://www.who.int/publications/i/item/9789240015128/
[6] Currier BS et al. Resistance training prescription for muscle strength and hypertrophy in healthy adults. Br J Sports Med. 2023;57:1211–1220. https://doi.org/10.1136/bjsports-2023-106807
[7] ACSM Position Stand. Resistance Training Prescription for Muscle Function, Hypertrophy, and Physical Performance in Healthy Adults: An Overview of Reviews. 2026. https://pubmed.ncbi.nlm.nih.gov/41843416/
[8] Ministério da Saúde. Guia Alimentar para a População Brasileira. 2ª ed., 2014. https://www.gov.br/saude/pt-br/composicao/saps/promocao-da-saude/guias-alimentares
[9] Watson NF et al. Recommended Amount of Sleep for a Healthy Adult: A Joint Consensus Statement of the AASM and SRS. 2015. https://pmc.ncbi.nlm.nih.gov/articles/PMC4434546/

Consulta a páginas institucionais, resumos e registros bibliográficos; não se afirma revisão integral dos textos ou certeza graduada formalmente. Revisar versões vigentes, populações, licenças e qualidade metodológica antes de transformar evidência em regras quantitativas. Não reproduzir tabelas ou imagens de artigos sem licença. Pendente: protocolo específico de hidratação, curadoria de exercícios/receitas, avaliação profissional e jurídica.
