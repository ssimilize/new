# Lane eggs: running note

Newest last. A session that takes this lane over reads the tail first.

- 2026-12-23T09:30:13Z doing: Client half of eggs: reading, then shells, hatch, cards, book, forecast
- 2026-12-23 paw prints (D23). Rule, card, book, stamp, texts, specs are in. **What the nine simulated hours say** (`scripts/play --minutes 60`, thumb x
  seed 1, 2, 3; before = commit 846eed9, after = the same with only the rule; minutes:seconds):

  | thumb | longest time without anybody new, before | after | of that while a common, uncommon or rare could still come | time with only legendaries left |
  |---|---|---|---|---|
  | NEW | 20:43, 32:55, 20:52 | 34:04, 18:25, 19:55 | 3:45, 4:40, 5:12 | 40:04, 35:29, 35:16 |
  | USUAL | 21:59, 20:27, 19:14 | 15:12, 19:39, 23:19 | 5:51, 6:53, 6:16 | 28:40, 27:28, 30:32 |
  | GOOD | 21:36, 17:45, 22:14 | 21:15, 20:15, 17:19 | 5:38, 5:39, 5:37 | 29:23, 32:07, 31:00 |

  **The goal (at most 9 minutes for USUAL) is missed: 15 to 23 minutes.** The prints do what they are for: while anybody but a legendary is missing, nobody
  waits longer than 7 minutes. But they work so well that all twelve of the four open worlds are at home by minute 20 to 27, and then nobody new is left
  until Foil Fair opens (minute 39 to 50). Another number does not help (USUAL, longest): 6 prints 19:44, 18:20, 18:46; 10: 15:04, 18:12, 18:03;
  12: 13:21, 16:34, 20:35; 14: 13:13, 15:26, 18:51. Foil Fair lower helps no more: 2,000 m 21:51, 18:00, 21:59; 1,600 m 26:15, 22:27, 23:13.
  So eight stays. What is missing is something new for a nest that is complete but for its legendary: a decision of the lead.
- 2026-12-23T13:38:03Z doing: eggs: last proofs of paw prints, then measuring rules for the last (legendary) egg of a nest
- 2026-12-23 **the last egg of a nest: rules measured, nothing built, the lead decides.** The table above has a flaw: the test kernel always starts its dice with the
  same number (`MockAdapters` Seed 1234567), so its three seeds shared one run of egg luck and differed in the thumb only. New runs with real luck: a copy
  of commit 4ecb99b, dice and weather different in each run, 60 minutes, USUAL, 40 runs a rule (24 for the two "both" rows). Minutes, median / nine of ten
  runs stay below. "Rule" = what happens in a nest that lacks only its legendary; twins leave prints there too.

  | rule | longest without a new pet | longest without a new pet or coat | legendaries after 1 h | stars after 1 h |
  |---|---|---|---|---|
  | today | 15.6 / 19.7 (worst 26.5) | 10.7 / 14.7 | 0.6 | 115k |
  | **8 prints: the next egg wears a coat she lacks** | 15.4 / 19.6 | **6.1 / 6.7** | 0.6 | 116k |
  | the same, and the 24th print brings the legendary | 14.6 / 17.1 | 6.0 / 6.3 | 1.1 | 125k |
  | the same, and the 32nd print brings the legendary | 15.0 / 18.8 | 6.1 / 6.9 | 0.8 | 121k |
  | 8 prints bring the legendary | 8.8 / 15.4 | 7.0 / 11.8 | 4.9 | 192k |
  | 12 prints bring the legendary | 9.2 / 10.1 (worst 10.1) | 7.7 / 9.7 | 3.9 | 170k |
  | 16 / 24 prints bring the legendary | 11.5 / 13.1, 14.5 / 17.5 | 8.5 / 11.9, 10.1 / 14.4 | 2.7, 1.3 | 141k, 120k |
  | warmer trail: +1 / +2 points legendary a print | 15.4 / 19.3, 15.2 / 19.2 | 10.5 / 14.7 | 1.1, 1.6 | 119k, 134k |
  | a twin there counts 3 / 5 / 8 times for Big Mama's promise | 13.1 / 16.3, 12.2 / 14.7, 9.9 / 10.1 | 9.0, 9.3, 7.8 | 1.4, 2.4, 3.6 | 127k, 141k, 171k |

  Other thumbs, new pet or coat, today -> coat rule: NEW 10.7 / 14.5 -> 5.8 / 6.9; GOOD 12.7 / 14.2 -> 6.3 / 7.0. Prints as they are, with real luck: while a
  common, uncommon or rare is missing the longest wait is 5.5 / 6.3, worst 7.6 (USUAL); NEW worst 9.7; GOOD worst 6.3. So "at most 7" above was a little too good.
  Ten hours (five runs a rule, a hint only): coats at home 86 today, 122 with the coat rule, of 360; legendaries after 2 h 1.8 today, 1.6 coat rule,
  5.2 with the 24th print, 6.0 with 12 prints.
  **Recommendation: the coat rule.** Same eight prints, same stamp, legendary odds untouched, economy unchanged. It does not meet the goal as written (a new
  PET within 9 minutes); only about 12 prints to a legendary comes near, and that makes four legendaries of the first hour. Its price: weather coats run out sooner.
- 2026-12-23T13:51:20Z doing: eggs: rules for the last egg measured (status/eggs.md); running own specs and neighbours, then the report
- 2026-12-23 **the coat rule is built (D26).** Common, uncommon and rare of a nest at home: eight prints there and the next egg wears a coat its pet lacks.
  Measured on the finished rule, own dice and weather each, 60 minutes, middle / nine of ten / most (`scripts/play --minutes 60 --runs 40`):
  USUAL (40) pet or coat 10:40 / 14:41 / 18:37 before, **6:11 / 6:43 / 7:03** now: goal met. A new PET still takes 15:30 / 18:31 / 27:38 (before 15:32 / 19:23 / 26:31).
  NEW (24) 5:39 / 6:50 / 6:54, pet 18:04 / 22:35 / 25:08. GOOD (24) 6:11 / 6:33 / 6:57, pet 20:39 / 25:26 / 27:04. Legendaries (0 in the middle, 3 at most) and stars as before.
  Cases, all in `Rules.goal`, `Rules.prints`, `Draw` and the specs: a pet with all coats lets a sister go first; prism comes last; when common to rare have every
  coat the prints rest, even if the legendary lacks one; a legendary with every coat comes as she is and the prints wait; a new storm coat wins and the prints wait.
  Open: only ears and Studio can judge stamp, star notes and the second in which the coat runs over the shell. Weather coats run out sooner (hint: 122 of 360 after ten hours, 86 before).
