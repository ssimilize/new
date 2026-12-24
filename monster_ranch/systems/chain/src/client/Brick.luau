--[[
	Brick: what a home_brick is made of and does, for home's Rows. Three faces stand in the same place, one is seen.

		Brick.row -> row for Home:Rows      Brick.face(piece, "sleep" | "oh" | "giggle")     nothing happens when it is no brick
]]

local Brick = {}

local FACES = { "sleep", "oh", "giggle" }

local function wear(p: any)
	for _, name in FACES do
		local list = p.parts[name].list
		-- A thing that was still loading gets its parts later, so this looks every frame and writes only when there is news.
		if p.State["seen" .. name] ~= list or p.State.shown ~= p.State.face then
			p.State["seen" .. name] = list
			for _, one in list do
				one.part.Transparency = if name == p.State.face then 0 else 1
			end
		end
	end
	p.State.shown = p.State.face
end

function Brick.face(p: any, name: string)
	if p.Id == "home_brick" then
		p.State.face = name
	end
end

Brick.row = {
	id = "home_brick",
	world = "toon",
	size = 2.5,
	-- selene: allow(mixed_table)
	parts = {
		{ "body", 0, 0, 0, recipe = "toon/home_brick" },
		{ "sleep", 0, 0, 0, recipe = "toon/home_brick_sleep" },
		{ "oh", 0, 0, 0, recipe = "toon/home_brick_oh" },
		{ "giggle", 0, 0, 0, recipe = "toon/home_brick_giggle" },
	},
	act = {
		start = function(p)
			p.State.face = "sleep"
			wear(p)
		end,
		step = wear,
		-- The tickle itself: it squeaks and jumps a little. Falling is the business of Row.
		touch = function(p)
			p:Busy(0.3)
			p:Kick("all", "fat", 0.12)
			p:Sound("squeak", 1.2, 0.5)
		end,
	},
}

return Brick
