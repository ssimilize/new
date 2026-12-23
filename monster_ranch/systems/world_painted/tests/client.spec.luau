-- Painted Forest: inside its budget, painted by the flyer, washed by ink, and it goes without a trace. The way: way.spec.luau.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PLACE = 6

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { clients = { "world_painted" } })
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
	describe("Painted Forest", function()
		it(
			"stands in full with its moments with at most 320 parts, as a silhouette with at most 12",
			function()
				local c, Stack = client()
				local Moments = c:require(c.systems:FindFirstChild("WorldPainted").Moments)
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
					expect(if full > 200 and full <= 320 then "" else said).toBe("")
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

		it("shows other moments on other flights, and everybody who watches one the same", function()
			local c = client()
			local Moments = c:require(c.systems:FindFirstChild("WorldPainted").Moments)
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
						and string.find(one:GetFullName(), "Painted", 1, true)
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
