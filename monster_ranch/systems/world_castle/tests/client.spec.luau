-- Dragon Castles: inside its budget, one dragon, every moment played, and gone without a trace. Its way: way.spec.luau.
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

	describe("Dragon Castles", function()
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
						string.format(
							"Dragon Castles in full: %d parts, everything: %d",
							full,
							(Stack:Count())
						)
					)
					expect(full > 100).toBe(true)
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

		it("plays every moment: one dragon who comes, roars, breathes fire and goes home again", function()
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
				local camera, dragon = c.world.workspace.CurrentCamera, place.Data.dragon.dragon
				local function board(): any -- the wall with the knights; it may be built anew under way
					for _, one in Stack._rows[PLACE].moments or {} do
						if one.moment.name == "fire" and one.built then
							return one.at
						end
					end
					return nil
				end
				local home = dragon.body:GetPivot().Position
				local near, woke, burnt, done = math.huge, 0, 0, 0
				local said = words(c, function()
					for at = from - 1, till + 1.2, 1 / 30 do
						local here = if down then way:Down(at) else way:Up(at)
						camera.CFrame = here * t.Roblox.CFrame.new(0, 3, 22)
						Stack:Show(if down then way:DownZ(at) else way:UpZ(at), at)
						beat += 1 / 15
						c.world:Frame(1 / 30)
						near = math.min(near, (dragon.body:GetPivot().Position - here.Position).Magnitude)
						local moon = place.Data.moon.moon_awake:GetPivot().Position
						woke += if moon.Y > place.Floor - 500 then 1 else 0
						local wall = board()
						if wall then
							local hot, ready = 0, 0
							for _, jet in wall.data.jets do
								hot += if jet:GetPivot().Position.Y > place.Floor - 500 then 1 else 0
							end
							for _, one in wall.data.guards do
								ready += if one.done then 1 else 0
							end
							burnt = math.max(burnt, hot)
							done = math.max(done, ready)
						end
					end
				end)
				expect(if near < 260 then "came" else near).toBe("came")
				if down then
					expect(said).toBe("RACE YOU!")
				else
					expect(said).toBe("HALT! | ROOOAR! | TOASTY!")
					expect(if woke > 20 then "awake" else woke).toBe("awake")
					expect(burnt).toBe(3)
					expect(done).toBe(3) -- every marshmallow
				end
				-- He sits on his castle again.
				local gone = (dragon.body:GetPivot().Position - home).Magnitude
				expect(if gone < 6 then "home" else gone).toBe("home")
			end
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("shows its moon only to those who are inside", function()
			local c, Stack = dressed(PLACE)
			local camera = c.world.workspace.CurrentCamera
			local function high(y: number): number
				camera.CFrame = t.Roblox.CFrame.new(240, y, 0)
				Stack:Show(PLACE - 0.5)
				run(c, 200)
				local place = Stack._rows[PLACE].place
				local at = place.Data.moon.moon:GetPivot().Position
				return if at.Z > 30000 then -math.huge else at.Y - place.Floor
			end
			expect(high(FLOOR + 300) > 0).toBe(true)
			expect(high(FLOOR - 200) < -3000).toBe(true)
			expect(high(FLOOR + 900) < -3000).toBe(true)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)
	end)
end
