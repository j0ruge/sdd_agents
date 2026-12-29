# Extrato de aceite — L8b

Medido em 2026-12-28 11:43, sob a delegação `full` assinada pelo dono em 2026-12-28.

- **O que muda:** retomada autônoma de missão com aviso e registro; âncoras do `TODO.md` medidas na árvore certa; descarte de saída deixa de ser lido como mescla; aceite de vários ADRs declarados; fechamento lista resoluções com a base em outro worktree; três chapéus recebem os consertos repetidos e abrem "simplificar e refazer"; lembrete de versões de terceiros a cada 30 dias.
- **Tamanho:** 6 incrementos, estimados em 35, 22, 55, 58, 55 e 55 linhas de produção. Nenhuma opção de comando, chave de configuração ou formato novo.
- **Ponytail:** uma linha por item na nota de dimensionamento do `01-plano.md`. Cortados a confirmação humana na retomada, o turno extra e a suíte por incremento do loopback, e o `--append` do ADR.
- **Ajustes do worker sobre o rascunho:** retirada a ordem de rodar a suíte em série (o `tests/pool.sh` já limita o uso da máquina); registro da primeira resposta corrigido; ADR 0042 escrito.
- **Provas:** `--check` 6 linhas, nenhuma cega; `--risks` rc 0; `--red` 6 de 6 vermelhos no HEAD; leitura independente APTO; `sdd adr check` ok.
- **Pedido do dono fora do `TODO.md`:** o terceiro conserto no mesmo lugar (2026-12-28).
