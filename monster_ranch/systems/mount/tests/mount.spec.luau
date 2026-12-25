-- Where everybody is, who may move him, and that nobody is ever left in somebody's hands.
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Mount", "Config")

	-- pool: so many lights for everybody. Everybody rides Big Mama, who can be all four sizes.
	local function game(pool: number?): (any, any)
		local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
		if pool then
			local Big = h:System("Big")
			function Big:Pool()
				return pool
			end
		end
		return h, h:System("Mount")
	end
	-- What went wrong on the server belongs into the message, or one looks for it a second time.
	local function call(h, p, action: string, args: any)
		local answer = h:Invoke(p, action, args)
		if not answer.ok then
			error(action .. ": " .. tostring(answer.err) .. " | " .. table.concat(t.warnings, " | "), 2)
		end
		return answer.data
	end
	local function walk(h, p, x: number, z: number, on: string?, y: number?)
		return call(h, p, "Mount.Walk", { x = x, y = y or 0, z = z, r = 0, on = on })
	end
	local function size(h, p, wanted: number)
		return call(h, p, "Big.Size", { key = h:System("Mount"):Lead(p), size = wanted })
	end

	describe("Mount", function()
		it("knows where everybody is and does not believe seven-league boots", function()
			local h, Mount = game()
			local p = h:Join()
			local start = Mount:Where(p)
			expect(start.x).toBe(Config.START[1])
			expect(start.land).toBe("toon")
			local x, z = start.x, start.z
			for _ = 1, 20 do -- a kitten at full speed
				h:Advance(0.2)
				x += 4
				walk(h, p, x, z)
			end
			expect(Mount:Where(p).x).toBe(x)
			expect(Mount:Near(p, x + 10, z, 9)).toBe(true) -- half her body counts
			expect(Mount:Near(p, x + 10, z, 8)).toBe(false)
			expect(#Mount:Within(x, z, 5)).toBe(1)
			h:Advance(0.2)
			walk(h, p, x + 900, z)
			expect(Mount:Where(p).x).toBe(x)
			expect(h:LastEvent(p, "Mount.Put").payload.why).toBe("step")
			-- a cheat that goes on from where it was put back: every no costs it, none is a gift
			local from = Mount:Where(p).x
			for _ = 1, 50 do
				h:Advance(0.2)
				walk(h, p, Mount:Where(p).x + 55, z)
			end
			expect(Mount:Where(p).x - from < 20 * 1.3 * Config.HASTE * 10 + 80).toBe(true)
			-- the laziest cheat: ten times as fast in small steps. It gains half as much again at most.
			x = Mount:Where(p).x
			for i = 1, 50 do
				h:Advance(0.2)
				walk(h, p, x + i * 40, z)
			end
			expect(Mount:Where(p).x - x < 20 * Config.HASTE * 10 + 80).toBe(true)
			expect(h:Reject(p, "Mount.Walk", { x = 0 / 0, y = 0, z = 0, r = 0 })).toBe("BadRequest")
		end)

		it("Take and Give: one at a time, and nobody is left behind in a hand", function()
			local h, Mount = game()
			local p = h:Join()
			local freed = {}
			h.kernel.Bus:Subscribe("Mount.Freed", function(_, what)
				table.insert(freed, what.why)
			end)
			expect(Mount:Take(p, "ring")).toBe(true)
			expect(Mount:Take(p, "ring")).toBe(true)
			expect(Mount:Take(p, "leap")).toBe(false)
			expect(Mount:Busy(p)).toBe("ring")
			expect(h:Client(p).session.Mount.busy).toBe("ring")
			local x = Mount:Where(p).x
			h:Advance(1)
			walk(h, p, x + 5, 60)
			expect(Mount:Where(p).x).toBe(x) -- she stands still while somebody has her
			Mount:Give(p, "leap") -- not his to give
			expect(Mount:Busy(p)).toBe("ring")
			Mount:Give(p, "ring")
			expect(Mount:Busy(p)).toBe(nil)
			expect(freed).toEqual({ "ring" })
			table.clear(freed)
			-- a dream only keeps the others away: she rides herself, far outside, and has not left her land
			expect(Mount:Take(p, "dream")).toBe(true)
			Mount:Put(p, 8000, 60, 0, "dream")
			h:Advance(0.5)
			walk(h, p, 8005, 0)
			expect(Mount:Where(p).x).toBe(8005)
			expect(Mount:Where(p).land).toBe("toon")
			Mount:Give(p, "dream")
			Mount:Take(p, "ring") -- the fight begins, and she closes the game in the middle
			p = h:Rejoin(p, 5)
			expect(Mount:Busy(p)).toBe(nil)
			expect(h:Client(p).session.Mount.busy).toBe(false)
			expect(Mount:Take(p, "dream")).toBe(true)
			h:Leave(p)
			expect(Mount:Take(p, "dream")).toBe(false)
			Mount:Give(p, "dream") -- the others tidy up late: nothing breaks
			expect(Mount:Busy(p)).toBe(nil)
			expect(Mount:Where(p)).toBe(nil)
			expect(t.warnings).toEqual({})
		end)

		it("puts her somewhere at once and tells her client, also one that is still starting", function()
			local h, Mount = game()
			local p = h:Join()
			local land = h:System("Land"):At(700, 10)
			Mount:Put(p, 700, 3, 10, "leap", 1)
			expect(Mount:Where(p).land).toBe(land)
			local event = h:LastEvent(p, "Mount.Put").payload
			expect({ event.x, event.y, event.z, event.why, event.r }).toEqual({ 700, 3, 10, "leap", 1 })
			expect(h:Client(p).session.Mount.put.n).toBe(event.n)
			h:Advance(0.2)
			walk(h, p, 705, 10)
			expect(Mount:Where(p).x).toBe(705)
		end)

		it("knows who has just come and has not moved yet", function()
			local h, Mount = game()
			local p = h:Join()
			expect(Mount:Fresh(p)).toBe(true)
			local at = Mount:Where(p)
			h:Advance(1)
			walk(h, p, at.x + 9, at.z)
			expect(Mount:Fresh(p)).toBe(false)
			Mount:Put(p, at.x, at.y, at.z, "gate")
			expect(Mount:Fresh(p)).toBe(false)
		end)

		it("nobody changes what somebody else stands on, or what is far away", function()
			local h, Mount = game()
			local a, b = h:Join(), h:Join()
			h:System("Big"):RegisterKind("x", {
				Look = function(key)
					return {
						natural = 1,
						cap = 3,
						owner = false,
						may = true,
						x = if key == "x_far" then 400 else 0,
						z = 60,
					}
				end,
			})
			h:Advance(1)
			expect(h:Reject(a, "Big.Size", { key = "x_far", size = 0 })).toBe("Not just now.")
			walk(h, b, 2, 62, "x_1") -- she says so, but she stands on the ground: beside it, or under it
			expect(Mount:Where(b).on).toBe(nil)
			h:Advance(1)
			walk(h, b, 10, 66, "x_1", 8) -- as high as it is, but beside it
			expect(Mount:Where(b).on).toBe(nil)
			h:Advance(1)
			walk(h, b, 2, 62, "x_1", 8)
			expect(Mount:Where(b).on).toBe("x_1")
			expect(h:Reject(a, "Big.Size", { key = "x_1", size = 0 })).toBe("Not just now.")
			call(h, b, "Big.Size", { key = "x_1", size = 0 }) -- she herself may: it flings her
			h:Advance(1)
			walk(h, b, 2, 62)
			call(h, b, "Big.Size", { key = "x_1", size = 1 })
			h:Advance(1)
			call(h, a, "Big.Size", { key = "x_1", size = 0 })
			expect(t.warnings).toEqual({})
		end)

		it("a friend climbs up behind a house, rides along, and is on her feet when it ends", function()
			local h, Mount = game(8)
			local Big = h:System("Big")
			local a, b, c, d = h:Join(), h:Join(), h:Join(), h:Join()
			expect(h:Reject(b, "Mount.Climb", { user = a.UserId })).toBe("Your friend is too small for that.")
			size(h, a, 2)
			size(h, b, 1)
			h:Advance(1)
			call(h, b, "Mount.Climb", { user = a.UserId })
			expect(Big:Size(Mount:Lead(b))).toBe(0)
			expect(h:Client(c).global.Mount.riders["u" .. b.UserId].behind).toBe(a.UserId)
			call(h, c, "Mount.Climb", { user = a.UserId })
			expect(h:Reject(d, "Mount.Climb", { user = a.UserId })).toBe("There is no room left up there.")
			h:Advance(1)
			walk(h, a, 30, 60)
			expect(Mount:Where(b).x).toBe(30)
			call(h, c, "Mount.Off")
			expect(Mount:Behind(c)).toBe(nil)
			expect(math.abs(Mount:Where(c).x - 30) < 30).toBe(true)
			size(h, a, 1) -- a horse carries nobody
			expect(Mount:Behind(b)).toBe(nil)
			h:Advance(1)
			size(h, a, 2)
			call(h, b, "Mount.Climb", { user = a.UserId })
			h:Leave(a)
			expect(Mount:Behind(b)).toBe(nil)
			expect(Mount:Where(b) ~= nil).toBe(true)
			expect(t.warnings).toEqual({})
		end)

		it("he is asked first, once: one tap, and from then on the friend only jumps up", function()
			local h, Mount = game(8)
			local asked, may = {}, true
			local other = h.kernel._systemApi
			local Folk = {
				Asking = function()
					return "all"
				end,
				MayAsk = function()
					return may, if may then nil else "You have just asked. Wait a little."
				end,
				Ask = function(_, from, to, kind)
					table.insert(asked, { from.UserId, to.UserId, kind })
				end,
				Said = function(_, from, to, yes)
					table.insert(asked, { from.UserId, to.UserId, yes })
				end,
			}
			function h.kernel:_systemApi(name)
				return if name == "Folk" then Folk else other(self, name)
			end
			local a, b = h:Join(), h:Join()
			size(h, a, 2)
			h:Advance(1)
			expect(call(h, b, "Mount.Climb", { user = a.UserId }).asked).toBe(true)
			expect(Mount:Behind(b)).toBe(nil)
			expect(asked).toEqual({ { b.UserId, a.UserId, "ride" } })
			may = false
			h:Advance(1)
			expect(h:Reject(b, "Mount.Climb", { user = a.UserId })).toBe(
				"You have just asked. Wait a little."
			)
			expect(call(h, a, "Mount.Lift", { user = b.UserId }).up).toBe(true)
			expect(asked[2]).toEqual({ b.UserId, a.UserId, true })
			expect(Mount:Behind(b)).toBe(a)
			call(h, b, "Mount.Off")
			h:Advance(1)
			expect(call(h, b, "Mount.Climb", { user = a.UserId }).asked).toBe(nil)
			expect(Mount:Behind(b)).toBe(a)
			-- friends on Roblox need no question at all, not even on the first day
			local c = h:Join()
			h.adapters.friends[c.UserId] = { [a.UserId] = true }
			h.adapters.friends[a.UserId] = { [c.UserId] = true }
			h:Leave(c)
			c = h:Join(c.UserId)
			h:Advance(1)
			expect(Mount:Friendly(a, c)).toBe(true)
			expect(Mount:Friendly(a, b)).toBe(false)
			expect(call(h, c, "Mount.Climb", { user = a.UserId }).asked).toBe(nil)
			expect(Mount:Behind(c)).toBe(a)
			expect(t.warnings).toEqual({})
		end)

		it("friends begin together: a house takes five more to be a hill, and each has three", function()
			local h, Mount = game()
			local a, b = h:Join(), h:Join()
			local Big, Land = h:System("Big"), h:System("Land")
			for _, p in { a, b } do
				Big:Grant(p, "friend")
			end
			h:Advance(1)
			local house
			for _, one in Land:All("toon") do
				if
					one.natural == 2
					and not (one.on or one.live or one.lost)
					and one.x ^ 2 + one.z ^ 2 > 200 ^ 2
				then
					house = one
					break
				end
			end
			local far = 14 + house.wide / 2
			local function to(p, side: number)
				local x, z = house.x + side * 8, house.z + far
				Mount:Put(p, x, Land:Height(x, z), z, "spec", 0)
			end
			to(a, -1)
			h:Advance(1)
			local wish = { key = house.key, size = 3 }
			expect(h:Reject(a, "Big.Size", wish)).toBe("You need more lights for that.") -- alone
			to(b, 1)
			h:Advance(1)
			expect(h:Reject(a, "Big.Size", wish)).toBe("You need more lights for that.") -- a stranger
			h.adapters.friends[a.UserId] = { [b.UserId] = true }
			h.adapters.friends[b.UserId] = { [a.UserId] = true }
			local id = b.UserId
			h:Leave(b)
			b = h:Join(id)
			to(b, 1)
			h:Advance(1)
			call(h, a, "Big.Size", wish)
			expect(Big:Size(house.key)).toBe(2)
			expect(h:Client(b).global.Big.fills[house.key].want).toBe(3)
			call(h, b, "Big.Size", wish)
			expect(Big:Size(house.key)).toBe(3)
			expect(t.warnings).toEqual({})
		end)

		it("another one goes in front and takes the size over", function()
			local h, Mount = game()
			local Big, Friends = h:System("Big"), h:System("Friends")
			local p = h:Join()
			local other = Friends:Join(p, { line = "budling", stuff = "moon", way = "giveBack", start = 3 })
			size(h, p, 1)
			local first = Mount:Lead(p)
			expect(Mount:Stuff(p)).toBe("ink")
			call(h, p, "Friends.Team", { ids = { other, "m1" } })
			expect(Mount:Lead(p)).toBe(Friends:Key(p, other))
			expect(Big:Size(first)).toBe(0)
			expect(Big:Size(Mount:Lead(p))).toBe(1)
			expect(Mount:Stuff(p)).toBe("moon")
			expect(t.warnings).toEqual({})
		end)

		it(
			"a cord that snaps throws a kitten far: believed when somebody said so, and only so long",
			function()
				local h, Mount = game()
				local p = h:Join()
				local function flies(seconds: number): boolean
					local x = Mount:Where(p).x
					local to = x
					for _ = 1, seconds * 5 do
						h:Advance(0.2)
						to += 145 * 0.2 * (if x > 0 then -1 else 1)
						walk(h, p, to, 60)
					end
					return math.abs(Mount:Where(p).x - to) < 1
				end
				h:Advance(2)
				expect(flies(2)).toBe(false)
				h:Advance(3)
				Mount:Lend(p, { studs = 145 }, 3)
				expect(flies(2)).toBe(true)
				h:Advance(9)
				expect(flies(2)).toBe(false)
				h:Advance(3)
				Mount:Lend(p, { act = "glide", studs = { 150, 52, 42, 40 }, fall = { 45, 30, 20, 14 } }, 3)
				expect(flies(1)).toBe(true)
				expect(t.warnings).toEqual({})
			end
		)

		it("a bath of something nobody can be made of does no harm", function()
			local h, Mount = game()
			local p = h:Join()
			local Land = h:System("Land")
			local spots = Land.Spots
			function Land:Spots(land, kind)
				return if kind == "bath"
					then { { id = "press", x = 0, z = 60, r = 14 } }
					else spots(Land, land, kind)
			end
			h:Advance(1.5)
			expect(Mount:Stuff(p)).toBe("ink")
			expect(t.warnings).toEqual({})
		end)

		it("believes what each stuff can do, and no more", function()
			local h, Mount = game()
			local p = h:Join()
			local Friends = h:System("Friends")
			for _, stuff in t.Content("Stuffs").List do
				local id =
					Friends:Join(p, { line = "budling", stuff = stuff.id, way = "giveBack", start = 0 })
				h:Advance(2)
				call(h, p, "Friends.Team", { ids = { id, "m1" } })
				expect(Mount:Stuff(p)).toBe(stuff.id)
				local start = Mount:Where(p)
				-- a kitten: 20 studs a second, a sail 70; four seconds of it
				local pace = if stuff.id == "foil" then 70 else 20
				local x = start.x
				for _ = 1, 20 do
					h:Advance(0.2)
					x += pace * 0.2 * (if start.x > 0 then -1 else 1)
					walk(h, p, x, start.z)
				end
				expect({ stuff.id, math.abs(Mount:Where(p).x - x) < 1 }).toEqual({ stuff.id, true })
			end
			expect(t.warnings).toEqual({})
		end)
	end)

	it("the client: my body is there, runs under my thumb and changes in the same frame", function()
		local h, Mount = game()
		local p = h:Join()
		local c = t.ClientHarness.new(h, p)
		c:Advance(1)
		local mine = c.kernel:Get("Mount")
		expect(mine:Lead()).toBe(Mount:Lead(p))
		expect(mine:Body() ~= nil).toBe(true)
		local human = c.character:FindFirstChildOfClass("Humanoid")
		local from = mine:Place().Position
		RobloxMock.rawSet(human, "MoveDirection", t.Roblox.Vector3.new(1, 0, 0))
		c:Advance(1)
		expect(mine:Place().Position.X - from.X > 12).toBe(true)
		-- straight back: she skids and is off the other way, on the same line
		local before = mine:Place().Position
		RobloxMock.rawSet(human, "MoveDirection", t.Roblox.Vector3.new(-1, 0, 0))
		c:Advance(1)
		expect(before.X - mine:Place().Position.X > 8).toBe(true)
		expect(math.abs(before.Z - mine:Place().Position.Z) < 1).toBe(true)
		RobloxMock.rawSet(human, "MoveDirection", t.Roblox.Vector3.zero)
		c:Advance(1)
		expect(math.abs(Mount:Where(p).x - mine:Place().Position.X) < 1).toBe(true)
		c.world:Run(function()
			c.kernel:Get("Big"):Tap(1)
		end)
		expect(mine:Size()).toBe(1)
		c:Advance(1)
		expect(mine:Size()).toBe(1)
		expect(mine:Body().form).toBe(2)
		expect(math.abs(mine:Body().height - 8) < 0.5).toBe(true)
		-- a house is too dear: it is a house for a moment and then a horse again
		c.world:Run(function()
			c.kernel:Get("Big"):Tap(2)
		end)
		c:Advance(1)
		expect(mine:Size()).toBe(1)
		expect(c:Problems()).toEqual({})
	end)

	it("the client: from a hill to a kitten and back she is never smaller than nothing", function()
		local h = game(12)
		local p = h:Join()
		local c = t.ClientHarness.new(h, p)
		c:Advance(1)
		local mine, Big = c.kernel:Get("Mount"), c.kernel:Get("Big")
		local Rules = t.Content("Big")
		for _, size in { 3, 0, 2, 0, 3, 1, 0, 3, 2, 1 } do
			c.world:Run(function()
				Big:Tap(size)
			end)
			expect(mine:Size()).toBe(size)
			local least, most = math.huge, 0
			local from = mine:Body().height
			for _ = 1, 45 do
				c:Advance(1 / 60)
				local tall = mine:Body().height
				least, most = math.min(least, tall), math.max(most, tall)
			end
			local studs = Rules.SIZES[size + 1].studs
			-- it swings past the goal, one sees that, but by a share and not by studs
			expect(least > math.min(studs, from) * 0.8).toBe(true)
			expect(most < math.max(studs, from) * 1.25).toBe(true)
			expect(math.abs(mine:Body().height / studs - 1) < 0.03).toBe(true)
			c:Advance(1.3)
		end
		expect(c:Problems()).toEqual({})
	end)

	it(
		"the client: a cap grows with its mushroom and throws who stands on it; what is gone leaves no wall",
		function()
			local h, Mount = game(12)
			local p, friend = h:Join(), h:Join()
			local c = t.ClientHarness.new(h, p)
			local function pass(seconds: number)
				c:Advance(0.1) -- what the server says arrives at the end of a call
				c:Advance(seconds, 1 / 30)
			end
			pass(1)
			local mine, Big, Rules = c.kernel:Get("Mount"), h:System("Big"), t.Content("Big")
			local row
			for _, one in t.Shared("Land", "Things").of("toon") do
				if
					one.recipe == "toon/decor_bouncer"
					and one.parts
					and one.key
					and (one.x + 326) ^ 2 + (one.z + 263) ^ 2 < 400
				then
					row = one
				end
			end
			local function cap(): any
				local found
				mine:Solids():Near(row.x, row.z, 6, function(thing)
					if thing.tag and thing.tag.on and thing.tag.on.key == row.key then
						found = thing
					end
				end)
				return found
			end
			local tall = cap().tall
			c.world:Run(function()
				Big:SetSize(p, row.key, 0)
			end)
			pass(1)
			local small = cap()
			local share = small.tall / tall * Rules.SIZES[row.natural + 1].studs / 2
			if math.abs(share - 1) > 0.05 then
				error(
					string.format(
						"a kitten's cap is %.2f of what it should be: %.2f high, before %.2f",
						share,
						small.tall,
						tall
					)
				)
			end
			c.world:Run(function()
				Big:SetSize(p, row.key, row.natural) -- a small one she only walks over
			end)
			pass(1)
			small = cap()
			Mount:Put(p, row.x, small.y + small.tall + 3, row.z, "lab", 0)
			pass(1.5)
			local before = mine:Place().Position.Y
			expect(math.abs(before - small.y - small.tall) < 0.6).toBe(true)
			-- the server knows what she stands on: nobody else may pull it away
			Mount:Put(friend, row.x + 8, 5, row.z, "lab", 0)
			h:Advance(1)
			expect(h:Reject(friend, "Big.Size", { key = row.key, size = 0 })).toBe("Not just now.")
			c.world:Run(function()
				Big:SetSize(p, row.key, 2)
			end)
			pass(0.5)
			local up = mine:Place().Position.Y - before
			if up < 11 then
				error(
					string.format(
						"%.1f studs up, the cap is %.1f high now (%.1f)",
						up,
						cap().tall,
						small.tall
					)
				)
			end
			expect(cap().tall > small.tall * 3).toBe(true)
			-- pocketed: the stem and the cap
			c.world:Run(function()
				Big:SetSize(p, row.key, 0)
			end)
			pass(1)
			expect((h:System("Land"):Pocket(row.key))).toBe("toon/decor_bouncer")
			pass(0.5)
			expect(cap()).toBe(nil)
			expect(mine:Solids():Get(row.key)).toBe(nil)
			expect(c:Problems()).toEqual({})
		end
	)

	it(
		"the client: right behind the hero on a hill, running or standing, out while a finger looks around, and through what is in the way",
		function()
			local h = game(12)
			local p = h:Join()
			local c = t.ClientHarness.new(h, p)
			c:Advance(1)
			local mine, Big = c.kernel:Get("Mount"), c.kernel:Get("Big")
			local human = c.character:FindFirstChildOfClass("Humanoid")
			local V3 = t.Roblox.Vector3
			c.world:Run(function()
				Big:Tap(3)
			end)
			c:Advance(1.5)
			local function eye(): (number, number)
				local body = mine:Body()
				local head = body.place * body:Local("head")
				local at = c.world.game:GetService("Workspace").CurrentCamera.CFrame.Position
				local way = at - head.Position
				return math.sqrt(way.X * way.X + way.Z * way.Z), way.Y
			end
			local out = eye()
			expect(out > 100).toBe(true)
			RobloxMock.rawSet(human, "MoveDirection", V3.new(0, 0, -1))
			c:Advance(4)
			local far, over = eye()
			if far < 14 or far > 34 or over < 8 or over > 26 then
				error(string.format("%.0f behind the hero, %.0f over his feet", far, over))
			end
			-- she looks where she runs, or her ear sweeps through the eye
			local looks = mine:Body().looking
			expect(type(looks)).toBe("function")
			local ahead = mine:Place():PointToObjectSpace(looks())
			expect(math.abs(math.deg(math.atan2(ahead.X, -ahead.Z))) < 26).toBe(true)
			RobloxMock.rawSet(human, "MoveDirection", V3.zero)
			c:Advance(1)
			local yaw = mine:Eye().yaw
			c:Advance(6)
			far, over = eye()
			if far > 34 then
				error(
					string.format("she stands and the eye is %.0f behind him, %.0f over his feet", far, over)
				)
			end
			expect(math.abs(mine:Eye().yaw - yaw) < 0.02).toBe(true) -- the picture never turns by itself
			expect(type(mine:Body().looking)).toBe("function")
			-- The wheel of feelings opens: the two stand beside its middle, as far as it says, and nothing turns.
			local lens = c.world.workspace.CurrentCamera
			local function aside(): number -- in halves of the picture's height
				local at = lens.CFrame:PointToObjectSpace(mine:Eye().focus)
				return at.X / (-at.Z * math.tan(math.rad(lens.FieldOfView) / 2))
			end
			expect(math.abs(aside()) < 0.05).toBe(true)
			mine:Aside(-0.8)
			c:Advance(1)
			expect(math.abs(aside() + 0.8) < 0.08).toBe(true)
			expect(math.abs(mine:Eye().yaw - yaw) < 0.02).toBe(true)
			mine:Aside(nil)
			c:Advance(1)
			expect(math.abs(aside()) < 0.05).toBe(true)
			mine:Eye():Look(0.5, 0)
			c:Advance(2.5)
			expect(eye() > 80).toBe(true)
			c:Advance(6)
			expect(eye() < 34).toBe(true)
			-- A wild one a third of her size floats between the eye and him: it is glass, and there again when it is through.
			local wild
			local function hidden(): boolean
				local row = c.kernel.Core.Critters.World.inside.faded[wild]
				return row ~= nil and row.amount == 1
			end
			c.world:Run(function()
				wild = c.kernel.Core.Critters.New({ line = "floelet", form = 2, size = 14, still = true })
				local body = mine:Body()
				local head = (body.place * body:Local("head")).Position
				wild:Place(t.Roblox.CFrame.new(lens.CFrame.Position:Lerp(head, 0.4) - V3.new(0, 7, 0)))
			end)
			c:Advance(0.6)
			if not hidden() then
				error("the wild one before the eye is not glass")
			end
			c.world:Run(function()
				wild:Place(t.Roblox.CFrame.new(mine:Place().Position + V3.new(0, 0, -160)))
			end)
			c:Advance(1.5)
			expect(hidden()).toBe(false)
			c.world:Run(function()
				wild:Destroy()
			end)
			-- a sign between eye and rider, on open ground
			c.world:Run(function()
				Big:Tap(0)
			end)
			h:System("Mount"):Put(p, -20, 40, 250, "lab", 0)
			c:Advance(4)
			local sign
			c.world:Run(function()
				sign = c.Instance.new("Part")
				sign.Parent = c.world.game:GetService("Workspace")
				local at = c.world.game
					:GetService("Workspace").CurrentCamera.CFrame.Position
					:Lerp(mine:Place().Position + V3.new(0, 1.9, 0), 0.5) -- in the middle of what she sees
				mine:Solid("sign", "toon/cottage", t.Roblox.CFrame.new(at.X, at.Y - 0.8, at.Z), 0.06, sign)
			end)
			c:Advance(0.3)
			if sign.LocalTransparencyModifier <= 0.7 then
				local camera = c.world.game:GetService("Workspace").CurrentCamera.CFrame.Position
				local thing = mine:Solids():Get("sign")
				error(
					string.format(
						"the sign is not seen through (%.2f): she is at %s, the eye at %s, the sign at %.1f %.1f %.1f, %.1f high",
						sign.LocalTransparencyModifier,
						tostring(mine:Place().Position),
						tostring(camera),
						thing.x,
						thing.y,
						thing.z,
						thing.tall
					)
				)
			end
			c.world:Run(function()
				mine:Solid("sign")
			end)
			c:Advance(0.4)
			expect(sign.LocalTransparencyModifier).toBe(0)
			expect(c:Problems()).toEqual({})
		end
	)

	it(
		"the client: a floor for her alone carries her over the water, and is gone when it is taken away",
		function()
			local h = game()
			local p = h:Join()
			local c = t.ClientHarness.new(h, p)
			c:Advance(1)
			local mine, Land = c.kernel:Get("Mount"), c.kernel:Get("Land")
			local deep
			for i = 0, 400 do -- somewhere in the lake of the meadow
				local x, z = (i % 20) * 6 - 60, i // 20 * 6 - 60
				if Land:Height(x, z) < -6 then
					deep = { x, z }
					break
				end
			end
			c.world:Run(function()
				mine:Floor("dry", function()
					return 2
				end)
			end)
			h:System("Mount"):Put(p, deep[1], 2, deep[2], "spec", 0)
			c:Advance(1.5)
			expect(math.abs(mine:Place().Y - 2) < 0.01).toBe(true)
			c.world:Run(function()
				mine:Floor("dry")
			end)
			c:Advance(1.5)
			expect(mine:Place().Y < 0).toBe(true)
			expect(c:Problems()).toEqual({})
		end
	)

	it(
		"the client: a deck that walks carries her, she runs on it as on land, and takes its speed along when she leaves",
		function()
			local h, Mount = game()
			local p = h:Join()
			local c = t.ClientHarness.new(h, p)
			c:Advance(1)
			local mine = c.kernel:Get("Mount")
			local human = c.character:FindFirstChildOfClass("Humanoid")
			local CF, V3 = t.Roblox.CFrame, t.Roblox.Vector3
			local from = c.kernel:Now()
			-- a giant that walks north at 18 studs a second and turns slowly, 70 over the ground
			local function giant(now: number): any
				local s = now - from
				return CF.new(40, 90, 300 - 18 * s) * CF.Angles(0, s * 0.05, 0)
			end
			local function back(x: number): number -- a ridge along his spine
				return 8 - math.abs(x) * 0.1
			end
			local room = { half = 60, low = -6, high = 200, ground = back }
			Mount:Frames("h_1_0", giant, room)
			c.world:Run(function()
				mine:Frames("h_1_0", giant, room)
			end)
			local function aboard(): any -- where she is on his back
				return giant(c.kernel:Now()):PointToObjectSpace(mine:Place().Position)
			end
			local at = giant(c.kernel:Now())
			Mount:Put(p, at.X + 10, at.Y + 4, at.Z, "spec", 0)
			c:Advance(1.5)
			expect(mine:Deck()).toBe("h_1_0")
			local first = aboard()
			expect(math.abs(first.Y - back(first.X)) < 0.5).toBe(true)
			c:Advance(4)
			expect((aboard() - first).Magnitude < 1).toBe(true) -- she stands still there, he has gone 72 studs
			expect(
				(V3.new(Mount:Where(p).x, 0, Mount:Where(p).z) - mine:Place().Position * V3.new(1, 0, 1)).Magnitude
					< 12
			).toBe(true)
			-- He walks 18 studs a second under her: standing she has no speed, and thrown she comes down where she was, or as far beside
			-- it as she was pushed on his back.
			local _, goes = mine:Deck()
			expect(math.abs(goes.Magnitude - 18) < 1).toBe(true)
			expect(mine:Seen(p.UserId).speed < 0.5).toBe(true)
			for _, push in { 0, 30 } do
				local was = aboard()
				c.world:Run(function()
					local v = mine:Seen(p.UserId).velocity
					mine:Fling(60, push - v.X, -v.Z)
				end)
				c:Advance(0.2)
				expect(aboard().Y > was.Y + 4).toBe(true)
				c:Advance(2)
				local far = aboard() - was
				expect(mine:Deck()).toBe("h_1_0")
				expect(
					if push == 0 then far.Magnitude < 1 else far.X > 3 and far.X < 20 and math.abs(far.Z) < 8
				).toBe(true)
			end
			first = aboard()
			RobloxMock.rawSet(human, "MoveDirection", V3.new(1, 0, 0))
			c:Advance(1)
			local ran = aboard()
			expect((ran - first).Magnitude > 12).toBe(true)
			expect(ran.Y < first.Y).toBe(true)
			c:Advance(5) -- over the rim, and down
			expect(mine:Deck()).toBe(nil)
			expect(mine:Place().Y < 60).toBe(true)
			c.world:Run(function()
				mine:Frames("h_1_0")
			end)
			expect(c:Problems()).toEqual({})
		end
	)

	it("the client: a leaf from her pocket carries her until she touches the ground", function()
		local h, Mount = game()
		local p = h:Join()
		local c = t.ClientHarness.new(h, p)
		c:Advance(1)
		local mine = c.kernel:Get("Mount")
		local human = c.character:FindFirstChildOfClass("Humanoid")
		local asked = 0
		mine:Lender("leaf", function()
			asked += 1
			Mount:Lend(p, { studs = 40 }, 6)
			return { act = "glide", studs = { 40, 52, 42, 40 }, fall = { 6, 6, 6, 6 } }
		end)
		local function press(down: boolean)
			RobloxMock.rawSet(human, "Jump", down)
		end
		press(true) -- on the ground a jump is a jump
		c:Advance(0.05)
		press(false)
		c:Advance(1)
		expect(asked).toBe(0)
		c.world:Run(function()
			mine:Fling(120)
		end)
		RobloxMock.rawSet(human, "MoveDirection", t.Roblox.Vector3.new(0, 0, -1))
		c:Advance(0.9)
		press(true)
		c:Advance(0.5)
		expect(asked).toBe(1)
		local y = mine:Place().Y
		c:Advance(1)
		expect(y - mine:Place().Y < 7.5).toBe(true)
		press(false)
		c:Advance(4)
		press(true)
		c:Advance(0.05)
		press(false)
		c:Advance(0.1)
		expect(asked).toBe(1)
		expect(c:Problems()).toEqual({})
	end)

	it(
		"the client: somebody has her and films nothing: one sees the land where she stands, not the ground under it",
		function()
			local h, Mount = game(12)
			local p = h:Join()
			local c = t.ClientHarness.new(h, p)
			c:Advance(1)
			local workspace = c.world.game:GetService("Workspace")
			local me = c.kernel:Get("Mount"):Place().Position
			Mount:Take(p, "film")
			local take
			c.world:Run(function()
				take = c.kernel.Core.Stage.Camera:Take({
					name = "Film",
					priority = 60,
					blend = 0,
					step = function()
						return t.Roblox.CFrame.new(me + t.Roblox.Vector3.new(0, 300, 0)), 70
					end,
				})
			end)
			c:Advance(1.5)
			expect(workspace.CurrentCamera.CFrame.Position.Y > me.Y + 250).toBe(true)
			c.character.HumanoidRootPart.CFrame = t.Roblox.CFrame.new(me.X, -400, me.Z)
			c.world:Run(function()
				take:Release(0)
			end)
			c:Advance(3)
			expect((workspace.CurrentCamera.CFrame.Position - me).Magnitude < 40).toBe(true)
			expect(workspace.CurrentCamera.CFrame.Position.Y > me.Y).toBe(true)
		end
	)

	it("whoever knows a water dips her in a stuff; it is hers until a while after the last time", function()
		local h, Mount = game()
		local p, told = h:Join(), 0
		h.kernel.Bus:Subscribe("Mount.Dipped", function(_, what)
			told += if what.stuff == "jelly" then 1 else 0
		end)
		expect(Mount:Dip(p, "nothing")).toBe(false)
		for _ = 1, 6 do
			expect(Mount:Dip(p, "jelly")).toBe(true)
			h:Advance(0.5)
		end
		expect(Mount:Stuff(p)).toBe("jelly")
		expect(told).toBe(1)
		h:Advance(t.Content("Stuffs").BATH + 1)
		expect(Mount:Stuff(p) ~= "jelly").toBe(true)
	end)

	it("nobody climbs up behind somebody who has hidden him", function()
		local h, Mount = game(12)
		local hides = true
		local other = h.kernel._systemApi
		function h.kernel:_systemApi(name)
			return if name == "Hud"
				then {
					Hidden = function()
						return hides
					end,
				}
				else other(self, name)
		end
		local a, b = h:Join(), h:Join()
		h:System("Big"):SetSize(b, Mount:Lead(b), 2)
		h:Advance(2)
		h:Reject(a, "Mount.Climb", { user = b.UserId })
		expect(Mount:Behind(a)).toBe(nil)
		hides = false
		h:Advance(2)
		h:Call(a, "Mount.Climb", { user = b.UserId })
		expect(Mount:Behind(a)).toBe(b)
	end)

	it("a weather was good for something: frozen water under her, a jump nobody jumps by himself", function()
		local h, Mount = game(12)
		local Land, used = h:System("Land"), {}
		local coat, water = "clear", -100
		function Land:WeatherAt()
			return coat
		end
		function Land:Water()
			return water
		end
		local other = h.kernel._systemApi
		function h.kernel:_systemApi(name)
			return if name == "Clouds"
				then {
					Use = function(_, _, what)
						used[what] = (used[what] or 0) + 1
					end,
				}
				else other(self, name)
		end
		local p = h:Join()
		local here = Mount:Where(p)
		local ground = Land:Height(here.x, here.z)
		local function walk(y: number)
			h:Advance(0.2)
			h:Call(p, "Mount.Walk", { x = here.x, y = y, z = here.z, r = 0 })
		end
		coat = "aurora"
		walk(ground)
		expect(used.aurora).toBe(nil)
		walk(ground + 60)
		expect(used.aurora).toBe(1)
		coat, water = "frost", ground + 5
		walk(ground + 5)
		expect(used.frost).toBe(1)
		walk(ground + 1)
		expect(used.frost).toBe(1)
	end)

	it("nobody gets dizzy in a fight: the twelve seconds begin when it is over", function()
		local h, Mount = game(12)
		local Big, Friends = h:System("Big"), h:System("Friends")
		function Friends:Holds()
			return 0
		end
		local p = h:Join()
		Mount:Take(p, "ring")
		Big:SetSize(p, Mount:Lead(p), 2)
		h:Advance(20)
		expect(Big:Size(Mount:Lead(p))).toBe(2)
		expect(h:Client(p).global.Big.dizzy).toEqual({})
		Mount:Give(p, "ring")
		h:Advance(8)
		expect(Big:Size(Mount:Lead(p))).toBe(2)
		h:Advance(6)
		expect(Big:Size(Mount:Lead(p))).toBe(0)
	end)

	it(
		"the client: a size she has not lived for: she sways, her eyes swim, hic, and she is a kitten again",
		function()
			local h = game(12)
			local Friends = h:System("Friends")
			function Friends:Holds()
				return 0
			end
			local p = h:Join()
			local c = t.ClientHarness.new(h, p)
			c:Advance(0.5)
			local Mount, Ladder = c.kernel:Get("Mount"), c.kernel:Get("Big")
			local told, moods, heard = {}, {}, {}
			c.kernel:_cue("Big.Dizzy"):Connect(function(key, left)
				table.insert(told, if left then math.round(left) else "over")
				expect(key).toBe(Mount:Lead())
			end)
			local Sound = c.kernel.Core.Stage.Sound
			local play = Sound.Play
			function Sound:Play(name, options)
				if name == "dizzy" then
					table.insert(heard, options.body)
				end
				return play(self, name, options)
			end
			local critter = Mount:Body()
			local mood = critter.Mood
			function critter:Mood(name)
				table.insert(moods, name)
				return mood(self, name)
			end
			Ladder:Tap(2)
			c:Advance(0.5)
			expect(told).toEqual({ 12 })
			expect(Ladder:Size(Mount:Lead())).toBe(2)
			local function sway(seconds: number): number
				local most = 0
				for _ = 1, seconds * 10 do
					c:Advance(0.1)
					most = math.max(most, math.abs(critter.place.RightVector.Y))
				end
				return most
			end
			local early = sway(4)
			sway(2)
			local late = sway(3)
			expect(early > 0.01 and late > early * 1.5 and late < 0.12).toBe(true)
			expect(heard).toEqual({})
			c:Advance(1.6)
			expect(heard).toEqual({ 2 })
			c:Advance(1.5)
			expect(Ladder:Size(Mount:Lead())).toBe(0)
			expect(told).toEqual({ 12, "over" })
			expect(moods).toEqual({ "dizzy", "calm" })
			expect(sway(1) < 0.02).toBe(true)
			expect(c:Problems()).toEqual({})
		end
	)

	it(
		"the client: between the feet of a hill she becomes a kitten, and in no picture is the eye inside anybody",
		function()
			local h, Mount = game(24)
			local p = h:Join()
			local c = t.ClientHarness.new(h, p)
			c:Advance(1)
			local mine, Big = c.kernel:Get("Mount"), c.kernel:Get("Big")
			local Sight = c:require(c.world.game:GetService("ReplicatedStorage").Systems.Mount.Sight)
			local camera = c.world.game:GetService("Workspace").CurrentCamera
			local CF, body = t.Roblox.CFrame, nil
			c.world:Run(function()
				body = c.kernel.Core.Critters.New({ line = "staticat", form = 4, size = 96, still = true })
			end)
			local worst = {}
			for try, at in { { 0, 0 }, { 12, 10 }, { -30, 4 }, { 0, 44 } } do
				c.world:Run(function()
					body:Place(CF.new(-40, 8, 250) * CF.Angles(0, try * 1.3, 0))
					Big:Tap(if try % 2 == 0 then 2 else 3)
				end)
				c:Advance(1.5)
				Mount:Put(p, -40 + at[1], 8, 250 + at[2], "spec", 0.4)
				c:Advance(3)
				c.world:Run(function()
					Big:Tap(0)
				end)
				for frame = 1, 90 do
					c:Advance(1 / 30, 1 / 30)
					local place = body.place
					local look = {
						bodies = {
							{
								x = place.X,
								y = place.Y,
								z = place.Z,
								rx = place.RightVector.X,
								rz = place.RightVector.Z,
								tall = body.height,
								large = true,
								hull = Sight.hull(body.line, body.form),
							},
						},
					}
					expect(look.bodies[1].hull ~= nil).toBe(true)
					-- who has to be around the eye is not drawn just now (Critters/Inside): that is no black picture
					local away = c.kernel.Core.Critters.World.inside.faded[body]
					if Sight.inside(look, camera.CFrame.Position) and not (away and away.amount == 1) then
						table.insert(worst, string.format("%d: %.2f s", try, frame / 30))
					end
					if frame == 90 then
						-- and in the end one sees her, not her neck and not a leg
						local far = (camera.CFrame.Position - mine:Place().Position).Magnitude
						if far < 4 or far > 14 then
							table.insert(worst, string.format("%d: the eye rests %.1f away", try, far))
						end
					end
				end
			end
			expect(worst).toEqual({})
			expect(c:Problems()).toEqual({})
		end
	)

	it(
		"the client: the monster she rides stays until all of the new one is here, eight seconds at most",
		function()
			local h = game(8)
			local p = h:Join()
			local c = t.ClientHarness.new(h, p)
			c:Advance(1)
			local mine, Critters = c.kernel:Get("Mount"), c.kernel.Core.Critters
			local real, here = Critters.Mine, false
			function Critters.Mine(line, stuff, form)
				if line == "mossbun" or line == "budling" then
					return here
				end
				return real(line, stuff, form)
			end
			local Friends = h:System("Friends")
			local function wears(line: string)
				Friends:Get(p, Friends:Lead(p)).line = line
				h.kernel.Bus:Publish("Friends.Team", p)
			end
			wears("mossbun")
			c:Advance(2)
			expect(mine:Body().line).toBe("staticat")
			here = true
			c:Advance(0.5)
			expect(mine:Body().line).toBe("mossbun")
			here = false
			wears("budling")
			c:Advance(7, 0.1)
			expect(mine:Body().line).toBe("mossbun")
			c:Advance(2.5, 0.1) -- the news needs a second to her
			expect(mine:Body().line).toBe("budling")
			wears("staticat")
			Critters.Mine = real
			expect(c:Problems()).toEqual({})
		end
	)
end
