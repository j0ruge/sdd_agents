# Registro do I2 — Evidência da R8 da L5b (#533)

Data do inventário — 2026-12-22 03:12

**Completude da prova original:** incompleta

A #533 permanece aberta. O inventário cobre os 50 casos registrados pelo EXEC e os controles
citados antes e depois das sabotagens. As fontes versionadas preservam o resultado resumido.
Enquanto houver lacunas, `check-r8-record.py` exige que o título exato da #533 apareça uma vez
na seção aberta do `TODO.md` e recusa uma marca `RESOLVED by` no próprio item.

Na tabela, **SHA executado** é o SHA observado na execução individual. **rc** é o código de
saída do processo da sonda, e **Saída bruta** é o registro original dessa execução. O aviso
`teto de 12 s` e as referências ao marcador verde constam das notas como resultados resumidos.
O `rc=3` descrito no handoff é o resultado da jornada simulada.

O conserto da R8 foi integrado em
[`1a50dd42`](https://github.com/j0ruge/sdd_agents/commit/1a50dd42110bc4a7347e2c903a07d665ba1be771).
A nota do EXEC identifica
[`0c4cd137`](https://github.com/j0ruge/sdd_agents/commit/0c4cd1371334e7e11f02b387f7cacb306f2a91ef)
como a base do diferencial e `1a50dd42` como a correção. As notas e o handoff da execução
entraram em
[`5500c0f6`](https://github.com/j0ruge/sdd_agents/commit/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144).
Esses commits identificam o código e o registro em Git. As cópias descartáveis com as
alterações individuais não têm SHA de execução registrado nas fontes consultadas.

A [REVIEW r6](https://github.com/j0ruge/sdd_agents/blob/9fd01c4ae4b48ad5b9d173636be6fee63f2da64b/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/40-review-r6.md#L150-L164)
corrobora os casos de regressão e a suíte no head revisado `61398c9a`. O reteste amostral
da r6 e a execução de R9 têm procedência própria. A coleta do I2 consultou as notas, os
handoffs e os commits locais do R8 e da r6. Nessas fontes, nenhuma saída bruta da
execução original foi recuperada.

## Sabotagens

M01–M16 correspondem ao leitor e M17–M50 aos sensores, na ordem do registro histórico.

| ID | Caso | Resultado resumido | Fonte | Comando | SHA executado | rc | Saída bruta |
|---|---|---|---|---|---|---|---|
| M01 | degrada a raiz da pilha de recuos | html-list-end-unique | [nota 245](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L245) | não recuperado | não recuperado | não recuperado | não recuperado |
| M02 | rastreia itens também dentro de cerca | html-root-after-fenced-list | [nota 246](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L246) | não recuperado | não recuperado | não recuperado | não recuperado |
| M03 | abandona só um nível de lista por linha | html-root-after-list | [nota 247](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L247) | não recuperado | não recuperado | não recuperado | não recuperado |
| M04 | trata linha vazia como saída do item | html-list-after-blank | [nota 248](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L248) | não recuperado | não recuperado | não recuperado | não recuperado |
| M05 | não retira da pilha o item encerrado | teto de 12 s | [nota 249](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L249) | não recuperado | não recuperado | não recuperado | não recuperado |
| M06 | deixa o HTML ativo ao sair do item | html-list-end-unique | [nota 250](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L250) | não recuperado | não recuperado | não recuperado | não recuperado |
| M07 | usa margem absoluta para reconhecer HTML | html-list-indented-script | [nota 251](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L251) | não recuperado | não recuperado | não recuperado | não recuperado |
| M08 | identifica item falso dentro de HTML | html-root-contains-fake-list | [nota 252](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L252) | não recuperado | não recuperado | não recuperado | não recuperado |
| M09 | deixa de reconhecer marcadores de itens | html-list-end-unique | [nota 253](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L253) | não recuperado | não recuperado | não recuperado | não recuperado |
| M10 | permite lista numerada diferente de 1 interromper parágrafo | html-list-ordered-cannot-interrupt | [nota 254](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L254) | não recuperado | não recuperado | não recuperado | não recuperado |
| M11 | nega item numerado 1 após parágrafo | html-list-ordered-can-interrupt | [nota 255](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L255) | não recuperado | não recuperado | não recuperado | não recuperado |
| M12 | trata quebra temática como marcador de lista | html-root-after-thematic-break | [nota 256](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L256) | não recuperado | não recuperado | não recuperado | não recuperado |
| M13 | não registra o recuo do novo item | html-list-end-unique | [nota 257](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L257) | não recuperado | não recuperado | não recuperado | não recuperado |
| M14 | deixa marcador na linha inicial do HTML | html-list-start-custom-tag | [nota 258](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L258) | não recuperado | não recuperado | não recuperado | não recuperado |
| M15 | herda parágrafo anterior ao abrir item novo | html-list-start-custom-tag | [nota 259](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L259) | não recuperado | não recuperado | não recuperado | não recuperado |
| M16 | recoloca a chamada antiga sem a margem relativa | html-list-indented-script | [nota 260](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L260) | não recuperado | não recuperado | não recuperado | não recuperado |
| M17 | retira o HTML comum às quatro fixtures da revisão | html-list-end-unique | [nota 261](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L261) | não recuperado | não recuperado | não recuperado | não recuperado |
| M18 | inverte a expectativa de despacho de html-list-end-unique | html-list-end-unique | [nota 262](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L262) | não recuperado | não recuperado | não recuperado | não recuperado |
| M19 | inverte a expectativa de despacho de html-list-end-duplicate | html-list-end-duplicate | [nota 263](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L263) | não recuperado | não recuperado | não recuperado | não recuperado |
| M20 | inverte a expectativa de despacho de html-list-end-script | html-list-end-script | [nota 264](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L264) | não recuperado | não recuperado | não recuperado | não recuperado |
| M21 | inverte a expectativa de despacho de html-list-still-inside | html-list-still-inside | [nota 265](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L265) | não recuperado | não recuperado | não recuperado | não recuperado |
| M22 | inverte a expectativa de despacho de html-list-ordered-dedent | html-list-ordered-dedent | [nota 266](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L266) | não recuperado | não recuperado | não recuperado | não recuperado |
| M23 | inverte a expectativa de despacho de html-list-after-blank | html-list-after-blank | [nota 267](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L267) | não recuperado | não recuperado | não recuperado | não recuperado |
| M24 | inverte a expectativa de despacho de html-list-indented-script | html-list-indented-script | [nota 268](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L268) | não recuperado | não recuperado | não recuperado | não recuperado |
| M25 | inverte a expectativa de despacho de html-list-start-custom-tag | html-list-start-custom-tag | [nota 269](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L269) | não recuperado | não recuperado | não recuperado | não recuperado |
| M26 | inverte a expectativa de despacho de html-list-ordered-cannot-interrupt | html-list-ordered-cannot-interrupt | [nota 270](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L270) | não recuperado | não recuperado | não recuperado | não recuperado |
| M27 | inverte a expectativa de despacho de html-list-ordered-can-interrupt | html-list-ordered-can-interrupt | [nota 271](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L271) | não recuperado | não recuperado | não recuperado | não recuperado |
| M28 | inverte a expectativa de despacho de html-root-after-list | html-root-after-list | [nota 272](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L272) | não recuperado | não recuperado | não recuperado | não recuperado |
| M29 | inverte a expectativa de despacho de html-nested-list-dedent | html-nested-list-dedent | [nota 273](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L273) | não recuperado | não recuperado | não recuperado | não recuperado |
| M30 | inverte a expectativa de despacho de html-root-after-thematic-break | html-root-after-thematic-break | [nota 274](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L274) | não recuperado | não recuperado | não recuperado | não recuperado |
| M31 | inverte a expectativa de despacho de html-root-after-fenced-list | html-root-after-fenced-list | [nota 275](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L275) | não recuperado | não recuperado | não recuperado | não recuperado |
| M32 | inverte a expectativa de despacho de html-root-contains-fake-list | html-root-contains-fake-list | [nota 276](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L276) | não recuperado | não recuperado | não recuperado | não recuperado |
| M33 | retira linha do sensor `got=` | marcador verde do Check R8 | [nota 277](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L277) | não recuperado | não recuperado | não recuperado | não recuperado |
| M34 | retira linha do sensor `for markup_case in html-list-end-unique html-list-end-duplicate html` | sintaxe ou execução do Check R8 | [nota 278](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L278) | não recuperado | não recuperado | não recuperado | não recuperado |
| M35 | retira linha do sensor `html-list-ordered-dedent html-list-after-blank html-list-indented-sc` | censo dos casos do Check R8 | [nota 279](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L279) | não recuperado | não recuperado | não recuperado | não recuperado |
| M36 | retira linha do sensor `html-list-ordered-cannot-interrupt html-list-ordered-can-interrupt h` | censo dos casos do Check R8 | [nota 280](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L280) | não recuperado | não recuperado | não recuperado | não recuperado |
| M37 | retira linha do sensor `html-nested-list-dedent html-root-after-thematic-break html-root-aft` | censo dos casos do Check R8 | [nota 281](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L281) | não recuperado | não recuperado | não recuperado | não recuperado |
| M38 | retira linha do sensor `html-root-contains-fake-list; do` | sintaxe ou execução do Check R8 | [nota 282](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L282) | não recuperado | não recuperado | não recuperado | não recuperado |
| M39 | retira linha do sensor `if ! result="$(python3 "$ROOT/tests/check-worker-ahead.py" "$ROOT" -` | sintaxe ou execução do Check R8 | [nota 283](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L283) | não recuperado | não recuperado | não recuperado | não recuperado |
| M40 | retira linha do sensor `got="${got:+$got$'\n'}$markup_case: $result"` | sintaxe ou execução do Check R8 | [nota 284](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L284) | não recuperado | não recuperado | não recuperado | não recuperado |
| M41 | retira linha do sensor `fi` | sintaxe ou execução do Check R8 | [nota 285](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L285) | não recuperado | não recuperado | não recuperado | não recuperado |
| M42 | retira linha do sensor `done` | sintaxe ou execução do Check R8 | [nota 286](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L286) | não recuperado | não recuperado | não recuperado | não recuperado |
| M43 | retira linha do sensor `if [ -z "$got" ]; then` | sintaxe ou execução do Check R8 | [nota 287](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L287) | não recuperado | não recuperado | não recuperado | não recuperado |
| M44 | retira linha do sensor `pass 'owner request bounds raw html by its list item'` | sintaxe ou execução do Check R8 | [nota 288](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L288) | não recuperado | não recuperado | não recuperado | não recuperado |
| M45 | retira linha do sensor `else` | marcador verde do Check R8 | [nota 289](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L289) | não recuperado | não recuperado | não recuperado | não recuperado |
| M46 | retira linha do sensor `fail 'owner request bounds raw html by its list item' \` | sintaxe ou execução do Check R8 | [nota 290](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L290) | não recuperado | não recuperado | não recuperado | não recuperado |
| M47 | retira linha do sensor `'one turn before wait only for a unique visible heading, with the sa` | sintaxe ou execução do Check R8 | [nota 291](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L291) | não recuperado | não recuperado | não recuperado | não recuperado |
| M48 | retira linha do sensor `fi` | sintaxe ou execução do Check R8 | [nota 292](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L292) | não recuperado | não recuperado | não recuperado | não recuperado |
| M49 | troca o marcador literal de sucesso | marcador verde do Check R8 | [nota 293](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L293) | não recuperado | não recuperado | não recuperado | não recuperado |
| M50 | troca o marcador literal de falha | diagnóstico vermelho do Check R8 | [nota 294](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L294) | não recuperado | não recuperado | não recuperado | não recuperado |

## Controles

Os controles de R5 a R8 e da reserva única foram relatados em conjunto. As linhas
antes/depois registram a cobertura do relato. Os limites relatados para os controles
foram grupo próprio, 256 MiB por processo e 12 s por sonda, com 40 s para a reserva.
O comando da suíte completa consta da nota do EXEC.

| ID | Controle | Resultado resumido | Fonte | Comando | SHA executado | rc | Saída bruta |
|---|---|---|---|---|---|---|---|
| C01 | R5 (antes) | verde | [resumo do EXEC](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/20-handoff-exec.md#L87-L90) | não recuperado | não recuperado | não recuperado | não recuperado |
| C02 | R6 (antes) | verde | [resumo do EXEC](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/20-handoff-exec.md#L87-L90) | não recuperado | não recuperado | não recuperado | não recuperado |
| C03 | R7 (antes) | verde | [resumo do EXEC](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/20-handoff-exec.md#L87-L90) | não recuperado | não recuperado | não recuperado | não recuperado |
| C04 | R8 (15 cenários) (antes) | verde | [resumo do EXEC](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/20-handoff-exec.md#L87-L90) | não recuperado | não recuperado | não recuperado | não recuperado |
| C05 | reserva única (antes) | verde | [resumo do EXEC](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/20-handoff-exec.md#L87-L90) | não recuperado | não recuperado | não recuperado | não recuperado |
| C06 | suíte do kit (antes) | verde, 21 etapas, 109 sondas do worker e 3 casos skipped | [nota 295](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L295) | `tests/run-all.sh` | não recuperado | não recuperado | não recuperado |
| C07 | R5 (depois) | verde | [resumo do EXEC](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/20-handoff-exec.md#L87-L90) | não recuperado | não recuperado | não recuperado | não recuperado |
| C08 | R6 (depois) | verde | [resumo do EXEC](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/20-handoff-exec.md#L87-L90) | não recuperado | não recuperado | não recuperado | não recuperado |
| C09 | R7 (depois) | verde | [resumo do EXEC](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/20-handoff-exec.md#L87-L90) | não recuperado | não recuperado | não recuperado | não recuperado |
| C10 | R8 (15 cenários) (depois) | verde | [resumo do EXEC](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/20-handoff-exec.md#L87-L90) | não recuperado | não recuperado | não recuperado | não recuperado |
| C11 | reserva única (depois) | verde | [resumo do EXEC](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/20-handoff-exec.md#L87-L90) | não recuperado | não recuperado | não recuperado | não recuperado |
| C12 | suíte do kit (depois) | verde, 21 etapas, 110 sondas do worker e 3 casos skipped | [nota 295](https://github.com/j0ruge/sdd_agents/blob/5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md#L295) | `tests/run-all.sh` | não recuperado | não recuperado | não recuperado |

## Pendências para a rodada final de mutação

- M01–M50 e C01–C05/C07–C11 ainda precisam de comando completo, SHA executado, rc e saída.
- C06 e C12 ainda precisam de SHA executado, rc e saída. O comando da suíte consta
  do relato, com 109 e 110 sondas do worker antes e depois, respectivamente.
- Se a saída original continuar indisponível, registrar a nova execução por ID com data,
  comando, SHA, rc e caminho da saída. Manter a procedência do histórico da R8 associada
  aos registros acima. A #533 requer prova de todos os casos e controles.
