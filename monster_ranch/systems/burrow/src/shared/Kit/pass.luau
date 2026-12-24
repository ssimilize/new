-- The ways through (tasks, Kinds/Through): a round tunnel 40 long, a roll that leans in from the side, and what closes the ends.
-- In Toon it is the belly of the sleeping dog, in Plush Hills the lining, in Jelly Lagoon the way under the sugar. Studs as Kinds/Hole.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Hole)

local V = Vector3.new
local W, T, L = Plan.WIDE, Plan.TALL, Plan.LONG

type Look = {
	skin: number, -- the walls
	pale: number, -- what runs through them
	roll: number, -- the rolls that lean in
	tip: number, -- their ends
	floor: number,
	path: number,
	kind: "fur" | "seam" | "jelly",
}

local LOOKS: { [string]: Look } = {
	toon = {
		skin = 0xF2B75E,
		pale = 0xFFDD94,
		roll = 0xFFDD94,
		tip = 0xC98444,
		floor = 0x4F9E3C,
		path = 0x7BC950,
		kind = "fur",
	},
	plush = {
		skin = 0xD9486B,
		pale = 0xFF8FA6,
		roll = 0xFFF1E2,
		tip = 0xE8CDB8,
		floor = 0xB93A5E,
		path = 0xF27A94,
		kind = "seam",
	},
	jelly = {
		skin = 0xFF7FB8,
		pale = 0xFFC2DD,
		roll = 0x8BE6D8,
		tip = 0xD8FFF6,
		floor = 0xF7E3C0,
		path = 0xFFF7E8,
		kind = "jelly",
	},
}

-- A lock of fur: a soft cone that lies along the way he is stroked.
local function lock(Shape: any, high: number, wide: number, colour: number): any
	return Shape.lathe(
		{ { wide, 0 }, { wide * 0.9, high * 0.3 }, { wide * 0.45, high * 0.75 }, { 0, high } },
		{
			sides = 5,
			smooth = 1,
			colour = colour,
		}
	)
end

local function room(look: Look): any
	return function(make)
		local Shape = make.Shape
		local profile = {}
		for i = 0, 8 do
			-- ribs, softly: under a belly nothing is straight
			profile[i + 1] = { W / 2 + 0.5 + 0.8 * math.cos(i * math.pi / 2), -0.5 + i * (L + 1) / 8 }
		end
		local tube = Shape.lathe(profile, { sides = 16, smooth = 1, open = true, colour = look.skin })
			:Turn(90, 0, 0)
			:Scale(1, T / W * 1.14, 1)
			:Move(0, T * 0.42, 0)
		tube:Split(function(x, y, z)
			if look.kind == "seam" then
				return 0.45 - math.abs((z % 10) - 5) -- the back of a seam, every ten studs
			elseif look.kind == "jelly" then
				return math.sin(z * 0.63 + math.atan2(y - 6, x) * 2) - 0.6 -- a ribbon wound round it like round a straw
			end
			return math.sin(x * 0.7) * math.sin(z * 0.35 + y * 0.2) - 0.45
		end, look.pale)
		tube:Add(
			Shape.box(V(W + 2, 1, L + 1), { colour = look.floor }):Split(function(x, _, z)
				return 4.2 + math.sin(z * math.pi / 10) * 0.8 - math.abs(x)
			end, look.path),
			0,
			-0.5,
			L / 2
		)
		if look.kind == "fur" then
			for i = 0, 13 do
				local a = math.rad(28 + (i * 53) % 124)
				local z = 2 + i * 2.75
				local r = W * 0.49
				tube:Add(
					lock(Shape, 4.4, 1.5, if i % 3 == 0 then look.tip else look.pale)
						:Turn(118, 0, 0)
						:Turn(0, 0, math.deg(a) - 90),
					math.cos(a) * r,
					T * 0.42 + math.sin(a) * r * 0.66,
					z
				)
			end
		elseif look.kind == "seam" then
			for i = 0, 7 do
				local side = if i % 2 == 0 then 1 else -1
				-- stuffing that has gathered in the corners, like snow
				tube:Add(Shape.ball(V(4.4, 3.2, 5.5), 1):Paint(look.roll), side * W * 0.4, 0.5, 3 + i * 4.8)
			end
		else
			for i = 0, 8 do
				local a = i * 2.4
				tube:Add(
					Shape.ball(1 + (i % 3) * 0.5, 1):Paint(look.tip),
					math.cos(a) * W * 0.4,
					T * 0.45 + math.sin(a) * T * 0.4,
					3 + i * 4.2
				)
			end
		end
		return { make.Craft.piece(tube, "SmoothPlastic") }
	end
end

-- It stands with its middle at x = 0 and leans in along x; 12 wide, 15 high, 13 long. Two of them close the way.
local function fold(look: Look): any
	return function(make)
		local Shape = make.Shape
		local roll = Shape.ball(V(13, T + 3, 13), 3, 2.6):Paint(look.roll):Move(0, T / 2, 0)
		roll:Split(function(x, y, z)
			if look.kind == "seam" then
				return 0.3 - math.abs(z) -- one quilting line
			end
			return math.sin(y * 0.9 + math.sin(z * 0.5) * 1.6) - 0.7
		end, look.tip)
		roll:Flat(-0.4)
		if look.kind == "fur" then
			for _, side in { -1, 1 } do
				for i = 0, 3 do
					roll:Add(
						lock(Shape, 3.6, 1.6, if i % 2 == 0 then look.roll else look.tip):Turn(
							0,
							0,
							-side * (100 + i * 6)
						),
						side * 5.4,
						2.6 + i * 3.3,
						(i % 2 - 0.5) * 5
					)
				end
			end
		end
		return make.Craft.toon(roll, { unit = 7, line = 0.2, strokes = 0, shade = 0.2 })
	end
end

-- Round and shut, at z = 0: behind her, and behind the light at the other end.
local function finish(look: Look): any
	return function(make)
		local Shape = make.Shape
		local lid = Shape.ball(V(W + 4, T + 6, 5), 2, 2.2):Paint(look.roll):Move(0, T * 0.42, 0)
		lid:Split(function(x, y)
			local r = math.sqrt(x * x + (y - 5.4) ^ 2)
			return math.sin(r * 1.1) - 0.6
		end, look.pale)
		return { make.Craft.piece(lid, "SmoothPlastic") }
	end
end

local out = {}
for land, look in LOOKS do
	out[land .. "/task_pass"] = room(look)
	out[land .. "/task_pass_fold"] = fold(look)
	out[land .. "/task_pass_end"] = finish(look)
end
return out
