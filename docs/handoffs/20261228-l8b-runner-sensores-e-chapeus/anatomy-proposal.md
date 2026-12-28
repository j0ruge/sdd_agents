# Proposta para a anatomia do agente

## I2 — Mecanismos de verificação

Em `.claude/rules/anatomia-do-agente.md`, inserir após o parágrafo sobre
`tests/check-checkpoint.sh --red` na seção 4. O Check de I2 mede o descarte e preserva
a exigência de âncora nos controles com mescla.

> Na regra 2 do `tests/check-checkpoint.sh`, `>/dev/null 2>&1` em posição de
> operador e nessa ordem descarta os dois fluxos. Uma mescla efetiva na mesma
> célula continua exigindo âncora. A marca `✓` reconhece linhas de aprovação.
> Para contar casos distintos, usar `NO_COLOR=1`, extrair os IDs do nome final
> de cada caso e deduplicá-los antes da contagem.

## I3 — Mecanismos de verificação

Na seção 4 de `.claude/rules/anatomia-do-agente.md`, substituir a descrição do ramo
vermelho do preflight no parágrafo iniciado por `Desde 20260925-o-sensor-le-o-que-a-ancora-diz`.
O Check de I3 mede a identificação da retomada, a falha remanescente no EXEC, as sobras
e a vinculação do aviso ao lançamento do worker.

> O preflight consulta a branch atual, a identidade da missão e o registro de uma sessão
> de fase no `pipeline.log` da própria missão. Na retomada, uma falha do `TEST_CMD` com
> F/R em `pending` ou `doing` gera aviso com missão, rc, IDs e caminho do log. Para a
> árvore suja, o aviso informa a contagem e os caminhos que a próxima sessão recebe como
> sobras. Depois dos consertos, o gate de EXEC exige a suíte verde. A revisão pela rota
> do worker exige a árvore limpa. Para o primeiro lançamento, permanece a exceção
> de manifesto ausente comprovado por `test_cmd_missing_manifest`.
>
> O preflight exige cópias instaladas e iguais às fontes com Claude. No Codex, uma
> cópia Claude instalada e divergente gera aviso de sincronização.

## I4 — Mecanismos de verificação

Na seção de verificação de `.claude/rules/anatomia-do-agente.md`, acrescentar após o
parágrafo sobre `ADR_CHECK=block`:

> Quando a missão declara vários ADRs em `adr:`, o `gate_PLAN` confere o vínculo de cada
> arquivo com `00-missao.md` e o `gate_EXEC` volta a verificá-los. Antes de gravar o aceite,
> `sdd approve` confere a lista inteira, verifica o escopo das mudanças antes e depois da
> troca de branch e recusa âncoras nas linhas de status que vai atualizar. O mesmo commit
> de aprovação registra os ADRs propostos como `accepted`.

O Check de I4, em `tests/check-gates.sh`, exige `0 1` para o grupo
`approval covers the declared ADR set`. O grupo comprova o aceite de dois ADRs no mesmo
commit e a recusa de vínculo incorreto, mudança externa ou âncora no status do segundo ADR.
