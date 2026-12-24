--!native
-- The cap of somebody who has studied endless rooms: a square lamp off their ceiling, humming, with a golden tassel.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local Tube = require(Build.Tube)

local HALF, THICK = 1.62, 0.2
local SET = CFrame.new(0, 1.38, 0.2) * CFrame.Angles(math.rad(15), 0, 0)
local TIE = SET * V(-HALF + 0.06, 0.12, -HALF + 0.1)

local ACTS = {
	{
		"hat",
		SET.Position,
		Act.loose({
			much = 1.4,
			at_rest = function(s)
				-- Whoever has passed throws it into the air.
				local won = Act.felt(s, "gift", "cheer", "proud", "love")
				local u = if won then (won - 0.15) / 1.05 else 0
				if u <= 0 or u >= 1 then
					return CFrame.identity
				end
				return CFrame.new(0, 1.9 * math.sin(math.pi * u), 0)
					* CFrame.Angles(math.rad(360 * Act.soft(u)), 0, 0)
			end,
		}),
	},
	{
		"tassel",
		TIE + V(-0.08, -0.06, -0.06),
		function(s, own)
			local x =
				Act.spring(own, "x", math.clamp(-s.air.Z * 1.6 - s.jolt.Z * 0.1, -70, 70), 7, 0.13, s.dt)
			local z = Act.spring(
				own,
				"z",
				math.clamp(s.air.X * 1.6 + s.jolt.X * 0.1 - s.turn * 0.1, -70, 70),
				7,
				0.13,
				s.dt
			)
			return CFrame.Angles(
				math.rad(-x + 4 * math.sin(s.time * 1.9)),
				0,
				math.rad(z + 5 * math.sin(s.time * 1.5))
			)
		end,
		"hat",
	},
}
local Lamp = require(Live.Lamp)
Lamp.TURN = SET.Rotation * CFrame.Angles(math.rad(-90), 0, 0)

return {
	id = "ceilinglight",
	slot = "hat",
	name = "Ceiling Light Cap",
	set = "yellowrooms",
	tier = 3,
	channels = { "glow", "metal" },
	live = Lamp,
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		local c = w.colours
		local mix = w.Colour.mix
		local set = SET
		w:Spot("lamp", "neck", w.M.head + set * V(0, -THICK / 2 - 0.05, 0))
		w:Spot("corner", "neck", w.M.head + set * V(HALF - 0.2, THICK / 2, -HALF + 0.2))
		local back = set:Inverse()
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			return if math.max(math.abs(p.X), math.abs(p.Z)) > HALF + 0.2 then -1 else p.Y + 0.1
		end)
		local grey = 0x8E8D9C
		local square = { { -HALF, -HALF }, { -HALF, HALF }, { HALF, HALF }, { HALF, -HALF } }
		local lamp = Small.slab(w, square, {
			thick = THICK,
			rim = 0.13,
			side = grey,
			border = mix(grey, 0x3A3A4C, 0.35),
			face = c.glow,
		})
		-- It looks to -Z: laid down, its light falls on her hair.
		local place = Small.at(w, V(0, 0, 0), set * CFrame.Angles(math.rad(-90), 0, 0))
		w.Cut.split(lamp, function(x, y, z)
			-- The lid above is plain tin.
			return if z > 0.05 then 0.1 else -0.1 + 0 * (x + y)
		end, mix(grey, 0xFFFFFF, 0.14))
		w.Cut.split(lamp, function(x, y, z)
			if z > -THICK / 2 + 0.02 then
				return -0.1
			end
			-- A dark lip around the pane, and the shadow of the two tubes behind it.
			local far = math.max(math.abs(x), math.abs(y))
			return 0.022 - math.abs(far - HALF * 0.87)
		end, 0x3A3848)
		w.Cut.split(lamp, function(x, y, z)
			if z > -THICK / 2 + 0.02 or math.max(math.abs(x), math.abs(y)) > HALF * 0.84 then
				return -0.1
			end
			return 0.2 - math.abs(math.abs(x) - 0.62)
		end, mix(c.glow, 0xFFFFFF, 0.65))
		w.Cut.split(lamp, function(x, y, z)
			if z < THICK / 2 - 0.02 then
				return -0.1
			end
			-- Screws and a seam on its lid.
			local screw = 0.07 - math.sqrt((math.abs(x) - 1.3) ^ 2 + (math.abs(y) - 1.3) ^ 2)
			local seam = 0.02 - math.abs(math.max(math.abs(x), math.abs(y)) - HALF * 0.87)
			return math.max(screw, seam)
		end, mix(grey, 0x2E2C40, 0.6))
		place.name, place.finish, place.tones, place.line, place.far = "lamp", "matt", false, 0.034, true
		w:Put(lamp, place)
		-- The tassel, off the corner before her left ear.
		local top = w.M.head + (set * V(-HALF + 0.06, 0.12, -HALF + 0.1))
		local cord, gold = 0x3A3848, mix(c.metal, 0xFFC22A, 0.5)
		local own = { bind = "neck", home = "neck", finish = "matt", line = 0.022, far = false }
		local function put(name: string, shape: any, o: any)
			local options = table.clone(own)
			options.name = name
			for k, v in o or {} do
				options[k] = v
			end
			w:Put(shape, options)
		end
		put("cord", (Tube.make(w, {
			path = {
				w.M.head + (set * V(-HALF * 0.5, 0.12, -HALF * 0.5)),
				top + V(0.02, 0.02, 0),
				top + V(-0.1, -0.12, -0.08),
				top + V(-0.12, -0.42, -0.1),
				top + V(-0.12, -0.78, -0.1),
			},
			wide = 0.034,
			sides = 5,
			rings = 12,
			colour = cord,
		})), {
			line = false,
			bind = act.with("tassel", function(a, b, c)
				local p = set:Inverse() * V(a, b, c)
				return Act.soft((0.12 - p.Y) / 0.16) * (if p.X < -HALF * 0.8 then 1 else 0)
			end),
		})
		local tassel = w.Loft.make({
			{ -0.46, 0.13 },
			{ -0.44, 0.15 },
			{ -0.12, 0.12 },
			{ -0.08, 0.08 },
			{ -0.03, 0.11 },
			{ 0.05, 0.1 },
			{ 0.1, 0.03 },
		}, { sides = 9, colour = gold, crisp = 50, top = false })
		w.Cut.split(tassel, function(x, y, z)
			-- Threads.
			return if y > -0.1
				then 0.05 - math.abs(y + 0.07)
				else 0.012 - math.abs((math.atan2(x, z) / 0.7 + 0.5) % 1 - 0.5) * 0.09
		end, mix(gold, 0x8A4A10, 0.55))
		put(
			"tassel",
			w.Shape.new():Add(tassel, CFrame.new(top + V(-0.12, -0.82, -0.1))),
			{ tones = false, far = false, bind = act.tassel }
		)
	end,
}
