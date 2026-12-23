--[[
	Tails: what drops off a flyer with a trail (content/Trails.luau, `loop`), for Fx:Loop("trail.<name>", part, { size, life }).
	Seen from behind on the way up, so it is played small and short there, large and long for others. At most three emitters.
]]

local Curves = require(script.Parent.Curves)
local pop, shrink = Curves.pop, Curves.shrink

local PINK, BLUE = Color3.fromRGB(255, 92, 168), Color3.fromRGB(74, 168, 255)

-- stylua: ignore start
return {
	["trail.bubbles"] = {
		{ sprite = "bubble", rate = 26, life = { 0.5, 1 }, speed = { 3, 9 }, size = pop(0.9), colour = "white",
			from = "ball", room = 1.2, gravity = -4 },
		{ sprite = "bubble", rate = 10, life = { 0.6, 1.1 }, speed = { 2, 6 }, size = pop(1.7), colour = { "white", "main" },
			from = "ball", room = 1, gravity = -4 },
	},
	["trail.slime"] = {
		{ sprite = "drop", rate = 18, life = { 0.4, 0.8 }, speed = { 6, 13 }, size = shrink(1), colour = "main",
			from = "ball", room = 0.8, gravity = 26 },
		{ sprite = "splat", rate = 6, life = { 0.4, 0.7 }, speed = { 6, 13 }, size = pop(1.2), colour = "light",
			from = "ball", room = 1, turn = 60 },
	},
	["trail.mud"] = {
		{ sprite = "splat", rate = 18, life = { 0.4, 0.8 }, speed = { 4, 10 }, size = pop(1.2), colour = "main",
			from = "ball", room = 0.8, gravity = 20, turn = 200 },
		{ sprite = "crumb", rate = 14, life = { 0.4, 0.8 }, speed = { 4, 12 }, size = shrink(0.7), colour = "dark",
			from = "ball", room = 0.8, gravity = 30, turn = 300 },
	},
	["trail.hearts"] = {
		{ sprite = "heart", rate = 14, life = { 0.5, 1 }, speed = { 3, 8 }, size = pop(1.1), colour = "rose",
			from = "ball", room = 1, gravity = -5 },
		{ sprite = "heart", rate = 8, life = { 0.4, 0.8 }, speed = { 3, 8 }, size = pop(0.7), colour = "white",
			from = "ball", room = 1.2, gravity = -5 },
	},
	["trail.wool"] = {
		{ sprite = "wool", rate = 16, life = { 0.5, 1 }, speed = { 6, 13 }, size = pop(1), colour = { "white", "main" },
			from = "ball", room = 1, turn = 60 },
	},
	["trail.party"] = {
		{ sprite = "paper", rate = 22, life = { 0.6, 1.2 }, speed = { 4, 12 }, size = 0.75, colour = PINK,
			from = "ball", room = 1, drag = 2, gravity = 8, turn = 420, squash = true },
		{ sprite = "paper", rate = 22, life = { 0.6, 1.2 }, speed = { 4, 12 }, size = 0.75, colour = "gold",
			from = "ball", room = 1, drag = 2, gravity = 8, turn = 420, squash = true },
		{ sprite = "paper", rate = 14, life = { 0.6, 1.2 }, speed = { 4, 12 }, size = 0.75, colour = BLUE,
			from = "ball", room = 1, drag = 2, gravity = 8, turn = 420, squash = true },
	},
	["trail.paint"] = {
		{ sprite = "splat", rate = 14, life = { 0.4, 0.8 }, speed = { 6, 13 }, size = pop(1), colour = "main",
			from = "ball", room = 1, turn = 90 },
		{ sprite = "drop", rate = 14, life = { 0.4, 0.8 }, speed = { 6, 13 }, size = shrink(0.8), colour = PINK,
			from = "ball", room = 1, gravity = 26 },
	},
	["trail.petals"] = {
		{ sprite = "petal", rate = 22, life = { 0.7, 1.3 }, speed = { 3, 8 }, size = 0.9, colour = "light",
			from = "ball", room = 1.2, drag = 1, gravity = 5, turn = 200, squash = true },
		{ sprite = "petal", rate = 10, life = { 0.7, 1.3 }, speed = { 3, 8 }, size = 1.1, colour = "main",
			from = "ball", room = 1.2, drag = 1, gravity = 5, turn = 200, squash = true },
	},
	["trail.popcorn"] = {
		{ sprite = "wool", rate = 14, life = { 0.4, 0.8 }, speed = { 5, 12 }, size = pop(0.7), colour = { "white", "main" },
			from = "ball", room = 1, gravity = 24, turn = 300 },
	},
	["trail.rocket"] = {
		{ sprite = "flame", rate = 26, life = { 0.2, 0.4 }, speed = { 1, 4 }, size = shrink(1.4), colour = { "gold", "main" },
			from = "ball", room = 0.5, glow = 0.7 },
		{ sprite = "smoke", rate = 16, life = { 0.6, 1.2 }, speed = { 1, 4 }, size = pop(1.8), colour = "white",
			from = "ball", room = 0.8, turn = 50 },
	},
	["trail.feathers"] = {
		{ sprite = "feather", rate = 22, life = { 0.8, 1.5 }, speed = { 3, 9 }, size = 1.2, colour = "white",
			from = "ball", room = 1.2, drag = 1.5, gravity = 4, turn = 160, squash = true },
	},
	["trail.snow"] = {
		{ sprite = "flake", rate = 24, life = { 0.6, 1.2 }, speed = { 6, 13 }, size = pop(0.9), colour = "white",
			from = "ball", room = 1.4, gravity = 4, turn = 120 },
	},
	["trail.comet"] = {
		{ sprite = "spark", rate = 24, life = { 0.4, 0.9 }, speed = { 6, 13 }, size = pop(1), colour = { "white", "main" },
			from = "ball", room = 1, glow = 0.9 },
	},
}
-- stylua: ignore end
