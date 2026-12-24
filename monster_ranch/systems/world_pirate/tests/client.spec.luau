-- Pirate Sky: inside its budget, one kraken, every moment played, and gone without a trace. Its way: way.spec.luau.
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

	-- Far away nobody moves the parts until somebody looks: Life knows where a thing is.
	local function where(one: any): any
		return if one.life then one.life:Home() else one.thing:GetPivot()
	end

	describe("Pirate Sky", function()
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
					print(
						string.format("Pirate Sky in full: %d parts, everything: %d", full, (Stack:Count()))
					)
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

		it("plays every moment: pillows fly, sharks turn, the kraken hugs and lets go again", function()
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
				local camera, kraken = c.world.workspace.CurrentCamera, place.Data.kraken.kraken
				local home = where(kraken.head).Position
				local near, held, looks = math.huge, 0, { big = 0, happy = 0, sleepy = 0 }
				local said = words(c, function()
					for at = from - 1, till + 1.2, 1 / 30 do
						local here = if down then way:Down(at) else way:Up(at)
						camera.CFrame = here * t.Roblox.CFrame.new(0, 3, 22)
						Stack:Show(if down then way:DownZ(at) else way:UpZ(at), at)
						beat += 1 / 15
						c.world:Frame(1 / 30)
						near = math.min(near, (where(kraken.head).Position - here.Position).Magnitude)
						-- How many pieces of his arms are round the flyer.
						local count = 0
						for _, arm in kraken.arms do
							for _, one in arm do
								count += if (where(one).Position - here.Position).Magnitude < 75 then 1 else 0
							end
						end
						held = math.max(held, count)
						local faces = 0
						for look in looks do
							if where(kraken.looks[look]).Position.Y > place.Floor - 500 then
								looks[look] += 1
								faces += 1
							end
						end
						expect(faces).toBe(1) -- one face, never none and never two
					end
				end)
				if down then
					expect(said).toBe("COME BACK, TREASURE!")
					expect(looks.big + looks.happy).toBe(0)
				else
					expect(said).toBe("PILLOW FIGHT! | WE CAN'T SWIM! | HUG!")
					expect(if near < 170 then "near" else near).toBe("near")
					expect(if held >= 16 then "held" else held).toBe("held")
					expect(looks.big > 5 and looks.happy > 5 and looks.sleepy > 5).toBe(true)
				end
				expect((where(kraken.head).Position - home).Magnitude < 8).toBe(true) -- he is home again
			end
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)
	end)
end
