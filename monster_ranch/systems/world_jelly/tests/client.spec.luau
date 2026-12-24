-- Jelly Lagoon: inside its budget, awake when somebody comes, and gone without a trace. The way of the flyer: way.spec.luau.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { clients = { "world_jelly" } })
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

	describe("Jelly Lagoon", function()
		it("shows other moments on another flight, and the same ones to everybody who watches it", function()
			local c = client()
			local Moments = c:require(c.systems:FindFirstChild("WorldJelly").Moments)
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
			Stack:Show(1.1)
			run(c, 240)
			local clock, worst = os.clock(), 0
			for _ = 1, 300 do
				local before = os.clock()
				Stack:_step(1 / 60)
				worst = math.max(worst, os.clock() - before)
			end
			print(
				string.format(
					"Stack with Jelly Lagoon, a frame: %.3f ms, longest %.2f ms",
					(os.clock() - clock) / 300 * 1000,
					worst * 1000
				)
			)
			local all = Stack:Count()
			local full, far = 0, 0
			for kind, layer in Stack._rows[2].layers do
				for _, record in layer.things do
					local count = #parts(record.instance)
					if kind == "farFloor" or kind == "farBody" then
						far += count
					else
						full += count
					end
				end
			end
			print(string.format("Jelly Lagoon in full: %d parts, everything that stands: %d", full, all))
			expect(full > 60).toBe(true)
			expect(full <= 320).toBe(true)
			-- Coming home from far above.
			Stack:Show(4.5)
			run(c, 240)
			Stack:Show(3.5)
			run(c, 240)
			far = 0
			for kind, layer in (Stack._rows[2] or { layers = {} }).layers do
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
				for _, record in Stack._rows[2].layers.body.things do
					if record.instance and record.instance.Name == "jelly/gummy_glad" then
						count += 1
					end
				end
				return count
			end
			camera.CFrame = t.Roblox.CFrame.new(2000, 0, 0)
			Stack:Show(1.1)
			run(c, 240)
			local before = awake()
			for _, record in Stack._rows[2].layers.body.things do
				if record.instance and record.instance.Name == "jelly/gummy" then
					camera.CFrame = record.instance:GetPivot() * t.Roblox.CFrame.new(0, 0, 60)
					break
				end
			end
			run(c, 30)
			expect(awake() > before).toBe(true)
			camera.CFrame = t.Roblox.CFrame.new(2000, 0, 0)
			run(c, 30)
			expect(awake()).toBe(before)
			expect(#c:Problems()).toBe(0)
		end)

		it("bursts the bubble she blows, shuts her eyes, and blows the next one", function()
			local c, Stack = client()
			Stack:Show(1.1)
			run(c, 240)
			local function where(name: string): any
				for _, record in Stack._rows[2].layers.floor.things do
					if record.instance and record.instance.Name == name then
						return record.instance:GetPivot().Position
					end
				end
				return nil
			end
			local floor = Stack._rows[2].place.Floor
			c.world.workspace.CurrentCamera.CFrame = t.Roblox.CFrame.new(240, floor - 60, 0)
			run(c, 30)
			local gum = where("jelly/gum")
			expect(math.abs(gum.Y - floor) < 40).toBe(true)
			Stack:Burst(2, t.Roblox.CFrame.new(gum), true)
			run(c, 20)
			expect((where("jelly/gum") - gum).Magnitude > 1000).toBe(true) -- out of the way
			expect(math.abs(where("jelly/bell_lids").Y - floor) < 60).toBe(true) -- eyes shut
			run(c, 240)
			expect(math.abs(where("jelly/gum").Y - floor) < 40).toBe(true)
			expect(Stack._rows[2].place.Data.medusa.since).toBe(nil)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)
	end)
end
