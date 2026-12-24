# Open land lab

Measures one big square of smooth terrain made from a seed. Results: `design/research/wild/10-openland-measured.md`.

- `python labs/openland/build.py bare|full --size 4096 --mode slice|fast|saved`, then `python labs/openland/studio.py bare|full` (`--close` closes only that Studio).
- `shared/` Land (height function, looks), Writer (terrain in slices), Shell (far tiles), Acts (flight, crater), Probe (numbers).
- `systems/openland` takes orders in the full place through the workspace attribute `OL_Order` (list in its header).
- Changing `settings().Rendering.QualityLevel` stays saved for every Studio on the PC: set it back to Level21 afterwards.
