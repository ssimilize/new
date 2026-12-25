-- Faults of the server halves of wild, friends, folk, nests and big that somebody else has found by reading
-- (previews/reports/bugs_server_wild.md, 25 Dec). Each case says what should be true, so it is red until the fault is mended; the ones
-- called "control" are green and show that the case itself is sound. It lies here because the systems were held by other sessions.
local NestWorld = require("../../systems/nests/tests/World")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	-- ─── Folk: a swap while the store writes ─────────────────────────────────────────

	-- Two on the real servers: a has a cometkit, b an inklet, both lie on the blanket and a has shaken hands.
	local function swap()
		local h = t.TestKernel.new({
			systems = { "big", "bag", "land", "friends", "mount", "wild", "hold", "story", "ring", "folk" },
		})
		local w = { h = h, Friends = h:System("Friends"), Mount = h:System("Mount") }
		local a, b = h:Join(), h:Join()
		w.a, w.b = a, b
		h:Advance(1)
		h.adapters.advance(2 * 86400) -- neither is here for the first time
		h:Advance(1)
		for _, one in { a, b } do
			local why = w.Mount:Busy(one)
			if why then
				w.Mount:Give(one, why)
			end
		end
		local mine = w.Friends:Join(a, { line = "cometkit", stuff = "ink", way = "giveBack", start = 0 })
		local theirs = w.Friends:Join(b, { line = "inklet", stuff = "ink", way = "giveBack", start = 0 })
		for _, one in { a, b } do
			h:Call(one, "Friends.Team", { ids = { "m1" } })
		end
		local at = w.Mount:Where(a)
		w.Mount:Put(b, at.x + 6, at.y, at.z, "test")
		h:Advance(2)
		h:Call(a, "Folk.Offer", { user = b.UserId })
		h:Call(b, "Folk.Offer", { user = a.UserId })
		h:Call(a, "Folk.Put", { id = mine })
		h:Call(b, "Folk.Put", { id = theirs })
		h:Advance(t.Shared("Folk", "Config").SWAP.LOOK + 0.5)
		h:Call(a, "Folk.Shake", {})
		-- The store takes its time: fn runs while the n-th write from now on is under way.
		function w.During(n, fn)
			local store = h.adapters.DataStore
			local plain, count = store.Update, 0
			store.Update = function(...)
				count += 1
				local got = table.pack(plain(...))
				if count == n then
					fn()
				end
				return table.unpack(got, 1, got.n)
			end
		end
		-- How many of a family she has.
		function w.Has(player, line)
			local n = 0
			for _, id in w.Friends:List(player) do
				n += if w.Friends:Get(player, id).line == line then 1 else 0
			end
			return n
		end
		return w
	end
	-- 1 and 2 are the two saves before the swap, 3 to 5 the first gift.
	local MIDDLE = 5

	-- Each of the two has exactly one of the two: hers still, or the other one.
	local function fair(w)
		local a = { w.Has(w.a, "cometkit"), w.Has(w.a, "inklet") }
		local b = { w.Has(w.b, "cometkit"), w.Has(w.b, "inklet") }
		local text = `a has {a[1]} cometkit and {a[2]} inklet, b has {b[1]} and {b[2]}`
		assert(a[1] + a[2] == 1 and b[1] + b[2] == 1, text)
	end

	describe("Folk, a swap", function()
		it("control: nobody disturbs it, both have the other one", function()
			local w = swap()
			expect(w.h:Call(w.b, "Folk.Shake", {}).done).toBe(true)
			expect({ w.Has(w.a, "inklet"), w.Has(w.b, "cometkit") }).toEqual({ 1, 1 })
			expect({ w.Has(w.a, "cometkit"), w.Has(w.b, "inklet") }).toEqual({ 0, 0 })
		end)

		it("whoever leaves in the middle of it does not get one and keep his own", function()
			local w = swap()
			w.During(MIDDLE, function()
				w.h:Leave(w.b)
			end)
			w.h:Invoke(w.b, "Folk.Shake", {})
			w.b = w.h:Rejoin(w.b, 60)
			w.h:Advance(2)
			fair(w)
		end)

		it("whoever gets into a ring in the middle of it does not get one and keep his own", function()
			local w = swap()
			w.During(MIDDLE, function()
				w.Mount:Take(w.b, "ring")
			end)
			w.h:Invoke(w.b, "Folk.Shake", {})
			fair(w)
		end)
	end)

	describe("Friends, a swap", function()
		it("a full ranch can swap one for one", function()
			local w = swap()
			local Config = t.Shared("Friends", "Config")
			local most = Config.MOST
			Config.MOST = #w.Friends:List(w.a)
			local ok, why = pcall(function()
				expect(w.h:Call(w.b, "Folk.Shake", {}).done).toBe(true)
			end)
			Config.MOST = most
			assert(ok, why)
		end)
	end)

	-- ─── Wild: what a way gives ──────────────────────────────────────────────────────

	local function wild(nests)
		local at = {}
		local w = { at = at, eggs = {} }
		w.h = t.TestKernel.new({
			systems = { "big", "land", "friends", "wild" },
			stubs = {
				Mount = {
					Where = function(_, player)
						return at[player]
					end,
					Lead = function(_, player)
						return at[player] and "x_" .. player.UserId
					end,
					Noticed = function()
						return 1
					end,
					Busy = function() end,
					Within = function(_, x, z, reach)
						local list = {}
						for player, place in at do
							if (place.x - x) ^ 2 + (place.z - z) ^ 2 < reach * reach then
								table.insert(list, player)
							end
						end
						return list
					end,
				},
				Home = {
					Morning = function() end,
					Spot = function(_, _player, x, z)
						return x, z
					end,
				},
				Nests = nests and {
					Give = function(_, _, new)
						table.insert(w.eggs, new.line)
						return "e1"
					end,
				} or nil,
			},
			startTime = 1_800_000_720,
		})
		w.Wild, w.Friends, w.Big = w.h:System("Wild"), w.h:System("Friends"), w.h:System("Big")
		w.Big:RegisterKind("x", {
			Look = function(key)
				for player, place in at do
					if key == "x_" .. player.UserId then
						return { natural = place.size or 0, cap = 3, owner = false, may = false }
					end
				end
				return nil
			end,
		})
		-- One light in the bowl at her gate, two hours away, and she stands beside it again. Then its moment is over.
		function w.Bowl(before)
			local Config = t.Shared("Wild", "Config")
			local p = w.h:Join()
			at[p] = { x = 0, z = 40, r = 0, land = "toon" }
			w.h:Advance(Config.BOWL.after + 5)
			w.h:Call(p, "Wild.Bowl", { lights = 1 })
			before()
			at[p] = nil
			p = w.h:Rejoin(p, Config.BOWL.away + 60) or p
			at[p] = { x = 0, z = 40, r = 0, land = "toon" }
			w.h:Advance(5)
			at[p].x = 4 -- a step of her own: before that whoever sits there waits (server/Bowl)
			w.h:Advance(Config.BOWL.moment + 5)
			return p
		end
		-- A hill carries a lost baby to its herd; `before` runs when it has been found.
		function w.Baby(before)
			local p = w.h:Join()
			w.h:Advance(((10 - w.h:System("Land"):Hour()) % 24) * t.Content("Lands").DAY / 24)
			at[p] = { x = 0, z = 0, r = 0, size = 0, land = "toon" }
			for _, reason in { "friend", "jelly", "clay", "plush", "foil", "painted" } do
				w.Big:Grant(p, reason)
			end
			local known = {}
			for _, row in w.Wild:Near(0, 0, 3000) do
				known[row.key] = true
			end
			w.h:Advance(60)
			local one, mother
			for _, row in w.Wild:Near(0, 0, 420) do
				one = if row.way == "lostBaby" then row else one
			end
			assert(one, "no baby is lost")
			for _, row in w.Wild:Near(one.x, one.z, 480) do
				if row.line == one.line and row.size == 2 and not known[row.key] and not mother then
					mother = row
				end
			end
			at[p].x, at[p].z = one.x + 20, one.z
			w.h:Advance(20)
			at[p].size = 3
			before(p)
			local Config = t.Shared("Wild", "Config")
			local beat = 1 / (Config.RATE * Config.PARTS)
			for _ = 1, 120 / beat do
				local dx, dz = mother.x - at[p].x, mother.z - at[p].z
				local d = math.sqrt(dx * dx + dz * dz)
				if d > 4 then
					at[p].x += dx / d * 8 * beat
					at[p].z += dz / d * 8 * beat
				end
				w.h:Advance(beat)
				if not w.Wild:Get(one.key) then
					return p, one
				end
			end
			error("it never comes home")
		end
		return w
	end

	describe("Wild, a way", function()
		it("control: the bowl brings a new friend", function()
			local w = wild(true)
			local p = w.Bowl(function() end)
			expect(#w.Friends:List(p)).toBe(2)
			expect(w.h:Section(p, "Wild").bowl).toBe(false)
		end)

		it("the bowl of whoever knows all its families brings an egg", function()
			local w = wild(true)
			local p = w.Bowl(function()
				w.Friends.Wish = function()
					return nil
				end
			end)
			expect(w.h:Section(p, "Wild").bowl).toBe(false) -- it is used up
			expect(t.warnings).toEqual({})
			expect(#w.eggs).toBe(1)
		end)

		it("who knows its family gets an egg for a lost baby, and the way rests", function()
			local w = wild(true)
			local p = w.Baby(function()
				w.Friends.Wish = function()
					return nil
				end
			end)
			expect(#w.eggs).toBe(1)
			expect(w.Wild:Ready(p, "lostBaby")).toBe(false)
		end)

		it("on a full ranch nothing is taken: the way of the lost baby is open again", function()
			local w = wild(true)
			local p = w.Baby(function()
				w.Friends.Full = function()
					return true
				end
			end)
			expect(#w.Friends:List(p)).toBe(1)
			expect(w.Wild:Ready(p, "lostBaby")).toBe(true)
		end)
	end)

	-- ─── Big: a light on a gatepost ──────────────────────────────────────────────────

	describe("Big, a light that burns at a friend's gate", function()
		local function world()
			local h = t.TestKernel.new({ systems = { "big" } })
			local Big = h:System("Big")
			local natural = { t_1 = 0, t_2 = 0 }
			Big:RegisterKind("t", {
				Look = function(key)
					return natural[key]
						and { natural = natural[key], cap = 3, owner = false, may = true, x = 0, z = 0 }
				end,
			})
			local p = h:Join()
			Big:Grant(p, "friend")
			return h, Big, p, Big:Free(p)
		end

		it("control: it is out of her hand until it is fetched", function()
			local h, Big, p, all = world()
			Big:Leave(p, 1, "u7")
			h:Advance(500)
			expect(Big:Free(p)).toBe(all - 1)
		end)

		it("stays there when the lights of a comet go out", function()
			local h, Big, p, all = world()
			Big:Leave(p, 1, "u7")
			Big:Shine(p, 4, "ufo")
			h:Call(p, "Big.Size", { key = "t_1", size = 2 })
			h:Advance(1)
			h:Call(p, "Big.Size", { key = "t_2", size = 2 })
			Big:Shine(p, 0, "ufo")
			h:Advance(200) -- everything that was lent is home
			expect({ Big:Size("t_1"), Big:Size("t_2") }).toEqual({ 0, 0 })
			expect(Big:Free(p)).toBe(all - 1)
		end)
	end)

	-- ─── Nests ───────────────────────────────────────────────────────────────────────

	describe("Nests, an egg", function()
		it("a lost egg whose family was away for a version walks behind her again", function()
			local w = NestWorld.new(t)
			local p = w:Join()
			local Nests = w.h:System("Nests")
			local id = Nests:Give(p, { line = "boolet", way = "lostEgg" })
			local save = w.h:Section(p, "Nests")
			expect(save.tail).toBe(id)
			local line = save.eggs[id].line
			save.eggs[id].line = "no_such_line"
			Nests.PlayerAdded(p)
			save.lost[id].line = line
			Nests.PlayerAdded(p)
			expect(save.eggs[id].line).toBe(line)
			expect(save.tail).toBe(id)
		end)

		it("what an egg lay in is not eaten by a full bag", function()
			local w = NestWorld.new(t)
			local p = w:Join()
			local Bag, room = w.h:System("Bag"), 0
			-- as systems/bag: only what has room
			function Bag:Add(player, _kind, id, n)
				local got = math.min(n, room)
				w.bag[player][id] = (w.bag[player][id] or 0) + got
				return got
			end
			w.bag[p].ink = 40
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			w.h:Call(p, "Nests.Bed", { egg = id, stuff = "ink" })
			w.h:Advance(2)
			local answer = w.h:Invoke(p, "Nests.Carry", { egg = id })
			local egg = w.h:Section(p, "Nests").eggs[id]
			-- refused and still in its bed, or 40 ink are somewhere
			expect(egg.bed == "ink" or w.bag[p].ink == 40 or answer == nil).toBe(true)
		end)
	end)

	-- ─── Village ─────────────────────────────────────────────────────────────────────

	describe("Village, a light that is lent for a wish", function()
		-- She makes a wish true with a neighbour's light, leaves at once, is away so long and does it again: what is left in her hand.
		local function left(away: number): { number }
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
					"village",
				},
			})
			local Big, Mount, Home = h:System("Big"), h:System("Mount"), h:System("Home")
			function Big:Pool()
				return 4
			end
			local p = h:Join()
			h:Advance(2)
			expect(Home:Add(p, "toon_fountain", 10, -8, 0) ~= nil).toBe(true)
			local other = Home:Add(p, "toon/cottage", -14, 6, 0)
			-- She stands at the thing and makes the wish true; what is in her hand then.
			local function fit(): number
				h:Advance(3)
				if Mount:Busy(p) then
					Mount:Give(p, Mount:Busy(p))
				end
				h:Section(p, "Village").asks.f1 = { wish = "boat", g = 0, who = "mole" }
				h:Advance(2)
				-- the home's own lights burn in another thing of hers
				local house = t.Shared("Home", "Rules").key(p.UserId, other)
				Big:SetSize(p, house, 3)
				Big:SetSize(p, house, 2)
				local site = Home:Site(p)
				Mount:Put(p, site.x + 10, 0, site.z - 8, "test")
				h:Advance(1)
				h:Call(p, "Village.Fit", { user = p.UserId, name = "f1" })
				local lent = h:LastEvent(p, "Village.Lent")
				assert(lent, "nothing was lent")
				return Big:Free(p)
			end
			local first = fit()
			p = h:Rejoin(p, away)
			h:Advance(1)
			return { first, fit() }
		end

		it("control: after two minutes elsewhere only what is missing is lent", function()
			expect(left(120)).toEqual({ 0, 0 })
		end)

		it("after five seconds elsewhere only what is missing is lent", function()
			expect(left(5)).toEqual({ 0, 0 })
		end)
	end)
end
