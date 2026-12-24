--!native
--[[
	Cue: what goes with a movement that comes round again: crumbs and steam when the toast pops, bits of shell when something
	knocks. By the clock of the bones (Sense.clock), so that it happens in the very moment they move.

		live = Cue({ spot = "slot", every = 9, at = { 6 }, sprite = "crumb", colour = { from, to } | "accent", n = 5, size = 0.2,
			speed = { 1, 2 }, gravity = 12, steam = 0xFFFFFF?, sound = "toast", much = 0.3, felt = { "star" }, late = 0.1,
			below = 8 (not when she is faster) })
]]

local Sense = require(script.Parent.Sense)

return function(o: any): any
	local live = { budget = { particles = 24 } }

	function live.start(kit: any): any
		local colour = o.colour or 0xFFFFFF
		if type(colour) == "string" then
			colour = kit.colours[colour]
		end
		local s: any = { spots = kit:Spots(o.spot), points = {} }
		for i, spot in s.spots do
			local point = kit:Point()
			local size = o.size or 0.2
			s.points[i] = {
				spot = spot,
				point = point,
				bits = kit:Spray(point, {
					sprite = o.sprite or "crumb",
					life = { 0.4, 0.8 },
					speed = o.speed or { 1.5, 3.2 },
					size = { { 0, size }, { 0.8, size * 0.8 }, { 1, 0 } },
					see = { { 0, 0 }, { 0.8, 0 }, { 1, 1 } },
					colour = colour,
					from = "up",
					spread = 42,
					gravity = o.gravity or 12,
					turn = 240,
					glow = 0.3,
					n = o.n or 5,
				}),
				steam = o.steam and kit:Spray(point, {
					sprite = "smoke",
					life = { 0.7, 1.3 },
					speed = { 0.5, 1 },
					size = { { 0, 0.15 }, { 1, 0.7 } },
					see = { { 0, 0.5 }, { 0.3, 0.45 }, { 1, 1 } },
					colour = o.steam,
					from = "up",
					spread = 14,
					glow = 0.3,
					n = 4,
				}),
			}
		end
		return s
	end

	function live.step(s: any, _: number)
		local kit = s.kit
		local speed, _, lift = kit:Feel()
		for _, one in s.points do
			one.point.CFrame = CFrame.new(kit:Where(one.spot))
		end
		local calm = speed < (o.below or 8) and lift < 0.3
		local now = Sense.clock(kit) % o.every
		local go = false
		for i, at in o.at do
			go = Sense.once(s, "at" .. i, now - at) and calm or go
		end
		if o.felt then
			local felt = Sense.felt(kit, table.unpack(o.felt))
			go = Sense.once(s, "felt", if felt then felt - (o.late or 0) else nil) or go
		end
		if go then
			for _, one in s.points do
				one.bits:Burst(o.n or 5)
				if one.steam then
					one.steam:Burst(3)
				end
			end
			if o.sound then
				Sense.sound(kit, o.sound, o.much or 0.3)
			end
		end
	end

	return live
end
