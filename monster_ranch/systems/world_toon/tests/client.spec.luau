-- Toon Meadows: inside its budget, awake when somebody comes, and gone without a trace. The way of the flyer: way.spec.luau.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { clients = { "world_toon" } })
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

	describe("Toon Meadows", function()
		it("shows other moments on another flight, and the same ones to everybody who watches it", function()
			local c = client()
			local Moments = c:require(c.systems:FindFirstChild("WorldToon").Moments)
			for act = 1, 3 do
				local seen = { 0, 0 }
				for top = 30, 129 do
					local which = Moments.Pick({ Top = top / 10 }, act, 2)
					expect(Moments.Pick({ Top = top / 10 }, act, 2)).toBe(which)
					seen[which] += 1
				end
				expect(math.min(seen[1], seen[2]) >= 30).toBe(true) -- neither is a rarity
			end
		end)

		it("stands in full with at most 320 parts, as a silhouette with at most 12", function()
			local c, Stack = client()
			Stack:Show(0.1)
			run(c, 240)
			local clock, worst = os.clock(), 0
			for _ = 1, 300 do
				local before = os.clock()
				Stack:_step(1 / 60)
				worst = math.max(worst, os.clock() - before)
			end
			print(
				string.format(
					"Stack with Toon Meadows, a frame: %.3f ms, longest %.2f ms",
					(os.clock() - clock) / 300 * 1000,
					worst * 1000
				)
			)
			local all = Stack:Count()
			local full, far = 0, 0
			for kind, layer in Stack._rows[1].layers do
				for _, record in layer.things do
					local count = #parts(record.instance)
					if kind == "farFloor" or kind == "farBody" then
						far += count
					else
						full += count
					end
				end
			end
			print(string.format("Toon Meadows in full: %d parts, everything that stands: %d", full, all))
			expect(full > 150).toBe(true)
			expect(full <= 320).toBe(true)
			-- Coming home from far above.
			Stack:Show(3.5)
			run(c, 240)
			Stack:Show(2.5)
			run(c, 240)
			far = 0
			for kind, layer in (Stack._rows[1] or { layers = {} }).layers do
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
				for _, record in Stack._rows[1].layers.body.things do
					if record.instance and record.instance.Name == "toon/knot" then
						count += 1
					end
				end
				return count
			end
			camera.CFrame = t.Roblox.CFrame.new(2000, 0, 0)
			Stack:Show(0.1)
			run(c, 240)
			local before = awake()
			camera.CFrame = t.Roblox.CFrame.new(120, 260, 0)
			run(c, 30)
			expect(awake() > before).toBe(true)
			camera.CFrame = t.Roblox.CFrame.new(2000, 0, 0)
			run(c, 30)
			expect(awake()).toBe(before)
			expect(#c:Problems()).toBe(0)
		end)

		it("has a dog around it who wakes when somebody falls, and goes back to sleep", function()
			local c, Stack = client()
			local camera = c.world.workspace.CurrentCamera
			local CF = t.Roblox.CFrame.new
			Stack:Show(0.1)
			run(c, 240)
			local function lids(): number
				local count = 0
				for _, record in Stack._rows[1].layers.floor.things do
					if record.instance and record.instance.Name == "toon/dog_lid" then
						count += if record.instance:GetPivot().Position.Y > 0 then 1 else 0
					end
				end
				return count
			end
			camera.CFrame = CF(240, 8, 0)
			run(c, 60)
			expect(lids() >= 1).toBe(true)
			local open = 0
			for index = 1, 90 do
				camera.CFrame = CF(240, 700 - index * 5, 0)
				run(c, 1)
				open = math.max(open, 2 - lids())
			end
			expect(open).toBe(2)
			camera.CFrame = CF(240, 8, 0)
			run(c, 480)
			expect(lids() >= 1).toBe(true)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("gives the ground back its look when it goes", function()
			local c, Stack = client()
			local ground = c.world.workspace:FindFirstChild("Ground")
			if ground then
				local was = ground.Color
				Stack:Show(0.1)
				run(c, 240)
				expect(ground.Color ~= was).toBe(true)
				Stack:Clear()
				run(c, 240)
				expect(ground.Color).toBe(was)
			end
		end)
	end)
end
