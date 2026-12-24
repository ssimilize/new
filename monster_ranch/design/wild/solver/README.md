The numbers behind `../RING.md` (Python 3.12, numpy, numba; each call takes about a minute, the first one after a change of the rules compiles a minute longer; one core and 0.15 GB each).
`ring_rules.py` is the rule book as code: one function `step()` for a whole beat, and a switch for every variant that was tried (`CFG0` = what RING.md says).
`duel.py table | mixed | matrix | free` solves one against one exactly: worth of each power and stuff, stuffs with powers, power against power, must change against free choice. `answers.py` writes `answers.json`, the best mix for a champion.
`teams.py <seed> <games> small+great [file.npz]` lets learned players play random teams of three (other variants: `RING="echo=3 free=1"` in front); `pairs.py` and `spread.py <files>` find pairs, counters and how even whole teams are.
`wild.py table | habits | friends`: new, middling and good players against wild ones. Reaction times there are guesses.
