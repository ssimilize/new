--!native
-- Two halos: a thin golden ring, and above it a ring of small stars.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Small = require(Build.Small)

-- They float: they come after her head a moment late, lie back in the wind, and the stars wander around the ring.
local function hover(name: string, much: number): (any, any) -> CFrame
	return function(s, own)
		local x = Act.spring(
			own,
			name .. "x",
			math.clamp(s.air.Z * 0.75 + s.jolt.Z * 0.05, -26, 34) * much,
			6,
			0.3,
			s.dt
		)
		local z = Act.spring(
			own,
			name .. "z",
			math.clamp(-s.air.X * 0.7 - s.turn * 0.07 + s.jolt.X * 0.05, -28, 28) * much,
			6,
			0.3,
			s.dt
		)
		local y = Act.spring(
			own,
			name .. "y",
			math.clamp(s.air.Y * 0.012 - s.jolt.Y * 0.0009, -0.16, 0.34) * much,
			7,
			0.22,
			s.dt
		)
		return CFrame.new(0, y + 0.04 * math.sin(s.time * 1.6 + much) + 0.32 * much * s.lift, 0.006 * x)
			* CFrame.Angles(math.rad(x), 0, math.rad(z))
	end
end
local ACTS = {
	{ "ring", V(0, 1.5, 0.04), hover("r", 0.8) },
	{ "float", V(0, 2.1, 0.07), hover("s", 1.25) },
	{
		"stars",
		V(0, 2.1, 0.07),
		function(s, own)
			own.angle = ((own.angle or 0) + s.dt * (0.35 + 0.09 * s.speed + 5 * s.lift)) % (2 * math.pi)
			local lie = CFrame.Angles(math.rad(3), 0, 0)
			return lie * CFrame.Angles(0, own.angle, 0) * lie:Inverse()
		end,
		"float",
	},
}

return {
	id = "twinhalo",
	slot = "halo",
	name = "Halo and Star Ring",
	set = "sixwings",
	tier = 4,
	channels = { "metal" },
	live = require(Live.Dust)({
		spot = "halo",
		sprite = "star",
		colour = { 0xFFFFFF, 0xFFD45A },
		rate = 1.6,
		fast = 12,
		awake = 22,
		size = 0.26,
		gravity = 0.9,
		life = { 0.7, 1.3 },
		felt = { "star", "love", "gift" },
	}),
	make = function(w)
		local c = w.colours
		local act = Act.new(w, ACTS)
		-- Leaning a little to the front, so that it is an open ring from every side.
		local place = CFrame.new(w.M.head + V(0, 1.5, 0.04)) * CFrame.Angles(math.rad(3), 0, 0)
		local function put(name: string, shape: any, line: number, far: any)
			w:Put(shape, {
				name = name,
				at = nil,
				bind = if name == "ring" then act.ring else act.stars,
				home = "neck",
				finish = "gold",
				line = line,
				thin = if w.far then false else nil, -- few faces already: thinned again a ring tears
				far = far,
			})
		end
		put(
			"ring",
			w.Shape
				.new()
				:Add(Small.ring(w, 0.94, 0.1, c.metal, { sides = 20, around = 5, high = 0.9 }), place),
			0.024,
			true
		)
		local many = if w.far then 6 else 8
		local high = if w.far then 0.56 else 0.4 -- from afar the dark lines are thicker: a gap must stay between the rings
		local stars = w.Shape.new()
		for i = 0, many - 1 do
			local a = math.pi * 2 * i / many
			w:Spot("halo", "neck", (place * CFrame.Angles(0, a, 0) * CFrame.new(0, high, -1)).Position)
			-- Upright, its flat side outwards.
			local star = w.Loft.star(0.2, 0.44, 0.11, c.metal)
			stars:Add(
				star,
				place * CFrame.Angles(0, a, 0) * CFrame.new(0, high, -1) * CFrame.Angles(math.rad(-90), 0, 0)
			)
		end
		put("stars", stars, 0.02, false)
		if not w.far then
			put(
				"thread",
				w.Shape.new():Add(
					Small.ring(
						w,
						0.88,
						0.022,
						w.Colour.mix(c.metal, 0x8A5210, 0.3),
						{ sides = 12, around = 3 }
					),
					place * CFrame.new(0, high, 0)
				),
				0,
				false
			)
		end
	end,
}
