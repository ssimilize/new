--[[
	Fevers: ten rings in a row, in each of the nine worlds. The golden light in the middle is the same everywhere: a child
	knows at once what it is. What flies out and what keeps pouring off the flyer belongs to the world.

		Stage.Moment("fever", where)                   "fever.<world>", the one the player is in (or options.craft)
		Stage.Fx:Loop("fever." .. world, part)         as long as it lasts
		Fevers.EDGE[world]                             the colour of the rim of the picture

	To the four golden elements a world adds: burst, second (once), pour (rate, small: seen from right behind).
]]

local Curves = require(script.Parent.Curves)
local pop, shrink, grow, swell, FLASH = Curves.pop, Curves.shrink, Curves.grow, Curves.swell, Curves.FLASH

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end
local PINK, BLUE, LIME = rgb(0xFF5CA8), rgb(0x4AA8FF), rgb(0x8CF04A)

local EDGE = {
	toon = rgb(0xFFCF38),
	jelly = rgb(0x9CFF5A),
	clay = rgb(0xFF9A4A),
	plush = rgb(0xFF7FB8),
	foil = rgb(0xFF5AE0),
	painted = rgb(0x4AC8FF),
	film = rgb(0xFF5A4A),
	fluff = rgb(0xC9B0FF),
	moon = rgb(0x8FD0FF),
}

-- stylua: ignore start
local MADE = {
	toon = { -- a slot machine of stars
		{ sprite = "star", n = 22, life = { 0.6, 1.3 }, speed = { 20, 42 }, size = pop(1.9), colour = "gold", from = "ball", room = 1, drag = 2.2, turn = 240, glow = 0.4 },
		{ sprite = "star", n = 8, delay = 0.1, life = { 0.7, 1.2 }, speed = { 12, 24 }, size = pop(2.6), colour = PINK, from = "ball", room = 1.5, drag = 2.2, turn = 160 },
		{ sprite = "star", rate = 20, life = { 0.4, 0.8 }, speed = { 4, 10 }, size = pop(1.45), colour = "gold", from = "ball", room = 1.6, turn = 240, glow = 0.4 },
	},
	jelly = { -- a shaken bottle of lemonade
		{ sprite = "bubble", n = 22, life = { 0.8, 1.6 }, speed = { 12, 34 }, size = pop(2.4), colour = "white", from = "ball", room = 1, drag = 2, gravity = -14, glow = 0.3 },
		{ sprite = "drop", n = 16, delay = 0.06, life = { 0.5, 0.9 }, speed = { 24, 44 }, size = pop(1.6), colour = LIME, from = "up", spread = 55, gravity = 60, aim = true },
		{ sprite = "bubble", rate = 26, life = { 0.4, 0.8 }, speed = { 4, 10 }, size = pop(1.59), colour = "white", from = "ball", room = 1.6, gravity = -10, glow = 0.3 },
	},
	clay = { -- a firework of wet clay
		{ sprite = "splat", n = 16, life = { 0.5, 1 }, speed = { 16, 36 }, size = pop(2.4), colour = rgb(0xFF8A3C), from = "ball", room = 1, drag = 2, gravity = 26, turn = 160 },
		{ chunk = true, n = 12, size = 0.8, shape = "Ball", speed = { 16, 34 }, life = { 0.9, 1.5 }, colour = { "accent", "gold", "base" } },
		{ sprite = "crumb", rate = 26, life = { 0.4, 0.8 }, speed = { 5, 12 }, size = shrink(1.3), colour = rgb(0xFFA04A), from = "ball", room = 1.4, gravity = 30, turn = 320 },
	},
	plush = { -- so much love that the seam bursts
		{ sprite = "heart", n = 20, life = { 0.8, 1.5 }, speed = { 14, 32 }, size = pop(2.2), colour = PINK, from = "ball", room = 1, drag = 2.2, gravity = -6, turn = 40 },
		{ sprite = "wool", n = 12, delay = 0.05, life = { 0.8, 1.4 }, speed = { 12, 26 }, size = grow(2.6), colour = "white", from = "ball", room = 1.4, drag = 3.6, turn = 50 },
		{ sprite = "heart", rate = 18, life = { 0.5, 0.9 }, speed = { 4, 9 }, size = pop(1.45), colour = PINK, from = "ball", room = 1.6, gravity = -8, turn = 30 },
	},
	foil = { -- the fair has a winner: paper from every side
		{ sprite = "paper", n = 24, life = { 1, 2 }, speed = { 22, 46 }, size = 1.4, colour = PINK, from = "ball", room = 1, drag = 3, gravity = 12, turn = 420, squash = true },
		{ sprite = "paper", n = 24, life = { 1, 2 }, speed = { 22, 46 }, size = 1.4, colour = BLUE, from = "ball", room = 1, drag = 3, gravity = 12, turn = 420, squash = true },
		{ sprite = "paper", rate = 30, life = { 0.5, 1 }, speed = { 5, 12 }, size = 1.16, colour = "gold", from = "ball", room = 1.6, gravity = 8, turn = 420, squash = true },
	},
	painted = { -- somebody jumped into the paint box
		{ sprite = "splat", n = 12, life = { 0.6, 1.1 }, speed = { 14, 34 }, size = pop(3), colour = BLUE, from = "ball", room = 1, drag = 2.6, turn = 60 },
		{ sprite = "splat", n = 12, delay = 0.05, life = { 0.6, 1.1 }, speed = { 14, 34 }, size = pop(2.6), colour = PINK, from = "ball", room = 1, drag = 2.6, turn = 60 },
		{ sprite = "brush", rate = 18, life = { 0.4, 0.8 }, speed = { 9, 17 }, size = pop(1.89), colour = BLUE, from = "ball", room = 1.4, turn = 120 },
		{ sprite = "splat", rate = 12, life = { 0.4, 0.7 }, speed = { 9, 17 }, size = pop(1.45), colour = PINK, from = "ball", room = 1.4, turn = 120 },
	},
	film = { -- flashlights, and the popcorn of the whole house
		{ sprite = "wool", n = 26, life = { 0.8, 1.5 }, speed = { 24, 46 }, size = pop(1.5), colour = rgb(0xFFF0C0), from = "up", spread = 75, drag = 1.2, gravity = 50, turn = 360 },
		{ sprite = "glow", n = 7, delay = 0.08, life = { 0.12, 0.3 }, speed = { 30, 60 }, size = swell(9), see = FLASH, colour = "white", from = "ball", room = 5, glow = 1 },
		{ sprite = "wool", rate = 22, life = { 0.4, 0.8 }, speed = { 6, 13 }, size = pop(1.3), colour = rgb(0xFFF0C0), from = "ball", room = 1.4, gravity = 26, turn = 360 },
	},
	fluff = { -- the biggest pillow fight there ever was
		{ sprite = "feather", n = 24, life = { 1.2, 2.4 }, speed = { 18, 38 }, size = 2.4, colour = "white", from = "ball", room = 1, drag = 3, gravity = 5, turn = 130, squash = true },
		{ sprite = "wool", n = 12, life = { 0.8, 1.5 }, speed = { 12, 28 }, size = grow(3.4), colour = "white", from = "ball", room = 1.4, drag = 3.4, turn = 40 },
		{ sprite = "feather", rate = 22, life = { 0.6, 1.1 }, speed = { 4, 10 }, size = 1.74, colour = "white", from = "ball", room = 1.6, drag = 1, gravity = 4, turn = 200, squash = true },
	},
	moon = { -- every wish at once: shooting stars go off in all directions
		{ sprite = "streak", n = 18, life = { 0.5, 1 }, speed = { 40, 80 }, size = pop(4), colour = "white", from = "ball", room = 1.5, aim = true, drag = 0.6, glow = 1 },
		{ sprite = "spark", n = 20, delay = 0.12, life = { 0.8, 1.6 }, speed = { 8, 30 }, size = swell(2.2), colour = { "white", "accent" }, from = "ball", room = 3, drag = 2, glow = 1 },
		{ sprite = "spark", rate = 28, life = { 0.4, 0.8 }, speed = { 4, 10 }, size = pop(1.74), colour = { "white", "accent" }, from = "ball", room = 1.8, glow = 1 },
	},
}

local Recipes: { [string]: any } = {}
for world, list in MADE do
	local recipe: { any } = {
		{ sprite = "rays", behind = true, n = 1, life = { 0.7, 0.7 }, size = { { 0, 3 }, { 0.2, 20 }, { 1, 28 } }, see = FLASH, colour = "gold", turn = 50, glow = 1 },
		{ sprite = "wave", n = 1, delay = 0.05, life = { 0.5, 0.5 }, size = { { 0, 2 }, { 1, 34 } }, see = FLASH, colour = "gold", glow = 1 },
		{ sprite = "wave", n = 1, delay = 0.16, life = { 0.55, 0.55 }, size = { { 0, 2 }, { 1, 26 } }, see = FLASH, colour = EDGE[world], glow = 0.6 },
	}
	table.move(list, 1, #list, #recipe + 1, recipe)
	-- Whatever the world: a little gold stays with the flyer.
	table.insert(recipe, { sprite = "spark", rate = 14, life = { 0.4, 0.8 }, speed = { 2, 6 }, size = pop(1.3), colour = "gold", from = "ball", room = 2.4, glow = 1 })
	Recipes["fever." .. world] = recipe
end
-- stylua: ignore end

return { Recipes = Recipes, EDGE = EDGE }
