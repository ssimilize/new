local SHARD = 0 -- smooth.sh runs four of them at once
-- How much whoever rides is thrown about: every line as a horse, a house and a hill at the speed it is ridden with, sixty pictures a second.
-- up = studs the seat goes up and down, on = the same forwards and back, hz = how often a second, jerk = the longest way it makes in ONE picture
-- against the even way of the ride, foot = steps a second, start = the same jerk while she runs up, stops and turns. sh labs/body/smooth.sh
return function(t)
	t.describe("smooth", function()
		t.it("measures", function()
			local fs, serde = require("@lune/fs"), require("@lune/serde")
			local h = t.TestKernel.new({ systems = {} })
			local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
			local Critters = c:require(c.core.Critters)
			Critters.Attach({
				Steps = c:require(c.core.Steps).new(),
				Prefs = { Quality = 3, Motion = true, Effects = true },
				Core = {},
				Player = c.localPlayer,
			})
			local CF, V3 = t.Roblox.CFrame.new, t.Roblox.Vector3.new
			c.world.workspace.CurrentCamera.CFrame = CF(0, 20, 60)
			local Rules = t.Content("Big")
			local lines = {}
			for _, name in fs.readDir("core/client/Critters/Kit/lines") do
				if fs.isDir("core/client/Critters/Kit/lines/" .. name) then
					table.insert(lines, name)
				end
			end
			table.sort(lines)
			local only = fs.isFile("build/body/smooth_only.txt") and fs.readFile("build/body/smooth_only.txt")
				or ""
			local DT, out = 1 / 60, {}
			for n, line in lines do
				if n % 4 ~= SHARD then
					continue
				end
				if only ~= "" and not string.find(only, line, 1, true) then
					continue
				end
				for size = 1, 3 do
					local rule = Rules.SIZES[size + 1]
					local pet = Critters.New({
						line = line,
						form = size + 1,
						size = rule.studs,
						still = true,
						detail = "full",
						own = true,
					})
					pet:Place(CF(0, 0, 0))
					c:Advance(0.1, DT)
					pet:Trail(1)
					if pet.Ridden then
						pet:Ridden(if size >= 2 then "head" else "back")
					end
					c:Advance(0.8, DT * 2) -- she sits there a moment first, as in the game
					local z, speed, steps = 0, 0, 0
					local name = if size >= 2 then "head" else "back"
					local was, lastUp, turns = nil, nil, 0
					local low, high, jerk, start, when = nil, nil, 0, 0, 0
					local phase = nil
					for i = 1, 260 do
						-- 1 s up, 2.5 s even, then she stops
						local goal = if i <= 210 then rule.speed else 0
						local way = if goal > speed then 170 else 150
						speed = if goal > speed
							then math.min(goal, speed + way * DT)
							else math.max(goal, speed - way * DT)
						z -= speed * DT
						pet:Place(CF(0, 0, z))
						pet:Drive(speed, 0)
						c:Advance(DT, DT)
						local at = pet:Local(name).Position
						if was then
							local d = at - was
							if i > 60 and i <= 210 then
								jerk = math.max(jerk, d.Magnitude)
								low = if low then low:Min(at) else at
								high = if high then high:Max(at) else at
								if lastUp and d.Y * lastUp < 0 then
									turns += 1
								end
								local p = pet.body.phase
								if phase and p < phase - 0.5 then
									steps += 1
								end
								phase = p
							else
								if d.Magnitude > start then
									start, when = d.Magnitude, i
								end
							end
							if math.abs(d.Y) > 1e-4 then
								lastUp = d.Y
							end
						end
						was = at
					end
					local r = function(x)
						return math.floor(x * 100 + 0.5) / 100
					end
					out[line .. (size + 1)] = {
						up = r(high.Y - low.Y),
						on = r(high.Z - low.Z),
						hz = r(turns / 2 / 2.5),
						jerk = r(jerk),
						start = r(start),
						when = when,
						foot = r(steps / 2.5),
						legs = r(rule.speed / (pet.rig.legLong * pet.body.k * pet.pace)),
					}
					pet:Destroy()
				end
			end
			fs.writeFile("build/body/smooth_" .. SHARD .. ".json", serde.encode("json", out))
		end)
	end)
end
