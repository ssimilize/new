--[[
	Airs: Aunt Pancake's Hollow as numbers, in the frame of shared/Hollow (+z is the way out). The hangar where her weather is kept: five of them on
	their pads, and five who are waiting for one. Pure.

		Airs.PADS                  { kind, x, z }: where each weather sleeps; PAD = { r, high }
		Airs.GUESTS                { want = number of its weather, x, z, turn }
		Airs.GATE                  { z, wide, high }: two doors, each half as wide; the sky is behind them
		Airs.height, push, Throws, Shy, Crumbs, ROOF, KINDS     as in shared/Covers
]]

type Any = any

local Airs = {
	WALL = 57.4,
	ROOF = 42,
	PAD = { r = 6, high = 0.7 },
	PADS = {
		{ kind = "sun", x = -35, z = -20 },
		{ kind = "rain", x = -18, z = -33 },
		{ kind = "snow", x = 18, z = -33 },
		{ kind = "storm", x = 35, z = -20 },
		{ kind = "wind", x = 0, z = -18 },
	},
	GUESTS = {
		{ want = 1, x = 38, z = 16, turn = -70 }, -- a sunflower that hangs its head
		{ want = 2, x = 17, z = 2, turn = -30 }, -- an umbrella that has never been open
		{ want = 3, x = -38, z = 16, turn = 70 }, -- a puddle with a carrot in it
		{ want = 4, x = -17, z = 2, turn = 30 }, -- a robot without any current
		{ want = 5, x = 19, z = 27, turn = -40 }, -- a kite on the floor
	},
	GATE = { z = -49.6, wide = 40, high = 25 },
	KINDS = { "sun", "rain", "snow", "storm", "wind" },
}

function Airs.height(x: number, z: number): number
	for _, pad in Airs.PADS do
		local far = math.sqrt((x - pad.x) ^ 2 + (z - pad.z) ^ 2)
		if far < Airs.PAD.r + 1 then
			return Airs.PAD.high * math.min(1, Airs.PAD.r + 1 - far)
		end
	end
	return 0
end

function Airs.over(): boolean
	return false
end

-- Parachutes, packed badly: they throw one up. In the form of Hollow.things.
Airs.Throws = {
	{ x = -47, z = -2, r = 7.4, high = 5, throw = 62, turn = 80 },
	{ x = 47, z = -2, r = 7.4, high = 5, throw = 62, turn = -80 },
	{ x = -23, z = 33, r = 7.4, high = 5, throw = 58, turn = 150 },
	{ x = 33, z = 35, r = 6.6, high = 4.5, throw = 58, turn = 200 },
}
Airs.Shy = { { x = -43, z = -30 }, { x = 43, z = -30 } }
Airs.Crumbs = {
	{ "airs/map", -51.5, 9, 0, 1 },
	{ "airs/bags", 50, 12, -90, 1 },
	{ "airs/cone", -9, -44, 0, 1 },
	{ "airs/cone", 9, -44, 0, 1 },
	{ "airs/cone", -8, 38, 0, 0.8 },
	{ "airs/cone", 8, 38, 0, 0.8 },
	{ "airs/plane", -7, 14, 30, 1 },
	{ "airs/sock", 30, -39, -20, 1 },
} :: { Any }

function Airs.names(): { string }
	local out, seen = {}, {}
	local function want(name: string)
		if not seen[name] then
			seen[name] = true
			table.insert(out, name)
		end
	end
	for _, name in { "shell", "floor", "frame", "sky", "door1", "door2", "pad", "drift" } do
		want("airs/" .. name)
	end
	for _, name in { "flower", "flower_up", "brolly", "brolly_up", "puddle", "bot", "bot_up", "kite" } do
		want("airs/" .. name)
	end
	want("eggs/hatch3") -- who was in the puddle
	for _, kind in Airs.KINDS do
		want("airs/" .. kind)
	end
	for _, row in Airs.Crumbs do
		want(row[1])
	end
	return out
end

return Airs
