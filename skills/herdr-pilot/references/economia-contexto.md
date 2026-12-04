# Economia de contexto — comandos, fallbacks e modelos de handoff

Base: medição de 2026-11-29 (custo = nº de chamadas × contexto médio).

## Medir o contexto e o tempo parado de um worker (quem mede é o piloto)
Nem `hh usage` nem `hc ls` mostram o contexto **atual**: `hh usage` soma os tokens de todas as
chamadas (inclui cache read; só cresce) e `hc ls` só dá estado/turno. A fonte é o transcript
que a status line registra em `~/.claude/herdr-sessions/<tN>.json` (`transcript_path`).
Contexto atual = input + cache read + cache creation da última resposta:
```sh
t=t123  # endereço do worker (hc ls); o seu próprio: $HC_TERMINAL_ID
tp=$(jq -r .transcript_path ~/.claude/herdr-sessions/$t.json)
tail -n 200 "$tp" | jq -r 'select(.message.usage)|.message.usage|.input_tokens+(.cache_read_input_tokens//0)+(.cache_creation_input_tokens//0)' | tail -1
echo "parado há $(( ($(date +%s) - $(stat -f %m "$tp")) / 60 )) min"
```
Verificado em 2026-11-29 (t198 = 84.551; t6v = 268.788). Sem o `<tN>.json` (a status line
ainda não rodou) não há medida: decida pelo tamanho da fatia. Rode a medição junto com outro
bookkeeping, não numa chamada só para isso. Passou de ~150k → peça ao worker o `estado.md`
(abaixo); o worker não precisa se medir.

## Rodadas arquivadas (fallback)
O `hh done` arquiva cada rodada em `runs/<nome>/rodadaN.md` e cita o caminho na mensagem.
Se a mensagem do `[PRONTO]` não trouxer o caminho da rodada, copie
`runs/<nome>.md` para `runs/<nome>/rodadaN.md` (o `.md` é sobrescrito na próxima entrega).

## Screenshots
O piloto não abre PNG grande. O reviewer valida e cita o arquivo (`runs/<nome>/x.png`: o que
conferiu); prefira isso a ver você mesmo.
- Ver a tela do Herdr **agora**: `hh shot .herdr/runs/<nome>/x.png` (captura a janela atual,
  já sai ≤1200px; `--region x,y,w,h` recorta). Não mostra a evidência antiga do worker.
- Ver um PNG que um worker já salvou: `sips -Z 1200 <in.png> --out <out.png>` antes de abrir,
  ou peça ao reviewer que o descreva.

## Handoff do piloto — `<root>/.herdr/handoff.md`
Quando: item grande da missão fechado, ou o seu contexto passou de ~150k. Sobrescreva (o
anterior já foi absorvido). O cabeçalho tem de citar a missão/item e a data: o piloto novo só
o usa se baterem com a missão atual; senão o trata como histórico. Depois diga ao usuário: "abra um piloto novo; ele lê o handoff".
```
# Handoff — <missão> · item <n/nome> (<AAAA-MM-DD HH:MM>)
## Estado        — itens feitos / em curso (1 linha cada, com o worker vivo se houver)
## Decisões      — decisões de PRODUTO e por quê (1 linha cada); specs que o usuário aprovou
## Pendentes     — próximos passos na ordem, com o papel sugerido
## Workers vivos — nome, papel, para que serve, contexto aproximado
## Ponteiros     — .herdr/runs/<nome>.md e runs/<nome>/… relevantes (não copie o conteúdo)
```
Aprovações de ações externas ou sensíveis (push, PR, `--scope global`, permissões, config do
usuário, API paga) **não** atravessam sessões: não as registre como válidas; o piloto novo
pergunta de novo.

## Implementador em fatias — `runs/<nome>/estado.md` e `diff-rN`
No briefing do implementador:
- "A cada rodada, gere o diff só desta rodada em `.herdr/runs/<nome>/diff-rN` (`git diff`
  desde a rodada anterior; em Space sem git, `diff -u` contra o `.bak` da rodada anterior)."
- "Quando o piloto pedir (ou ao fechar a subetapa), grave `.herdr/runs/<nome>/estado.md` e
  entregue com `hh done`."
```
# Estado — <nome>
Feito: <subetapas concluídas, arquivos tocados, backups>
Falta: <próxima subetapa, critério de pronto>
Decisões/armadilhas: <o que não refazer, por quê>
Como validar: <comandos>
```
O próximo worker (mesmo papel, nome novo, ex.: `<nome>-2`) recebe no briefing:
"Contexto: leia `.herdr/runs/<nome>/estado.md` primeiro".

## Briefing da rodada N de revisão (`hc send <revisor>`)
Revisor ≠ autor; o mesmo revisor segue nas rodadas da mesma peça.
```
Rodada N. Diff só desta rodada: .herdr/runs/<impl>/diff-rN. Achados abertos: <ids, 1 linha cada>.
Confira que cada achado aberto foi resolvido e que nada da rodada anterior regrediu com os
testes críticos: <comandos>. Entregue só achados novos ou reabertos.
```
Rodada final: uma checagem completa curta da peça inteira (pega regressão fora do diff).
Revisor novo (contexto > ~150k ou parado > ~1h): briefing completo + "Achados resolvidos:
<lista>; abertos: <lista>" no lugar do histórico das rodadas.
