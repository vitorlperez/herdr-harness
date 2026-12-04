# herdr-harness

An agent **harness** (`hh`) for [Herdr](https://herdr.dev): roles, a pilot that delegates and verifies,
"lanes" with a plan-approval lock, and task-tracker hooks. This repo is an **add-on**, not a fork of Herdr.

> Herdr is a third-party open source project (Apache-2.0, <https://herdr.dev>; the parts used here are [herdr-core](https://github.com/herdrdev/herdr-core) and the [Herdr app](https://github.com/herdrdev/herdr-app)). They are **not**
> included here and this repo is not affiliated with them. You install the official Herdr first, then this layer.

## What is here

| Path | What it is |
|---|---|
| `bin/hh` | The harness CLI (single-file Python 3, no dependencies). Talks to Herdr through its public CLIs `hc` and `herdr-app`. |
| `templates/harness.json` | Example global config: 8 roles (pilot, scout, builder, reviewer, runner, writer, architect, harness-smith) with model, effort, permission, read-only flag. No skills attached. |
| `templates/harness.full.json` | Same, with the skill names the author attaches to roles (see "Skills" below). |
| `templates/roles/*.md` | Instructions injected into each role. |
| `templates/space/pilot.md`, `mission.md` | Example per-repo pilot rules and mission (`<repo>/.herdr/`). |
| `skills/herdr-pilot/` | The author's Claude Code skill that turns a session into the **pilot**: think, delegate (`hh spawn`), verify, never execute. |
| `install.sh` | Idempotent installer (copies files; never overwrites your `harness.json`). |
| `PROMPT.md` | One prompt to paste into Claude Code: "make my Herdr like Vitor's". |

## What `hh` adds on top of Herdr

- **Roles** with their own model/effort/skills/instructions, global config plus per-repo override (`hh config`, `hh set`, `hh add`).
- **Pilot** (`hh pilot`): plans and delegates each activity to the cheapest role that solves it, then verifies. Context renewal with `hh pilot --renew`.
- **Workers** (`hh spawn`) finish with `hh done`, which writes `.herdr/runs/<name>.md` and notifies the parent.
- **Lanes** (`hh lane new`): 1 task = 1 git worktree + 1 Herdr Space + 1 pilot, several at once.
  Stages: understand, plan, implement, review, test, ready-for-PR.
- **Plan lock**: a lane cannot move past "plan" until the human approves `plano.md`. The approval is a **sha256** of the file;
  if the plan changes afterwards, the lock closes again. Agents are denied `hh lane approve`.
- **Issue trackers**: `hh lane set --source linear|jira|none` links a lane to an issue (Linear/Jira are reached through the
  MCP connectors of your Claude Code; `hh` itself stores no credentials for them).
- Multi-account rotation for Claude Code (`hh accounts`), per-terminal token usage (`hh usage`), window screenshots (`hh shot`).

## Requirements

macOS (the author's setup), Python 3.9+, git, [Claude Code](https://claude.com/claude-code) installed and **logged in by you**,
and the official herdr-core (`hc`) plus, for pilots/lanes, the Herdr app (`herdr-app`), both on `PATH` (below).

## 1. Install Herdr (official sources)

`hh` talks to two commands, both from the official Herdr project:

- **`hc`**, from **herdr-core** (<https://github.com/herdrdev/herdr-core>, <https://herdr.dev/core>): runs programs and agents in terminals that stay alive. Required for everything.
- **`herdr-app`**, from the **Herdr app** (<https://github.com/herdrdev/herdr-app>, <https://herdr.dev/download>): needed for `hh pilot`, `hh lane` and `hh shot`.

Official install commands, as written in those pages:

```sh
# herdr-core (hc): macOS / Linux  (herdr.dev/core, README of herdrdev/herdr-core)
curl -fsSL https://releases.herdr.dev/core/install.sh | sh
# Windows (per the same page): powershell -c "irm https://releases.herdr.dev/core/install.ps1 | iex"

# Herdr app (herdr-app): README of herdrdev/herdr-app
curl -fsSL https://releases.herdr.dev/app/install.sh | sh
# or, on a Mac, download the .dmg at https://herdr.dev/download and drag Herdr to Applications
```

According to herdr.dev/download, the app installer also sets up herdr-core if you do not have it, and "puts the command in `~/.local/bin`";
the core installer puts `herdr-core` in `~/.local/bin`, with `hc` beside it if no `hc` exists yet (per the installer's own header). `hc update` updates the core. Check with `hc --version` and
`herdr-app --version`, and make sure `~/.local/bin` is on `PATH`. `install.sh` here warns if either command is missing.

**Not needed:** `herdrdev/herdr` (<https://herdr.dev>, "Herdr TUI") is a separate terminal UI (`brew install herdr`, `mise use -g herdr`). It does
not provide `hc` or `herdr-app`; install it only if you want that interface, `hh` does not use it.

## 2. Install the harness

```sh
git clone <this-repo-url> herdr-harness
cd herdr-harness
./install.sh --dry-run     # see what it would do
./install.sh               # --full-skills to use the author's skill list, --force to replace differing files
hh --help
hh config
```

Files written: `~/.local/bin/hh`, `~/.config/herdr-core/harness.json` (only if missing),
`~/.config/herdr-core/harness/roles/*.md`, `~/.claude/skills/herdr-pilot/`. Override with `HH_BIN_DIR`, `HH_CONFIG_DIR`, `HH_SKILLS_DIR`.
Running it twice changes nothing; files that differ are kept unless you pass `--force` (a `.bak-<timestamp>` is made).

## 3. Use it in a repo

```sh
mkdir -p .herdr/roles
cp <herdr-harness>/templates/space/pilot.md   .herdr/roles/pilot.md
cp <herdr-harness>/templates/space/mission.md .herdr/mission.md
hh pilot "your mission"                        # opens the pilot in a new tab
hh lane new --id ENG-1 --title "My task"       # plan -> you approve with: hh lane approve ENG-1
```

## Skills

Included: **`herdr-pilot`** (the author's own). Not included: the other skills named in `templates/harness.full.json`
(`oc-blackbox`, `oc-stamp`, `oc-route`, `advanced-evaluation`, `pr-review-toolkit`, `agent-harness-construction`).
They are third-party or of unclear origin, so each stays with its own author: install them from their own sources if you want them,
or keep `skills: []` in your roles (the default `harness.json`). The harness works without them.

## Safety

No credentials, tokens, e-mails or server addresses are stored in this repo. One feature touches credentials, so read this:

- **Account usage check.** To pick the Claude Code account with headroom, `hh spawn`, `hh pilot` and `hh lane new` (which opens a pilot) call
  the same code as `hh accounts`. When the local usage cache (`~/.local/state/hh/accounts-cache.json`, valid for 90 s) is missing, older than 90 s
  or the list of accounts changed, `hh` does this for **every account in its config, even if there is only one** (the default is a single
  account using `~/.claude`): it reads that account's Claude Code OAuth access token from your macOS Keychain (`security find-generic-password`) and sends it
  as a Bearer token **only** to `https://api.anthropic.com/api/oauth/usage` to fetch the 5-hour and weekly usage. If the token has expired, `hh` runs
  `claude auth status` for that account so Claude Code renews it, and reads the Keychain again. If the call fails it falls back to the usage the
  Claude Code status line wrote locally (`herdr-usage.json`). `hh accounts` and `hh accounts --refresh` do the same on demand.
  The endpoint is not a documented, stable public API. The token is not sent anywhere else. The cache keeps usage numbers and the
  account's e-mail and organization name (read from Claude Code's own `.claude.json`) on your disk, not the token.
- **There is no switch to turn this off** (and this repo does not change `hh`'s behavior). If you do not accept it, do not run `hh spawn`, `hh pilot`,
  `hh lane new` or `hh accounts`: the commands that never reach this code are the read-only ones such as `hh config`, `hh skills`, `hh lanes`, `hh done` and `--help`.
  Read `pick_account`, `accounts_state` and `fetch_account` in `bin/hh` before using it.

Review `bin/hh` before running it, as with any script. `install.sh` makes no network calls and never uses sudo.

## License

Apache-2.0 (see `LICENSE`, `NOTICE`). Herdr and Claude Code are separate products with their own licenses.

---

## Resumo em português

**herdr-harness** é uma camada de harness (`hh`) sobre o [Herdr](https://herdr.dev) oficial (de terceiros, Apache-2.0; usa o `hc` do [herdr-core](https://github.com/herdrdev/herdr-core) e o [app Herdr](https://github.com/herdrdev/herdr-app); **não** vêm neste repo e este repo não é afiliado a eles).
Traz: papéis (piloto, scout, builder, reviewer...), piloto que delega e verifica sem executar, workers que encerram com `hh done`,
**esteiras** (1 tarefa = 1 worktree + 1 Space + 1 piloto) com **trava do plano por sha256** (só o humano aprova: `hh lane approve`),
integração de tarefas com Linear/Jira (`hh lane set --source`), renovação do piloto e rodízio de contas do Claude Code. Atenção: `hh spawn`, `hh pilot`, `hh lane new` e `hh accounts` leem o token OAuth do Claude Code no Keychain (de cada conta configurada, mesmo uma só) e o enviam só a api.anthropic.com para consultar o uso, quando o cache local de 90 s vence; não há opção para desligar (detalhes em Safety).

Como usar: 1) instale o herdr-core (`curl -fsSL https://releases.herdr.dev/core/install.sh | sh`) e o app Herdr (<https://herdr.dev/download>); o `herdrdev/herdr` (TUI) não serve para o `hh`; 2) `git clone` + `./install.sh --dry-run` e depois `./install.sh`;
3) num repo, copie `templates/space/pilot.md` e `mission.md` para `.herdr/` e rode `hh pilot "missão"`.
O `install.sh` é idempotente e nunca sobrescreve o seu `harness.json`. Só a skill `herdr-pilot` está incluída; as demais ficam de fora por serem de terceiros.
Para deixar tudo igual ao do autor com um único prompt, abra o Claude Code e cole o conteúdo de [`PROMPT.md`](PROMPT.md).
