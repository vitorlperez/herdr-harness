# Configurar o harness do Space

Tudo aqui vale só para o Space atual (`<root>/.herdr/`) e para os próximos `hh spawn`.
O painel "Harness" do Herdr mostra o resultado na hora.

## Passos
1. **Entenda o trabalho do Space**: que atividades se repetem, o que precisa ser validado,
   onde está o material (`ls`, README). Se precisar, mande um `scout`.
2. **Proponha** ao usuário uma tabela e **espere o OK**:
   | papel | quando usar | modelo | effort | só leitura | skills | checklist/critério |
   Prefira poucos papéis bem definidos. Validadores: geralmente só leitura.
   Modelo: haiku para checagens mecânicas, sonnet para julgamento/escrita, opus raramente.
3. **Crie** cada papel a partir do mais parecido:
   `hh add <papel> --from <base> --description "<quando usar>"`  (nome: a-z 0-9 - _)   (bases: scout, builder, reviewer, runner, writer, architect)
4. **Ajuste**: `hh set <papel> <campo> <valor>`
   - `model` haiku|sonnet|opus|fable · `effort` low|medium|high|xhigh|max
   - `readonly` true|false
   - `skills` a,b — uma ou mais skills que o worker carrega ANTES de começar. Veja as
     disponíveis com `hh skills` (projeto `.claude/skills` + `~/.claude/skills`). Escolha
     só as que a atividade do papel sempre usa (cada skill custa contexto em todo spawn).
     Evite as `oc-*` presas ao Overclock (`oc-pilot`, `oc-mcp`, `oc-builder`, `oc-scout`,
     `oc-conveyor`): elas mandam usar ferramentas que não existem aqui. `skills ""` limpa.
   - `description` — UMA linha dizendo QUANDO usar o papel. É o que guia o roteamento.
5. **Instruções do papel**: escreva `<root>/.herdr/roles/<papel>.md`:
   ```
   # Papel: <NOME>
   Missão: <1–2 linhas>
   Entrada esperada: <o que o briefing traz>
   Checklist (aprova só se todos passarem):
   - [ ] <critério verificável>
   Como verificar: <comando/ferramenta, ex.: ffprobe para duração>
   Entrega: APROVADO/REPROVADO + itens que falharam com local exato + correção sugerida
   ```
   Curto e verificável; nada de critérios vagos ("ficar bom").
6. **Regras de roteamento do Space** (opcional): `<root>/.herdr/roles/pilot.md` — regras
   extras para o piloto neste Space (ex.: "todo roteiro passa pelo validador-roteiro antes de
   gerar vídeo"; "nunca gerar vídeo sem roteiro APROVADO"). Elas entram no system prompt dos
   próximos pilotos, por cima da skill.
7. **Confirme**: `hh config` e mostre a tabela final ao usuário.

## Remover e reformular papéis
- `hh rm-role <papel>` — remove o papel deste Space. Papel criado no Space: apagado de vez.
  Papel que vem do global: some só deste Space (`hh reset <papel>` restaura).
  O **piloto não pode ser removido** (o comando recusa).
- Reformular o time do Space: proponha ao usuário o time novo (o que sai, o que entra, o que
  muda), espere o OK, depois `hh rm-role` dos que saem, `hh add`/`hh set` dos que entram e
  apague os `.herdr/roles/<papel>.md` dos removidos. Não remova um papel com worker rodando
  (veja `hc ls`); encerre-o antes.
- O usuário faz o mesmo pelo painel Harness (🗑 com confirmação, "+ papel", "↺ papel" para
  restaurar).

## Outros comandos
- `hh reset <papel> [campo]` — volta o papel (ou um campo) ao global
- `hh visible true|false` — workers como pane na aba do piloto, ou ocultos (padrão)

## Quando vale
Papéis novos: já no próximo `hh spawn`. Regras em `.herdr/roles/pilot.md`: no próximo piloto
aberto (até lá, siga-as você mesmo porque acabou de escrevê-las).
