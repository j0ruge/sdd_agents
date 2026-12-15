# Notas — L6b

## Divulgação do escopo · 2026-12-15

- O plano foi revalidado sobre `0fa11062`, merge da L6a. O Check de I1 retornou 0
  antes da implementação, conforme esperado para o caso vermelho.
- O contrato passou após `b40f15de`. Na cópia isolada, retirar somente a opção
  de evidência indisponível fez o sensor falhar na asserção de escopo da prosa.
  Logs `red.log`, `green.log` e `missing-evidence.log` em
  `/home/joruge/.local/state/sdd-l6a/l6b-contract.86yXkoYE/`.
- Também passaram `tests/check-hat.sh`, `tests/check-lang.sh`, ShellCheck e
  as âncoras do TODO. O instalador sincronizou a cópia do chapéu de publicação.
- A alteração é um contrato de publicação. O PR informa o SHA revisado e
  a evidência disponível para a prosa posterior. A ordem das fases permanece
  REVIEW, DOCS e PR.
