# Proposta para a anatomia do agente

## 2. Ferramentas

Em `sdd run`, `sdd retry` e `sdd close` reais de projeto, o executável,
os agentes lidos pelo runner e os templates vêm do commit escolhido ao
iniciar a chamada. Na preparação da cópia, o runner anuncia o SHA e o
caminho e informa que as alterações locais da origem foram ignoradas.
Instalações sem Git mantêm o aviso e registram `kit_sha` nulo.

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


## 6. Sandboxes

A cópia automática ocupa aproximadamente 20 MB por versão usada e fica em
`~/.cache/sdd/kits/<identidade-do-clone>/<sha-completo>`. O runner verifica
o vínculo Git com o clone, o HEAD destacado, a limpeza do índice e da árvore
e os caminhos dos templates. A regra de leitura aponta para os templates
da cópia. Permissões de escrita do chapéu continuam sendo as do projeto.
O checkout principal usa a cópia automática mesmo com o HEAD destacado.
Um worktree vinculado e destacado, escolhido manualmente, é usado no lugar.
Alterações locais detectadas pelo Git ou falha na leitura do estado desse
worktree impedem a admissão da corrida e geram um diagnóstico com seu caminho.
O Claude pode usar um agente regular do projeto. Para um agente instalado
por symlink, o runner confere o conteúdo antes de cada sessão com `--agent`,
inclusive no retry interno. Uma diferença ou falha de leitura impede a
abertura da sessão e indica o link a corrigir.

Para inspecionar as versões, use `git -C <kit-principal> worktree list --porcelain`
e `git -C <cópia> status --porcelain --untracked-files=all`. Depois de confirmar
que a cópia está limpa e sem corridas em uso, remova-a com
`git -C <kit-principal> worktree remove <cópia>`.

## 7. Hooks

A troca para o kit escolhido ocorre antes de `coordination_enter`. O
`flock` da cópia protege sua preparação e é liberado antes da admissão no
checkout do projeto. Chamadas para projetos distintos podem usar a mesma
cópia. Uma disputa pelo mesmo checkout continua devolvendo
`CHECKOUT-BUSY` com rc 75, e alterar a cópia ativa aciona a guarda do kit.
