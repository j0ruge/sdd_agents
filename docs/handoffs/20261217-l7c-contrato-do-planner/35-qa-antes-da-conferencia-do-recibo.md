---
missao: 20261217-l7c-contrato-do-planner
fase: QA
status: done
data: 2026-12-19 17:40
qa_tested_head: 255c9498a9bf590880d5e3c565e42445a75431d5
gate: "Suíte nativa, suíte do host e 24 Checks em rc 0 no SHA 255c9498a9bf590880d5e3c565e42445a75431d5."
---

# QA · L7c · Reteste dos achados remotos

## TL;DR

O aceite confere as citações locais e mantém distintos o conteúdo da linha
e o seu terminador. Se a confirmação do início falhar, a EXEC termina com
o bloqueio registrado junto à tentativa do provedor.

- R11 exercita LF e CRLF, a falta de uma declaração e as linhas reescritas
  pelo aceite. Horários, endpoints e exemplos continuam válidos no contexto.
- R12 encerra o provedor e verifica o journal e a linha de autonomia.
- R13 mede a edição concorrente na troca atômica e a recuperação quando a
  interrupção ocorre depois de deslocar uma edição.
- R14 recupera a LACUNA persistida, entrega ao planner a última recusa e
  confere o veredito de PLAN após a nova leitura.
- Os 24 Checks, os dois mutantes focais e as suítes completas foram
  executados no mesmo SHA.

[Reteste anterior](34-qa-antes-dos-achados-remotos.md)
