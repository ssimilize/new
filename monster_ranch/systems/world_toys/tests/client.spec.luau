-- Toy Room: inside its budget, one kitten, every moment played, and gone without a trace. Its way: way.spec.luau.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local dressed = require("./Dressed")(t)
	local PLACE = 3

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
	-- What is said while fn runs.
	local function words(c, fn): string
		local fx, list = c.kernel.Core.Stage.Fx, {}
		local pop = fx.Pop
		fx.Pop = function(self, text, ...)
			table.insert(list, text)
			return pop(self, text, ...)
		end
		fn()
		fx.Pop = pop
		return table.concat(list, " | ")
	end

	describe("Toy Room", function()
		for _, down in { false, true } do
			it(
				"stands in full with at most 320 parts, on the way " .. (if down then "home" else "up"),
				function()
					local c, Stack, Sky = dressed(PLACE)
					local way = flight(Sky, 5.4)
					if down then
						way:Rocket(5.45)
					end
					Stack:On(way, down)
					Stack:Show(if down then PLACE - 0.05 else PLACE - 0.9, 0)
					run(c, 300)
					local full = parts(Stack)
					print(string.format("Toy Room in full: %d parts, everything: %d", full, (Stack:Count())))
					expect(full > 90).toBe(true)
					expect(if full <= 320 then "fits" else full .. " parts").toBe("fits")
					Stack:On(nil)
					Stack:Clear()
					Stack:Show(PLACE + 2.5)
					run(c, 240)
					Stack:Show(PLACE + 1.5)
					run(c, 240)
					local _, far = parts(Stack)
					expect(far > 0 and far <= 12).toBe(true)
					expect(table.concat(c:Problems(), "; ")).toBe("")
				end
			)
		end

		it("plays every moment: the kitten wakes, reads, boops and sleeps again", function()
			local c, Stack, Sky = dressed(PLACE)
			-- The mixer of the mock stands still, so the beat is counted here.
			local beat = 0
			c.kernel.Core.Stage.Beat = function()
				return beat
			end
			for _, down in { false, true } do
				local way = flight(Sky, 5.4)
				Stack:Clear()
				if down then
					way:Rocket(5.45)
				end
				Stack:On(way, down)
				Stack:Show(if down then PLACE - 0.05 else PLACE - 0.9, 0)
				run(c, 200)
				local place = Stack._rows[PLACE].place
				local from = if down then way:Falling(PLACE + 1) else way:Crossing(PLACE)
				local till = if down then way:Falling(PLACE) else way:Crossing(PLACE + 1)
				local camera, kitten = c.world.workspace.CurrentCamera, place.Data.kitten.kitten
				local home = kitten.base:GetPivot().Position
				local high, paw, looks = 0, math.huge, {}
				local said = words(c, function()
					for at = from - 1, till + 1.2, 1 / 30 do
						local here = if down then way:Down(at) else way:Up(at)
						camera.CFrame = here * t.Roblox.CFrame.new(0, 3, 22)
						Stack:Show(if down then way:DownZ(at) else way:UpZ(at), at)
						beat += 1 / 15
						c.world:Frame(1 / 30)
						high = math.max(high, kitten.head:GetPivot().Position.Y - home.Y)
						for _, one in kitten.paws do
							paw = math.min(paw, (one:GetPivot().Position - here.Position).Magnitude)
						end
						for name, thing in kitten.looks do
							looks[name] = (looks[name] or 0)
								+ (if thing:GetPivot().Position.Y > place.Floor - 500 then 1 else 0)
						end
					end
				end)
				if down then
					expect(said).toBe("SHHH!")
					expect(looks.big).toBe(0)
				else
					expect(said).toBe("CHOO CHOO! | ONCE UPON A TIME... | BOOP!")
					expect(if high > 380 then "long" else high).toBe("long") -- she grows all the way up
					expect(if paw < 110 then "boop" else paw).toBe("boop")
					expect(looks.shut > 5 and looks.slit > 5 and looks.big > 10 and looks.meow > 5).toBe(true)
				end
			end
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("puts every rider away with his balloons when a moment needs the room", function()
			local c, Stack, Sky = dressed(PLACE)
			Stack:On(flight(Sky, 5.4))
			Stack:Show(PLACE - 0.9, 0)
			run(c, 300)
			for _, trip in Stack._rows[PLACE].place.Data.trips do
				expect(not trip.bunch.lost and trip.bunch.instance.Parent ~= nil).toBe(true)
				expect(trip.rider.body.Parent ~= nil).toBe(true)
			end
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)
	end)
end
