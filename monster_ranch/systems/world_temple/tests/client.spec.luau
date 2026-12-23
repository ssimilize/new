-- Temple of the Winds: inside its budget, the singer awake, every moment played, and gone without a trace. Its way: way.spec.luau.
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

	describe("Temple of the Winds", function()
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
							"Temple of the Winds in full: %d parts, everything: %d",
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

		it(
			"plays every moment: stone while somebody is near, a storm that opens, one hamster only",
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
					local row = Stack._rows[PLACE]
					local place = row.place
					local from = if down then way:Falling(PLACE + 1) else way:Crossing(PLACE)
					local till = if down then way:Falling(PLACE) else way:Crossing(PLACE + 1)
					local camera, god = c.world.workspace.CurrentCamera, place.Data.god
					local function board(): any -- the moment with the statues; it may be built anew under way
						for _, one in Stack._rows[PLACE].moments or {} do
							if one.moment.name == "game" and one.built then
								return one.at
							end
						end
						return nil
					end
					local before, last, wild, stone, looks = nil, nil, 0, 0, {}
					local storm, met, both = 0, 0, 0 -- storm: how far aside it leaves its place over the tower
					local said = words(c, function()
						for at = from - 1, till + 1.2, 1 / 30 do
							local here = if down then way:Down(at) else way:Up(at)
							camera.CFrame = here * t.Roblox.CFrame.new(0, 3, 22)
							Stack:Show(if down then way:DownZ(at) else way:UpZ(at), at)
							beat += 1 / 15
							c.world:Frame(1 / 30)
							local game_ = board()
							if game_ then
								local statue, since = game_.data.statues[1], at - game_.t
								local now = statue.body:GetPivot()
								if before and last == statue and since > -2 and since < 0.7 then
									local moved = (now.Position - before.Position).Magnitude > 0.01
									if since < -0.8 then
										wild += if moved then 1 else 0
									elseif since > -0.6 then
										stone += if moved then 1 else 0
										looks[tostring(statue.gaze:GetPivot().Position)] = true
									end
								end
								before, last = now, statue
							end
							local gone = god.halves[1]:GetPivot().Position - god.home.Position
							storm = math.max(storm, (gone * t.Roblox.Vector3.new(1, 0, 1)).Magnitude)
							local shown = 0
							for index, one in god.bodies do
								if one.body:GetPivot().Position.Y > place.Floor - 500 then
									shown += 1
									met += if index == 2 then 1 else 0
								end
							end
							both += if shown == 1 then 0 else 1
						end
					end)
					expect(both).toBe(0)
					if down then
						expect(said).toBe("CHAMPION!")
						expect(met).toBe(0)
						expect(storm < 90).toBe(true) -- on the way home it stays where it is
					else
						expect(said).toBe("FREEZE! | WHO DARES? | ME!")
						expect(if wild > 10 then "wild" else wild).toBe("wild")
						expect(stone).toBe(0)
						local eyes = 0
						for _ in looks do
							eyes += 1
						end
						expect(if eyes > 10 then "look" else eyes).toBe("look") -- only the pupils go on
						expect(if storm > 90 then "came" else storm).toBe("came")
						expect(if met > 15 then "met" else met).toBe("met")
					end
					-- He is back on his throne.
					local home = god.bodies[1].body:GetPivot().Position - god.seat.Position
					expect(if home.Magnitude < 3 then "home" else home.Magnitude).toBe("home")
				end
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end
		)

		it("has statues that move only while the camera looks elsewhere", function()
			local c, Stack = dressed(PLACE)
			c.world.workspace.CurrentCamera.CFrame = t.Roblox.CFrame.new(200, FLOOR + 200, 60)
			Stack:Show(PLACE - 0.7)
			run(c, 240)
			local statue = Stack._rows[PLACE].place.Data.statues[1]
			local spot = statue.home.Position
			local eye = spot + t.Roblox.Vector3.new(60, 10, 0)
			local function poses(away: boolean): number
				local seen, last = 0, statue.left:GetPivot()
				c.world.workspace.CurrentCamera.CFrame =
					c.globals.CFrame.lookAt(eye, if away then eye + (eye - spot) else spot)
				run(c, 2)
				last = statue.left:GetPivot()
				for _ = 1, 180 do
					c.world:Frame(1 / 60)
					local now = statue.left:GetPivot()
					if
						(now.Position - last.Position).Magnitude > 0.01
						or now.LookVector:Dot(last.LookVector) < 0.999
					then
						seen += 1
					end
					last = now
				end
				return seen
			end
			expect(poses(false)).toBe(0)
			expect(poses(true) >= 2).toBe(true)
			expect(poses(false)).toBe(0)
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
