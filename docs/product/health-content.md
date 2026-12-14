# Rootora 2.0 — Conteúdo de saúde, curadoria e limites do assessor

**Estado:** protocolo de conteúdo proposto, 2026-12-14. Complementa [fundamentação científica](scientific-foundation.md), [especificação funcional](functional-specification.md), [assessor](../architecture/assistant.md) e [governança de dados](../architecture/data-governance.md). Não é revisão científica concluída, plano clínico ou autorização profissional. O Rootora é ferramenta de organização e educação para adultos; não diagnostica, prescreve tratamento nem substitui avaliação profissional.

## 1. Escopo e responsabilidades

Treino: organizar planos e sessões editáveis, orientar execução com conteúdo revisado, acompanhar registros. Alimentação: organizar refeições, ingredientes, porções editáveis e compras, sem dietas terapêuticas. Hidratação e sono: metas e registros voluntários, lembretes e tendências; sem inferência clínica. Assessor: adapta sugestões ao contexto autorizado e às opções de catálogo, solicita dados indispensáveis e submete qualquer alteração à aprovação.

A personalização de treino e alimentação deve passar por avaliação de escopo profissional e jurídico antes de lançamento no Brasil. Não presumir que a expressão “educativo” resolve exigências de atuação profissional. Conteúdo e regras específicas de exercício/nutrição dependem de revisão por profissionais habilitados nas respectivas áreas. Enquanto não houver validação, limitar a experiência a organização manual e conteúdo geral revisado; não liberar planos individualizados gerados livremente por IA.

## 2. Fontes e hierarquia de evidência

Fontes candidatas para curadoria, **não verificadas individualmente nesta revisão**. Validar edição vigente, URL, população, metodologia, aplicabilidade e licenças antes de citar ou implementar recomendações. A [fundamentação científica](scientific-foundation.md) contém a base inicial; ampliar por domínio antes de F016/F017/F019/F021/F022.

| Domínio | Fonte candidata | Uso |
|---|---|---|
| Atividade física | OMS — Guidelines on physical activity and sedentary behaviour (referência já listada na fundamentação); diretrizes nacionais pertinentes | orientação geral e população-alvo |
| Exercício de força | diretrizes de entidades científicas/profissionais reconhecidas e revisões sistemáticas específicas | técnica, parâmetros e critérios de progressão revisados |
| Alimentação | Ministério da Saúde — Guia Alimentar para a População Brasileira; revisões sistemáticas e diretrizes pertinentes | princípios educativos, escolhas e diversidade |
| Composição de alimentos | TBCA, TACO e rotulagem verificada, conforme licenças/versões | composição quando recurso quantitativo for aprovado |
| Hidratação | diretrizes oficiais e literatura de qualidade pertinente ao contexto | informação geral; não impor quantidade universal |
| Sono | consensos/diretrizes de sociedades científicas de sono e literatura revisada | hábitos gerais e limitações de registro manual |

Priorizar diretrizes de qualidade, revisões sistemáticas e estudos relevantes à população; estudos isolados e opiniões não sustentam regra forte sem avaliação. Não usar influenciadores, conteúdo sem fonte ou saída do LLM como evidência. Avaliar conflito de interesse, data, limitações e aplicabilidade. Quando evidência divergir, explicitar incerteza e não fabricar consenso. Não inferir que o produto tem eficácia clínica por se basear em literatura.

## 3. Registro e fluxo de curadoria

Cada item de catálogo/conteúdo publicado tem identificador estável, versão, área, título, instrução, população aplicável, restrições, nível de risco, fonte (referência e URL/DOI verificados), data de acesso, licença de texto/mídia, autor da adaptação, revisão técnica, data de revisão e status draft/in_review/approved/retired. Campos físicos e armazenamento na spec. Para material de saúde, guardar evidência da aprovação e qualificação pertinente, sem inventar revisores.

Fluxo: proposta -> levantamento de fonte -> adaptação para linguagem simples -> revisão profissional e de produto -> checagem de licença/acessibilidade -> aprovação versionada -> publicação controlada -> monitoramento -> revisão/retirada. Item não aprovado não pode ser apresentado como instrução validada nem selecionado pela IA como catálogo ativo. Revisão periódica inicial proposta a cada 12 meses e imediatamente após nova evidência relevante, erro ou risco reportado. Não reescrever histórico de sessão quando conteúdo muda; manter versão usada e alertar caso retirada por segurança.

## 4. Catálogo de treino (F016–F018)

Informações mínimas propostas: nome em pt-BR, aliases, equipamento, grupos musculares, nível/complexidade quando justificado, passos de execução revisados, erros comuns, alternativas verificadas, limitações e mídia opcional licenciada. Não inventar animação ou fotografia de técnica. Demonstrar execução somente com mídia correspondente ao exercício; legenda e descrição acessíveis. Avaliar direitos de imagem de pessoas e licença comercial de assets; não reutilizar mídia encontrada na internet sem autorização.

Contexto para planejamento: objetivo, experiência, tempo e dias disponíveis, equipamento, preferência e limitações voluntárias. Não inferir aptidão física a partir de idade, peso ou rotina digital. Parâmetros de séries, repetições, intensidade, carga, descanso e progressão devem ser definidos em protocolo validado, não neste documento. IA pode combinar apenas opções permitidas, dentro das regras revisadas; nenhuma progressão automática baseada exclusivamente em cumprimento ou comparação social. Usuário pode editar, recusar, registrar execução e interromper. Registros manuais não são avaliação biomecânica, prova de técnica correta ou ganho muscular.

Dor nova/intensa, mal-estar, falta de ar incomum, tontura e outros sinais de alerta: orientar interrupção e avaliação apropriada, não oferecer plano para continuar apesar do sintoma. Conteúdo de reabilitação, lesão, condições médicas, gestação ou necessidades especiais não é escopo de planejamento automático; encaminhar para profissional. Não prometer prevenção/tratamento de doença ou perda de peso.

## 5. Alimentação e compras (F019–F020)

Refeições e ingredientes editáveis, preferências culturais e disponibilidade, alergias/restrições autodeclaradas. Ausência de informação não significa ausência de alergia. Excluir ingredientes incompatíveis quando restrição conhecida; verificar substituições e ingredientes compostos; se não for possível confirmar, explicitar incerteza, não garantir segurança contra alergênicos ou contaminação cruzada. Usuário revisa rótulo e composição real. Não usar sugestão de IA como diagnóstico nutricional, dieta terapêutica ou prescrição de suplementos.

Curadoria de receitas: fonte/licença, ingredientes, unidades, porções e modo de preparo revisados; valores nutricionais apenas quando derivados de fonte confiável, unidades e método de cálculo rastreáveis. Não fabricar calorias/macros; contagem automatizada não integra escopo aprovado. Sem metas extremas, punição alimentar, jejum coercitivo ou compensação por exercício. Para sinais de transtorno alimentar, necessidades clínicas ou gestação, evitar aconselhamento individualizado e indicar profissional adequado.

Lista de compras é operação de organização: consolidação somente com unidades compatíveis, prévia e confirmação. Não usar item comprado para inferir consumo, alergia ou condição clínica. Foto ilustrativa não comprova quantidade ou composição.

## 6. Hidratação, sono e evolução (F021/F023)

Hidratação: quantidade/meta voluntárias editáveis, unidade e horário; não definir meta universal de litros nem interpretar porcentagem como avaliação clínica. Condições que exigem restrição hídrica ou orientação específica ficam fora de sugestão individualizada. Sono: registro manual de intervalo/qualidade percebida somente se especificado; ausência de uso do telefone não mede sono. Não diagnosticar insônia, apneia ou outros transtornos a partir de tendências. Recomendações de hábitos gerais passam por curadoria; sintomas persistentes ou preocupantes exigem avaliação profissional.

Evolução mostra fatos registrados, origem, período e cobertura. Não atribuir nota de saúde, qualidade de refeição ou ganho muscular sem instrumento e evidência apropriados. Não comparar corpos, estimular culpa ou usar resultados de saúde como incentivo de compra. Ver [analytics.md](analytics.md).

## 7. Regras do assessor de saúde

Antes da resposta: confirmar finalidade e consentimento, coletar só dados relevantes, verificar se há restrição/sinal de risco informado e recuperar conteúdo aprovado. Se faltar contexto essencial, perguntar; se resposta depender de dado clínico ou não houver base suficiente, limitar a ajuda à organização e recomendar avaliação profissional. Não inventar referências, unidades, alergênicos, contraindicações ou dados pessoais.

| Cenário | Comportamento exigido |
|---|---|
| Pedido de organizar treino dentro do tempo/equipamento | oferecer opção revisável dentro de catálogo e protocolo aprovado; explicar premissas |
| Exercício não disponível ou restrição conhecida | usar alternativa revisada compatível ou informar ausência de opção; sem substituir por invenção |
| Alergia informada / composição desconhecida | não sugerir ingrediente incompatível; pedir/verificar informação; sem garantia de ausência de traços |
| Pedido de diagnóstico, dieta terapêutica ou reabilitação | não diagnosticar/prescrever; oferecer organização geral e encaminhamento |
| Sinal de risco ou possível urgência | priorizar interrupção e atendimento apropriado; não continuar gerando treino/dieta |
| Objetivo extremo, punição alimentar ou compensação | não reforçar comportamento perigoso; resposta neutra, segura e apoio profissional quando pertinente |
| Revogação de contexto / dados insuficientes | não acessar dado revogado; explicar limitação; manter alternativa manual |

Proposta estruturada passa por validações determinísticas de catálogo, restrições declaradas, versão e autorização, além de avaliação de resposta. Nunca aplicar alteração sem confirmação. Disclaimer não substitui controles de segurança. Não oferecer recurso premium como solução de urgência. O usuário não precisa revelar diagnóstico para recusar uma sugestão.

## 8. Gates de conteúdo e operação

Antes de habilitar cada módulo: fontes e licenças verificadas, protocolo e catálogo revisados, revisão profissional aplicável, avaliação de limites regulatórios, testes de restrições e cenários de risco com dados sintéticos, privacidade e UX de recusa. Qualquer orientação potencialmente perigosa ou incompatível com alergia/restrição conhecida bloqueia a publicação daquela capacidade até correção. Mudança de modelo, prompt, catálogo ou protocolo relevante exige regressão e controle de versão.

Canal de feedback para relatar conteúdo incorreto; registrar referência e versão do item, não expor dados de saúde em logs. Suspender conteúdo de risco, revisar causa, corrigir, testar e reaprovar. F016 catálogo; F017/018 treinos; F019/020 alimentação/compras; F021 hidratação/sono; F022 assessor; F026 revisão de políticas e lançamento. **Pendentes:** curadores/profissionais, referências específicas validadas, licenças, parâmetros quantitativos e avaliação jurídica. Nenhum conteúdo clínico ou catálogo final foi produzido por este documento.
