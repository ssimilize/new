--!native
--[[
	Whirl: what one sees of a propeller that turns too fast to be seen: a ring of drawn streaks that jumps from one place to the
	next. Finds out by itself how fast the blade is. Wants the spots "hub" and "blade" (its end).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Whirl = { budget = { particles = 0 } }

function Whirl.start(kit: any): any
	local Toon = (require :: any)(ReplicatedStorage.Systems.HeroFx.Build.Toon)
	local c = kit.colours
	local s: any = { hub = kit:Spots("hub")[1], blade = kit:Spots("blade")[1], pace = 0, at = 0 }
	s.ring = Toon.thing(kit, "head.whirl", function(w)
		local card = Toon.card(w)
		for i, one in
			{
				{ 0, 104, 1.1, 0.06 },
				{ 180, 96, 1.04, 0.05 },
				{ 70, 70, 0.8, 0.045 },
				{ 250, 74, 0.76, 0.045 },
				{ 130, 50, 0.5, 0.035 },
			}
		do
			local path, many = {}, 9
			for side = 1, -1, -2 do
				for k = 0, many do
					local t = if side > 0 then k / many else 1 - k / many
					local a = math.rad(one[1] + one[2] * t)
					local r = one[3] + side * one[4] * t
					table.insert(path, math.sin(a) * r)
					table.insert(path, math.cos(a) * r)
				end
			end
			card:Fill(path, if i % 2 == 1 then 0xFFFFFF else kit.mix(c.accent or c.glow, 0xFFFFFF, 0.5))
		end
		-- Seen from above and from below.
		local below = card.shape:Clone():Turn(-90, 0, 0)
		return w.Shape.new():Add(card.shape:Turn(90, 0, 0)):Add(below)
	end, { line = 0, tones = false })
	return s
end

function Whirl.step(s: any, dt: number)
	local kit = s.kit
	if not s.hub or not s.blade then
		return
	end
	local hub = kit:Frame(s.hub)
	local head = kit.hero:Head()
	local way = head:VectorToObjectSpace(kit:Where(s.blade) - hub.Position)
	local angle = math.atan2(way.X, way.Z)
	if s.angle and dt > 0 then
		local turned = (angle - s.angle + math.pi) % (2 * math.pi) - math.pi
		s.pace += (math.abs(turned) / dt - s.pace) * (1 - math.exp(-dt * 10))
	end
	s.angle = angle
	if s.pace < 9 then
		s.ring:Hide()
		return
	end
	s.at += dt * 21
	local size = math.clamp((s.pace - 9) / 8, 0.3, 1)
	s.ring._hidden = false
	s.spin = math.floor(s.at) * 2.4
	s.ring:Put(
		CFrame.new(hub.Position) * head.Rotation * CFrame.Angles(0, s.spin, 0),
		Vector3.new(size, 1, size)
	)
end

return Whirl
