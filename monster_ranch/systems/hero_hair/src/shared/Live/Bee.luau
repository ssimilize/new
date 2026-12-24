--!native
--[[
	Bee: a bee that works on the sunflower of her hat: it comes, hums before it, sits in the middle and is dusted with gold, goes
	once around her head and comes again. Wants the spots "flower" (its heart) and "crown" (the top of the hat).
]]

local Flier = require(script.Parent.Flier)
local Hop = require(script.Parent.Hop)

local Bee = { budget = { particles = 16 } }
local ROUND = 11
local OUT = Vector3.new(-0.56, 0.44, -0.7) -- where the sunflower looks (Wear/hat/sunbrim)

function Bee.start(kit: any): any
	local s: any =
		{ flower = kit:Spots("flower")[1], crown = kit:Spots("crown")[1], bee = Flier.new(kit, "bee") }
	s.dust = Hop.new(kit, { s.flower }, 5, {
		sprite = "glow",
		life = { 0.7, 1.3 },
		speed = { 0.2, 0.7 },
		size = { { 0, 0.16 }, { 1, 0.03 } },
		see = { { 0, 0.1 }, { 0.6, 0.3 }, { 1, 1 } },
		colour = 0xFFD84A,
		gravity = 0.9,
		glow = 0.8,
		n = 14,
	})
	return s
end

function Bee.step(s: any, dt: number)
	local kit = s.kit
	if not s.flower or not s.crown then
		return
	end
	local speed, _, lift = kit:Feel()
	local t = kit.time % ROUND
	local heart = kit:Frame(s.flower)
	local goal, sits
	if speed > 12 or lift > 0.3 then
		-- Hold on!
		goal = kit:Frame(s.crown) * Vector3.new(0.5 * math.sin(kit.time * 5), 0.5, 0.9)
	elseif t < 4 then
		sits = t > 0.9
		goal = heart * (OUT * (if sits then 0.32 else 0.8) + Vector3.new(0, 0.02 * math.sin(kit.time * 9), 0))
	elseif t < 5.5 then
		goal = heart * (OUT * 0.95 + Vector3.new(0.35 * math.sin(kit.time * 4), 0.35, 0))
	else
		local a = (t - 5.5) / (ROUND - 5.5) * 2 * math.pi - 0.7
		local crown = kit:Frame(s.crown)
		goal = crown * Vector3.new(math.sin(a) * 2.7, 0.35 * math.sin(t * 3.1) - 0.1, -math.cos(a) * 2.7)
	end
	s.bee:Step(dt, goal, { beat = if sits then 9 else 30, near = if speed > 12 then 9 else 5, size = 1.2 })
	s.dust:Step(dt, if sits then 1 else 0.12 + 0.6 * lift)
end

return Bee
