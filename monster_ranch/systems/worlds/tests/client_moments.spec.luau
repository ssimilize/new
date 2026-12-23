-- The three moments of every world are heard, and none of them rattles.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local C = t.Roblox.CFrame.new
	local STEP = 1 / 30
	local TUNE = { note = true, splat = true } -- notes of a tune, each higher than the last
	local PACKS = { "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }

	-- { { name, since = seconds after the start of the place, at } } of one climb through the place.
	local function listen(number: number, which: number): { any }
		local id = PACKS[number]
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { clients = { "world_" .. id } })
		c.kernel.Prefs.Auto(false)
		local Stack = c.kernel.Core.World.Stack
		local folder = c.systems:FindFirstChild("World" .. id:sub(1, 1):upper() .. id:sub(2))
		local Moments = c:require(folder.Moments)
		if Moments.List then -- a world with one play for each act has only the list
			Moments.Force = which
		end
		local Sky = c:require(c.world.game:GetService("ReplicatedStorage").Content.Sky)
		local plot = Sky.plot(1)
		local way = Sky.way({
			from = (plot * C(20, 6, -34)).Position,
			to = (plot * C(38, 1, 2)).Position,
			top = number + 1.5,
		})
		Stack:On(way)
		Stack:Show(math.max(0.01, number - 0.99), 0)
		for _ = 1, 200 do
			c.world:Frame(1 / 60)
		end
		local heard, now = {}, 0
		local Sound = c.kernel.Core.Stage.Sound
		for _, how in { "Play", "Voice", "Note" } do
			Sound[how] = function(_, name)
				table.insert(heard, { name = if how == "Note" then "note" else tostring(name), when = now })
			end
		end
		local from = way:Crossing(number) or 0
		for at = math.max(0, from - 2.5), math.min(way.Climb, way:Crossing(number + 1) :: number), STEP do
			now = at
			Stack:Show(way:UpZ(at), at)
			c.world:Frame(STEP)
		end
		expect(table.concat(c:Problems(), "; ")).toBe("")
		return heard
	end

	describe("The moments of the worlds", function()
		for number, id in PACKS do
			it("are heard in " .. id, function()
				for which = 1, if id == "moon" then 1 else 2 do
					local heard = listen(number, which)
					local names, last, rattles = {}, {}, {}
					for _, one in heard do
						table.insert(names, string.format("%s %.1f", one.name, one.when))
						local list = last[one.name] or {}
						last[one.name] = list
						table.insert(list, one.when)
						-- The same sound no more than three times in a second.
						local fourth = list[#list - 3]
						if fourth and one.when - fourth <= 1 - STEP and not TUNE[one.name] then
							table.insert(rattles, string.format("%s %.2f", one.name, one.when))
						end
					end
					local all = string.format("%s, play %d: %s", id, which, table.concat(names, ", "))
					print(all)
					expect(if #rattles == 0 then "" else all .. " rattles: " .. table.concat(rattles, ", ")).toBe(
						""
					)
					expect(if #heard >= 3 then "" else all).toBe("")
				end
			end)
		end
	end)
end
