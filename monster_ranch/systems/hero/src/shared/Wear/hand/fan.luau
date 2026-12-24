--!native
--[[
	Your Own Weather: a folding fan. Open: a breeze. Shut: an opinion.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "fan",
	slot = "hand",
	name = "Your Own Weather",
	tier = 2,
	sound = "rustle",
	channels = { "accent", "second", "metal" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local MANY = 7
		local bones = {}
		for i = 1, MANY do
			bones[i] = { at = V(0, 0.06, 0) }
		end
		local held = Held.new(w, {
			lean = 6,
			bones = bones,
			move = function(i, s)
				-- Open while she is at ease; she snaps it shut and open again when asked, and the wind of a run folds it a little.
				local own = s.own
				local shut = if Held.swell(s, 0.5) > 0 then 1 else math.clamp(s.speed / 60, 0, 0.4)
				local open = 1 - Move.spring(own, "shut", shut, 24, 0.6, s.dt)
				local flap = 5 * math.sin(s.time * 3.1 - math.abs(i - 4) * 0.35)
				return Move.turn(flap, 0, (4 - i) * (2 + 15.5 * open))
			end,
		})
		local sky, wave = mix(c.accent, 0xFFFFFF, 0.12), mix(c.accent, 0xFFFFFF, 0.72)
		for i = 1, MANY do
			local blade = Shape.slab({
				{ -0.05, -0.12 },
				{ 0.05, -0.12 },
				{ 0.215, 1.12 },
				{ 0.15, 1.2 },
				{ 0, 1.225 },
				{ -0.15, 1.2 },
				{ -0.215, 1.12 },
			}, 0.026, { colour = sky })
			Cut.split(blade, function(x, y)
				return 0.36 - y - 0.0 * x
			end, 0xF3DDB0)
			-- Waves that go on from one blade to the next, and a gold hem.
			for n = 0, 2 do
				Cut.split(blade, function(x, y)
					local u = x / 0.17
					return 0.035 - math.abs(y - 0.55 - n * 0.2 - 0.05 * math.cos(u * math.pi))
				end, wave)
			end
			Cut.split(blade, function(x, y)
				return y - 1.12 + 0.35 * x * x
			end, c.metal or 0xFFD34D)
			held:Put(blade, {
				name = "blade",
				finish = "matt",
				far = i % 2 == 1,
				line = 0.02,
				at = CFrame.new(0, 0.06, (i - 4) * 0.03),
			}, i + 1)
		end
		held:Put(
			Shape.ball(V(0.15, 0.15, 0.3), if far then 1 else 3, 2):Paint(c.metal or 0xFFD34D),
			{ name = "pin", finish = "satin", line = 0.018, at = CFrame.new(0, 0.05, 0) }
		)
		held:Rod(c.second, -0.42, 0.02, 0.05, { name = "tail" })
		held:Put(
			Shape.lathe(
				{ { 0, -0.4 }, { 0.06, -0.42 }, { 0.1, -0.7 }, { 0.06, -0.72 }, { 0, -0.7 } },
				{ sides = if far then 5 else 10, smooth = 1, colour = c.second }
			),
			{ name = "tassel", finish = "matt", line = 0.018 }
		)
	end,
}
