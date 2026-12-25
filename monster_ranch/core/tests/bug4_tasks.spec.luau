-- Faults of the clients of systems/tasks, work and hills that somebody else has found by reading (previews/reports/bugs_client_tasks.md,
-- 25 Dec; same numbers). Each case says what should be true, so it is red until the fault is mended; the ones called "control" are green
-- and show that the case itself is sound. They lie here because those systems are held by other sessions; whoever mends may move them.
-- CASES="1 5 11" in the environment: only these (all of them take minutes on a full PC).
local process = require("@lune/process")
local picked = process.env.CASES
return function(t)
	local describe, expect = t.describe, t.expect
	local function it(name: string, fn: () -> ())
		local n = string.match(name, "^%d+")
		if not picked or table.find(string.split(picked, " "), n) then
			local began = os.clock()
			t.it(name, fn)
			if picked then
				print(string.format("%s: %.0f s", name, os.clock() - began))
			end
		end
	end
	local Real = require("../../systems/tasks/tests/Real")
	local Vector2, Vector3, CFrame = t.Roblox.Vector2, t.Roblox.Vector3, t.Roblox.CFrame
	local FRAME = 1 / 20
	local Places = {}
	for _, place in t.Shared("Tasks", "Rules").places() do
		Places[place.id] = place
	end

	-- One phone for all tasks (a start costs more than a case): she rides a real monster, a friend plays on the server only.
	local made: any = nil
	local function phone(): any
		if made then
			return made
		end
		local h = t.TestKernel.new({ systems = Real.SERVER })
		local p, q = h:Join(), h:Join()
		Real.ready(h, p)
		Real.ready(h, q)
		local c = t.ClientHarness.new(h, p, { clients = Real.CLIENT, viewport = Vector2.new(568, 320) })
		c:Advance(1, FRAME)
		local r = Real.new(h, c, p, 8)
		local friend = Real.new(h, c, q, 8)
		function friend.Size(_, size)
			friend.Big:SetSize(q, friend.Mount:Lead(q), size)
		end
		function friend.Slide(_, key, size)
			friend.Big:SetSize(q, key, size)
		end
		made = { h = h, p = p, q = q, c = c, r = r, friend = friend }
		function made.state(id: string): any
			return h.kernel.State:GlobalRoot("Tasks").open[id]
		end
		-- As shelf.Show of the server does it.
		function made.show(id: string)
			h.kernel.State:DirtyGlobal({ "Tasks", "open", id })
		end
		-- Its feast and its rest are over: the server opens it anew, with another seed.
		function made.anew(id: string)
			local was = made.state(id).seed
			made.state(id).till = h.kernel.Clock.Unix() - 1000
			c:Advance(1, FRAME)
			expect(made.state(id).seed ~= was).toBe(true)
			expect(made.state(id).till).toBe(false)
		end
		return made
	end

	-- What the stage plays from now on: { name, pitch }
	local function listens(view: any): ({ any }, () -> ())
		local Sound, list = view.shelf.Stage.Sound, {}
		local real = Sound.Play
		Sound.Play = function(self, name, options)
			table.insert(
				list,
				{ name = name, at = options and options.at, pitch = options and options.pitch }
			)
			return real(self, name, options)
		end
		return list, function()
			Sound.Play = real
		end
	end

	-- A module of a client by itself.
	local function module(c: any, system: string, name: string): any
		local at = c.globals.game:GetService("Players").LocalPlayer.PlayerScripts.Systems[system]
		return c:require(at[name])
	end

	describe("Tasks on a phone", function()
		it("1 a find that comes to the server a little late is not lost for ever", function()
			local w = phone()
			local r, c = w.r, w.c
			r:Go(Places.street_look.x, Places.street_look.z)
			c:Advance(1.5, FRAME)
			r:Size(3)
			c:Advance(1.5, FRAME)
			r:Ask("street_look")
			c:Advance(1, FRAME)
			local view = r:View("street_look")
			expect(view.up).toBe(true)
			-- The first of them needs 0.4 seconds more than the others: the second comes 2.2 after it, and "Slow down a little".
			local Net, first = c.kernel.Net, true
			local real = Net.Request
			Net.Request = function(self, name, args)
				if first and string.find(name, "Act") then
					first = false
					c.globals.task.wait(0.4)
				end
				return real(self, name, args)
			end
			for n = 1, 3 do
				r:Run(function()
					view:_find(n)
				end)
			end
			c:Advance(20, FRAME)
			Net.Request = real
			local up, shown = view.up, view.found
			local this = c:Store("session.Tasks.now")
			c:Request("Tasks.Leave")
			c:Advance(1.5, FRAME)
			expect({ up = up, shown = shown, server = this and this.count or 3 }).toEqual({
				up = false,
				shown = 3,
				server = 3,
			})
		end)

		it("2 control: whoever sleeps on the road sleeps when one comes for the first time", function()
			local w = phone()
			w.r:Size(0)
			w.r:Go(Places.snore.x + 30, Places.snore.z)
			w.c:Advance(1.5, FRAME)
			expect(w.r:View("snore").thing.model:Doing()).toBe("sleep")
		end)

		it("2 and sleeps there the second time too", function()
			local w = phone()
			w.anew("snore")
			expect(w.r:View("snore").thing.model:Doing()).toBe("sleep")
		end)

		it("3 leaves one white hand behind at most, however often she comes by", function()
			local w = phone()
			local function hands(): number
				local n = 0
				for _, gui in w.c.globals.game:GetService("Players").LocalPlayer.PlayerGui:GetChildren() do
					n += if gui.Name == "TaskGhost" then 1 else 0
				end
				return n
			end
			for _ = 1, 4 do
				w.r:Go(Places.snore.x + 30, Places.snore.z)
				w.c:Advance(5, FRAME) -- it breathes in at least once: the hand shows how
				w.r:Go(-900, 900)
				w.c:Advance(1, FRAME)
				expect(w.r:View("snore")).toBeNil()
			end
			expect(hands() <= 1 and 1 or hands()).toBe(1)
		end)

		it("4 a friend who has lain as a bridge gets up on my screen, also when I was away", function()
			local w = phone()
			local r, c, friend = w.r, w.c, w.friend
			local place = Places.sheep_bridge
			r:Go(place.x + 60, place.z)
			friend:Go(place.x, place.z)
			friend:Size(2)
			c:Advance(1.5, FRAME)
			w.h:Invoke(w.q, "Tasks.Begin", { task = "sheep_bridge" })
			c:Advance(1, FRAME)
			local Mount = c.kernel:Get("Mount")
			local before = Mount:Body(w.q.UserId)
			expect(before:Doing()).toBe("lie")
			r:Go(place.x + 700, place.z)
			c:Advance(1, FRAME)
			expect(r:View("sheep_bridge")).toBeNil()
			w.h:Invoke(w.q, "Tasks.Leave")
			c:Advance(0.5, FRAME)
			r:Go(place.x + 60, place.z)
			c:Advance(2, FRAME)
			expect({ friend.Mount:Busy(w.q), w.state("sheep_bridge").now.by or nil }).toEqual({}) -- control: she is free again
			local body = Mount:Body(w.q.UserId)
			expect({ same = body == before, lies = body:Doing() == "lie" }).toEqual({
				same = body == before,
				lies = false,
			})
		end)

		it("5 the sack that somebody else has emptied calls nobody any more", function()
			local w = phone()
			local r, c, friend = w.r, w.c, w.friend
			local place = Places.runaway_sack
			r:Size(0)
			friend:Size(0)
			r:Go(place.x + 60, place.z + 100)
			friend:Go(place.x, place.z)
			c:Advance(1.5, FRAME)
			local view, seen = r:View("runaway_sack"), false
			for _ = 1, 500 do
				if friend:Follow("runaway_sack") then
					break
				end
				c:Advance(0.2, FRAME)
				seen = seen or view.unmark ~= nil
			end
			expect({ seen, w.state("runaway_sack").till ~= false }).toEqual({ true, true })
			c:Advance(1, FRAME)
			expect({ done = view.done, marked = view.unmark ~= nil }).toEqual({ done = true, marked = false })
		end)

		it("6 whoever comes later sees all who have been fetched out of the brook", function()
			local w = phone()
			local r, c, friend = w.r, w.c, w.friend
			local place = Places.third_stone
			r:Go(place.x + 900, place.z)
			c:Advance(1, FRAME)
			for _ = 1, 400 do
				if w.state("third_stone").now.saved >= 1 then
					break
				end
				friend:Follow("third_stone")
				c:Advance(0.2, FRAME)
			end
			local now = w.state("third_stone").now
			expect({ now.saved, r:View("third_stone") }).toEqual({ 1 })
			r:Go(place.x + 40, place.z)
			c:Advance(1, FRAME)
			expect(#r:View("third_stone").ashore).toBe(now.saved)
			friend:Go(-900, 900)
		end)

		it("7 a trail that is found and rests has no light in the sky", function()
			local w = phone()
			local r, c = w.r, w.c
			local place = Places.lost_prints
			r:Go(place.x + 140, place.z)
			c:Advance(2, FRAME)
			local view = r:View("lost_prints")
			expect(view.column.Transparency < 0.8).toBe(true) -- control: it calls while it is open
			w.state("lost_prints").till = w.h.kernel.Clock.Unix() + 9 -- as Solve does
			w.show("lost_prints")
			c:Advance(15, FRAME)
			expect({ view.done, view.column.Transparency > 0.95 }).toEqual({ true, true })
		end)

		it("8 a race she gives up is not a gate she has won", function()
			local w = phone()
			local r, c = w.r, w.c
			local id
			for key, place in Places do
				if place.kind == "race" and place.land == "toon" then
					id = id or key
				end
			end
			r:Go(Places[id].x, Places[id].z)
			c:Advance(1.5, FRAME)
			r:Ask(id)
			c:Advance(1, FRAME)
			local view = r:View(id)
			expect(view.gate).toBe(1)
			local list, over = listens(view)
			c:Request("Tasks.Leave")
			c:Advance(1, FRAME)
			over()
			expect(view.gate).toBeNil()
			local won = 0
			for _, one in list do
				won += if one.name == "pick" and math.abs((one.pitch or 0) - 1.02) < 1e-3 then 1 else 0
			end
			expect(won).toBe(0)
		end)

		it("9 the light round of the nest is still again when the next night begins", function()
			local w = phone()
			local r, c = w.r, w.c
			local place = Places.warm_basket
			r:Go(place.x + 12, place.z)
			c:Advance(1.5, FRAME)
			local view = r:View("warm_basket")
			local function moves(): number
				local least, most = math.huge, -math.huge
				for _ = 1, 20 do
					c:Advance(FRAME, FRAME)
					local up = view.nest:GetPivot().UpVector.X
					least, most = math.min(least, up), math.max(most, up)
				end
				return most - least
			end
			expect(moves() < 1e-4).toBe(true) -- control
			r:Run(function()
				view:Feast(0) -- what the shelf calls for everybody who is paid
			end)
			w.anew("warm_basket")
			c:Advance(1, FRAME)
			expect(moves() < 1e-4).toBe(true)
		end)

		it("10 one throw lands once, also when a friend steps on a mat meanwhile", function()
			local w = phone()
			local r, c = w.r, w.c
			local place = Places.drop_post
			local x, z = t.Shared("Tasks", "Fit").out(place, 0, t.Shared("Tasks", "Kinds.Parcel").PAD)
			r:Go(x, z)
			c:Advance(1.5, FRAME)
			local view = r:View("drop_post")
			local list, over = listens(view)
			w.h:Invoke(w.p, "Tasks.Act", { task = "drop_post", what = "jump" })
			for _ = 1, 60 do
				c:Advance(FRAME, FRAME)
				if view.thrown then
					break
				end
			end
			expect(view.thrown ~= nil).toBe(true)
			local function starts(): number
				local n = 0
				for _, one in list do
					local mine = one.at and (one.at - view:_pad()).Magnitude < 0.1
					n += if mine and (one.name == "bounce" or one.name == "thud") then 1 else 0
				end
				return n
			end
			local once = starts()
			w.show("drop_post") -- mate() of the server: a friend has stepped on a mat or off it
			c:Advance(0.5, FRAME)
			over()
			expect({ once, starts() }).toEqual({ 1, 1 })
		end)

		it("14 a double tap on the sign of a task is not told that it does not work", function()
			local w = phone()
			local r, c = w.r, w.c
			r:Go(Places.round_dog.x, Places.round_dog.z)
			c:Advance(1.5, FRAME)
			local UI, said = r:View("round_dog").shelf.ctx.UI, {}
			local real = UI.Toast
			UI.Toast = function(what, ...)
				table.insert(said, if type(what) == "table" then what.Text else what)
				return real(what, ...)
			end
			for _ = 1, 2 do -- what the button of the hud calls
				r:Run(function()
					c.globals.task.spawn(function()
						c.kernel:Get("Tasks"):Ask("round_dog")
					end)
				end)
				c:Advance(0.2, FRAME)
			end
			c:Advance(0.5, FRAME)
			UI.Toast = real
			local began = c:Store("session.Tasks.now")
			c:Request("Tasks.Leave")
			c:Advance(1, FRAME)
			expect({ began and began.task, said }).toEqual({ "round_dog", {} })
		end)
	end)

	describe("Hills and work, one function at a time", function()
		local own: any = nil
		local function alone(): any
			if not own then
				local h = t.TestKernel.new({
					systems = {
						"big",
						"bag",
						"land",
						"friends",
						"mount",
						"wild",
						"hold",
						"story",
						"home",
						"nests",
						"hills",
						"work",
					},
				})
				own = t.ClientHarness.new(h, h:Join(), {
					clients = { "big", "land", "friends", "mount", "hud", "home", "wild", "hills", "work" },
					viewport = Vector2.new(568, 320),
				})
			end
			return own
		end
		local function none() end

		it("11 the cord hears what the server answers", function()
			local c = alone()
			local Cord = module(c, "Hills", "Cord")
			local gongs, why = 0, nil
			local self = setmetatable({
				ctx = {
					Stage = {
						Buzz = none,
						Fx = { Burst = none },
						Sound = {
							Play = function(_, name)
								gongs += if name == "hill.gong" then 1 else 0
							end,
						},
					},
					-- As core/client/NetClient answers: whether it went well, and then what.
					Net = {
						Request = function()
							return true, { at = 500 }
						end,
					},
					Now = function()
						return 100
					end,
				},
				row = { land = "toon" },
				foot = Vector3.new(0, 0, 0),
				give = 1,
				up = 0,
				note = 4,
				free = true,
			}, Cord)
			c.world:Run(function()
				local ok, err = pcall(function()
					self:_holds(0.05, Vector3.new(0, 2, 0), 1, {})
				end)
				why = not ok and err or nil
			end)
			c:Advance(0.2, FRAME)
			c:ClearProblems()
			expect({ asks = self.asks, pulled = self.pulled, gongs = gongs, why = why }).toEqual({
				asks = false,
				pulled = 100,
				gongs = 1,
			})
		end)

		it("12 the weathers of Aunt Pancake come to rest again after they have flown", function()
			local c = alone()
			local Pancake = module(c, "Hills", "Pancake")
			local home = Vector3.new(10, 3, 0)
			local one = {
				i = 1,
				kind = "sun",
				home = home,
				at = home,
				yaw = 0,
				doing = "rest",
				since = -9,
				thing = { PivotTo = none },
			}
			local self = setmetatable(
				{ airs = { one }, open = 0, swap = math.huge, frame = CFrame.new(0, 0, 0) },
				Pancake
			)
			local hops, last = 0, nil
			for n = 0, 60 * 20 do
				self:_airs(n / 20, 1 / 20, Vector3.new(0, 0, 40))
				if last ~= "back" and one.doing == "back" then
					hops += 1
				end
				last = one.doing
			end
			expect(hops).toBe(1) -- home once, when the show is over
		end)

		it("13 the band falls in at once when the candles are lit", function()
			local c = alone()
			local Party = module(c, "Work", "Party")
			local drops = {}
			local self = setmetatable({
				band = 0,
				beat = -1,
				loud = false,
				yard = { pieces = {} },
				ctx = {
					Stage = {
						Beat = function()
							return 3
						end,
						Fx = { Burst = none },
						Band = {
							Drop = function(_, options)
								table.insert(drops, options.now)
							end,
							Energy = none,
						},
					},
				},
			}, Party)
			self:_beats(nil, Vector3.new(0, 0, 0), true)
			expect(drops).toEqual({ true })
		end)
	end)
end
