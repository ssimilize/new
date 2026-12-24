# Made at home

How the 48 works look (`content/Works`, page `design/wild/home/WORK.md` 2). Recipes only: `toon/made_<id>`; a part that turns by itself is
`toon/made_<id>_top`. Small ones are drawn 2 to 3 studs high, houses and hills 8: whoever puts them somewhere gives them their size.
They are a system of their own because one system may have 60,000 triangles a world, and the twelve places of `work` need theirs.

| File | What |
|---|---|
| `Kit/first.luau` | garden, mill, oven: the twelve of the first evening and the first days |
| `Kit/rounds.luau` | what one has in hand in the rounds at garden, mill and oven (`toon/round_<id>`) |
| `Kit/fetch.luau` | fetching post: cart, great hammock (+ net), island on a rope. The egg cap is `nest/cap` |
| `Kit/press.luau` | the press: medal, dominoes, spring, bridge; and the two stones a laid bridge is put together from (`made_bridge_span`, `made_bridge_paw`) |

Rules: at most 2,500 triangles, great ones 6,000; a face only where the thing is alive; front +z, stands on 0.
Pictures: `python tools/shot.py made/made --strip 2 --size 1136x640`. Numbers: `lune run scripts/kit -- --of Made`.
