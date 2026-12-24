-- Film City: inside its budget, awake when somebody comes, and gone without a trace. The way of the flyer: way.spec.luau.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { clients = { "world_film" } })
		c.kernel.Prefs.Auto(false)
		c.kernel.Prefs.Quality(3)
		return c, c.kernel.Core.World.Stack
	end
	local function run(c, frames: number)
		for _ = 1, frames do
			c.world:Frame(1 / 60)
		end
	end
	local function parts(thing): { any }
		local out = {}
		if not thing then
			return out -- somebody's own business (place:Own)
		end
		for _, one in thing:GetDescendants() do
			if one:IsA("BasePart") then
				table.insert(out, one)
			end
		end
		if thing:IsA("BasePart") then
			table.insert(out, thing)
		end
		return out
	end

	describe("Film City", function()
		it("stands in full with at most 320 parts, as a silhouette with at most 12", function()
			local c, Stack = client()
			Stack:Show(6.1)
			run(c, 240)
			local clock, worst = os.clock(), 0
			for _ = 1, 300 do
				local before = os.clock()
				Stack:_step(1 / 60)
				worst = math.max(worst, os.clock() - before)
			end
			print(
				string.format(
					"Stack with Film City, a frame: %.3f ms, longest %.2f ms",
					(os.clock() - clock) / 300 * 1000,
					worst * 1000
				)
			)
			local all = Stack:Count()
			local full, far = 0, 0
			for kind, layer in Stack._rows[7].layers do
				for _, record in layer.things do
					local count = #parts(record.instance)
					if kind == "farFloor" or kind == "farBody" then
						far += count
					else
						full += count
					end
				end
			end
			print(string.format("Film City in full: %d parts, everything that stands: %d", full, all))
			expect(full > 60).toBe(true)
			expect(full <= 320).toBe(true)
			-- Coming home from far above.
			Stack:Show(9.5)
			run(c, 240)
			Stack:Show(8.5)
			run(c, 240)
			far = 0
			for kind, layer in (Stack._rows[7] or { layers = {} }).layers do
				expect(kind == "body").toBe(false)
				for _, record in layer.things do
					far += #parts(record.instance)
				end
			end
			print(string.format("As a silhouette: %d parts", far))
			expect(far > 0 and far <= 12).toBe(true)
			expect(#c:Problems()).toBe(0)
		end)

		it("counts down for whoever comes, bursts, blinks, and hangs up the next countdown", function()
			local c, Stack = client()
			local camera = c.world.workspace.CurrentCamera
			Stack:Show(6.1)
			run(c, 240)
			local floor = Stack._rows[7].place.Floor
			local function there(name: string): boolean
				for _, record in Stack._rows[7].layers.floor.things do
					if record.instance and record.instance.Name == name then
						if math.abs(record.instance:GetPivot().Position.Y - floor) < 60 then
							return true
						end
					end
				end
				return false
			end
			local seen = ""
			for index = 0, 110 do
				-- 260 studs a second, from below.
				camera.CFrame = t.Roblox.CFrame.new(236, floor - 480 + index * 260 / 60, 0)
				run(c, 1)
				for number = 3, 1, -1 do
					if there("film/lead_" .. number) and string.sub(seen, -1) ~= tostring(number) then
						seen ..= number
					end
				end
			end
			expect(seen).toBe("321")
			Stack:Burst(7, t.Roblox.CFrame.new(236, floor, 0), true)
			run(c, 10)
			expect(there("film/lead_1")).toBe(false)
			expect(there("film/lead_torn")).toBe(true)
			expect(there("film/eyeball_shut")).toBe(true)
			camera.CFrame = t.Roblox.CFrame.new(236, floor + 300, 0)
			run(c, 200)
			expect(there("film/lead_torn")).toBe(false)
			expect(there("film/lead_3")).toBe(true)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("throws its arms up when somebody comes by", function()
			local c, Stack = client()
			local camera = c.world.workspace.CurrentCamera
			camera.CFrame = t.Roblox.CFrame.new(3000, 800 + 600 * 5 + 300, 0)
			Stack:Show(6.3)
			run(c, 240)
			local houses = Stack._rows[7].place.Data.houses
			camera.CFrame = t.Roblox.CFrame.new(236, houses[4].home.Y + 60, 0)
			run(c, 60)
			expect(houses[4].up > 0.9).toBe(true)
			expect(houses[1].up < 0.1).toBe(true)
			expect(#c:Problems()).toBe(0)
		end)

		it("gives the player colour inside, and the old film its grey back outside", function()
			local c, Stack = client()
			local camera, light = c.world.workspace.CurrentCamera, c.kernel.Core.Stage.Light
			c.kernel.Core.Stage.World("film", 0)
			local floor = 800 + 600 * 5
			camera.CFrame = t.Roblox.CFrame.new(200, floor + 200, 60)
			Stack:Show(6.3)
			run(c, 240)
			expect(math.abs(light.Now.colour) < 0.05).toBe(true)
			camera.CFrame = t.Roblox.CFrame.new(200, floor - 200, 60)
			run(c, 60)
			expect(light.Now.colour < -0.8).toBe(true)
			-- Taken down while somebody is inside: nothing of it may stay in the light.
			camera.CFrame = t.Roblox.CFrame.new(200, floor + 200, 60)
			run(c, 60)
			Stack:Clear()
			run(c, 90)
			expect(light.Now.colour < -0.8).toBe(true)
			expect(#c:Problems()).toBe(0)
		end)

		it("skips when the flyer hits a torn frame", function()
			local c, Stack = client()
			local floor = 800 + 600 * 5
			c.world.workspace.CurrentCamera.CFrame = t.Roblox.CFrame.new(200, floor + 200, 60)
			Stack:Show(6.3)
			run(c, 240)
			local stage = c.kernel.Core.Stage
			local held, ripped = 0, 0
			local freeze, play = stage.Freeze, stage.Sound.Play
			stage.Freeze = function(seconds)
				held += 1
				return freeze(seconds)
			end
			stage.Sound.Play = function(self, name, options)
				ripped += if name == "rip" then 1 else 0
				return play(self, name, options)
			end
			c.kernel:_cue("Flight.Hit"):Fire({ hazard = "cloud" })
			run(c, 10)
			expect(held).toBe(0)
			c.kernel:_cue("Flight.Hit"):Fire({ hazard = "skip" })
			run(c, 10)
			stage.Freeze, stage.Sound.Play = freeze, nil
			expect(held).toBe(1)
			expect(ripped).toBe(1)
			expect(#c:Problems()).toBe(0)
		end)

		it("picks its three moments by the seed of the flight, and every combination comes up", function()
			local c = client()
			local Moments = c:require(c.systems:FindFirstChild("WorldFilm").Moments)
			local seen, many = {}, 0
			for seed = 1, 200 do
				local key = ""
				for act = 1, 3 do
					local choice = Moments.Pick({ Top = 9.4, Seed = seed }, act, 2)
					expect(choice).toBe(Moments.Pick({ Top = 9.4, Seed = seed }, act, 2))
					key ..= choice
				end
				if not seen[key] then
					seen[key] = true
					many += 1
				end
			end
			expect(many).toBe(8)
		end)

		it("leaves nothing behind after ten rounds", function()
			local c, Stack = client()
			local workspace = c.world.workspace
			run(c, 30)
			local function count(): number
				return #workspace:GetDescendants()
			end
			Stack:Show(6.3)
			run(c, 200)
			Stack:Clear()
			run(c, 60)
			local before = count()
			for _ = 1, 9 do
				Stack:Show(6.3)
				run(c, 120)
				Stack:Clear()
				run(c, 30)
			end
			expect(count() <= before).toBe(true)
			expect(#c:Problems()).toBe(0)
		end)
	end)
end
