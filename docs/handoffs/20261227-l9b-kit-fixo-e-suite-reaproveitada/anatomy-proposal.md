# Proposta para a anatomia do agente

## 3. Gestão de contexto

A EXEC, a QA e a REVIEW recebem no boot o SHA e o log da última execução de
`TEST_CMD` que passou com a árvore limpa, desde que o HEAD ainda seja o SHA
medido e `git status --porcelain --untracked-files=all --ignore-submodules=none`
retorne vazio. O revisor também pode obter esse aviso de `sdd-worker review-suite`
quando o Git ignora o diretório de logs. Cada sessão sem aviso válido executa
sua própria suíte integral. O Git omite arquivos ignorados nessa verificação.

## 4. Mecanismos de verificação

Em um `sdd run` real de uma missão do próprio kit, EXEC, QA e REVIEW podem usar
a última execução verde do mesmo processo. O runner compara o diretório Git
comum da instalação com o do checkout da missão. A execução que servirá de
prova precisa ter encerrado com rc 0 e com o mesmo HEAD limpo antes e depois.
O reaproveitamento exige o mesmo comando e perfil de execução, o log legível e
um HEAD limpo descendente com diferença não vazia restrita à pasta da missão.
O aviso do gate indica o SHA medido, o HEAD atendido e o log original. A
comparação seguinte continua partindo do SHA medido.

A próxima execução real de `TEST_CMD` invalida a prova anterior. Interpretação
inconclusiva do Git exige execução. E2E conserva resultado e log próprios, mesmo
com texto de comando idêntico. Projetos externos, outras chamadas, o publisher
e o `review-ci` continuam medindo seus respectivos comandos. A suíte integral
seguinte volta a conferir a forma dos arquivos de missão, inclusive o checkpoint.
