--!native
--[[
	Pointless: a sword of modelling balloon, twisted by somebody at the fair out of one long piece: a grip, two ears for a guard, a blade
	that is round at the end. It bends when she strikes, squeaks, and is straight again a beat later. Page: design/hero/lands/foil.md.
]]
local Held = require(game:GetService("ReplicatedStorage").Systems.Hero.Held)
local Foil = require(script.Parent.Parent.Parent.Build.Foil)
local V = Vector3.new

return {
	id = "pointless",
	slot = "hand",
	name = "Pointless",
	set = "dontletgo",
	tier = 3,
	sound = "squeak",
	channels = { "accent", "second", "glow" },
	make = function(w)
		local c, Move, far = w.colours, w.Move, w.far
		local held = Held.new(w, {
			lean = 13,
			bones = {
				{ at = V(0, 0.72, 0) },
				{ at = V(0, 1.45, 0), from = 2 },
			},
			move = function(i: number, s: any): CFrame
				-- Air in rubber: it nods after her hand, and a stroke bends it double.
				local much = Held.swell(s, 0.9)
				local own, late = s.own, i * 0.9
				local x = math.clamp(s.jolt.Z * 0.09 + s.air.Z * 0.5 - s.jolt.Y * 0.03, -22, 22) - 58 * much
				local z = math.clamp(-s.jolt.X * 0.09 + s.turn * 0.05 - s.air.X * 0.5, -22, 22)
				x = Move.spring(own, "x", x, 10 - 2 * i, 0.13, s.dt) + 1.6 * math.sin(s.time * 1.5 - late)
				z = Move.spring(own, "z", z, 10 - 2 * i, 0.13, s.dt) + 1.6 * math.sin(s.time * 1.2 - late)
				return Move.turn(x, 0, z)
			end,
		})
		local blade, light = c.accent, w.Colour.mix(c.accent, 0xFFFFFF, 0.75)
		-- Bent, not broken: along the blade the three bones take turns softly.
		local bones, back = held.chain.bones, held.at:Inverse()
		local function along(x: number, y: number, z: number, out: { number }): number
			local up = (back * V(x, y, z)).Y
			local i = if up < 1.08 then 1 else 2
			local t = math.clamp((up - (if i == 1 then 0.36 else 1.1)) / 0.7, 0, 1)
			t = t * t * (3 - 2 * t)
			out[1], out[2], out[3], out[4] = bones[i], 1 - t, bones[i + 1], t
			return 2
		end
		local home = w.Figure.bind("waist"):Inverse() * held.at
		local function put(list: { any }, name: string, tip: boolean?)
			local places, r = Foil.links(list)
			if tip then
				-- The end that was never filled: a little nose.
				table.insert(places, places[#places] + V(0, 0.1, 0))
				table.insert(r, 0.05)
			end
			local shape = Foil.twist(w, places, r, {
				colour = blade,
				light = light,
				sides = if far then 5 else 9,
				ink = if far then 4 else 7,
			})
			if not far then
				-- (Its shade is painted as she holds it: in the bind pose her arm stands out.)
				w.Cut.split(shape, function(_, _, _, x: number, y: number, z: number)
					return (0.62 * x - 0.3 * y + 0.55 * z - 0.45) * 0.3
				end, Foil.tone(blade))
				if tip then
					-- A long light on each half of the blade: air in rubber, not a board.
					w.Cut.split(shape, function(x: number, y: number, z: number): number
						local along_ = math.max(math.min(y - 0.38, 0.82 - y), math.min(y - 1.08, 1.92 - y))
						return math.min((math.cos(math.atan2(x, -z) - 0.55) - 0.955) * 0.5, along_ * 0.12)
					end, light)
				end
			end
			w:Put(shape, {
				name = name,
				on = "waist",
				at = home,
				bind = along,
				far = true,
				line = 0.03,
				thin = false,
				tones = false,
			})
		end
		put({ { V(0, -0.42, 0), V(0, 0.16, 0), 0.115 } }, "grip")
		for side = 1, -1, -2 do
			put({
				{ V(0, 0.18, 0), V(0.42 * side, 0.3, 0), 0.105, V(0, -0.1, 0) },
				{ V(0.42 * side, 0.3, 0), V(0, 0.24, 0), 0.1, V(0, 0.14, 0) },
			}, "guard")
		end
		put({
			{ V(0, 0.26, 0), V(0, 0.95, 0), 0.155 },
			{ V(0, 0.95, 0), V(0, 2.15, 0), 0.165 },
		}, "blade", true)
	end,
}
