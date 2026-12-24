--!native
--[[
	Tiny New Year: a sparkler that has decided never to go out. Every spark flies its own way and is back a moment later.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "sparkler",
	slot = "hand",
	name = "Tiny New Year",
	tier = 2,
	sound = "sizzle",
	channels = { "glow", "accent" },
	make = function(w)
		local c, Shape, Move = w.colours, w.Shape, w.Move
		local mix, far = Shape.Colour.mix, w.far

		local MANY = if far then 5 else 12
		local bones = {}
		for i = 1, MANY do
			bones[i] = { at = V(0, 1.05, 0) }
		end
		local held = Held.new(w, {
			bones = bones,
			move = function(i, s)
				local t = s.time * (1.5 + 0.17 * (i % 4)) + i * 0.618
				local life = t % 1
				local round = t // 1
				-- Another way every time, always the same for everybody who looks.
				local a = (round * 2.399 + i * 1.7) % (2 * math.pi)
				local up = math.sin(round * 1.3 + i * 2.2)
				local far2 = 0.16 + (0.66 + 0.9 * Held.swell(s, 1.6)) * life
				local flat = math.sqrt(1 - up * up * 0.8)
				local spin = s.time * 260 + i * 40
				return CFrame.new(
					math.cos(a) * flat * far2,
					up * far2 - 0.3 * life * life,
					math.sin(a) * flat * far2 * 0.7
				) * Move.turn(0, 0, spin)
			end,
		})
		held:Rod(0x6A6478, -0.5, 0.62, 0.028)
		held:Rod(mix(c.accent, 0x3A3044, 0.55), 0.55, 1.05, 0.05, { name = "powder" })
		local heart = Shape.ball(V(0.24, 0.24, 0.24), if far then 2 else 4, 2)
		heart:Paint(0xFFFFFF)
		held:Put(
			heart,
			{ name = "fire", finish = "glow", line = false, far = true, at = CFrame.new(0, 1.05, 0) }
		)
		local star =
			Shape.slab(Shape.Outline.star(8, 0.36, 0.12, 0), 0.03, { colour = mix(c.glow, 0xFFFFFF, 0.4) })
		held:Put(star, { name = "fire", finish = "flame", line = false, at = CFrame.new(0, 1.05, 0) })
		for i = 1, MANY do
			local r = 0.1 + 0.035 * (i % 3)
			local spark = Shape.slab(Shape.Outline.star(4, r, r * 0.3, 0), 0.025, {
				colour = if i % 3 == 0
					then mix(c.accent, 0xFFFFFF, 0.25)
					elseif i % 3 == 1 then 0xFFE27A
					else mix(c.glow, 0xFFFFFF, 0.3),
			})
			held:Put(
				spark,
				{ name = "spark", finish = "glow", line = false, at = CFrame.new(0, 1.05, 0) },
				i + 1
			)
		end
		held:Spot("fire", V(0, 1.05, 0))
	end,
}
