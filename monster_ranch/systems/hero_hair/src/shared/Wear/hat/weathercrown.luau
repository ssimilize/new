--!native
--[[
	Mostly Everything: the crown of all weathers. It has ten points, and every one is another sky: bolt, rainbow, sun, candy floss, northern
	lights, snow, eclipse, comet, ember and prism. It does not sit on her head, it turns slowly above it, and the points take turns in standing up.
	For a hundred thanks from others for a weather she has made (content/Wardrobe, kind "sky"): there is nothing above it.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Weather = require(Systems.HeroWear.Build.Weather)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Small = require(Build.Small)
local rad, sin, cos, clamp, min, max = math.rad, math.sin, math.cos, math.clamp, math.min, math.max

local SET = CFrame.new(0, 1.42, 0.1) * CFrame.Angles(rad(7), 0, rad(-4))
local R, HIGH, SIGN = 0.98, 0.15, 0.2
local AXIS = SET.UpVector
local HAPPY = { star = 1.6, cheer = 1.6, gift = 1.4, laugh = 1.2, love = 1.5, use = 1.4 }

return {
	id = "weathercrown",
	slot = "hat",
	name = "Mostly Everything",
	tier = 5,
	channels = {},
	make = function(w)
		local far = w.far
		local gold, bright, deep = 0xFFCB45, 0xFFF1B0, 0xD98A1C
		local rows = {
			{ "hat", SET.Position, Act.loose({ much = 1.1 }) },
			{
				"turn",
				SET.Position,
				function(s, own)
					local joy = HAPPY[s.event]
					local rate = if joy and s.since < joy then 300 else 14 + min(s.speed or 0, 30) * 2
					own.pace = Act.spring(own, "pace", rate, 3, 0.8, s.dt)
					own.turn = ((own.turn or 0) + own.pace * min(s.dt, 0.1)) % 360
					local up = Act.spring(own, "up", clamp(-s.jolt.Y * 0.003, -0.05, 0.26), 5, 0.25, s.dt)
					return CFrame.new(AXIS * (up + 0.035 * sin(s.time * 1.3)))
						* CFrame.fromAxisAngle(AXIS, rad(own.turn))
				end,
				"hat",
			},
		}
		-- Three groups of points rise and sink one after the other: a wave goes round.
		for g = 1, 3 do
			rows[g + 2] = {
				"g" .. g,
				SET.Position,
				function(s)
					return CFrame.new(AXIS * (0.05 * max(0, sin(s.time * 1.6 - g * 2.1))))
				end,
				"turn",
			}
		end
		local act = Act.new(w, rows)
		local function put(name: string, shape: any, bind: any, more: any?)
			local own = Small.at(w, Vector3.zero, SET)
			own.name, own.bind, own.line, own.far, own.thin = name, bind, 0.03, true, false
			own.finish, own.tones = "matt", false
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end

		-- ── The ring: a band with a rolled edge above and below ──
		local ring = w.Loft.make({
			{ -HIGH / 2, R - 0.035 },
			{ -HIGH / 2 - 0.012, R + 0.03 },
			{ -HIGH / 2 + 0.03, R + 0.035 },
			{ HIGH / 2 + 0.012, R + 0.03 },
			{ HIGH / 2, R - 0.035 },
			{ -HIGH / 2, R - 0.035 },
		}, {
			sides = if far then 10 else 22,
			crisp = 40,
			bottom = false,
			top = false,
			colour = { deep, bright, gold, bright, deep },
		})
		put("ring", ring, act.turn)

		-- ── The ten points ──
		for i, id in Weather.LIST do
			local a = rad(36 * (i - 1))
			local at = CFrame.new(sin(a) * (R + 0.005), HIGH / 2 + SIGN * 0.86, -cos(a) * (R + 0.005))
				* CFrame.Angles(0, -a, 0)
			Weather.put(w, id, SIGN, function(shape, finish, line)
				put(
					"sign",
					w.Shape.new():Add(shape, at),
					act["g" .. ((i - 1) % 3 + 1)],
					{ finish = finish, line = if far then false else line }
				)
			end)
		end
	end,
}
