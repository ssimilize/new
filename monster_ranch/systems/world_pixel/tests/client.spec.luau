-- Pixel Land: inside its budget, one boss, every moment played, and gone without a trace. Its way: way.spec.luau.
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

	describe("Pixel Land", function()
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
						string.format("Pixel Land in full: %d parts, everything: %d", full, (Stack:Count()))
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

		it(
			"plays every moment: the snake bites, the boss cries for joy and sinks home, pulls out a second pad",
			function()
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
					local camera, boss = c.world.workspace.CurrentCamera, place.Data.boss.boss
					local home = where(boss.head).Position
					local near, looks = math.huge, { mean = 0, joy = 0, shut = 0 }
					local said = words(c, function()
						for at = from - 1, till + 1.2, 1 / 30 do
							local here = if down then way:Down(at) else way:Up(at)
							camera.CFrame = here * t.Roblox.CFrame.new(0, 3, 22)
							Stack:Show(if down then way:DownZ(at) else way:UpZ(at), at)
							beat += 1 / 15
							c.world:Frame(1 / 30)
							near = math.min(near, (where(boss.head).Position - here.Position).Magnitude)
							local faces = 0
							for look in looks do
								if where(boss.looks[look]).Position.Y > place.Floor - 500 then
									looks[look] += 1
									faces += 1
								end
							end
							expect(faces).toBe(1) -- one face, never none and never two
						end
					end)
					if down then
						expect(said).toBe("SAME TIME TOMORROW?")
						expect(looks.joy > 5 and looks.shut > 0).toBe(true)
					else
						expect(said).toBe("OUCH! MY TAIL! | FINAL BOSS! | YOU CAME! | PLAYER 2?")
						expect(if near < 170 then "near" else near).toBe("near")
						expect(looks.mean > 5 and looks.joy > 5).toBe(true)
					end
					expect((where(boss.head).Position - home).Magnitude < 12).toBe(true) -- he is home again, and may look another way
				end
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end
		)
	end)
end
