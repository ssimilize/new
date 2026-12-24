--!native
-- A thin headset: ear pads with a ring of light, a band over the crown, a microphone before the mouth.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Press = require(Build.Press)
local Small = require(Build.Small)
local Tube = require(Build.Tube)

local ACTS = {
	{ "hat", V(0, -0.1, 0.04), Act.loose({ much = 0.4 }) },
	{
		-- The microphone waits beside her cheek and swings down when there is something to say. In the wind it goes up.
		"arm",
		V(1.3, -0.24, 0),
		function(s, own)
			local up =
				Act.keys(s.time % 12 - 4, { { 0, 0 }, { 0.35, 30 }, { 4, 28 }, { 4.3, -4 }, { 4.5, 0 } })
			if Act.felt(s, "star", "cheer", "laugh", "gift", "ring", "launch") then
				up = 0
			end
			if s.speed > 30 then
				up = 34
			end
			return CFrame.Angles(math.rad(Act.spring(own, "arm", up, 12, 0.35, s.dt)), 0, 0)
		end,
		"hat",
	},
}

return {
	id = "onair",
	slot = "hat",
	name = "On Air Headset",
	set = "encore",
	tier = 2,
	channels = { "metal", "glow" },
	live = require(Live.Beat)({ every = 0.92, colour = "glow", big = 1 }),
	make = function(w)
		local act = Act.new(w, ACTS)
		local c, head = w.colours, w.M.head
		local dark, soft = c.metal, w.Colour.mix(c.metal, 0xFFFFFF, 0.2)
		-- The hair lies under the band and makes room for the pads.
		Press(w, function(a, b, z)
			local side = math.abs(a)
			if side > 1.1 and (b + 0.2) ^ 2 + (z - 0.04) ^ 2 < 0.13 then
				return side - 1.1
			end
			local off = math.max(math.abs(z - 0.05) - 0.12, 0)
			return if b > 0 and off < 0.12 then math.sqrt(a * a + b * b) - 1.25 - off * 3 else -1
		end, true)
		local arch = {}
		for i = 0, 8 do
			local a = math.pi * i / 8
			arch[i + 1] = head + V(math.cos(a) * 1.32, math.sin(a) * 1.45 - 0.12, 0.05)
		end
		local band = Tube.make(
			w,
			{ path = arch, wide = 0.055, flat = 1.9, sides = 8, rings = 16, colour = dark, up = V(0, 0, 1) }
		)
		w:Put(band, { name = "band", bind = "neck", home = "neck", finish = "shine", line = 0.022 })
		-- A pad: a thick round cushion, a cap with a ring of light.
		local pad = Small.disc(w, {
			{ 0.17, 0.22 },
			{ 0.15, 0.31 },
			{ 0.02, 0.35 },
			{ -0.06, 0.33 },
			{ -0.08, 0.27 },
			{ -0.13, 0.25 },
			{ -0.14, 0.185 },
			{ -0.14, 0.12 },
			{ -0.16, 0.1 },
			{ -0.17, 0 },
		}, function(row)
			return if row <= 2 then soft elseif row == 7 then c.glow else dark
		end, 20)
		local place = CFrame.new(head + V(1.3, -0.2, 0.04)) * CFrame.Angles(0, math.rad(-90), 0)
		w:Put(w.Shape.new():Add(pad, place), {
			name = "pad",
			bind = "neck",
			home = "neck",
			pair = true,
			finish = "shine",
			line = 0.026,
			far = true,
		})
		for hand = 1, -1, -2 do
			w:Spot("pad", "neck", head + V(1.5 * hand, -0.2, 0.04))
		end
		local arm = Tube.make(w, {
			path = {
				head + V(1.36, -0.34, -0.1),
				head + V(1.3, -0.62, -0.42),
				head + V(1.02, -0.8, -0.86),
				head + V(0.62, -0.78, -1.12),
				head + V(0.42, -0.74, -1.19),
			},
			wide = 0.03,
			sides = 6,
			rings = 9,
			colour = dark,
		})
		w:Put(arm, { name = "arm", bind = act.arm, home = "neck", finish = "shine", line = 0.018 })
		local mike = Small.ball(w, 0.1, dark, { flat = 1.35, sides = 10, rows = 6 })
		w:Put(
			w.Shape
				.new()
				:Add(
					mike,
					CFrame.new(head + V(0.34, -0.72, -1.2)) * CFrame.Angles(0, math.rad(14), math.rad(82))
				),
			{ name = "mike", bind = act.arm, home = "neck", finish = "satin", line = 0.02, far = true }
		)
	end,
}
