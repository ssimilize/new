--!native
--[[
	Bite: the shark hood snaps at the star she has caught, chews, and has to burp. Goes with the jaw of Wear/hat/sharkhood. Wants
	the spot "jaw".
]]

local Sense = require(script.Parent.Sense)

local Bite = { budget = { particles = 30 } }

function Bite.start(kit: any): any
	local s: any = { spot = kit:Spots("jaw")[1], point = kit:Point(), fed = -9 }
	s.crumbs = kit:Spray(s.point, {
		sprite = "star",
		life = { 0.35, 0.75 },
		speed = { 3, 6 },
		size = { { 0, 0.42 }, { 0.7, 0.3 }, { 1, 0 } },
		colour = { 0xFFFFFF, 0xFFD84A },
		turn = 260,
		gravity = 10,
		n = 16,
	})
	s.gas = kit:Spray(s.point, {
		sprite = "puff",
		life = { 0.7, 1.1 },
		speed = { 1.6, 2.6 },
		size = { { 0, 0.3 }, { 1, 1 } },
		see = { { 0, 0.15 }, { 0.5, 0.4 }, { 1, 1 } },
		colour = 0xC9F0B4,
		drag = 2,
		glow = 0.2,
		n = 6,
	})
	return s
end

function Bite.step(s: any, _: number)
	local kit = s.kit
	if not s.spot then
		return
	end
	local ate = Sense.felt(kit, "star", "ring", "gift", "love")
	if Sense.once(s, "snap", if ate then ate - 0.28 else nil) then
		s.point.CFrame = CFrame.new(kit:Where(s.spot))
		s.crumbs:Burst(9)
		-- Through a cloud of stars it only swallows.
		if kit.time - s.fed > 1.2 then
			Sense.sound(kit, "eat", 0.3)
		end
		s.fed = kit.time
	end
	if Sense.once(s, "burp", if ate then ate - 1.82 else nil) then
		s.point.CFrame = CFrame.new(kit:Where(s.spot))
		s.gas:Burst(4)
		Sense.sound(kit, "burp", 0.3)
	end
end

return Bite
