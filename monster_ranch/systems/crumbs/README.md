# Crumbs

The stuffs of the lands are picked up while walking (`design/wild/NUMBERS.md` 20.10). In every square of 40 studs of open land lies one crumb of
what that land is made of: a drop of ink, a ball of wool, a cube of jelly. On the next game day (24 minutes) all of them lie somewhere else.
No button and no word: one walks into it, and it flies into the bag.

| size | how she finds it | units |
| --- | --- | --- |
| kitten | they glitter between the blades | 1 |
| horse | her hooves kick it loose, it hops ahead of her and she catches up | 2 |
| house | it is hidden in what she brushes against (a glint high up tells where), else it lies in the grass | 3 |
| hill | the ground around her paw jumps | 3 |

About five a minute on an ordinary way, never more than twelve in any minute (`Config.FULL` + `Config.BACK`). While the server would give
nothing, nothing lies there. None in a fight, a task, a hollow or a dream (`Mount:Busy`), none for a guest behind a friend, none high up in the air.

## How it works

`shared/Rules` says where a crumb lies, from the cell and the game day alone, the same on both sides: nothing is sent before one is found, and
the server has no instance. The server looks at where everybody walks four times a second (`Mount:Where`) and gives; the client shows it a moment
earlier, because feet and eyes are there. **There is no action**: the evening bot gets its crumbs by walking, like everybody else, and a cheat has
nobody to ask.

What a crumb looks like: `<land>/stuff_bit` in `shared/Kit/crumbs.luau`; a land without one of its own shows a drop of ink. Its sound is `crumb`
(`{ stuff, body }`) when Stage has it, and the step of that stuff.
