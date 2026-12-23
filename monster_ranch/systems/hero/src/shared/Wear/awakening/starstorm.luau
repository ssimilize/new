--!native
--[[
	Starstorm, the awakening of the storm fighter: she curls up, opens eyes of light, the stars of the sky come down into her,
	and she breaks out with hair like the night sky, a crown of stars and wings of light.

	rows: seconds, what happens. `s` is the show: s.hero, s.stage, s.kit (Core/Hero/Kit), s.aura, s:Camera(name).
]]
local V = Vector3.new
local sin, cos, rad = math.sin, math.cos, math.rad
local mix = require(game:GetService("ReplicatedStorage").Packages.Shape).Colour.mix

return {
	id = "starstorm",
	slot = "awakening",
	name = "STARSTORM",
	set = "stormstar",
	tier = 5,
	channels = { "glow" },
	aura = "aura/starstorm",
	budget = { particles = 150, parts = 30, lights = 1 },
	seconds = 7.4,
	-- What she wears from the white second on.
	awake = function(look)
		local new = table.clone(look)
		local c = table.clone(look.colours)
		c.hair, c.tip = mix(c.glow, 0xFFFFFF, 0.42), c.accent
		c.main = mix(c.main, 0xFFFFFF, 0.6)
		c.ink = mix(mix(c.glow, 0x1A2BD0, 0.62), 0x100A30, 0.3)
		new.colours = c
		new.face = table.clone(look.face or {})
		new.face.brow = mix(c.glow, 0x2A2A6A, 0.45)
		new.pieces = table.clone(look.pieces)
		table.insert(new.pieces, "halo/starcrown")
		return new
	end,
	start = function(kit)
		local c = kit.colours
		local state: any = { stars = {} }
		for i = 1, 14 do
			local part = kit:Mesh("awake.star" .. i % 3, function(w)
				local star = w.Loft.star(
					({ 0.34, 0.24, 0.42 })[i % 3 + 1],
					0.48,
					0.16,
					({ c.glow, c.metal, c.accent })[i % 3 + 1]
				)
				w:Put(
					w.Shape.new():Add(star, CFrame.Angles(rad(90), 0, 0)),
					{ finish = "glow", bind = "root" }
				)
			end)
			if i % 2 == 0 then
				kit:Trail(part, { width = 0.34, life = 0.45, colour = c.glow, tip = c.accent })
			end
			state.stars[i] = {
				part = part,
				size = part.Size,
				turn = i * 2.4,
				late = (i % 7) * 0.13,
				high = ((i * 5) % 9) * 0.55,
			}
		end
		state.body = kit:Point()
		state.into = kit:Spray(state.body, {
			sprite = "streak",
			rate = 40,
			life = { 0.45, 0.6 },
			speed = { 13, 17 },
			size = { { 0, 0.4 }, { 1, 1.7 } },
			see = { { 0, 1 }, { 0.6, 0.1 }, { 1, 0.6 } },
			colour = { c.glow, 0xFFFFFF },
			from = "in",
			aim = true,
			glow = 1,
		})
		state.out = kit:Spray(state.body, {
			sprite = "star",
			n = 60,
			life = { 0.8, 1.8 },
			speed = { 16, 40 },
			size = { { 0, 0 }, { 0.15, 1.2 }, { 1, 0 } },
			colour = { 0xFFFFFF, c.accent },
			from = "ball",
			drag = 2.6,
			turn = 220,
		})
		state.into:Rate(0)
		state.body.Size = V(17, 17, 17)
		return state
	end,
	-- Stars far outside, spiralling into her from 1.9 s on; gone at 4.4.
	step = function(state)
		local kit = state.kit
		local t = kit.time
		local middle = kit.hero:Middle().Position
		kit:Put(state.body, CFrame.new(middle))
		for _, one in state.stars do
			local own = math.clamp((t - 1.7 - one.late) / 2.5, 0, 1)
			if own <= 0 or own >= 1 then
				kit:Put(one.part, CFrame.new(0, -500, 0))
			else
				local far = 9.5 * (1 - own) ^ 1.5 + 0.3
				local a = one.turn + own * own * 11
				local high = (one.high + 1) * (1 - own) - 0.4 * (1 - own)
				kit:Put(
					one.part,
					CFrame.new(middle + V(cos(a) * far, high, sin(a) * far)) * CFrame.Angles(0, -a, t * 6),
					one.size * (0.3 + 0.9 * math.min(1, own * 4) * (1 - own * 0.45))
				)
			end
		end
	end,
	rows = {
		{
			0,
			function(s)
				s.hero:Pose("gather")
				s:Dark(1, 0.4)
				s:Camera("eyes")
				s:Sound("breath")
				s:Duck(0.12, 4.4)
			end,
		},
		{
			0.75,
			function(s)
				s.hero:Face("power")
				s:Sound("charge")
				s:Burst("sparks", (s.hero:Head() * CFrame.new(0, 0, -1.2)).Position, 0.5)
			end,
		},
		{
			1.15,
			function(s)
				s:Camera("low")
				s:Aura(0.5)
				s:Rim(0.5, 0.6)
			end,
		},
		{
			1.8,
			function(s)
				s.state.into:Rate(1)
				s:Sound("whoosh")
			end,
		},
		{
			2.9,
			function(s)
				s.hero:Pose("power")
				s:Lift(1, 0.9)
				s:Rim(1, 0.5)
				s:Aura(1.1)
				s:Camera("rise")
				s:Shake(0.25)
			end,
		},
		{
			3.7,
			function(s)
				s.state.into:Rate(0)
				s.hero:Pose("gather")
				s:Slow(0.4, 0.5)
			end,
		},
		{
			4.4,
			function(s)
				s:Awake()
				s.hero:Pose("power")
				s:Flash(0xFFFFFF, 0.28, 0.95)
				s:Dark(0, 0.6)
				s:Camera("wide")
				s:Shake(0.9)
				s:Sound("legendary")
				s:Sound("thunder")
				s:Burst("wave", s.hero:Feet().Position, 2.4)
				s:Burst("fever", s.hero:Middle().Position, 1)
				s.state.out:Burst(60)
				s:Aura(1.5)
			end,
		},
		{
			4.95,
			function(s)
				s:Title()
				s:Rim(0, 0.8)
				s:Lift(0.35, 1)
			end,
		},
		{
			6.3,
			function(s)
				s.hero:Face("determined")
				s.hero:Pose("star")
				s:Camera(nil)
				s:Aura(0.7)
			end,
		},
	},
}
