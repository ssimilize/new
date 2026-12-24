-- Fluff Peaks: inside its budget, awake when somebody comes, and gone without a trace. The way of the flyer: way.spec.luau.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { clients = { "world_fluff" } })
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

	describe("Fluff Peaks", function()
		it("stands in full with at most 320 parts, as a silhouette with at most 12", function()
			local c, Stack = client()
			Stack:Show(7.1)
			run(c, 240)
			local clock, worst = os.clock(), 0
			for _ = 1, 300 do
				local before = os.clock()
				Stack:_step(1 / 60)
				worst = math.max(worst, os.clock() - before)
			end
			print(
				string.format(
					"Stack with Fluff Peaks, a frame: %.3f ms, longest %.2f ms",
					(os.clock() - clock) / 300 * 1000,
					worst * 1000
				)
			)
			local all = Stack:Count()
			local full, far = 0, 0
			for kind, layer in Stack._rows[8].layers do
				for _, record in layer.things do
					local count = #parts(record.instance)
					if kind == "farFloor" or kind == "farBody" then
						far += count
					else
						full += count
					end
				end
			end
			print(string.format("Fluff Peaks in full: %d parts, everything that stands: %d", full, all))
			expect(full > 40).toBe(true)
			expect(full <= 320).toBe(true)
			-- Coming home from far above.
			Stack:Show(10.5)
			run(c, 240)
			Stack:Show(9.5)
			run(c, 240)
			far = 0
			for kind, layer in (Stack._rows[8] or { layers = {} }).layers do
				expect(kind == "body").toBe(false)
				for _, record in layer.things do
					far += #parts(record.instance)
				end
			end
			print(string.format("As a silhouette: %d parts", far))
			expect(far > 0 and far <= 12).toBe(true)
			expect(#c:Problems()).toBe(0)
		end)

		it("opens the cat's eyes when somebody comes, one after the other, and shuts them again", function()
			local c, Stack = client()
			local camera = c.world.workspace.CurrentCamera
			-- How far her two lids have gone up from the eye, in studs, the first one first.
			local function open(): (number, number)
				local cat = Stack._rows[8].place.Data.cat
				local head = cat.head:GetPivot()
				return head:PointToObjectSpace(cat.lids[1]:GetPivot().Position).Y,
					head:PointToObjectSpace(cat.lids[2]:GetPivot().Position).Y
			end
			camera.CFrame = t.Roblox.CFrame.new(3000, 0, 0)
			Stack:Show(7.1)
			run(c, 240)
			local shut = open()
			camera.CFrame = t.Roblox.CFrame.new(200, 800 + 600 * 6 + 20, 60)
			run(c, 30)
			local one, other = open()
			expect(one > shut + 15).toBe(true)
			expect(other < one - 5).toBe(true)
			run(c, 90)
			one, other = open()
			expect(one > shut + 25 and other > shut + 25).toBe(true)
			camera.CFrame = t.Roblox.CFrame.new(1000, 800 + 600 * 6 + 700, 0)
			run(c, 180)
			one, other = open()
			expect(math.abs(one - shut) < 1 and math.abs(other - shut) < 1).toBe(true)
			expect(#c:Problems()).toBe(0)
		end)

		it("has a warm shade inside, and takes it away again", function()
			local c, Stack = client()
			local camera, light = c.world.workspace.CurrentCamera, c.kernel.Core.Stage.Light
			c.kernel.Core.Stage.World("fluff", 0)
			local floor = 800 + 600 * 6
			camera.CFrame = t.Roblox.CFrame.new(200, floor - 200, 60)
			Stack:Show(7.3)
			run(c, 240)
			local before = light.Now.shade
			expect(before.R < 0.85).toBe(true)
			camera.CFrame = t.Roblox.CFrame.new(200, floor + 200, 60)
			run(c, 60)
			expect(light.Now.shade.R > 0.88).toBe(true)
			-- Taken down while somebody is inside: nothing of it may stay in the light.
			Stack:Clear()
			run(c, 90)
			expect(math.abs(light.Now.shade.R - before.R) < 0.02).toBe(true)
			expect(#c:Problems()).toBe(0)
		end)

		it("sneezes when the flyer hits a puff, and the neighbours catch it", function()
			local c, Stack = client()
			local floor = 800 + 600 * 6
			c.world.workspace.CurrentCamera.CFrame = t.Roblox.CFrame.new(200, floor + 200, 60)
			Stack:Show(7.3)
			run(c, 240)
			local stage = c.kernel.Core.Stage
			local sneezes, play = 0, stage.Sound.Play
			stage.Sound.Play = function(self, name, options)
				sneezes += if name == "sneeze" then 1 else 0
				return play(self, name, options)
			end
			c.kernel:_cue("Flight.Hit"):Fire({ hazard = "cloud" })
			run(c, 10)
			expect(sneezes).toBe(0)
			c.kernel:_cue("Flight.Hit"):Fire({ hazard = "puff" })
			run(c, 10)
			stage.Sound.Play = nil
			expect(sneezes).toBe(4)
			expect(#c:Problems()).toBe(0)
		end)

		it(
			"sneezes once in a flight, when the flyer is at the nose, and asks for a lift of 100 studs",
			function()
				local c, Stack = client()
				local Moments = c:require(c.systems:FindFirstChild("WorldFluff").Moments)
				local Sky = c:require(c.world.game:GetService("ReplicatedStorage").Content.Sky)
				local lifts = {}
				Moments.Force = 1
				Moments.Lift = function(studs)
					table.insert(lifts, studs)
				end
				local C = t.Roblox.CFrame.new
				local plot = Sky.plot(1)
				local way = Sky.way({
					from = (plot * C(20, 6, -34)).Position,
					to = (plot * C(38, 1, 2)).Position,
					top = 9.4,
				})
				Stack:On(way)
				Stack:Show(7.01, 0)
				run(c, 300)
				local early = true
				for at = way:Crossing(8), way:Crossing(9), 1 / 30 do
					Stack:Show(way:UpZ(at), at)
					run(c, 2)
					early = early and (#lifts == 0 or way:UpZ(at) > 7.46)
				end
				Moments.Force, Moments.Lift = nil, nil
				expect(#lifts).toBe(1)
				expect(lifts[1]).toBe(100)
				expect(early).toBe(true)
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end
		)

		it("picks its three moments by the seed of the flight, and every combination comes up", function()
			local c = client()
			local Moments = c:require(c.systems:FindFirstChild("WorldFluff").Moments)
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
			Stack:Show(7.3)
			run(c, 200)
			Stack:Clear()
			run(c, 60)
			local before = count()
			for _ = 1, 9 do
				Stack:Show(7.3)
				run(c, 120)
				Stack:Clear()
				run(c, 30)
			end
			expect(count() <= before).toBe(true)
			expect(#c:Problems()).toBe(0)
		end)
	end)
end
