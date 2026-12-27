-- Whoever rides is not thrown about: the seat of a horse, a house and a hill at the speed it is ridden with, sixty pictures a second.
-- Six bodies that go in different ways; all of them: sh labs/body/smooth.sh
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local LINES = { "budling", "staticat", "mochibun", "twinklet", "drizzlet", "tempestray" }
	-- by size: studs the seat goes up and down, forwards and back, and in one picture
	local MOST = { { 2.8, 1.4, 0.6 }, { 4.8, 3.6, 0.9 }, { 12.5, 10, 1.7 } }

	describe("Ride", function()
		it("is smooth on every size, and drawn in every picture also on a small screen", function()
			local h = t.TestKernel.new({ systems = {} })
			local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
			local Critters = c:require(c.core.Critters)
			Critters.Attach({
				Steps = c:require(c.core.Steps).new(),
				Prefs = { Quality = 3, Motion = true, Effects = true },
				Core = {},
				Player = c.localPlayer,
			})
			local CF, DT = t.Roblox.CFrame.new, 1 / 60
			c.world.workspace.CurrentCamera.CFrame = CF(0, 20, 60) -- it stays behind: she gets small
			local Rules = t.Content("Big")
			for _, line in LINES do
				for size = 1, 3 do
					local rule, mark = Rules.SIZES[size + 1], if size >= 2 then "head" else "back"
					local pet = Critters.New({
						line = line,
						form = size + 1,
						size = rule.studs,
						still = true,
						detail = "full",
						own = true,
					})
					pet:Place(CF(0, 0, 0))
					pet:Trail(1)
					pet:Ridden(mark)
					c:Advance(0.8, DT * 2)
					local z, speed, was, low, high, jolt, still = 0, 0, nil, nil, nil, 0, 0
					for i = 1, 150 do
						speed = math.min(rule.speed, speed + 170 * DT)
						z -= speed * DT
						pet:Place(CF(0, 0, z))
						pet:Drive(speed, 0)
						c:Advance(DT, DT)
						local at = pet:Local(mark).Position
						if was then
							local way = (at - was).Magnitude
							jolt = math.max(jolt, way)
							if i > 50 then
								still += if way == 0 then 1 else 0
								low = if low then low:Min(at) else at
								high = if high then high:Max(at) else at
							end
						end
						was = at
					end
					local most, name = MOST[size], line .. " as a " .. rule.id
					t.expect(
						name .. (if high.Y - low.Y <= most[1] then " ok" else " up " .. (high.Y - low.Y))
					)
						.toBe(name .. " ok")
					t.expect(
						name .. (if high.Z - low.Z <= most[2] then " ok" else " on " .. (high.Z - low.Z))
					)
						.toBe(name .. " ok")
					t.expect(name .. (if jolt <= most[3] then " ok" else " jolt " .. jolt))
						.toBe(name .. " ok")
					expect(still < 5).toBe(true)
					pet:Destroy()
				end
			end
		end)
	end)
end
