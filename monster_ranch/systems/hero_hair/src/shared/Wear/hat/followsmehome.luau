--!native
--[[
	Follows Me Home: no hat at all, an orbit. On a thin ring of light that lies aslant around her head runs a moon as large as an apple,
	with a small night at its side. It has a face on both sides, so that nobody ever stands behind it. When she runs it hurries; when she lands it goes on being up there.
	Page: design/hero/lands/moon.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Lunar = require(Systems.HeroWear.Build.Lunar)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Small = require(Build.Small)
local rad, sin, cos, abs, clamp, min = math.rad, math.sin, math.cos, math.abs, math.clamp, math.min

-- High before her brow, low behind her: nothing of it ever crosses her eyes.
local SET = CFrame.new(0, 0.98, 0.1) * CFrame.Angles(rad(17), 0, rad(-9))
local R, MOON = 1.66, 0.3
local AXIS = SET.UpVector
local HAPPY = { star = 1.6, cheer = 1.6, gift = 1.4, laugh = 1.2, love = 1.5 }

return {
	id = "followsmehome",
	slot = "hat",
	name = "Follows Me Home",
	set = "fallsup",
	tier = 5,
	channels = { "main", "second", "accent", "glow" },
	make = function(w)
		local c, mix, far = w.colours, w.Colour.mix, w.far
		local k = Lunar.colours(w)
		local act = Act.new(w, {
			{ "hat", SET.Position, Act.loose({ much = 1.2 }) },
			{
				"moon",
				SET.Position,
				function(s, own)
					local joy = HAPPY[s.event]
					local rate = if joy and s.since < joy then 420 else 32 + min(s.speed or 0, 30) * 6
					own.pace = Act.spring(own, "spin", rate, 3, 0.8, s.dt)
					own.turn = (own.turn or 0) + own.pace * min(s.dt, 0.1)
					local up = Act.spring(own, "far", clamp(-s.jolt.Y * 0.003, -0.08, 0.3), 5, 0.25, s.dt)
					return CFrame.new(AXIS * (up + 0.03 * sin(s.time * 1.2)))
						* CFrame.fromAxisAngle(AXIS, rad(own.turn))
				end,
				"hat",
			},
		})
		local place = Small.at(w, Vector3.zero, SET)
		local function put(name: string, shape: any, bind: any, more: any?)
			local own = table.clone(place)
			own.name, own.bind, own.line, own.far, own.thin = name, bind, 0.028, true, false
			own.finish, own.tones = "matt", false
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end

		-- ── The orbit ──
		put(
			"orbit",
			Small.ring(w, R, 0.018, k.star, { sides = if far then 14 else 40, around = 4 }),
			act.hat,
			{ finish = "flame", line = false }
		)

		-- ── The moon: at the back of the ring in the bind pose, its face outwards ──
		local many = if far then 5 else 11
		local rows = {}
		for i = 0, many do
			local a = math.pi * i / many
			rows[i + 1] = { -MOON * cos(a), math.max(MOON * sin(a), 0.004) }
		end
		local moon = w.Loft.make(rows, { sides = if far then 8 else 20, crisp = 180, colour = k.day })
		-- (Its face looks along +Z, away from her.)
		Lunar.on(w, moon, {
			size = 0.19,
			seed = 41,
			stars = false,
			side = function(x, y, _)
				return x + 0.19 - 0.9 * y * y
			end,
			first = if far
				then nil
				else function(x, y, z)
					if abs(z) < 0.05 then
						return nil
					end
					local u, v = x - 0.045, y - 0.01
					-- Two eyes that are nearly asleep, cheeks, and a mouth that has just said good night.
					local e = abs(u) - 0.098
					local lid = v - 0.03 - 1.7 * e * e * 4
					if abs(e) < 0.055 and abs(lid + 0.018) < 0.013 then
						return w.ink
					elseif (abs(u) - 0.172) ^ 2 + ((v + 0.052) * 1.3) ^ 2 < 0.0011 then
						return mix(c.accent, 0xFF8FA3, 0.6)
					elseif u * u + (v + 0.075) ^ 2 < 0.0009 and v + 0.075 < 0.008 then
						return w.ink
					end
					-- Around the face there is room: no crater looks like a third eye.
					return if u * u + v * v < 0.03 and x + 0.19 - 0.9 * y * y > 0 then k.day else nil
				end,
		})
		put("moon", Small.move(w, moon, CFrame.new(0, 0, R)), act.moon, {
			line = 0.032,
			tones = false,
		})
		if not far then
			-- What it loses on its way: three crumbs behind it.
			for i, one in { { 17, 0.075 }, { 26, 0.05 }, { 33, 0.032 } } do
				local a = rad(-one[1])
				put(
					"crumb",
					Small.move(
						w,
						Lunar.crumb(w, one[2], { seed = i * 2 }),
						CFrame.new(sin(a) * R, 0.03 * sin(i * 2.2), cos(a) * R) * CFrame.Angles(i, i * 2, 0)
					),
					act.moon,
					{ line = 0.018 }
				)
			end
		end
	end,
}
