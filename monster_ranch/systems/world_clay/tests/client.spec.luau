-- Clay Canyon: inside its budget, awake when somebody comes, and gone without a trace. The way of the flyer: way.spec.luau.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PLACE = 3

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { clients = { "world_clay" } })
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

	describe("Clay Canyon", function()
		it("stands in full with 60 to 130 parts, as a silhouette with at most 12", function()
			local c, Stack = client()
			Stack:Show(PLACE - 0.9)
			run(c, 240)
			local clock, worst = os.clock(), 0
			for _ = 1, 300 do
				local before = os.clock()
				Stack:_step(1 / 60)
				worst = math.max(worst, os.clock() - before)
			end
			print(
				string.format(
					"Stack with Clay Canyon, a frame: %.3f ms, longest %.2f ms",
					(os.clock() - clock) / 300 * 1000,
					worst * 1000
				)
			)
			local all = Stack:Count()
			local full, far = 0, 0
			for kind, layer in Stack._rows[PLACE].layers do
				for _, record in layer.things do
					local count = #parts(record.instance)
					if kind == "farFloor" or kind == "farBody" then
						far += count
					else
						full += count
					end
				end
			end
			print(string.format("Clay Canyon in full: %d parts, everything that stands: %d", full, all))
			-- Not more than a picture holds: fewer than 60 would be empty, more than 130 a crowd.
			expect(full > 60).toBe(true)
			expect(full <= 130).toBe(true)
			-- Coming home from far above.
			Stack:Show(PLACE + 2.5)
			run(c, 240)
			Stack:Show(PLACE + 1.5)
			run(c, 240)
			far = 0
			for kind, layer in (Stack._rows[PLACE] or { layers = {} }).layers do
				expect(kind == "body").toBe(false)
				for _, record in layer.things do
					far += #parts(record.instance)
				end
			end
			print(string.format("As a silhouette: %d parts", far))
			expect(far > 0 and far <= 12).toBe(true)
			expect(#c:Problems()).toBe(0)
		end)

		it("wakes up when somebody comes and falls asleep again", function()
			local c, Stack = client()
			local camera = c.world.workspace.CurrentCamera
			local function awake(): number
				local count = 0
				for _, record in Stack._rows[PLACE].layers.body.things do
					if record.instance and record.instance.Name == "clay/nap_eyes" then
						count += 1
					end
				end
				return count
			end
			camera.CFrame = t.Roblox.CFrame.new(2000, 0, 0)
			Stack:Show(PLACE - 0.9)
			run(c, 240)
			local before = awake()
			camera.CFrame = t.Roblox.CFrame.new(120, Stack._rows[PLACE].place.Floor + 300, 0)
			run(c, 30)
			expect(awake() > before).toBe(true)
			camera.CFrame = t.Roblox.CFrame.new(2000, 0, 0)
			run(c, 30)
			expect(awake()).toBe(before)
			expect(#c:Problems()).toBe(0)
		end)

		it("puts a lump that hit the flyer on the glass, at most two, and none for ever", function()
			local c = client()
			local bits = c.kernel:Get("WorldClay").Bits
			local hit = c.kernel:_cue("Flight.Hit")
			hit:Fire({ hazard = "cloud", x = 0, y = 0 })
			expect(#bits).toBe(0)
			for index = 1, 3 do
				hit:Fire({ hazard = "lump", x = index - 2, y = 0 })
				run(c, 10)
			end
			expect(#bits).toBe(2)
			local camera = c.world.workspace.CurrentCamera.CFrame
			expect((bits[1].thing:GetPivot().Position - camera.Position).Magnitude < 12).toBe(true)
			run(c, 130)
			expect(#bits).toBe(0)
			expect(#c:Problems()).toBe(0)
		end)

		it("shows other moments on another flight, and the same ones to everybody who watches it", function()
			local c = client()
			local Moments = c:require(c.systems:FindFirstChild("WorldClay").Moments)
			for act = 1, #Moments.List do
				local seen = { 0, 0 }
				for top = 30, 129 do
					local way = { Top = top / 10 }
					local which = Moments.Pick(way, act, 2)
					expect(Moments.Pick({ Top = top / 10 }, act, 2)).toBe(which)
					seen[which] += 1
				end
				-- Neither of the two is a rarity.
				expect(math.min(seen[1], seen[2]) >= 30).toBe(true)
			end
		end)

		it("comes and goes ten times without leaving anything", function()
			local c, Stack = client()
			local counts = {}
			for round = 1, 10 do
				Stack:Show(PLACE - 0.9)
				run(c, 120)
				Stack:Clear()
				run(c, 60)
				counts[round] = #c.world.workspace:GetDescendants()
			end
			expect(counts[10]).toBe(counts[2])
			expect(#c:Problems()).toBe(0)
		end)
	end)
end
