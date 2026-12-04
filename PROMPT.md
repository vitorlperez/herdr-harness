# Prompt: "make my Herdr like mine"

Paste the block below into Claude Code (already installed and logged in by you) on the Mac you want to set up.
Repo: <https://github.com/vitorlperez/herdr-harness> (Herdr itself is third-party: <https://herdr.dev>, Apache-2.0).

```text
You will set up my Mac with the Herdr agent runtime plus a harness layer ("hh") so it matches the author's setup.
Repo with the harness: https://github.com/vitorlperez/herdr-harness
Herdr is third-party (Apache-2.0): https://herdr.dev . What the harness needs: herdr-core (`hc`): https://github.com/herdrdev/herdr-core ,
and the Herdr app (`herdr-app`): https://github.com/herdrdev/herdr-app . NOT the Herdr TUI (herdrdev/herdr): it does not provide them.

Rules: go in order, tell me what you are about to run before each step, never invent or ask for secrets,
never print tokens/keys, never read or copy my credentials (the only exception is the account-usage check of `hh`, described in step 4), and stop and ask whenever something is missing.
I do the Claude Code login myself. Do not push, publish or create remote repos.

0. Prerequisites: macOS, git, Python 3.9+, Claude Code logged in. Check each with a version command and report.
1. Install the official herdr-core and Herdr app, using ONLY these official commands (herdr.dev/core, herdr.dev/download, and the READMEs of
   herdrdev/herdr-core and herdrdev/herdr-app). Show me each command before running it:
   `curl -fsSL https://releases.herdr.dev/core/install.sh | sh`   (herdr-core, provides `hc`)
   `curl -fsSL https://releases.herdr.dev/app/install.sh | sh`    (Herdr app, provides `herdr-app`; or I download the .dmg at https://herdr.dev/download)
   Do NOT install `herdr` via brew/mise (that is the TUI, not needed). Verify `hc --version` and `herdr-app --version` work and ~/.local/bin is on
   PATH; if not, ask me before editing my shell profile.
2. Clone the harness: `git clone https://github.com/vitorlperez/herdr-harness ~/herdr-harness && cd ~/herdr-harness`.
   Read README.md and skim bin/hh and install.sh before running anything, and tell me anything that looks unexpected.
3. Run `./install.sh --dry-run`, show me the output, then `./install.sh`. (It copies `hh` to ~/.local/bin, role templates to
   ~/.config/herdr-core/harness/, never overwrites an existing harness.json, and installs the skill `herdr-pilot` to ~/.claude/skills.)
   Make sure ~/.local/bin is on PATH (ask me before editing the profile).
4. Verify: `hh --help`, `hh config` (8 roles: pilot opus/medium; scout haiku/low read-only; builder sonnet/medium;
   reviewer sonnet/high read-only; runner haiku/low; writer sonnet/low; architect opus/high read-only; harness-smith opus/high), and `hh skills`.
   Warning to tell me, before I ever run `hh spawn`, `hh pilot` or `hh lane new`: to pick the Claude Code account with headroom, those commands and
   `hh accounts` read, for every account in hh's config (even if there is only one), my Claude Code OAuth token from the macOS Keychain and send it only to
   https://api.anthropic.com/api/oauth/usage to fetch usage, whenever the local 90-second usage cache is stale; if the token expired, hh runs
   `claude auth status` so Claude Code renews it. That endpoint is undocumented and there is no switch to disable this. Do NOT run these commands
   unless I ask and accept it; `hh --help`, `hh config`, `hh skills` and `hh lanes` do not do this.
5. Optional skills: the author also attaches third-party skills to some roles (oc-blackbox, oc-stamp, oc-route, advanced-evaluation,
   pr-review-toolkit, agent-harness-construction). They are NOT in the repo. Ask me if I want them; if yes, help me find each one at its
   own official source (and check its license) and then re-run `./install.sh --full-skills`. If no, keep the default (no skills on roles).
6. In a test repo of mine (ask me which, or create an empty one), create `.herdr/roles/pilot.md` and `.herdr/mission.md` from
   ~/herdr-harness/templates/space/, then run `hh config` there and show me the result.
7. Lanes with plan lock: explain that `hh lane new --id <ID> --title "<title>"` creates 1 worktree + 1 Herdr Space + 1 pilot;
   the pilot writes the lane's plano.md; ONLY I approve it (`hh lane approve <ID>`), approval is a sha256 of the file and a changed
   plan closes the lock again. You must never approve a plan yourself. Do a dry run only if I ask.
8. Optional task tracker: if I use Linear or Jira, help me connect its MCP connector in Claude Code (I log in), then show
   `hh lane set --source linear` or `--source jira`. Skip if I don't.
9. Final check: run `hh lanes` and `hh pilot --help`, summarize what was installed, where, and how to undo it
   (delete ~/.local/bin/hh, ~/.config/herdr-core/harness/, ~/.claude/skills/herdr-pilot; backups end in .bak-<timestamp>).

What I provide: the Claude Code login, a test repo, my tracker connector (if any), and approval of every plan.
```

## Prompt em português (mesmo conteúdo)

Cole no Claude Code (já instalado e logado por você) no Mac que quer configurar.

```text
Você vai configurar o meu Mac com o runtime de agentes Herdr e uma camada de harness ("hh"), igual ao setup do autor.
Repo do harness: https://github.com/vitorlperez/herdr-harness
Herdr é de terceiros (Apache-2.0): https://herdr.dev . O harness precisa do herdr-core (`hc`): https://github.com/herdrdev/herdr-core
e do app Herdr (`herdr-app`): https://github.com/herdrdev/herdr-app . NÃO do TUI (herdrdev/herdr): ele não fornece esses comandos.

Regras: siga em ordem, diga o que vai rodar antes de cada passo, nunca invente nem peça segredos, nunca imprima tokens/chaves,
nunca leia nem copie minhas credenciais (única exceção: a checagem de uso de contas do `hh`, descrita no passo 4), e pare e pergunte quando faltar algo. Eu faço o login do Claude Code.
Não faça push, não publique e não crie repositórios remotos.

0. Pré-requisitos: macOS, git, Python 3.9+, Claude Code logado. Confira cada um e reporte.
1. Instale o herdr-core e o app Herdr usando SÓ estes comandos oficiais (herdr.dev/core, herdr.dev/download e READMEs de herdrdev/herdr-core e
   herdrdev/herdr-app); mostre cada comando antes de rodar:
   `curl -fsSL https://releases.herdr.dev/core/install.sh | sh`   (herdr-core, fornece `hc`)
   `curl -fsSL https://releases.herdr.dev/app/install.sh | sh`    (app Herdr, fornece `herdr-app`; ou eu baixo o .dmg em https://herdr.dev/download)
   NÃO instale o `herdr` por brew/mise (é o TUI, não serve). Confirme `hc --version` e `herdr-app --version` e ~/.local/bin no PATH;
   se não, pergunte antes de editar meu perfil do shell.
2. Clone: `git clone https://github.com/vitorlperez/herdr-harness ~/herdr-harness && cd ~/herdr-harness`.
   Leia o README.md e passe os olhos em bin/hh e install.sh antes de rodar; avise se algo parecer estranho.
3. Rode `./install.sh --dry-run`, mostre a saída e depois `./install.sh` (copia o `hh` para ~/.local/bin, os papéis para
   ~/.config/herdr-core/harness/, nunca sobrescreve um harness.json existente e instala a skill `herdr-pilot`). Garanta ~/.local/bin no PATH.
4. Verifique: `hh --help`, `hh config` (8 papéis) e `hh skills`.
   Avise-me, antes de eu rodar `hh spawn`, `hh pilot` ou `hh lane new`: para escolher a conta do Claude Code com folga, esses comandos e o
   `hh accounts` leem, de cada conta da config do hh (mesmo que seja uma só), o token OAuth do Claude Code no Keychain e o enviam só a
   https://api.anthropic.com/api/oauth/usage para consultar o uso, sempre que o cache local de 90 s estiver vencido; se o token expirou, o hh roda
   `claude auth status` para o Claude Code renová-lo. O endpoint não é documentado e não há opção para desligar. NÃO rode esses comandos sem eu
   pedir e aceitar; `hh --help`, `hh config`, `hh skills` e `hh lanes` não fazem isso.
5. Skills opcionais de terceiros (oc-blackbox, oc-stamp, oc-route, advanced-evaluation, pr-review-toolkit, agent-harness-construction):
   NÃO estão no repo. Pergunte se quero; se sim, ajude a achar cada uma na fonte oficial (conferindo a licença) e rode
   `./install.sh --full-skills`. Se não, mantenha o padrão (papéis sem skills).
6. Num repo de teste meu, crie `.herdr/roles/pilot.md` e `.herdr/mission.md` a partir de ~/herdr-harness/templates/space/ e rode `hh config`.
7. Esteiras com trava do plano: explique `hh lane new --id <ID> --title "<título>"` (1 worktree + 1 Space + 1 piloto); o piloto escreve
   o plano.md; SÓ EU aprovo (`hh lane approve <ID>`), a aprovação é um sha256 e plano alterado reabre a trava. Você nunca aprova.
8. Opcional: se uso Linear ou Jira, ajude a conectar o MCP no Claude Code (eu faço o login) e mostre `hh lane set --source linear|jira`.
9. Final: rode `hh lanes` e `hh pilot --help`, resuma o que foi instalado e como desfazer.

Eu forneço: login do Claude Code, um repo de teste, o conector de tarefas (se usar) e a aprovação de cada plano.
```
