--!native
--[[
	Glint: a star of light that runs along something polished: a lens, a crown, a halo. Drawn, with four points.

		live = Glint({ spot = "lens", every = 3.8, size = 0.8, run = true, colour = "metal" })
			spot     the name of its places (w:Spot), in the order the light runs along them
			run      from the first to the last of them; else it lights up at one after the other
	In the awakening it hardly rests.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Sense = require(script.Parent.Sense)

local LONG = 0.62

return function(o: any): any
	local live = { budget = { particles = 0 } }

	function live.start(kit: any): any
		local Toon = (require :: any)(ReplicatedStorage.Systems.HeroFx.Build.Toon)
		local edge = kit.mix(kit.colours[o.colour or "glow"] or 0xFFF3C4, 0xFFFFFF, 0.45)
		local function star(u: number): { number }
			local path = {}
			for i = 0, 7 do
				local a = i / 8 * 2 * math.pi
				local r = if i % 4 == 0 then u elseif i % 2 == 0 then u * 0.72 else u * 0.13
				table.insert(path, math.sin(a) * r)
				table.insert(path, math.cos(a) * r)
			end
			return path
		end
		local thing = Toon.thing(kit, "head.glint." .. (o.colour or "glow"), function(w)
			local card = Toon.card(w)
			card:Fill(star(0.5), edge)
			card:Fill(star(0.36), 0xFFFFFF)
			return card.shape
		end, { line = 0, tones = false })
		return { thing = thing, spots = kit:Spots(o.spot), wait = 0.8, turn = 0 }
	end

	function live.step(s: any, dt: number)
		local kit, spots = s.kit, s.spots
		if #spots == 0 then
			return
		end
		local _, _, lift = kit:Feel()
		if not s.at then
			s.wait -= dt * (1 + 5 * lift)
			local felt = Sense.felt(kit, "star", "gift", "proud", "love")
			if s.wait <= 0 or Sense.once(s, "felt", felt) then
				s.at, s.wait = 0, (o.every or 4) * (0.75 + 0.5 * (s.turn * 0.618034 % 1))
				s.turn += 1
			else
				return
			end
		end
		s.at += dt / LONG
		if s.at >= 1 then
			s.at = nil
			s.thing:Hide()
			return
		end
		local t, place = s.at, nil
		if o.run and #spots > 1 then
			local f = t * (#spots - 1)
			local i = math.min(math.floor(f), #spots - 2)
			place = kit:Where(spots[i + 1]):Lerp(kit:Where(spots[i + 2]), f - i)
		else
			place = kit:Where(spots[math.floor(s.turn * 0.618034 % 1 * #spots) + 1])
		end
		local big = (o.size or 0.8) * math.sin(math.pi * t) ^ 0.8 * (1 + 0.5 * lift) * kit.strength
		s.thing._hidden = false
		s.thing:Put(
			kit:Facing(place) * CFrame.new(0, 0, -0.12) * CFrame.Angles(0, 0, math.rad(-40 + 80 * t)),
			big
		)
	end

	return live
end
