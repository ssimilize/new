-- Neon Stage: inside its budget, the singer awake, every moment played, and gone without a trace. Its way: way.spec.luau.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local dressed = require("./Dressed")(t)
	local PLACE = 3
	local FLOOR = 800 + 600 -- studs: the first world is 800 high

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

	describe("Neon Stage", function()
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
						string.format("Neon Stage in full: %d parts, everything: %d", full, (Stack:Count()))
					)
					expect(full > 150).toBe(true)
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

		it("plays every moment, sings the height, and has the singer back on her tower", function()
			local c, Stack, Sky = dressed(PLACE)
			for _, down in { false, true } do
				local way = flight(Sky, 5.4)
				Stack:Clear()
				if down then
					way:Rocket(5.45)
				end
				Stack:On(way, down)
				Stack:Show(if down then PLACE - 0.05 else PLACE - 0.9, 0)
				run(c, 200)
				local from = if down then way:Falling(PLACE + 1) else way:Crossing(PLACE)
				local till = if down then way:Falling(PLACE) else way:Crossing(PLACE + 1)
				local camera, near = c.world.workspace.CurrentCamera, math.huge
				local said = words(c, function()
					for at = from - 1, till + 0.6, 1 / 30 do
						local here = if down then way:Down(at) else way:Up(at)
						camera.CFrame = here * t.Roblox.CFrame.new(0, 3, 22)
						Stack:Show(if down then way:DownZ(at) else way:UpZ(at), at)
						c.world:Frame(1 / 30)
						local idol = Stack._rows[PLACE].place.Data.idol
						if idol and idol.now then
							near = math.min(near, (idol.now.Position - here.Position).Magnitude)
						end
					end
				end)
				expect(near < 160).toBe(true) -- she came along
				if down then
					expect(said).toBe("ENCORE!")
				else
					expect(string.find(said, "%d00!") ~= nil).toBe(true)
					expect(string.find(said, "HIGHER!", 1, true) ~= nil).toBe(true)
				end
			end
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("sings a ring back, and says ooooh when the row breaks", function()
			local c, Stack = dressed(PLACE)
			c.world.workspace.CurrentCamera.CFrame = t.Roblox.CFrame.new(200, FLOOR + 200, 60)
			Stack:Show(PLACE - 0.7)
			run(c, 240)
			local sound = c.kernel.Core.Stage.Sound
			local notes, note = {}, sound.Note
			sound.Note = function(self, step, ...)
				table.insert(notes, step)
				return note(self, step, ...)
			end
			local said = words(c, function()
				c.kernel:_cue("Flight.Ring"):Fire({ chain = 4, x = 0, y = 0 })
				run(c, 60)
				c.kernel:_cue("Flight.ChainBroke"):Fire(1) -- not worth a sigh
				run(c, 30)
				c.kernel:_cue("Flight.ChainBroke"):Fire(5)
				run(c, 30)
			end)
			sound.Note = note
			expect(table.concat(notes, " ")).toBe("4")
			expect(said).toBe("OOOOH...")
			-- Below, nobody hears it, and it is not said later.
			c.world.workspace.CurrentCamera.CFrame = t.Roblox.CFrame.new(200, FLOOR - 200, 60)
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
