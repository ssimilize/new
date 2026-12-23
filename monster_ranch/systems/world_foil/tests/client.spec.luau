-- Foil Fair: inside its budget, the striker measures the flyer, animals let go, and it goes without a trace. The way: way.spec.luau.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PLACE = 5

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { clients = { "world_foil" } })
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
			return out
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
	local function flight(c, top: number)
		local Sky = c:require(c.world.game:GetService("ReplicatedStorage").Content.Sky)
		local plot, C = Sky.plot(2), t.Roblox.CFrame.new
		return Sky.way({
			from = (plot * C(20, 6, -34)).Position,
			to = (plot * C(38, 1, 2)).Position,
			top = top,
		})
	end
	local function find(Stack, name: string): any
		for _, record in Stack._rows[PLACE].layers.body.things do
			if record.instance and record.instance.Name == name then
				return record.instance
			end
		end
		return nil
	end
	local function floor(c): number
		return c:require(c.world.game:GetService("ReplicatedStorage").Content.Laws).floorStuds(PLACE)
	end

	describe("Foil Fair", function()
		it(
			"stands in full with its moments with 120 to 320 parts, as a silhouette with at most 12",
			function()
				local c, Stack = client()
				local Moments = c:require(c.systems:FindFirstChild("WorldFoil").Moments)
				for which = 1, 2 do
					Moments.Force = which
					Stack:Clear()
					Stack:On(flight(c, PLACE + 1.4))
					Stack:Show(PLACE - 0.9, 0)
					run(c, 300)
					local full = 0
					local counts = {}
					for kind, layer in Stack._rows[PLACE].layers do
						counts[kind] = 0
						for _, record in layer.things do
							counts[kind] += #parts(record.instance)
						end
						full += counts[kind]
					end
					local said = string.format(
						"moments %d: %d parts (floor %d, body %d, moments %d)",
						which,
						full,
						counts.floor or 0,
						counts.body or 0,
						counts.moments or 0
					)
					expect(if full >= 120 and full <= 320 then "" else said).toBe("")
				end
				Stack:On(nil)
				Stack:Show(PLACE + 2.5)
				run(c, 240)
				Stack:Show(PLACE + 1.5)
				run(c, 240)
				local far = 0
				for kind, layer in (Stack._rows[PLACE] or { layers = {} }).layers do
					expect(kind == "body").toBe(false)
					for _, record in layer.things do
						far += #parts(record.instance)
					end
				end
				expect(if far > 0 and far <= 12 then "" else far .. " parts").toBe("")
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end
		)

		it("measures the flyer with its puck and rings the bell at the top", function()
			local c, Stack = client()
			local camera, C = c.world.workspace.CurrentCamera, t.Roblox.CFrame.new
			local low = floor(c)
			camera.CFrame = C(240, low + 60, 0)
			Stack:Show(PLACE - 0.9)
			run(c, 300)
			local puck, bell = find(Stack, "foil/puck"), find(Stack, "foil/bell")
			local before = puck:GetPivot().Position.Y - low
			camera.CFrame = C(240, low + 360, 0)
			run(c, 60)
			local after = puck:GetPivot().Position.Y - low
			expect(before < 120).toBe(true)
			expect(after > 330 and after < 430).toBe(true)
			local still = bell:GetPivot().UpVector.Y
			camera.CFrame = C(240, low + 590, 0)
			local most = 1
			for _ = 1, 40 do
				run(c, 1)
				most = math.min(most, bell:GetPivot().UpVector.Y)
			end
			expect(still > 0.999).toBe(true)
			expect(most < 0.97).toBe(true)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it(
			"lets its animals fly off when somebody comes too near or bumps into a balloon, and they come home",
			function()
				local c, Stack = client()
				local camera, C = c.world.workspace.CurrentCamera, t.Roblox.CFrame.new
				camera.CFrame = C(3000, floor(c) + 300, 0)
				Stack:Show(PLACE - 0.9)
				run(c, 300)
				local dog = find(Stack, "foil/dog")
				local home = dog:GetPivot().Position
				local out = t.Roblox.Vector3.new(home.X, 0, home.Z).Unit
				local function away(): number
					return (dog:GetPivot().Position - home).Magnitude
				end
				camera.CFrame = C(home + out * 40)
				run(c, 60)
				expect(away() > 25).toBe(true)
				camera.CFrame = C(home + out * 300)
				run(c, 660)
				expect(away() < 8).toBe(true)
				-- A bump far away from it, but in the same world.
				camera.CFrame = C(home + out * 200)
				run(c, 2)
				c:require(c.systems:FindFirstChild("WorldFoil").Place).Bump()
				run(c, 60)
				expect(away() > 25).toBe(true)
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end
		)

		it("shows other moments on other flights, and everybody who watches one the same", function()
			local c = client()
			local Moments = c:require(c.systems:FindFirstChild("WorldFoil").Moments)
			for act = 1, 3 do
				local seen = { 0, 0 }
				for seed = 1, 200 do
					local way = { Seed = seed, Top = 8 }
					local pick = Moments.Pick(way, act, 2)
					expect(Moments.Pick({ Seed = seed, Top = 3 }, act, 2)).toBe(pick)
					seen[pick] += 1
				end
				expect(seen[1] > 70 and seen[2] > 70).toBe(true)
			end
		end)

		it("comes and goes ten times without leaving anything", function()
			local c, Stack = client()
			local function count(): number
				local n = 0
				for _, one in c.world.workspace:GetDescendants() do
					if
						one:IsA("BasePart")
						and one.Parent
						and string.find(one:GetFullName(), "Foil", 1, true)
					then
						n += 1
					end
				end
				return n
			end
			local first
			for round = 1, 10 do
				Stack:On(flight(c, PLACE + 1.4))
				Stack:Show(PLACE - 0.9, 0)
				run(c, 90)
				Stack:Clear()
				run(c, 10)
				first = first or count()
				if round == 10 then
					expect(count()).toBe(first)
				end
			end
			expect(Stack:Count()).toBe(0)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)
	end)
end
