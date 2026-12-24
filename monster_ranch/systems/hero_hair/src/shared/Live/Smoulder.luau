--!native
--[[
	Smoulder: hair that does not burn, but could: now and then something rises from a tip, in the flight more of it stays behind her,
	and in the awakening every tip has a flame. Violet shadows for the Shadow King, embers for the Dragon Lord.

		live = Smoulder({ spot = "tip", flames = 8, tones = function(kit) -> { rim, edge, body, core }, sprite = "smoke",
			colour = { from, to } | fn(kit) -> { from, to }, size = 0.4, rate = 1.2, fast = 9, awake = 16, gravity = -1, glow = 0.4 })
]]

local Hop = require(script.Parent.Hop)
local Tongues = require(script.Parent.Tongues)

return function(o: any): any
	local live = { budget = { particles = 40 } }

	function live.start(kit: any): any
		local tips = kit:Spots(o.spot or "tip")
		local size = o.size or 0.4
		return {
			flames = Tongues.new(
				kit,
				tips,
				if kit.own then o.flames or 8 else 3,
				o.key or "smoulder",
				o.tones(kit),
				{ lick = true, sink = 0.4, tall = 1.45, slim = 0.86 }
			),
			dust = Hop.new(kit, tips, 1, {
				sprite = o.sprite or "smoke",
				life = o.life or { 0.8, 1.6 },
				speed = o.speed or { 0.3, 1 },
				size = { { 0, size * 0.5 }, { 0.6, size }, { 1, size * (o.ends or 0) } },
				see = { { 0, 0.3 }, { 0.5, 0.35 }, { 1, 1 } },
				colour = if type(o.colour) == "function" then o.colour(kit) else o.colour,
				from = "up",
				spread = 40,
				gravity = o.gravity or -1,
				drag = 0.8,
				glow = o.glow or 0.4,
				n = 26,
			}),
		}
	end

	function live.step(s: any, dt: number)
		local kit = s.kit
		local speed, fall, lift = kit:Feel()
		local fast = math.clamp((math.max(speed, math.abs(fall)) - 8) / 24, 0, 1)
		local great = math.clamp(lift * 1.5 - 0.2, 0, 1)
		local rest, wind, power = o.rate or 1.2, o.fast or 9, o.awake or 16
		s.dust:Step(dt, kit.strength * (rest + (wind - rest) * fast + (power - rest) * great))
		s.flames:Step(dt, kit.strength * (0.3 * fast + 1.05 * great), math.max(0.4 * fast, great), great)
	end

	return live
end
