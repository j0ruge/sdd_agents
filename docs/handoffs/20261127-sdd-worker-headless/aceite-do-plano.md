# Extrato para o aceite da L5d

Base integrada \`1b1d1d07ae65815e23ce1015389d2bcd70227ac9\` na branch \`feat/sdd-worker-headless\`. Os merges da L5b (#529 e #531) e da L5c (#539 e #541) são ancestrais. A prova integrada \`tests/check-worker.sh\` nessa base saiu com rc 0 e confirmou que o despacho autorizado inicia uma vez antes da espera.

A entrega mantém dois incrementos. I1 prova lançamento, posse e retomada com um único supervisor. I2 prova os efeitos de dois lotes e a sobreposição permitida do planejamento de L2 com o EXEC de L1. O dimensionamento com a Ponytail reutiliza o relay, o runner e os sensores existentes. O plano preserva as escolhas do grill e os vínculos de risco.

O checkpoint passou na validação estrutural e os dois Checks pendentes ficaram vermelhos em \`eca027caf02a69395377bdb0aaa785a9203e44b4\`. O aceite exige revalidação da delegação e nova leitura do checkpoint no commit final do plano.
