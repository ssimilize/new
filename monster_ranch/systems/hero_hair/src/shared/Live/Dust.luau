--!native
--[[
	Dust: something small that comes loose from her head now and then: hearts, stars, gold leaves, snow. More when she flies, a
	whole handful when something nice happens to her.

		live = Dust({ spot = "dust", sprite = "heart", colour = { from, to } | "accent", rate = 0.5, fast = 6, size = 0.4,
			gravity = 1, turn = 60, life = { 1, 1.8 }, felt = { "love", "pet" }, throw = 8, awake = 14 })
			rate at rest, fast in the flight, awake in the awakening: so many a second
			calm = true: only while she just stands there; not while she dances, poses or plays a scene
]]

local Hop = require(script.Parent.Hop)
local Sense = require(script.Parent.Sense)

return function(o: any): any
	local most = math.ceil(math.max(o.rate or 0.5, o.fast or 4, o.awake or 10) * 1.6) + 1
	local live = { budget = { particles = math.min(most, 40) } }

	function live.start(kit: any): any
		local c = kit.colours
		local size = o.size or 0.4
		local colour = o.colour or "glow"
		if type(colour) == "string" then
			colour = { kit.mix(c[colour], 0xFFFFFF, 0.35), c[colour] }
		end
		local spots = kit:Spots(o.spot)
		return {
			spots = spots,
			due = 0,
			hop = Hop.new(kit, spots, 1, {
				sprite = o.sprite or "star",
				life = o.life or { 1, 1.8 },
				speed = o.speed or { 0.3, 0.9 },
				size = { { 0, size * 0.3 }, { 0.2, size }, { 0.7, size * 0.8 }, { 1, 0 } },
				see = { { 0, 0.4 }, { 0.15, 0 }, { 0.75, 0.05 }, { 1, 1 } },
				colour = colour,
				gravity = o.gravity or 0.6,
				turn = o.turn or 60,
				drag = 1,
				glow = o.glow or 0.4,
				n = live.budget.particles,
			}),
		}
	end

	function live.step(s: any, dt: number)
		local kit = s.kit
		if #s.spots == 0 then
			return
		end
		local speed, fall, lift = kit:Feel()
		local fast = math.clamp((math.max(speed, math.abs(fall)) - 8) / 24, 0, 1)
		local rate = (o.rate or 0.5) + ((o.fast or 4) - (o.rate or 0.5)) * fast
		rate += ((o.awake or 10) - rate) * lift
		if o.calm and not kit:Idle() then
			rate = 0
		end
		s.hop:Step(dt, rate * kit.strength)
		if o.felt and Sense.once(s, "nice", Sense.felt(kit, table.unpack(o.felt))) then
			for i = 1, math.min(#s.spots, 2) do
				s.hop:Throw(math.ceil((o.throw or 8) / 2), kit:Where(s.spots[i]))
			end
		end
	end

	return live
end
