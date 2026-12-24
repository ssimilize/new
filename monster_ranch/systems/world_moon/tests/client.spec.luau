-- The Moon: inside its budget, awake when somebody comes, and gone without a trace. The way of the flyer: way.spec.luau.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { clients = { "world_moon" } })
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

	describe("the Moon", function()
		it("stands in full with at most 320 parts, as a silhouette with at most 12", function()
			local c, Stack = client()
			Stack:Show(8.1)
			run(c, 240)
			local clock, worst = os.clock(), 0
			for _ = 1, 300 do
				local before = os.clock()
				Stack:_step(1 / 60)
				worst = math.max(worst, os.clock() - before)
			end
			print(
				string.format(
					"Stack with the Moon, a frame: %.3f ms, longest %.2f ms",
					(os.clock() - clock) / 300 * 1000,
					worst * 1000
				)
			)
			local all = Stack:Count()
			local full, far = 0, 0
			for kind, layer in Stack._rows[9].layers do
				for _, record in layer.things do
					local count = #parts(record.instance)
					if kind == "farFloor" or kind == "farBody" then
						far += count
					else
						full += count
					end
				end
			end
			print(string.format("The Moon in full: %d parts, everything that stands: %d", full, all))
			expect(full > 80).toBe(true)
			expect(full <= 320).toBe(true)
			-- Coming home from far above.
			Stack:Show(11.5)
			run(c, 240)
			Stack:Show(10.5)
			run(c, 240)
			far = 0
			for kind, layer in (Stack._rows[9] or { layers = {} }).layers do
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
				for _, record in Stack._rows[9].layers.body.things do
					if record.instance and record.instance.Name == "moon/old_wake" then
						count += 1
					end
				end
				return count
			end
			camera.CFrame = t.Roblox.CFrame.new(2000, 0, 0)
			Stack:Show(8.1)
			run(c, 240)
			local before = awake()
			camera.CFrame = t.Roblox.CFrame.new(150, Stack._rows[9].place.Floor + 300, 0)
			run(c, 30)
			expect(awake() > before).toBe(true)
			camera.CFrame = t.Roblox.CFrame.new(2000, 0, 0)
			run(c, 30)
			expect(awake()).toBe(before)
			expect(#c:Problems()).toBe(0)
		end)

		it("has a lid that sees who comes, breaks, and is baked again; its face wakes from above", function()
			local c, Stack = client()
			local camera = c.world.workspace.CurrentCamera
			local CF = t.Roblox.CFrame.new
			Stack:Show(8.1)
			run(c, 240)
			local place = Stack._rows[9].place
			local floor = place.Floor
			local function there(name: string): boolean
				for _, record in Stack._rows[9].layers.floor.things do
					if record.instance and record.instance.Name == name then
						if math.abs(record.instance:GetPivot().Position.Y - floor) < 200 then
							return true
						end
					end
				end
				return false
			end
			camera.CFrame = CF(236, floor - 700, 0)
			run(c, 5)
			expect(there("moon/lid")).toBe(true)
			expect(there("moon/lid_oh")).toBe(false)
			for index = 1, 130 do
				camera.CFrame = CF(236, floor - 700 + index * 300 / 60, 0)
				run(c, 1)
			end
			expect(there("moon/lid_oh")).toBe(true)
			Stack:Burst(9, CF(236, floor, 0), true)
			run(c, 10)
			expect(there("moon/lid_oh") or there("moon/lid")).toBe(false)
			expect(there("moon/crumb")).toBe(true)
			camera.CFrame = CF(236, floor + 400, 0)
			run(c, 200)
			expect(there("moon/lid")).toBe(true)
			expect(there("moon/crumb")).toBe(false)
			-- And home again.
			expect(there("moon/face_wake")).toBe(false)
			for index = 1, 60 do
				camera.CFrame = CF(236, floor + 700 - index * 300 / 60, 0)
				run(c, 1)
			end
			expect(there("moon/face_wake")).toBe(true)
			expect(there("moon/face_nap")).toBe(false)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("shows the player's own pet on its flag, and Big Mama to who has none", function()
			local h = t.TestKernel.new({ systems = { "pets" } })
			local player = h:Join()
			h:System("Pets"):Welcome(player, "inklet")
			h:Advance(1)
			local c = t.ClientHarness.new(h, player, { clients = { "world_moon" } })
			local Stack = c.kernel.Core.World.Stack
			local Sky = c:require(c.world.game:GetService("ReplicatedStorage").Content.Sky)
			local plot, C = Sky.plot(2), t.Roblox.CFrame.new
			local way = Sky.way({
				from = (plot * C(20, 6, -34)).Position,
				to = (plot * C(38, 1, 2)).Position,
				top = 9.3,
			})
			local function picture(who: any, stack: any): any
				stack:Clear()
				stack:On(way)
				stack:Show(8.01, 0)
				run(who, 300)
				return who.playerGui:FindFirstChild("FlagPicture")
			end
			local board = picture(c, Stack)
			expect(board ~= nil).toBe(true)
			expect(table.concat(c:Problems(), "; ")).toBe("")
			expect(board:FindFirstChild("Portrait", true) ~= nil).toBe(true)
			Stack:Clear()
			run(c, 60)
			expect(c.world.workspace:FindFirstChild("FlagPicture", true)).toBe(nil)
			expect(c.playerGui:FindFirstChild("FlagPicture")).toBe(nil)
			expect(#c:Problems()).toBe(0)
			local mama = picture(client())
			expect(mama ~= nil and mama:FindFirstChild("Portrait", true) ~= nil).toBe(true)
		end)
	end)
end
