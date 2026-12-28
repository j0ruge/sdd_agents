# <título da missão>

<Uma frase: o que o usuário ganha com este PR.>

> Gerado pelo pipeline `sdd` — missão `<YYYYMMDD>-<slug>`. Único gate humano: **o merge**.
> Depois do merge: `sdd close <missão>`.

## O que mudou

<3–6 bullets, em linguagem de produto. O leitor do PR não leu o plano.>

## Como verificar

<!-- Só o que o shell do leitor roda. Quando o TEST_CMD cita uma variável do runner ($SDD_HOME,
     $TODO_FILE, $DEFAULT_BRANCH), a linha do gate é `sdd preflight`: ele roda o TEST_CMD no
     ambiente do runner. Os comandos próprios do projeto seguem literais. -->

```bash
<comandos que provam que funciona, na ordem>
```

## Evidências

| Fase | Resultado | Artefato |
|---|---|---|
| Execução | <N incrementos, suíte verde> | [`checkpoint.md`](<link>) |
| QA | <aprovado / aprovado após N fixes / skipped — sem mudança user-visible> | [`<report>`](<link>) |
| Review | <todos os itens Grade A em r<N>> | [`40-review-r<N>.md`](<link>) |
| Docs | <checklist de drift ✅> | [`45-docs.md`](<link>) |

### Escopo da REVIEW

SHA revisado — <reviewed_head: da última rodada, ou SHA revisado indisponível>

Prosa da DOCS posterior à REVIEW — <caminhos fora do parecer, Nenhuma prosa posterior ou Escopo da prosa indisponível>

<!-- Confirme que reviewed_head: pertence ao histórico do HEAD publicado. Compare as duas árvores
     e confira as alterações de prosa com o checklist da DOCS. Liste os caminhos que ficaram fora
     do parecer. Use Nenhuma prosa posterior só com uma comparação verificável sem alterações
     de prosa da DOCS. Quando faltar o SHA ou falhar a comparação, informe a evidência indisponível. -->

**Sensores novos** (<rodam no CI a partir deste PR | rodam na suíte local, pelo `<TEST_CMD>`>):

- `<spec/teste>` — <o que ele prova>

## Plano

[`01-plano.md`](<link>) · [`00-missao.md`](<link>) — leia se quiser o porquê das decisões.

## Pendências (Decisions for a Human)

> As escolhas que exigem julgamento humano podem seguir abertas. Os itens ⛔ exigem prova de
> aplicação no HEAD publicado antes do merge delegado.

- [ ] <pendência — contexto — onde decidir>
- [x] <pendência do plano já respondida> — <a resposta em uma linha> (`<handoff>`)
- [ ] ⛔ `<documento da linha ⛔ do 45-docs.md>` — aplicar cada trecho da DOCS no local indicado. Depois de aplicar e commitar os trechos, preencher `Status` da linha correspondente em `45-docs.md` só com `✅` e registrar o hash do commit da aplicação em `Evidence`. Commitar também o `45-docs.md`.
  > <cada local e seu trecho da seção `<!-- sdd:proposed -->`, citados>

> Conserve o item e os trechos no corpo do PR após a aplicação. Se a redação aprovada mudar,
> cite a versão atualizada da proposta.

## Achados fora de escopo

<Registrados no `TODO.md`; viram candidatas a missões futuras.>

- <o quê> — `arquivo:linha`
- kit: <o item completo do handoff>
  <continuações do mesmo achado, se houver>

## Riscos e não-feitos

- <explícito, honesto>

---
<!-- ticket: <chave da issue, se JIRA_ENABLED> · versão: <versao> -->
