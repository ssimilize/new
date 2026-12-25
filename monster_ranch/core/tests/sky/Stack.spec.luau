-- The tower of worlds: from the ranch to the Moon and back, six times, without a hitch and without leaving anything behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local C, V = t.Roblox.CFrame.new, t.Roblox.Vector3.new
	local SLICE = 0.0015
	local LIMIT = 0.08 -- the share of slices that may take longer

	-- A client with nothing in it but the core. pack(...) = the world packs to add.
	local function client(packs: { any }?)
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { set = "sky" })
		local Stack = c.kernel.Core.World.Stack
		for _, pack in packs or {} do
			Stack:Add(pack)
		end
		return c, Stack, c.kernel.Core.World.Kit
	end
	-- A clock that only work moves: `cost` seconds for each thing that is put up or taken down.
	local function counting(Stack, Kit, cost: number)
		local now = 0
		Stack._clock = function()
			return now
		end
		local put, drop = Kit.Put, Kit.Drop
		Kit.Put = function(...)
			now += cost
			return put(...)
		end
		Kit.Drop = function(...)
			now += cost
			return drop(...)
		end
	end
	-- A pack of simple parts: `count` things in the body.
	local function pack(id: string, count: number, more: any?): any
		local out = {
			Id = id,
			Floor = function(place)
				for index = 1, 4 do
					place:Put("toon/lolly", place:At(0, index / 4, 200))
				end
			end,
			Build = function(place)
				for index = 1, count do
					place:Put("toon/lolly", place:At(index / count, index * 0.38, 130))
				end
			end,
		}
		for key, value in more or {} do
			out[key] = value
		end
		return out
	end
	local function way(c, top: number)
		local Sky = c:require(c.world.game:GetService("ReplicatedStorage").Content.Sky)
		return Sky.way({ from = V(222, 8, 0), to = V(214, 1, 6), top = top })
	end
	-- One flight, each(phase, t) after every frame.
	local function fly(c, Stack, top: number, dt: number, each: ((string, number) -> ())?)
		local path = way(c, top)
		local camera = c.world.workspace.CurrentCamera
		local function frame(cframe, z: number, time: number, phase: string)
			camera.CFrame = cframe * C(0, 6, 22)
			Stack:Show(z, time)
			c.world:Frame(dt)
			if each then
				each(phase, time)
			end
		end
		Stack:On(path)
		local time = 0
		while time < path.Climb do
			frame(path:Up(time), path:UpZ(time), time, "up")
			time += dt
		end
		path:Rocket(top)
		Stack:On(path, true)
		time = 0
		while time < path.Dive do
			frame(path:Down(time), path:DownZ(time), time, "down")
			time += dt
		end
		Stack:On(nil)
		Stack:Show(0)
		return path
	end
	local function settle(c, seconds: number)
		for _ = 1, seconds * 30 do
			c.world:Frame(1 / 30)
		end
	end

	describe("Stack", function()
		it("flies to the Moon and back six times and leaves nothing behind", function()
			-- With the server's kit, as in the game: what the client bakes itself costs it time in every frame.
			local h = t.TestKernel.new({ systems = { "things" } })
			local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, set = "sky" })
			local server = require("../lib/ServerKit")(c, h, math.huge)
			c:Boot()
			local Stack, Kit = c.kernel.Core.World.Stack, c.kernel.Core.World.Kit
			local meter = t.Quiet.Meter() -- its clock runs at the speed of the quiet PC; a look after every frame
			Stack._clock = meter.Clock
			Stack:Show(0)
			for _ = 1, 30 do -- both sides: the server answers only when its time goes on as well
				c:Advance(5, 1 / 30)
				if server.Kit.Folder:GetAttribute("Done") then
					break
				end
			end
			expect(server.Given > 300).toBe(true)
			expect(server.Kit.Folder:GetAttribute("Done")).toBe(true)
			local most, bodies, worst = 0, 0, 0
			local after = {}
			local quietest = 1 -- share of the slices that took too long, in the best of the rounds
			for round = 1, 6 do
				local frames = 0
				local slices, over = Stack.Stats.slices, Stack.Stats.over
				meter:Clear()
				fly(c, Stack, 8.6, 1 / 20, function()
					frames += 1
					h.adapters.advance(1 / 20)
					local parts, full = Stack:Count()
					most, bodies = math.max(most, parts), math.max(bodies, full)
					meter:Look()
				end)
				settle(c, 2)
				after[round] = #c.world.workspace:GetDescendants()
				worst = math.max(worst, Stack.Stats.worst)
				-- What other programs held up is taken off: as often as it happened to the looks.
				local share = (Stack.Stats.over - over) / (Stack.Stats.slices - slices)
				quietest = math.min(quietest, meter:Own(share))
			end
			local stats = Stack.Stats
			print(
				string.format(
					"      Stack: %d slices, longest %.2f ms, %d of them over %.1f ms; at most %d parts, %d places in full; %d instances after each round",
					stats.slices,
					worst * 1000,
					stats.over,
					SLICE * 1000,
					most,
					bodies,
					after[6]
				)
			)
			expect(bodies).toBe(2)
			for round = 2, 6 do
				expect(after[round]).toBe(after[1])
			end
			-- Real time on a shared PC jumps now and then, but not in every round; the counted clock below is the exact proof.
			expect(quietest < LIMIT).toBe(true)
			expect(Kit.Memory:Report().breaches).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it("never works longer than its slice, whatever a thing costs", function()
			for _, cost in { 0.0001, 0.0004, 0.0007 } do
				local c, Stack, Kit = client({ pack("toon", 200), pack("jelly", 200) })
				counting(Stack, Kit, cost)
				Stack:Show(0)
				settle(c, 2)
				fly(c, Stack, 3.5, 1 / 30)
				settle(c, 2)
				expect(Stack.Stats.worst <= SLICE + 1e-9).toBe(true)
				expect(Stack.Stats.slices > 100).toBe(true)
			end
		end)

		it("has the next floor ready two seconds before it breaks, at every crossing", function()
			local c, Stack, Kit = client({ pack("toon", 250), pack("jelly", 250), pack("clay", 250) })
			counting(Stack, Kit, 0.0004)
			Stack:Show(0)
			settle(c, 4)
			local path = way(c, 6.5)
			local late = {}
			fly(c, Stack, 6.5, 1 / 30, function(phase, time)
				for place = 2, 7 do
					local at = if phase == "up" then path:Crossing(place) else nil
					if at and at - time < 2 and at - time > 1.96 then
						local row = Stack._rows[place]
						if not (row and row.layers.floor and row.layers.floor.state == "full") then
							table.insert(late, place)
						end
					end
				end
			end)
			expect(late).toEqual({})
		end)

		it("skips what a fast flight cannot see and shows its silhouette", function()
			local built = {}
			local packs = {}
			for index, id in { "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" } do
				packs[index] = pack(id, 100)
				local build = packs[index].Build
				packs[index].Build = function(place)
					built[place.Place] = (built[place.Place] or 0) + 1
					build(place)
				end
			end
			local c, Stack, Kit = client(packs)
			counting(Stack, Kit, 0.0004)
			Stack:Show(0)
			settle(c, 4)
			table.clear(built)
			local empty = 0
			-- Fourteen: four seconds of warp through ten places, then four worlds of the Deep Sky.
			fly(c, Stack, 13.5, 1 / 30, function()
				local here = Stack._rows[Stack._place]
				if not here or next(here.layers) == nil then
					empty += 1
				end
			end)
			local count = 0
			for _ in built do
				count += 1
			end
			expect(built[14]).toBe(1)
			expect(count < 14).toBe(true)
			expect(empty <= 2).toBe(true)
		end)

		it("turns the colours of a world in the Deep Sky, and tells the items", function()
			local seen
			local c, Stack = client({
				pack("toon", 3, {
					Items = { star = "toon/star" },
					Build = function(place)
						seen = place
						place:Put("toon/lolly", place:At(0.5, 0, 130))
					end,
				}),
			})
			Stack:Show(9.5)
			settle(c, 1)
			expect(seen.Place).toBe(10)
			expect(seen.Zone).toBe(1)
			expect(seen.Tint ~= nil).toBe(true)
			expect(Stack:Items(10).star).toBe("toon/star")
			expect(Stack:Items(10).colour).toBe(seen.Tint)
			expect(Stack:Items(1).colour == nil).toBe(true)
			expect(Stack:Items(2).star).toBe("toon/star") -- a world without a pack borrows
			expect(Stack:Ready(10)).toBe(true)
			expect(Stack:Ready(5)).toBe(false)
		end)

		it("fills up a pack that is still being made with the plain world", function()
			local c, Stack = client()
			Stack:Add({ Id = "fluff", Items = { star = "toon/star" } })
			Stack:Preload(8)
			Stack:Show(7.5)
			settle(c, 1)
			expect(Stack:Ready(8)).toBe(true)
			-- Every world has its own tower by now, so of the plain one only the islands are left.
			expect(#Stack._rows[8].layers.body.things > 0).toBe(true)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("puts moments on the way, tells them the time, and takes them along", function()
			local log = {}
			local c, Stack = client({
				pack("toon", 3, {
					Moments = {
						{
							name = "geese",
							at = 0.5,
							build = function(place, _, at)
								log.thing = place:Put("toon/sheep", at.cframe)
								log.at = at
							end,
							step = function(_, _, since)
								log.first = log.first or since
								log.last = since
							end,
						},
						{
							name = "never this low",
							at = 0.9,
							build = function()
								log.high = true
							end,
						},
					},
				}),
			})
			Stack:Show(0)
			settle(c, 1)
			local path = way(c, 0.7)
			Stack:On(path)
			for time = 0, path.Climb, 1 / 30 do
				Stack:Show(path:UpZ(time), time)
				c.world:Frame(1 / 30)
			end
			expect(math.abs(path:UpZ(log.at.t) - 0.5) < 0.001).toBe(true)
			expect(log.first < 0 and log.last > 0).toBe(true)
			expect(log.high == nil).toBe(true)
			expect(log.thing.Parent ~= nil).toBe(true)
			Stack:On(nil)
			expect(log.thing.Parent == nil).toBe(true)
		end)

		it("keeps the room a moment asked for, though the body is built after it", function()
			local built, spot = {}, nil
			local c, Stack = client({
				pack("toon", 0, {
					Build = function(place)
						table.insert(built, "body")
						place:Put("toon/lolly", C(spot + V(10, 0, 0)))
						place:Put("toon/lolly", C(spot + V(20, 0, 0)), { stay = true })
						place:Put("toon/lolly", C(spot + V(80, 0, 0)))
					end,
					Moments = {
						{
							name = "guest",
							at = 0.5,
							build = function(place, _, at)
								table.insert(built, "moment")
								spot = at.cframe.Position
								place:Clear(spot, 50)
							end,
						},
					},
				}),
			})
			Stack:On(way(c, 1.9))
			Stack:Show(0.05, 0)
			for _ = 1, 120 do
				c.world:Frame(1 / 60)
			end
			expect(table.concat(built, " ")).toBe("moment body")
			local far = {}
			for _, record in Stack._rows[1].layers.body.things do
				table.insert(far, math.round((record.instance:GetPivot().Position - spot).Magnitude))
			end
			table.sort(far)
			expect(table.concat(far, " ")).toBe("20 80")
			expect(#c:Problems()).toBe(0)
		end)

		it("survives a pack with a mistake: one warning, and the others stand", function()
			local c, Stack = client({
				pack("toon", 3, {
					Build = function(place)
						place:Put("toon/lolly", place:At(0.5, 0, 130))
						error("the baker forgot the salt")
					end,
					Step = function()
						error("again and again")
					end,
				}),
			})
			Stack:Show(0.5)
			settle(c, 1)
			local problems = c:Problems()
			expect(#problems).toBe(2)
			expect(string.find(problems[1], "salt", 1, true) ~= nil).toBe(true)
			expect(Stack:Ready(1)).toBe(true)
			c:ClearProblems()
			Stack:Clear()
			settle(c, 1)
			expect(c.world.workspace:FindFirstChild("Stack") == nil).toBe(true)
		end)

		it("lets what stands on the grass hop when a giant lands, also what moves by itself", function()
			local still, alive
			local c, Stack = client({
				pack("toon", 0, {
					Build = function(place)
						still = place:Put("toon/lolly", C(20, 0, 0), { hop = true })
						alive = place:Put(
							"toon/lolly",
							C(30, 0, 0),
							{ hop = true, live = { sway = 3, period = 4 } }
						)
						place:Put("toon/lolly", C(25, 0, 0))
					end,
				}),
			})
			c.world.workspace.CurrentCamera.CFrame = C(25, 4, 30)
			Stack:Show(0.1)
			settle(c, 0.5)
			-- What World.Life moves are the parts, not the pivot.
			local function high(thing): number
				local part = if thing:IsA("BasePart")
					then thing
					else thing:FindFirstChildWhichIsA("BasePart", true)
				return part.Position.Y
			end
			local low, top = { high(still), high(alive) }, { 0, 0 }
			c.kernel.Core.Stage.Moment("land.giant", V(0, 0, 0), {})
			for _ = 1, 60 do
				c:Advance(1 / 60, 1 / 60)
				top[1] = math.max(top[1], high(still) - low[1])
				top[2] = math.max(top[2], high(alive) - low[2])
			end
			expect(top[1] > 0.5 and top[2] > 0.5).toBe(true)
			settle(c, 2)
			expect((still:GetPivot().Position - V(20, 0, 0)).Magnitude < 0.01).toBe(true)
			expect(math.abs(high(alive) - low[2]) < 0.3).toBe(true)
			local Ground = c.kernel.Core.Stage.Ground
			expect(next(Ground._things) ~= nil).toBe(true)
			Stack:Clear()
			expect(next(Ground._things) == nil).toBe(true)
		end)

		it("wakes a body at the place it was carried to, though nobody saw it move", function()
			local first, home
			local c, Stack = client({
				pack("toon", 0, {
					Build = function(place)
						home = place
						first = place:Put("toon/lolly", C(0, 0, 0), { live = { bob = 1, period = 4 } })
						local life = place:Moves(first)
						place:Watch(first, { near = 50, life = life })
					end,
				}),
			})
			c.world.workspace.CurrentCamera.CFrame = C(6000, 4, 0) -- far away: it rests
			Stack:Show(0.1)
			settle(c, 0.5)
			home:Carry(first, C(80, 0, 0))
			local second = home:Swap(first, "toon/sheep")
			expect(second.Name).toBe("toon/sheep")
			expect((second:GetPivot().Position - V(80, 0, 0)).Magnitude < 0.01).toBe(true)
			-- Who watches the flyer turns where it lives now, not where it was put.
			settle(c, 0.5)
			expect((home:Moves(second):Home().Position - V(80, 0, 0)).Magnitude < 0.01).toBe(true)
			-- And whoever only knows the first body still finds it.
			home:Carry(first, C(0, 0, 90))
			expect((home:Swap(first, "toon/lolly"):GetPivot().Position - V(0, 0, 90)).Magnitude < 0.01).toBe(
				true
			)
		end)

		it("lets inhabitants turn to the flyer and jump when they notice", function()
			local thing, noticed
			local c, Stack = client({
				pack("toon", 1, {
					Build = function(place)
						thing = place:Put("toon/sheep", C(0, 100, 0))
						place:Watch(thing, {
							near = 50,
							hop = 3,
							seen = function(on)
								noticed = on
							end,
						})
					end,
				}),
			})
			c.world.workspace.CurrentCamera.CFrame = C(300, 100, 0)
			Stack:Show(0.1)
			settle(c, 0.5)
			expect(noticed == nil).toBe(true)
			c.world.workspace.CurrentCamera.CFrame = C(30, 100, 16) -- the flyer is 16 studs before it
			settle(c, 0.2)
			expect(noticed).toBe(true)
			expect(thing:GetPivot().Position.Y > 101).toBe(true)
			settle(c, 2)
			expect(thing:GetPivot():VectorToWorldSpace(V(0, 0, 1)).X > 0.99).toBe(true)
			expect(math.abs(thing:GetPivot().Position.Y - 100) < 0.01).toBe(true)
		end)
	end)
end
