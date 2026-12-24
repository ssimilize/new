# Bag

Everything a player carries, in one purse. No action changes it: other systems do, on the server, and `Got` says what came and why.

Contract, cheat and budget: `design/wild/CONTRACTS.md`, section bag. API and kinds: the header of `src/server/init.luau`.

- Kinds and their room are the table `KINDS`: a new good is one row there. `dye` (coats out of the dye tub) came with `work`.
- Things have the only room that grows: `Bag:RegisterRoom`, home gives more with each step.
- `Bag:Add` answers how many went in. Whoever gives something says what happens to the rest.

Check: `lune run scripts/test -- bag`.
