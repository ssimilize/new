--!strict
--[[
	Phrases: the 48 bars a climb is made of. A row is a new phrase: no code.

	One phrase is a bar of eight eighths (2 seconds). `path` is the line the rings hang on, `side` a second line
	that leaves it and comes back: the fork, rings here or stars there. Both are functions of u (0 to 1 over the
	bar) and give x and y from -1 to 1; the course turns, mirrors and stretches them by the level of the world.

	  rings    one letter an eighth: o ring                    . nothing
	  stars    on the path:  * two stars   1 one   D four, a roll   O a bunch of six   J eight around a ring
	           on the side:  + two stars   Q a bunch of six         x two on each line
	  hazards  m on the other side of the window   i in the middle   n beside the path   s beside the side line
	           g a gate: one left, one right       c a corridor: one above, one below    f somewhere far
	  answer   how the next bar replies: mirror (left and right), flip (up and down), turn (both), again
	  level    1 to 6: from which worlds on it is flown
	  long     the shape needs two bars; the second one goes on instead of replying

	Only + - * / and sqrt: a phone and the server must get the same digits.
]]

export type Path = (number) -> (number, number)
export type Phrase = {
	id: string,
	level: number,
	path: Path,
	side: Path?,
	rings: string,
	stars: string,
	hazards: string,
	answer: string,
	long: boolean?,
}

-- ─── Curves without a sine of the machine ────────────────────────────────────────────

-- Sine of so many full turns, right to a thousandth.
local function sin(turns: number): number
	local f = turns - math.floor(turns)
	local y = if f < 0.5 then 8 * f * (1 - 2 * f) else -8 * (f - 0.5) * (2 - 2 * f)
	return 0.225 * (y * math.abs(y) - y) + y
end

local function cos(turns: number): number
	return sin(turns + 0.25)
end

-- 0 at the ends of each piece, 1 in its middle.
local function hop(u: number, times: number?): number
	local f = u * (times or 1)
	f -= math.floor(f)
	return 4 * f * (1 - f)
end

-- A straight way through points at equal distances in time.
local function through(points: { { number } }): Path
	return function(u: number): (number, number)
		local at = math.clamp(u, 0, 1) * (#points - 1)
		local index = math.min(math.floor(at), #points - 2)
		local a, b, f = points[index + 1], points[index + 2], at - index
		return a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f
	end
end

local function sweep(u: number): (number, number)
	return 2 * u - 1, 0
end

local Curves = { sin = sin, cos = cos, hop = hop, through = through }

-- ─── The bars ────────────────────────────────────────────────────────────────────────

local List: { Phrase } = {
	-- Level 1: one line, long bends, clouds far away
	{
		id = "stroll",
		level = 1,
		path = sweep,
		rings = "o...o...",
		stars = "********",
		hazards = "........",
		answer = "mirror",
	},
	{
		id = "hill",
		level = 1,
		path = function(u)
			return 2 * u - 1, 2 * hop(u) - 1
		end,
		rings = "o...o...",
		stars = "********",
		hazards = "....m...",
		answer = "mirror",
	},
	{
		id = "swing",
		level = 1,
		path = function(u)
			return cos(u / 2), 1 - 2 * hop(u)
		end,
		rings = "o...o...",
		stars = "********",
		hazards = "........",
		answer = "mirror",
	},
	{
		id = "wave",
		level = 1,
		path = function(u)
			return 2 * u - 1, sin(u)
		end,
		rings = "o.o...o.",
		stars = "********",
		hazards = "..m.....",
		answer = "mirror",
	},
	{
		id = "pearls",
		level = 1,
		path = sweep,
		rings = "o...o...",
		stars = "..O...O.",
		hazards = "........",
		answer = "mirror",
	},
	{
		id = "ramp",
		level = 1,
		path = function(u)
			return 2 * u - 1, 2 * u - 1
		end,
		rings = "o.o.o...",
		stars = "********",
		hazards = "...m....",
		answer = "turn",
	},
	{
		id = "heartbeat",
		level = 1,
		path = function(u)
			return 0.7 * sin(u), 0.4 * sin(u)
		end,
		rings = "o.o.o...",
		stars = "O.**O...",
		hazards = "......f.",
		answer = "mirror",
	},
	{
		id = "snake",
		level = 1,
		path = function(u)
			return sin(u), 2 * u - 1
		end,
		rings = "..o...o.",
		stars = "********",
		hazards = "..m...m.",
		answer = "flip",
	},

	-- Level 2: circles, hops and steps; the first gates
	{
		id = "bounce",
		level = 2,
		path = function(u)
			return 2 * u - 1, 2 * hop(u, 2) - 1
		end,
		rings = "o...o...",
		stars = "********",
		hazards = "..m...m.",
		answer = "mirror",
	},
	{
		id = "loop",
		level = 2,
		path = function(u)
			return sin(u), -cos(u)
		end,
		rings = "o..o..o.",
		stars = "********",
		hazards = "...i....",
		answer = "mirror",
	},
	{
		id = "ladder",
		level = 2,
		path = function(u)
			return 0.25 * sin(u), 2 * u - 1
		end,
		rings = "o.o.o.o.",
		stars = "*.*.*.O.",
		hazards = "...f....",
		answer = "flip",
	},
	{
		id = "ripple",
		level = 2,
		path = function(u)
			return 2 * u - 1, 0.55 * sin(2 * u)
		end,
		rings = "o...o...",
		stars = "********",
		hazards = ".m...m..",
		answer = "mirror",
	},
	{
		id = "doorway",
		level = 2,
		path = function(u)
			return 0.8 * sin(u / 2), 0.6 * sin(u)
		end,
		rings = "..o...o.",
		stars = "**O.**..",
		hazards = "..g.....",
		answer = "mirror",
	},
	{
		id = "hopscotch",
		level = 2,
		path = through({
			{ -1, -1 },
			{ -1, -1 },
			{ -0.33, -0.33 },
			{ -0.33, -0.33 },
			{ 0.33, 0.33 },
			{ 0.33, 0.33 },
			{ 1, 1 },
			{ 1, 1 },
			{ 1, 1 },
		}),
		rings = "o...o...",
		stars = "D.D.D.D.",
		hazards = "...m....",
		answer = "turn",
	},
	{
		id = "scoop",
		level = 2,
		path = function(u)
			return sin(u), 1 - 2 * hop(u, 2)
		end,
		rings = "..o...o.",
		stars = "********",
		hazards = "....i...",
		answer = "flip",
	},
	{
		id = "swirl",
		level = 2,
		path = function(u)
			local r = 0.2 + 0.8 * u
			return r * sin(1.25 * u), r * cos(1.25 * u)
		end,
		rings = "o...o...",
		stars = "********",
		hazards = "......i.",
		answer = "turn",
	},

	-- Level 3: the line splits
	{
		id = "fork",
		level = 3,
		path = function(u)
			return -hop(u), 0.6 * (2 * u - 1)
		end,
		side = function(u)
			return hop(u), 0.6 * (2 * u - 1)
		end,
		rings = "o..o..o.",
		stars = "*+x++x+*",
		hazards = "...i....",
		answer = "mirror",
	},
	{
		id = "braid",
		level = 3,
		path = function(u)
			return sin(u), 0.7 * (2 * u - 1)
		end,
		side = function(u)
			return -sin(u), 0.7 * (2 * u - 1)
		end,
		rings = "..o...o.",
		stars = "*++x*++x",
		hazards = "........",
		answer = "flip",
	},
	{
		id = "zigzag",
		level = 3,
		path = through({ { -1, -1 }, { -0.5, 1 }, { 0, -1 }, { 0.5, 1 }, { 1, -1 } }),
		rings = "o...o...",
		stars = "********",
		hazards = "..m...m.",
		answer = "mirror",
	},
	{
		id = "eight",
		level = 3,
		path = function(u)
			return sin(u), 0.9 * sin(2 * u)
		end,
		rings = "o..o..o.",
		stars = "********",
		hazards = "..m...m.",
		answer = "flip",
	},
	{
		id = "overunder",
		level = 3,
		path = function(u)
			return 2 * u - 1, hop(u)
		end,
		side = function(u)
			return 2 * u - 1, -hop(u)
		end,
		rings = "o...o...",
		stars = "*++xx++*",
		hazards = "...i....",
		answer = "mirror",
	},
	{
		id = "slalom",
		level = 3,
		path = function(u)
			return cos(u), 0.3 * sin(2 * u)
		end,
		rings = "o...o...",
		stars = "********",
		hazards = "m...m...",
		answer = "mirror",
	},
	{
		id = "crown",
		level = 3,
		path = through({ { -0.8, 0 }, { -0.8, 0 }, { 0.8, 0.5 }, { 0.8, 0.5 }, { -0.8, 0 } }),
		rings = "o...o...",
		stars = "J...J...",
		hazards = "..f...f.",
		answer = "flip",
	},
	{
		id = "hook",
		level = 3,
		path = function(u)
			return sin(0.7 * u), -cos(0.9 * u)
		end,
		rings = "o...o.o.",
		stars = "********",
		hazards = "..i..m..",
		answer = "turn",
	},

	-- Level 4: more to choose, less room
	{
		id = "orbit",
		level = 4,
		path = function(u)
			return 0.15 * sin(u), 0.15 * cos(u)
		end,
		side = function(u)
			return sin(u), cos(u)
		end,
		rings = "o..o..o.",
		stars = "x++x+x++",
		hazards = "........",
		answer = "mirror",
	},
	{
		id = "square",
		level = 4,
		path = through({ { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 }, { -1, -1 } }),
		rings = "o.o.o...",
		stars = "********",
		hazards = ".i...i..",
		answer = "turn",
	},
	{
		id = "treasure",
		level = 4,
		path = function(u)
			return -0.4 - 0.6 * hop(u), 0.5 * sin(u)
		end,
		side = function(u)
			return -0.4 + 1.4 * hop(u), 0.5 * sin(u)
		end,
		rings = "o..o..o.",
		stars = "*..xQ+.*",
		hazards = "......n.",
		answer = "mirror",
	},
	{
		id = "gallop",
		level = 4,
		path = function(u)
			return 2 * u - 1, 2 * hop(u, 2.666) - 1
		end,
		rings = "o..o..o.",
		stars = "********",
		hazards = ".m..m...",
		answer = "mirror",
	},
	{
		id = "rails",
		level = 4,
		path = function(u)
			return -0.48, sin(u)
		end,
		side = function(u)
			return 0.48, sin(u)
		end,
		rings = "o...o...",
		stars = "x+x+x+x+",
		hazards = "........",
		answer = "mirror",
	},
	{
		id = "corridor",
		level = 4,
		path = function(u)
			return 2 * u - 1, 0.35 * sin(u)
		end,
		rings = "o...o...",
		stars = "********",
		hazards = "..c...c.",
		answer = "mirror",
	},
	{
		id = "compass",
		level = 4,
		path = through({
			{ 0, 1 },
			{ 0, 0 },
			{ 1, 0 },
			{ 0, 0 },
			{ 0, -1 },
			{ 0, 0 },
			{ -1, 0 },
			{ 0, 0 },
			{ 0, 1 },
		}),
		rings = "o...o...",
		stars = "D.D.D.D.",
		hazards = "...f...f",
		answer = "mirror",
	},
	{
		id = "surf",
		level = 4,
		path = function(u)
			return cos(u / 2), 0.9 * sin(1.5 * u)
		end,
		rings = "o.o...o.",
		stars = "********",
		hazards = "m...m...",
		answer = "mirror",
	},

	-- Level 5: both hands full
	{
		id = "plait",
		level = 5,
		path = function(u)
			return 0.8 * sin(2 * u), 0.8 * (2 * u - 1)
		end,
		side = function(u)
			return -0.8 * sin(2 * u), 0.8 * (2 * u - 1)
		end,
		rings = "o..o..o.",
		stars = "*+x+*+x+",
		hazards = "........",
		answer = "flip",
	},
	{
		id = "spiral",
		level = 5,
		path = function(u)
			local r = 1 - 0.85 * u
			return r * cos(1.5 * u), r * sin(1.5 * u)
		end,
		rings = "o..o..o.",
		stars = "********",
		hazards = "..m..m..",
		answer = "turn",
	},
	{
		id = "needle",
		level = 5,
		path = function(u)
			return 0.8 * sin(u), 0.7 * cos(u / 2)
		end,
		rings = "..o...o.",
		stars = "********",
		hazards = "..g...g.",
		answer = "mirror",
	},
	{
		id = "switchback",
		level = 5,
		path = through({ { -1, -1 }, { 1, -0.5 }, { -1, 0 }, { 1, 0.5 }, { -1, 1 } }),
		rings = "o...o...",
		stars = "********",
		hazards = ".n...n..",
		answer = "flip",
	},
	{
		id = "bow",
		level = 5,
		path = function(u)
			return sin(u), sin(2 * u)
		end,
		side = function(u)
			return -sin(u), sin(2 * u)
		end,
		rings = "..o...o.",
		stars = "*+x+*+x+",
		hazards = "........",
		answer = "flip",
	},
	{
		id = "minefield",
		level = 5,
		path = function(u)
			return cos(u / 2), 0.7 * sin(u)
		end,
		rings = "o...o...",
		stars = "********",
		hazards = ".n.n.n..",
		answer = "mirror",
	},
	{
		id = "heart",
		level = 5,
		long = true,
		path = through({
			{ 0, -1 },
			{ 0.35, -0.6 },
			{ 0.7, -0.2 },
			{ 0.95, 0.25 },
			{ 0.9, 0.7 },
			{ 0.55, 1 },
			{ 0.2, 0.85 },
			{ 0, 0.4 },
			{ -0.2, 0.85 },
			{ -0.55, 1 },
			{ -0.9, 0.7 },
			{ -0.95, 0.25 },
			{ -0.7, -0.2 },
			{ -0.35, -0.6 },
			{ 0, -1 },
		}),
		rings = "o...o...",
		stars = "********",
		hazards = "....i...",
		answer = "again",
	},
	{
		id = "leap",
		level = 5,
		path = function(u)
			return cos(u), 1.6 * hop(u, 2) - 0.8
		end,
		rings = "o...o...",
		stars = "D***D***",
		hazards = "..n...n.",
		answer = "mirror",
	},

	-- Level 6: the sky shows off
	{
		id = "cyclone",
		level = 6,
		path = function(u)
			return 0.8 * sin(2 * u), 0.9 * cos(2 * u)
		end,
		rings = "o..o..o.",
		stars = "********",
		hazards = "..i...i.",
		answer = "mirror",
	},
	{
		id = "pinball",
		level = 6,
		path = through({ { -1, 1 }, { 1, 0.4 }, { -0.6, -0.2 }, { 0.8, -1 }, { -1, 1 } }),
		rings = "o...o...",
		stars = "D***D***",
		hazards = ".n.n.n..",
		answer = "turn",
	},
	{
		id = "twofold",
		level = 6,
		path = function(u)
			return -hop(u, 2), 0.8 * (2 * u - 1)
		end,
		side = function(u)
			return hop(u, 2), 0.8 * (2 * u - 1)
		end,
		rings = "o.o...o.",
		stars = "*+Q.*+Q.",
		hazards = "........",
		answer = "flip",
	},
	{
		id = "pentagram",
		level = 6,
		long = true,
		path = through({ { 0, 1 }, { 0.6, -0.9 }, { -0.95, 0.3 }, { 0.95, 0.3 }, { -0.6, -0.9 }, { 0, 1 } }),
		rings = "o..o..o.",
		stars = "********",
		hazards = "....i...",
		answer = "again",
	},
	{
		id = "staccato",
		level = 6,
		path = through({
			{ -1, 0.6 },
			{ -1, 0.6 },
			{ -0.4, -0.6 },
			{ -0.4, -0.6 },
			{ 0.4, 0.6 },
			{ 0.4, 0.6 },
			{ 1, -0.6 },
			{ 1, -0.6 },
			{ 1, -0.6 },
		}),
		rings = "o.o.o.o.",
		stars = "D.D.D.D.",
		hazards = "...n...n",
		answer = "mirror",
	},
	{
		id = "dragon",
		level = 6,
		path = function(u)
			return 0.5 * sin(u) - 0.5, 0.6 * cos(u)
		end,
		side = function(u)
			return -0.5 + 1.5 * hop(u), 0.6 * cos(u)
		end,
		rings = "o..o..o.",
		stars = "x..+QQ.x",
		hazards = "..s..s..",
		answer = "mirror",
	},
	{
		id = "whip",
		level = 6,
		path = function(u)
			return (0.2 + 0.8 * u) * sin(2 * u + 0.25), 0.9 * (1 - 2 * u)
		end,
		rings = "o.o...o.",
		stars = "********",
		hazards = "...n...n",
		answer = "flip",
	},
	{
		id = "tightrope",
		level = 6,
		path = function(u)
			return 0.8 * (2 * u - 1), 0.2 * sin(u)
		end,
		rings = "..o...o.",
		stars = "**J.**J.",
		hazards = ".c...c..",
		answer = "mirror",
	},
}

local ById: { [string]: Phrase } = {}
for _, row in List do
	ById[row.id] = row
end

return {
	List = List,
	ById = ById,
	Curves = Curves,
	-- What a world opens with, right behind its floor: this is how you know where you are with closed eyes.
	SIGNATURE = {
		toon = "wave",
		jelly = "bounce",
		clay = "slalom",
		plush = "braid",
		foil = "orbit",
		painted = "surf",
		film = "staccato",
		fluff = "swirl",
		moon = "leap",
	} :: { [string]: string },
	-- The level of a world, bottom to top; the Deep Sky is flown at the last one.
	LEVELS = { 1, 2, 3, 3, 4, 4, 5, 5, 6 },
	-- By level: how far a line swings (studs), how far it may run in an eighth, what stays free beside it.
	ACROSS = { 8, 9, 10, 11, 12, 12.5 },
	UP = { 4.4, 5, 5.5, 6, 6.3, 6.5 },
	RUN = { 5, 6, 7, 8, 9, 10 },
	FREE = { 3.5, 3, 2.5, 2, 1.6, 1.3 },
}
