--!native
--[[
	Fan Club: seven round fans with light sticks, and a small round stage under her feet. They jump to a beat of 120, one half
	on one, the other on two. Every now and then the rabbit cannot bear it any longer, faints, and is handed round over the
	heads of the others, once around her, until it is itself again. When she runs, the whole club runs after her; in the air
	five of them hang on balloons.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Fans = require(Build.Fans)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, rad, pi, clamp, floor = math.sin, math.cos, math.rad, math.pi, math.clamp, math.floor

local function around(angle: number, far: number): Vector3
	return V(sin(rad(angle)) * far, 0, -cos(rad(angle)) * far)
end
-- angle = where around her. The rabbit is number three.
local ROWS = {
	{ angle = 42, at = around(42, 2.25), air = V(2.3, -1.7, 2.4), kind = 1, size = 1.15 },
	{ angle = -45, at = around(-45, 2.3), air = V(-2.4, -1.9, 2.7), kind = 2, size = 1.25 },
	{ angle = -92, at = around(-92, 2.35), air = V(-1.1, -2.7, 3.6), kind = 4, size = 1.1 },
	{ angle = 90, at = around(90, 2.45), air = V(1.3, -2.5, 3.4), kind = 3, size = 1.3 },
	{ angle = 138, at = around(138, 2.4), air = V(0.1, -3.2, 4.6), kind = 2, size = 1.05 },
	{ angle = -140, at = around(-140, 2.4), kind = 3, size = 1.15 },
	{ angle = 180, at = around(180, 2.6), kind = 1, size = 1.2 },
}
local BEAT, FAINT = 0.5, 3
local ROUND = { fall = 5, up = 5.6, go = 6, back = 9.5, stand = 10, cycle = 13 }

return {
	id = "encore",
	slot = "aura",
	name = "Fan Club",
	line = "Seven round fans jump to the beat at your feet, until one faints.",
	set = "encore",
	tier = 3,
	channels = { "main", "second", "accent", "glow", "metal", "hair" },
	budget = { particles = 14, parts = 60, lights = 1 },
	start = function(kit)
		local c = kit.colours
		local state: any = { ones = {} }
		local rows = {}
		for i = 1, if kit.own then 7 else 4 do
			local row = table.clone(ROWS[i])
			row.air = row.air or V(0, -5, 6)
			-- Running, they are a crowd behind her.
			row.run = V(row.at.X * 0.85, 0, math.abs(row.at.Z) * 0.8 + 1.4 + (i % 3) * 0.7)
			row.late = (i % 3) * 0.05
			rows[i] = row
			local faces = { Fans.face(kit, "cheer"), Fans.face(kit, if row.kind == 3 then "cry" else "star") }
			if i == FAINT then
				faces[3] = Fans.face(kit, "faint")
			end
			state.ones[i] = {
				body = Fans.body(kit, row.kind),
				face = Toon.flip(kit, faces),
				stick = Fans.stick(kit, (i - 1) % 3 + 1),
				balloon = if i <= 5 then Fans.balloon(kit) else nil,
			}
		end
		state.pack = Pack.new(kit, rows, "hop")
		state.pack.calm = true
		state.disc = Toon.flip(kit, { Fans.disc(kit, 1), Fans.disc(kit, 2) })
		state.low = kit:Point()
		state.low.Size = V(4, 0.4, 4)
		state.hearts = kit:Spray(state.low, {
			sprite = "heart",
			rate = 2.6,
			life = { 1.1, 1.7 },
			speed = { 1.2, 2.2 },
			size = { { 0, 0 }, { 0.2, 0.34 }, { 0.75, 0.3 }, { 1, 0 } },
			colour = { c.accent, c.glow },
			from = "up",
			spread = 16,
			glow = 0.5,
		})
		state.light = kit:Light(state.low, { range = 9, strength = 0, colour = c.glow })
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local t, shown, much = kit.time, pack.shown, pack.much
		local air, here = pack.air, pack.here
		local beat = floor(t / BEAT)
		local ground = pack.floor or here.Y
		local run = clamp((pack.speed - 2) / 4, 0, 1)

		-- The stage under her.
		local wide = 1.75 * shown * (0.5 + 0.5 * much) * (if air then 0 else 1 - 0.45 * run)
		state.disc:Show(
			if wide > 0.05 then beat % 2 + 1 else 0,
			CFrame.new(here.X, ground + 0.03, here.Z) * CFrame.Angles(0, Pack.yaw(pack.eye), 0),
			V(wide, 1, wide) * (1 + 0.05 * math.exp(-(t % BEAT) * 9))
		)

		-- The one that cannot bear it. As soon as she walks it is well again.
		local r = t % ROUND.cycle
		local out = r > ROUND.fall and r < ROUND.stand and not air and run < 0.1
		state.gone = clamp((state.gone or 0) + (if out then dt * 5 else -dt * 5), 0, 1)
		local way = 0
		if out then
			-- Handed on with every beat.
			local steps = (r - ROUND.go) / BEAT
			way = clamp(
				(floor(steps) + Ease.soft(clamp((steps % 1) * 1.7, 0, 1))) * BEAT / (ROUND.back - ROUND.go),
				0,
				1
			)
		end

		for i, one in state.ones do
			local mine = pack.ones[i]
			local row = mine.row
			local s = row.size * shown * (0.55 + 0.45 * much)
			if s < 0.05 or (air and i > 5) then
				one.body:Hide()
				one.face:Hide()
				one.stick:Hide()
				if one.balloon then
					one.balloon:Hide()
				end
				continue
			end
			-- One half jumps on one, the other half on two.
			local own = (t / BEAT + (i % 2)) % 2
			local jump, squash = 0, 1
			if not air and mine.hop >= 1 then
				jump = 0.42 * Ease.hop(clamp(own / 0.8, 0, 1))
				squash = 1 + 0.12 * sin(clamp(own / 0.8, 0, 1) * pi) - 0.22 * Ease.bump(own, 0.8, 1.15, 0.1)
			end
			local place = mine.place + V(0, mine.lift + jump + 0.05, 0)
			local tall, broad = mine.tall * squash, mine.wide / math.sqrt(squash)
			local lean = if air then 0.16 * sin(t * 2.4 + i) else 0.1 * sin(t / BEAT * pi + i)
			local mood = if air or run > 0.3 or (beat + i * 3) % 8 < 3 then 2 else 1
			local swing = 0.55 * sin(t / BEAT * pi + (i % 2) * pi)
			local hand = V(-0.44, 0.55, -0.12)

			if i == FAINT and state.gone > 0 then
				mood = 3
				local lies = Ease.soft(clamp((r - ROUND.fall) / 0.45, 0, 1))
					* (1 - Ease.soft(clamp((r - ROUND.back - 0.1) / 0.35, 0, 1)))
				local up = Ease.soft(clamp((r - ROUND.up) / 0.35, 0, 1))
					* (1 - Ease.into(clamp((r - ROUND.back) / 0.35, 0, 1)))
				local angle = rad(row.angle + 360 * way)
				local base = CFrame.new(here) * CFrame.Angles(0, pack.look, 0)
				local on = (base * CFrame.new(sin(angle) * 2.35, 0, -cos(angle) * 2.35)).Position
				local bounce = 0.5 * Ease.hop((r / BEAT) % 1)
				place = V(on.X, ground + 0.1 + 0.45 * lies * s + up * (1.15 + bounce), on.Z)
				lean = -1.5 * lies + 0.2 * sin(t * 9) * up
				tall, broad = 1, 1
				swing = -2.6
			elseif state.gone > 0.5 and way > 0 and way < 1 then
				-- Whoever has it on the head ducks and looks up.
				local d = (ROWS[FAINT].angle + 360 * way - row.angle + 180) % 360 - 180
				local under = 1 - clamp(math.abs(d) / 30, 0, 1)
				tall *= 1 - 0.3 * under
				broad *= 1 + 0.15 * under
				place -= V(0, jump * under, 0)
			end

			local up = V(0, 1, 0) + (if air then mine.fast * -0.012 else V(0, 0, 0))
			local pose = Toon.upright(kit, place, up) * CFrame.Angles(0, 0, lean)
			local scale = V(s * broad, s * tall, 0.4)
			one.body:Put(pose, scale)
			one.face:Show(mood, one.body:On(pose, scale), scale)
			one.stick:Put(
				pose
					* CFrame.new(hand.X * scale.X, hand.Y * scale.Y, hand.Z)
					* CFrame.Angles(0, 0, if air then 2.5 else swing + 0.12),
				V(s, s, 0.4)
			)
			if one.balloon then
				if air then
					one.balloon:Put(
						pose * CFrame.new(0.4 * s, 0.75 * s, 0.1) * CFrame.Angles(0, 0, -0.1 - lean * 0.6),
						V(1.15, 1.15, 0.4) * shown
					)
				else
					one.balloon:Hide()
				end
			end
		end
		state.hearts:Rate(much * shown)
		kit:Put(state.low, CFrame.new(here + V(0, if air then -2 else 0.5, 0)))
		state.light.Brightness = 0.5 * much * shown
	end,
}
