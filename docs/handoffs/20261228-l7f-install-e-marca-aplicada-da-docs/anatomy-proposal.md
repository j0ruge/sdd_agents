# Proposta para a regra de anatomia do agente

Destino `.claude/rules/anatomia-do-agente.md`, §2, após as regras de leitura dos templates. A DOCS
leva o trecho ao checklist em `45-docs.md`. A pessoa autorizada aplica a proposta pelo PR.

Substituir estas três linhas. A primeira identifica o trecho de forma única.

```md
Depois da regra dos templates vêm as do **projeto** (ADR 0019 §2): a chave `READ_EXTRA`, de default
vazio, declara os diretórios das skills de que as fases dependem, escritos com `$HOME` no
`.sdd/config.sh` rastreado; cada entrada vira a mesma regra só de leitura, e a entrada que é symlink
```

Trecho proposto.

```md
Depois da regra dos templates vêm as do **projeto** (ADR 0019 §2, alterada pela ADR 0041).
Ao criar `.sdd/config.sh`, o `sdd install` usa a busca do preflight para preencher `READ_EXTRA`
com as entradas válidas e necessárias para as fases Claude habilitadas. O install mostra os
diretórios autorizados e avisa sobre as pendências. A configuração fica sob controle do
projeto e reinstalações a preservam, inclusive com `--force`. Quando ausente, a chave vale vazio.
Os caminhos sob a home usam `$HOME` no arquivo rastreado e os demais ficam absolutos. Cada entrada
vira uma regra só de leitura, e a que é symlink
```
