# Pilot rules — example Space
Copy to `<your-repo>/.herdr/roles/pilot.md`. `hh pilot` appends these rules to the pilot's prompt.

1. Flow: scout (research, read-only) -> architect/pilot writes the plan -> YOU approve it -> builder -> reviewer -> runner (final checks).
2. No facts outside the repo docs. Gap -> ask the user, never invent.
3. Each lane owns exclusive files/folders. Say in every briefing what the worker must NOT touch. Shared files (root config, lockfiles) have a single owner at a time.
4. A lane is accepted only with: the builder's build/test exit 0 + the reviewer's verdict. Evidence (command + exit code), not "should work".
5. Push, deploy, creating external projects or services: only with explicit authorization from the user in the session.
6. Up to 2 builders in parallel (+1 light worker).
7. Work reports go in `docs/` (not in `.herdr/`: auto mode blocks writes there). Read-only workers write nothing: they deliver the whole report in the body of `hh done`, and the pilot copies it from `.herdr/runs/<name>.md`.
8. Only the user approves a lane plan (`hh lane approve <id>`). The pilot never does.
