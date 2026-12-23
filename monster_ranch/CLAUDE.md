# Monster Ranch

This game is built with Shipyard. The method is in skill `shipyard`; the state is in this folder.
Run `yard status` first, every session. It shows the milestone, the open gates and who is working.

## The rules that keep this game moving
1. One milestone at a time, in order: Concept, Prototype, Vertical slice, Alpha, Beta, Launch, then
   expansions. Work only on the open gates of the current milestone (`yard status`).
2. A gate passes on evidence, not on your word: `yard verify <id> --evidence <file>`. Never edit
   `milestones/ladder.json` by hand.
3. Functional in the game first. A system is done when it was seen working (headless sim, then play),
   has a test and has a fresh preview. Fix what play shows before anything else.
4. A new idea is not a task: `yard park "<idea>"`. Parked ideas become expansions automatically.
5. No tool, pipeline or framework unless an open gate is blocked without it (`yard tool request`).
   Look in `yard lib` first: most tools already exist on this PC.
6. One session per system. Your first edit in a system claims it; an edit in someone else's is refused.
   Reach the holder with `yard msg <id> "..."`.
7. Never build blind: after a change run `yard check`, then `yard preview`, and look at the result.
8. Headless first (lune, rojo, selene). Studio is one shared window: use it only for what cannot be
   checked headlessly, take the Studio lease, and run `yard ram --wait` before play.
9. Memory is a feature: stay inside `budgets.json`; every connection and instance you create goes in a
   Bin; pooled things use Pool. `yard check` fails when the place is over budget.
10. The engine saying no is an obstacle to break, not a reason to stop: `yard obstacle new "..."` and
    skill `shipyard-breakthrough`. Plugins and external tools are allowed and expected.
11. Ask the owner once, through Pagebox, and keep working on other gates while you wait. Owner-only
    steps go to one list: `yard owner add "<step>"`.
12. State every delegated agent's model and effort (`yard route`). Use the `yard-*` agents.

## Where things are
- `design/` pitch, scope (MoSCoW, locked at the vertical slice), decisions. `milestones/` the ladder.
- `systems/<id>/` one folder per system: `system.json`, `src/{shared,server,client}`, `tests/`, `preview/`.
- `content/` data rows (new content should need no code). `packages/` Kernel, Bin, Signal, Pool, MemoryBudget.
- `art/ audio/ ui/ world/` assets by specialty, each with previews. `tools/` game tools. `labs/` experiments.
- `expansions/` backlog and the generated timeline. `previews/index.html` everything, visible.
- `status/<lane>.md` each lane's running note (`yard checkin` writes it). `build/` generated.
