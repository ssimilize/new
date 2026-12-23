-- Blossom Shrine: inside its budget, everybody awake, all moments played, and gone without a trace. Its way: way.spec.luau.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local dressed = require("./Dressed")(t)
	local PLACE = 2
	local FLOOR = 800 -- studs: the first world is 800 high

	local function run(c, frames: number)
		for _ = 1, frames do
			c.world:Frame(1 / 60)
		end
	end
	local function parts(Stack): (number, number)
		local full, far = 0, 0
		for kind, layer in (Stack._rows[PLACE] or { layers = {} }).layers do
			for _, record in layer.things do
				local count = if record.parts then record.parts() else 0
				if kind == "farFloor" or kind == "farBody" then
					far += count
				else
					full += count
				end
			end
		end
		return full, far
	end
	local function flight(Sky, top: number)
		local plot = Sky.plot(1)
		local C = t.Roblox.CFrame.new
		return Sky.way({
			from = (plot * C(20, 6, -34)).Position,
			to = (plot * C(38, 1, 2)).Position,
			top = top,
		})
	end

	describe("Blossom Shrine", function()
		it(
			"stands in full with at most 320 parts, moments and all, as a silhouette with at most 12",
			function()
				local c, Stack, Sky = dressed(PLACE)
				Stack:On(flight(Sky, 4.4))
				Stack:Show(PLACE - 0.9, 0)
				run(c, 300)
				local full = parts(Stack)
				print(
					string.format(
						"Blossom Shrine in full: %d parts, everything that stands: %d",
						full,
						(Stack:Count())
					)
				)
				expect(full > 150).toBe(true)
				expect(if full <= 320 then "fits" else full .. " parts").toBe("fits")
				Stack:Clear()
				Stack:Show(PLACE + 2.5)
				run(c, 240)
				Stack:Show(PLACE + 1.5)
				run(c, 240)
				local _, far = parts(Stack)
				print(string.format("As a silhouette: %d parts", far))
				expect(far > 0 and far <= 12).toBe(true)
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end
		)

		it("plays every moment once, on the way up and on the way home", function()
			local c, Stack, Sky = dressed(PLACE)
			local stage = c.kernel.Core.Stage
			local drums, words = 0, {}
			local hit, pop = stage.Band.Hit, stage.Fx.Pop
			stage.Band.Hit = function(self, name, options)
				drums += if name == "tom" then 1 else 0
				return hit(self, name, options)
			end
			stage.Fx.Pop = function(self, text, ...)
				table.insert(words, text)
				return pop(self, text, ...)
			end
			for _, down in { false, true } do
				local way = flight(Sky, 4.4)
				Stack:Clear()
				if down then
					way:Rocket(4.45)
				end
				Stack:On(way, down)
				Stack:Show(if down then PLACE - 0.05 else PLACE - 0.9, 0)
				run(c, 200)
				local from = if down then way:Falling(PLACE + 1) else way:Crossing(PLACE)
				local till = if down then way:Falling(PLACE) else way:Crossing(PLACE + 1)
				local torn, paws, smile = false, 0, false
				for at = from - 1, till + 0.3, 1 / 30 do
					Stack:Show(if down then way:DownZ(at) else way:UpZ(at), at)
					c.world:Frame(1 / 30)
					local now = 0
					local layer = Stack._rows[PLACE].layers.moments
					for _, record in if layer then layer.things else {} do
						local thing = record.instance
						if
							thing
							and thing.Name == "shrine/drum_torn"
							and thing:GetPivot().Position.Y > FLOOR
						then
							torn = true
						elseif thing and thing.Name == "shrine/paw" then
							now += 1
							paws = math.max(paws, now)
						elseif thing and thing.Name == "shrine/fox_lids" then
							smile = true
						end
					end
				end
				if down then
					expect(paws).toBe(14)
				else
					expect(torn).toBe(true)
					expect(smile).toBe(true)
				end
			end
			stage.Band.Hit, stage.Fx.Pop = hit, pop
			expect(drums).toBe(12) -- seven gates, four strokes, one flyer
			expect(table.concat(words, " | ")).toBe("BOOM! | HELLO, LITTLE ONE. | PAWS UP!")
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("has petals in the air only while somebody is inside", function()
			local c, Stack = dressed(PLACE)
			local camera = c.world.workspace.CurrentCamera
			local function petals(): number
				local count = 0
				for _, one in c.world.workspace:GetDescendants() do
					count += if one.Name == "Petals" then 1 else 0
				end
				return count
			end
			camera.CFrame = t.Roblox.CFrame.new(200, FLOOR - 200, 60)
			Stack:Show(PLACE - 1.1)
			run(c, 200)
			expect(petals()).toBe(0)
			camera.CFrame = t.Roblox.CFrame.new(200, FLOOR + 200, 60)
			run(c, 30)
			expect(petals()).toBe(1)
			camera.CFrame = t.Roblox.CFrame.new(200, FLOOR - 200, 60)
			run(c, 30)
			expect(petals()).toBe(0)
			camera.CFrame = t.Roblox.CFrame.new(200, FLOOR + 200, 60)
			run(c, 30)
			Stack:Clear()
			run(c, 30)
			expect(petals()).toBe(0)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("leaves nothing behind after ten rounds", function()
			local c, Stack = dressed(PLACE)
			local workspace = c.world.workspace
			workspace.CurrentCamera.CFrame = t.Roblox.CFrame.new(200, FLOOR + 200, 60)
			run(c, 30)
			Stack:Show(PLACE - 0.7)
			run(c, 200)
			Stack:Clear()
			run(c, 60)
			local before = #workspace:GetDescendants()
			for _ = 1, 9 do
				Stack:Show(PLACE - 0.7)
				run(c, 120)
				Stack:Clear()
				run(c, 30)
			end
			expect(#workspace:GetDescendants() <= before).toBe(true)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)
	end)
end
