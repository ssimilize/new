-- Lost Halls: inside its budget, every moment played, and gone without a trace. Its way: way.spec.luau.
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

	describe("Lost Halls", function()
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
						string.format("Lost Halls in full: %d parts, everything: %d", full, (Stack:Count()))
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

		it("plays every moment: doors open in time, one shadow at a time, a sock that comes out", function()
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
				local from = if down then way:Falling(PLACE + 1) else way:Crossing(PLACE)
				local till = if down then way:Falling(PLACE) else way:Crossing(PLACE + 1)
				local camera = c.world.workspace.CurrentCamera
				local function moment(name: string): any -- it may be built anew under way
					for _, one in Stack._rows[PLACE].moments or {} do
						if one.moment.name == name and one.built then
							return one.at
						end
					end
					return nil
				end
				local function near(thing: any, one: any): boolean
					return (thing:GetPivot().Position - one.data.wall.Position).Magnitude < 250
				end
				local mild = 0 -- frames with the wrong shadow
				local opened, shut, shadows, many, hid, came, apart, together =
					{}, 0, {}, 0, 0, 0, 0, math.huge
				local said = words(c, function()
					for at = from - 1, till + 1.2, 1 / 30 do
						local here = if down then way:Down(at) else way:Up(at)
						camera.CFrame = here * t.Roblox.CFrame.new(0, 3, 22)
						Stack:Show(if down then way:DownZ(at) else way:UpZ(at), at)
						beat += 1 / 15
						c.world:Frame(1 / 30)
						local doors, shadow = moment("doors"), moment("shadow")
						local sock, pair = moment("sock"), moment("pair")
						for index, one in if doors then doors.data.doors else {} do
							-- A door in its frame lies along it; an open one stands aside.
							local open = math.abs(
								one.leaves[1]:GetPivot().RightVector:Dot(one.frame.RightVector)
							) < 0.98
							local ahead = -one.frame:PointToObjectSpace(here.Position).Z
							if ahead < 0 and ahead > -40 then
								opened[index] = open
							elseif not open and ahead < -60 then
								shut += 1
							end
						end
						if shadow then
							local seen = 0
							for index, thing in shadow.data.shadows do
								if
									(thing:GetPivot().Position - shadow.data.wall.Position).Magnitude < 200
								then
									seen += 1
									shadows[index] = true
								end
							end
							many = math.max(many, seen)
						end
						if sock then
							local p = sock.data.wall:PointToObjectSpace(sock.data.sock:GetPivot().Position)
							local since = at - sock.t
							if since < -1 then
								hid += if p.Z < 0 then 0 else 1 -- behind its wall
								mild += if near(sock.data.mild, sock) then 1 else 0
							elseif since > -0.3 and since < 0.3 then
								came += if p.Z > 0 then 1 else 0
								-- Now the monster on its wall is a sock's shadow.
								mild += if near(sock.data.mild, sock)
										and not near(sock.data.shadows[3], sock)
									then 0
									else 1
							end
						end
						if pair then
							local top = t.Roblox.CFrame.new(0, 20 * 4.7, 0)
							local heads = {}
							for side, thing in pair.data.socks do
								heads[side] = (thing:GetPivot() * top).Position
							end
							local far = (heads[1] - heads[-1]).Magnitude
							apart, together = math.max(apart, far), math.min(together, far)
						end
					end
				end)
				if down then
					expect(said).toBe("MY PAIR!")
					expect(if apart > 200 then "apart" else apart).toBe("apart")
					expect(if together < 60 then "together" else together).toBe("together")
				else
					expect(said).toBe("WHO'S THERE? | ...HI?")
					for index = 1, 3 do
						expect(opened[index]).toBe(true)
					end
					expect(shut > 5).toBe(true) -- they were closed before
					expect(many).toBe(1)
					expect(#shadows).toBe(3)
					expect(hid).toBe(0)
					expect(mild).toBe(0)
					expect(if came > 5 then "came" else came).toBe("came")
				end
			end
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("has small socks that hide from whoever comes near and looks", function()
			local c, Stack = dressed(PLACE)
			c.world.workspace.CurrentCamera.CFrame = t.Roblox.CFrame.new(200, FLOOR + 200, 60)
			Stack:Show(PLACE - 0.7)
			run(c, 240)
			local sock = Stack._rows[PLACE].place.Data.socks[1]
			local spot = sock.nook.Position
			local function out(far: number, away: boolean): number
				local eye = spot + t.Roblox.Vector3.new(far, 10, 0)
				c.world.workspace.CurrentCamera.CFrame =
					c.globals.CFrame.lookAt(eye, if away then eye + (eye - spot) else spot)
				run(c, 150)
				return sock.out
			end
			expect(out(60, false)).toBe(0)
			local hidden = sock.thing:GetPivot().Position
			expect(out(60, true)).toBe(1)
			expect((sock.thing:GetPivot().Position - hidden).Magnitude > 10).toBe(true)
			expect(out(60, false)).toBe(0)
			expect(out(320, false)).toBe(1) -- from far away one sees it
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
