# How a sheet of stuffs is judged

One sheet = one stuff, one body (baby, teen, adult, mega), 36 families, nine in a row, in the order of `content/Lines.luau`. Pictures come
from Studio (`build.py`), never from the mock: it cannot draw glass, foil or cloth.

Look at the sheet small first (as on a phone), then at every row large. For each family give one line, only when something is wrong:

    <family>  <mark>  <what one sees, where>

| Mark | Meaning |
|---|---|
| `NAME` | a stranger would not say this material |
| `FACE` | something lies over an eye or the mouth, an eye is made of the stuff, two mouths, a line through the face |
| `GREY` | dull or washed out; its own colours are gone (film and moon are pale on purpose: there only when it looks dirty) |
| `PLASTIC` | looks like a smooth plastic figure |
| `HOLE` | one looks into the body or through it where the stuff is not clear; torn at a seam |
| `LOST` | the family cannot be told any more: what makes it that family has vanished |
| `UGLY` | fits none of these and one would not want to have it; say why |

What each stuff must say at once:

| Stuff | From afar | From near |
|---|---|---|
| ink | thick black line, flat tones | brush ends, dots in the shade |
| jelly | light goes through it | bubbles, wet spots, something darker inside |
| clay | lumpy, matt, rich colours | thumbprints with loops, dents, streaks of a second colour |
| plush | a stitched seam | thick thread, a button or a patch, pile |
| foil | shines, blown up tight | crimped weld, creases running into it |
| paint | streaks in several hues | strokes that stand out, drips |
| film | black and white, white rim or black line | grain, a scratch |
| fluff | soft outline, no hard edge anywhere | fine hair in whirls |
| moon | pale, with craters | dust, a rim round every hole |

Not a fault: the pose, a shut eye, the light, what a family has around it (rings, lightning).
At the end: the three worst, the three best, and one sentence on whether the whole sheet looks as if one hand had made it.

## Before anybody opens Studio

- `python labs/stuffsheet/sheet.py ink plush jelly --form 3` paints every family by itself: real shapes, colours and drawings, six families a sheet, for
  each stuff the front, the back and thumb size. Eight seconds a body, no Studio, no picture slot (`--line staticat --px 460` for one of them).
  It does not show the shine of glass and foil, shadows and the pose.
- `lune run labs/stuffsheet/faces -- ink plush jelly --form 2` finds what lies over an eye or a mouth by numbers, the most triangles and where colour
  gets lost. What it names is looked at first.
- Whole books go through the line: `python tools/line.py <lane> + view ! <command>`.
