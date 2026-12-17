---
missao: 20261126-l5b-o-worker-e-os-verbos-dele
fase: REVIEW
rodada: 13
status: done
data: 2026-11-29 09:33
reviewed_head: 9b711c83d7df5b29d22c41b89e189cddc66ebbb9
gate: O preflight Codex passou com tests/run-all.sh no head publicado 9b711c83d7df5b29d22c41b89e189cddc66ebbb9, com árvore limpa. A triagem defensiva estática confirmou pendências nas provas de orçamento, suíte e revisão. Ainda não há parecer integral A.
---

# Review — rodada r13 — O worker e os verbos dele

## TL;DR

O head do #529 está integrado com a `main` e passou no preflight. A triagem independente dos novos comentários confirmou defeitos de orçamento, evidência de suíte e leitura do estado da revisão. A linha volta a EXEC com cinco incrementos, sem publicar prontidão enquanto os controles estiverem pendentes.

## Escopo e evidência

- Base `d25e76192e5ae48e00cebb7d2209daa361cf0022`. O head atual preserva 86 achados e suas âncoras. A integração posterior à r12 exige revisão completa após as correções.
- O preflight em `/tmp/sdd-pr529-review-current.4C4uKe/preflight.log` retornou rc 0 com `TEST_CMD ran green`. A leitura estática independente conferiu as 13 threads novas do CodeRabbit e três apontamentos do corpo da revisão. A triagem não substitui os retestes nem a revisão integral.
- O inventário atual tem 30 threads abertas. Os commits candidatos à evidência das 17 threads anteriores estão no histórico. As disposições finais precisam usar a impressão digital atual e uma prova confirmada no head. O Copilot informou cota esgotada. Isso fica registrado como ausência de revisão.
- A definição aprovada na #429 exige Git 2.36 somente para atos que dependem de `git worktree list --porcelain -z`. O preflight geral conserva o piso existente. A escolha 8 e o I4 reservam o reinício automático à alteração exclusivamente numérica do teto. Alterar as aspas também fica sob a guarda normal de configuração. Esses dois comentários descrevem limites do contrato atual.

## Achados e correções

| Incremento | Correção e fronteira da prova |
|---|---|
| R26 | Usar a identidade canônica da missão nas linhas do ledger, inclusive antigas, preservando repositório e campanha. Comparar a soma com sua precisão de origem e formatar apenas a apresentação. Cobrir os agregados esperados para nomes equivalentes e valores fracionários ordinários. Alinhar o ADR à soma conhecida e à exceção Codex assinada. Atualizar a explicação histórica da #434 com a escolha 8, preservando a resolução existente. |
| R27 | Fazer orçamento e autorização identificarem a mesma concessão assinada e reler antes da abertura da sessão. Preservar o consentimento assistido, a validação Codex e as verificações Claude já existentes. Provar identidade consistente da concessão, teto vigente e ordem do gate antes da sessão, com mudança legítima de configuração e processo simulado. |
| R28 | Fazer o leitor compartilhado do TEST_CMD reconhecer nomes literais com aspas e distinguir uma instrução vazia da composição que executa a suíte. Preservar comandos válidos com executável citado. Usar fixtures de classificação e uma suíte de controle que produza uma marca de execução. |
| R29 | Atualizar o inventário de revisões na decisão final de `review-findings --resolve`, incluindo o erro de leitura. Aceitar os dois marcadores ordenados que o leitor já reconhece na seção raiz do grill, preservando cercas e unicidade. Documentar as escritas no GitHub que o verbo de resolução faz. |
| R30 | Propagar erros de leitura das fixtures. Exigir stdout vazio quando o esperado for vazio. Fazer I1–I14 só contarem a marca se o sensor sair com rc 0. Preservar as notas detalhadas e acrescentar um resumo de R24/R25 à cauda. |

A evidência pode usar verificações locais, dados ordinários e serviços simulados para confirmar os contratos de saída, validação e ordem. Mantenha a execução defensiva, sem criar nem reproduzir exploits. Nenhum teste deve abrir sessão paga ou operação real no GitHub. Reaproveite os sensores existentes. Cada incremento precisa apresentar a prova vermelha pela causa esperada, o controle verde e o resultado da suíte.

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | B | O classificador e o leitor de decisões reconhecem formatos diferentes nos caminhos de validação e uso. |
| Type Safety | B | A triagem encontrou identificadores equivalentes lidos de formas diferentes pelo escritor e pelo leitor do ledger. |
| Error Handling | B | A etapa final de revisão usa dados que podem ter mudado, e duas fixtures não preservam adequadamente o resultado. |
| Security | B | As provas de teto e autorização precisam corresponder à mesma concessão, e a evidência da suíte ainda aceita formatos que precisam de validação. |
| Performance | — | A triagem não mediu a escala da branch inteira depois da integração. |
| Test Coverage | B | Os controles atuais não pinam a ordem completa, a precisão do agregado e o alcance das formas de entrada. |
| Documentation | B | O ADR e o guia ainda precisam alinhar o subtotal conhecido e as escritas de revisão ao código. |
| **Overall** | **B** | Há correções confirmadas nas provas exigidas para o merge. |

### Recommended Actions

- **Should Fix (HIGH).** Fechar R26–R29 antes de publicar `local/ci` e revisar o head final.
- **Consider Fixing (MEDIUM/LOW).** Fechar R30 e conferir as decisões documentadas durante a rodada final.

_Cost footprint — triagem estática independente reportada ao worker. Preflight executado uma vez no head publicado. Custo faturado indisponível._
