--!native
--[[
	Hairlift: two long flat tails out of one knot on the crown, right and left. On the ground they hang down like the ears of a dog. As soon as
	she runs they begin to turn, they come up, and in the air they are a rotor. When she has landed they turn on for a while, slower and
	slower, and fold down again.
]]
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Small = require(Build.Small)
local Tail = require(Build.Tail)
local Tone = require(Build.Tone)
local V = Vector3.new
local rad, sin, abs, max, clamp = math.rad, math.sin, math.abs, math.max, math.clamp

local OWN = 0xE8A13C -- the hair it was drawn in
local HUB = V(0, 1.5, 0.16)
local BEND = 1.25 -- as far out as her head is wide: nearer in, the tails hung through it

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		glint = Tone.glint(w, OWN),
		line = Tone.line(w, OWN, c.hair, 0x6A2A10, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0xB4551E, 0.5),
		deep = Tone.mix(w, OWN, c.hair, 0x8E3A18, 0.6),
	}, { tipMuch = 0.6 })
end

return {
	id = "hairlift",
	slot = "hair",
	name = "Hairlift",
	tier = 3,
	channels = { "hair", "tip" },
	line = { front = 0.76, side = 0.18, shade = 0.1 },
	cap = { back = -0.5, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local Move, Pin = w.Move, w.Hair.pin
		local head = w.M.head
		Slick.put(w, hair, {
			lift = 0.13,
			knots = { { 180, 80 } },
			lit = Tone.glint(w, OWN),
			many = 30,
			both = true,
			from = {
				{ 24, 56 },
				{ 60, 24 },
				{ 80, 4 },
				{ 104, -4 },
				{ 124, -24 },
				{ 150, -36 },
				{ 180, -40 },
			},
		})
		local hub = head + HUB
		local chain = w:Chain({
			name = "rotor",
			kind = "own",
			above = "neck",
			points = {
				hub,
				hub + V(0.24, 0, 0),
				hub + V(BEND, 0, 0),
				hub + V(-0.24, 0, 0),
				hub + V(-BEND, 0, 0),
				hub + V(-2.2, 0, 0),
			},
			from = { 0, 1, 2, 1, 4 },
			move = function(i, s)
				local own, dt = s.own, s.dt
				if i == 1 then
					local joy = (s.event == "cheer" or s.event == "star" or s.event == "launch")
						and s.since < 1.6
					local want = max(clamp((s.speed - 4) / 8, 0, 1) * 0.55, s.flat, if joy then 0.7 else 0)
					-- Quickly there, slowly gone.
					local spin = own.spin or 0
					spin += (want - spin) * clamp(dt * (if want > spin then 3.4 else 1.1), 0, 1)
					own.spin = spin
					local angle = own.angle or 0
					if spin > 0.06 then
						angle += dt * (120 + 860 * spin)
					else
						-- It stops where it began: one tail right, one left.
						local rest = math.round(angle / 180) * 180
						angle += (rest - angle) * clamp(dt * 3, 0, 1)
					end
					own.angle = angle % 360
					local x = Move.spring(own, "x", clamp(s.jolt.X * 0.05, -10, 10), 9, 0.14, dt)
					local z = Move.spring(own, "z", clamp(s.jolt.Z * 0.05, -10, 10), 9, 0.14, dt)
					return CFrame.Angles(rad(z), 0, rad(-x)) * CFrame.Angles(0, rad(own.angle), 0)
				end
				local side = if i <= 3 then 1 else -1
				local low = i % 2 == 1
				local spin = own.spin or 0
				-- Asleep they hang; turning they rise, a little above level.
				local hang = (if low then 58 else 14) * (1 - clamp(spin * 2.4, 0, 1)) - 5 * spin
				local jump = clamp(-s.jolt.Y * 0.12, -30, 24) * (1 - spin)
				local bob = 2.4 * sin(s.time * 1.8 + i) * (1 - spin)
				local now = Move.spring(own, "h" .. i, hang + bob + jump, if low then 7 else 9, 0.16, dt)
				-- The blades trail a little when they are quick.
				local trail = if low then -14 * spin else -6 * spin
				return CFrame.Angles(0, rad(trail), 0) * CFrame.Angles(0, 0, rad(-side * now))
			end,
		})
		-- ── The mast: a short stalk with a white band, a round knot on it ──
		local function put(shape: any, place: CFrame, own: any, line: any)
			local o = Small.on(w, CFrame.new(head) * place, own)
			o.line, o.finish, o.far, o.thin = line, hair.finish, true, false
			w:Put(shape, o)
		end
		put(
			w.Loft.make({ { 0.8, 0.36 }, { 1.06, 0.24 }, { 1.4, 0.2 } }, {
				sides = if w.far then 5 else 12,
				crisp = 80,
				bottom = false,
				top = false,
				colour = hair.base,
			}),
			CFrame.new(0, 0, 0.16),
			"neck",
			0.026
		)
		put(
			Small.ring(w, 0.26, 0.11, 0xF6F2FF, { sides = 12, high = 1.3, around = 6 }),
			CFrame.new(0, 1.2, 0.16),
			"neck",
			0.026
		)
		put(Small.ball(w, 0.3, hair.base, { sides = 11, rows = 7 }), CFrame.new(HUB), Pin(chain, 1), 0.03)
		-- ── The two blades: broad, flat, pointed; the left one is the right one turned half round ──
		for side = -1, 1, 2 do
			local a, b = if side > 0 then 2 else 4, if side > 0 then 3 else 5
			local bind = w.Bind.mix(Pin(chain, a), Pin(chain, b), function(x)
				return clamp((abs(x) - BEND + 0.2) / 0.4, 0, 1)
			end)
			local path = {}
			for k, p in
				{
					{ 0.14, 0, 0 },
					{ 0.6, 0.02, 0.03 },
					{ 1.2, 0.03, 0.02 },
					{ 1.85, 0.02, -0.06 },
					{ 2.4, 0.02, -0.2 },
				}
			do
				path[k] = HUB + V(p[1] * side, p[2], p[3] * side)
			end
			Tail.put(w, hair, {
				path = path,
				wide = { 0.17, 0.36, 0.5, 0.5, 0.02 },
				chain = bind,
				up = V(0, 1, 0),
				flat = 0.4,
				sides = 12,
				rings = 20,
				strands = 9,
				lit = Tone.glint(w, OWN),
				tipFrom = 0.6,
				tipMuch = 0.9,
			})
		end
	end,
	front = function(w, hair)
		start(w, hair)
		Fan.put(w, hair, {
			name = "fringe",
			part = { 26, 74 },
			cuts = { { -84, 0.06 }, { -14, 0.48 }, { 12, 0.56 }, { 36, 0.62 }, { 82, 0.04 } },
			tips = {
				{ -66, -0.36, -6, 1.0 },
				{ -2, 0.26, -10, 1.05 },
				{ 22, 0.4, -6, 1.1 },
				{ 72, -0.2, 0, 0.9 },
			},
			lift = 0.18,
			puff = 0.08,
			step = 0.03,
			hug = 0.4,
			sweep = -6,
			close = 0.3,
			across = 9,
			rows = 8,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.6,
			shade = hair.shadeOf,
			dark = 0.24,
		})
	end,
}
