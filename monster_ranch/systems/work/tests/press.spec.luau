-- What comes out of the press: the rules (picture, row of bricks, bridge, spring) and the server that lets one use them, with its cheats.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Work", "Press")
	local Config = t.Shared("Work", "Config")
	local HomeRules = t.Shared("Home", "Rules")
	local Server = t.Server("Work", "Press")

	local function near(a, b)
		return math.abs(a - b) < 1e-3
	end

	-- A rider at the middle of her ranch (site at 0, 0; the frame is the world's), looking toward -z.
	local function world()
		local w = {
			now = 1000,
			global = {},
			fired = {},
			line = { medal = 1, dominoes = 1 },
			at = { x = 0, y = 20, z = 0, r = 0 },
			owner = true, -- the ground under her is her own ranch
			pieces = {},
			added = {},
			sizes = {},
			monsters = {
				m1 = { memories = { swim = "toon 1 7", jump = "jelly 2 9" } },
				m2 = { memories = {} },
			},
			lead = "m_7_1",
			others = {},
			homes = {}, -- [x .. " " .. z] that belong to somebody
			stars = 0,
			stones = 0,
		}
		local p, q = { UserId = 7 }, { UserId = 8 }
		w.p, w.q = p, q
		local save = {}
		w.save = save
		local ctx = { Net = {} }
		function ctx.Exact()
			return w.now
		end
		function ctx.Now()
			return w.now
		end
		function ctx.Section()
			return save
		end
		function ctx.Global()
			return w.global
		end
		function ctx.DirtyGlobal() end
		function ctx.Dirty() end
		function ctx.RequestSave() end
		function ctx.Players()
			return { p }
		end
		function ctx.Net.Fire(_, player, event, news)
			table.insert(w.fired, { player, event, news })
		end
		local Mount = {
			Lead = function()
				return w.lead
			end,
			Where = function(_, who)
				return if who == p then w.at else w.others[who]
			end,
			Busy = function()
				return w.busy
			end,
			Near = function()
				return not w.far
			end,
			Within = function()
				local list = {}
				for who in w.others do
					table.insert(list, who)
				end
				return list
			end,
		}
		local Friends = {
			Of = function(_, key)
				local user, n = string.match(key, "^m_(%d+)_(%d+)$")
				return tonumber(user), "m" .. n
			end,
			Get = function(_, _, id)
				return w.monsters[id]
			end,
			Key = function(_, who, id)
				return "m_" .. who.UserId .. "_" .. string.sub(id, 2)
			end,
		}
		local Home = {
			Owner = function(_, x, z, y)
				if y then -- asked where she stands
					return if w.owner then p else nil
				end
				return if w.homes[math.round(x) .. " " .. math.round(z)] then q else nil
			end,
			Pieces = function()
				return w.pieces
			end,
			Step = function()
				return 4
			end,
			Frame = function()
				-- the site at the middle of the world, looking as the world does
				local function same(_, v)
					return v
				end
				return { Position = { Y = 0 }, PointToObjectSpace = same, VectorToObjectSpace = same }
			end,
			Spot = function(_, _, x, z)
				return x, z
			end,
			Add = function(_, _, recipe, x, z, turn)
				table.insert(w.added, { recipe = recipe, x = x, z = z, turn = turn })
				return "p" .. #w.added
			end,
			Find = function(_, _, recipe)
				for slot, piece in w.pieces do
					if piece.recipe == recipe then
						return slot, piece
					end
				end
				return nil, nil
			end,
		}
		local Big = {
			SetSize = function(_, _, key, size)
				table.insert(w.sizes, key .. " " .. size)
				if w.stuck then
					return false
				end
				w.pieces.b.size = size
				return true
			end,
		}
		w.press = Server.new(ctx, {
			Mount = Mount,
			Friends = Friends,
			Home = Home,
			Big = Big,
			Bag = {
				Count = function()
					return w.stars
				end,
				Take = function(_, _, _, _, n)
					w.stars -= n
					return true
				end,
			},
			Stamping = function()
				return not w.idle
			end,
			Stack = function(_, n)
				w.stones += n
			end,
			Height = function()
				return 30
			end,
			Use = function(_, id)
				if (w.line[id] or 0) < 1 then
					return false
				end
				w.line[id] -= 1
				return true
			end,
		})
		return w
	end

	describe("Press, rules", function()
		it("presses the newest first time, and nothing where there is none", function()
			local picture = Rules.picture({ swim = "toon 1 7", jump = "jelly 2 9", view = "toon 3 8" })
			expect(picture).toEqual({ kind = "jump", land = "jelly", size = 2, day = 9 })
			expect(Rules.picture({})).toBeNil()
			expect(Rules.picture({ not_a_kind = "toon 1 1" })).toBeNil()
		end)

		it("lays twelve bricks in a row the way she looks, where home says they can stand", function()
			local function fits(x, z)
				return (HomeRules.fits({}, 4, "home_brick", x, z, 1))
			end
			local row = Rules.row(fits, 0, 24, 0, -1)
			expect(#row).toBe(Config.DOMINOES.n)
			local pieces = {}
			for index, one in row do
				expect({ index, one.turn, one.x % 2, one.z % 2 }).toEqual({ index, 4, 0, 0 })
				expect({ index, (HomeRules.fits(pieces, 4, "home_brick", one.x, one.z, 1)) }).toEqual({
					index,
					true,
				})
				pieces["p" .. index] = { recipe = "home_brick", x = one.x, z = one.z, size = 1 }
				if index > 1 then
					expect({ one.x - row[index - 1].x, one.z - row[index - 1].z }).toEqual({
						0,
						-Config.DOMINOES.apart,
					})
				end
			end
			-- Where the way she looks is shut, another way; where nothing is, nothing.
			local other = Rules.row(function(x, z)
				return fits(x, z) and z >= 20
			end, 0, 24, 0, -1)
			expect(other[1].turn ~= 4).toBe(true)
			expect(Rules.row(function()
				return false
			end, 0, 0, 1, 0)).toBeNil()
		end)

		it("a bridge starts at her feet, ends at the height of the other side and is walked on", function()
			local span = Rules.span(10, 20, 0, 0, 30)
			expect({ span.x, span.y, span.z, span.rise }).toEqual({ 10, 20, -60, 10 })
			local endX, endZ = Rules.ends(10, 0, 0)
			expect({ endX, endZ }).toEqual({ 10, -120 })
			expect({ Rules.deck(0, 60, 10), Rules.deck(0, -60, 10) }).toEqual({ 0, 10 })
			expect(Rules.deck(0, 0, 10)).toBe(5 + Config.BRIDGE.hump)
			expect(Rules.deck(8, 0, 10)).toBeNil()
			expect(Rules.deck(0, 61, 10)).toBeNil()
			-- turned a quarter it goes toward -x
			local side = Rules.span(0, 0, 0, math.pi / 2, 0)
			expect(near(side.x, -60) and near(side.z, 0)).toBe(true)
			expect(Rules.on(side, -60, Config.BRIDGE.hump, 0)).toBe(true)
			expect(Rules.on(side, -60, -1, 0)).toBe(false) -- underneath
			expect(Rules.on(side, -60, Config.BRIDGE.hump, 12)).toBe(false) -- beside it
			expect(Rules.span(0, 0, 0, 0, 500).rise).toBe(Config.BRIDGE.steep)
		end)

		it("looks out of the bag before a dip, water or a ledge, not on a meadow", function()
			local function flat()
				return 20
			end
			expect(Rules.gap(flat, 0, 20, 0, 0)).toBe(false)
			expect(Rules.gap(function(_, z)
				return if z < -40 and z > -80 then 4 else 20
			end, 0, 20, 0, 0)).toBe(true)
			expect(Rules.gap(function(_, z)
				return if z < -40 and z > -80 then 16 else 20, if z < -40 and z > -80 then 19 else nil
			end, 0, 20, 0, 0)).toBe(true)
			expect(Rules.gap(function(_, z)
				return if z < -100 then 45 else 20
			end, 0, 20, 0, 0)).toBe(true)
		end)

		it("the spring throws whoever steps into it, not who passes or flies over", function()
			expect(Rules.spring(3, 3, 0, 26)).toBe(true)
			expect(Rules.spring(12, 0, 0, 26)).toBe(false)
			expect(Rules.spring(0, 0, 30, 26)).toBe(false)
			expect(Rules.spring(20, 0, 0, 96)).toBe(true) -- a larger one is wider
		end)
	end)

	describe("Press, the medal", function()
		it("hangs on the one she rides, everybody hears of it, once", function()
			local w = world()
			expect((w.press:Do(w.p, "medal"))).toBe(true)
			expect({ w.line.medal, w.save.medals.m1.kind }).toEqual({ 0, "jump" })
			expect(w.global.medals.m_7_1).toEqual({ kind = "jump", land = "jelly", size = 2 })
			w.line.medal = 1
			local ok, why = w.press:Do(w.p, "medal")
			expect({ ok, why, w.line.medal }).toEqual({ false, "It wears one already.", 1 })
			w.press:Go(w.p)
			expect(w.global.medals).toEqual({})
			w.press:Come(w.p)
			expect(w.global.medals.m_7_1.kind).toBe("jump")
		end)

		it("is not spent on somebody else's, on nobody, without a picture or without a medal", function()
			local w = world()
			w.lead = nil
			expect((w.press:Do(w.p, "medal"))).toBe(false)
			w.lead = "m_8_1"
			expect((w.press:Do(w.p, "medal"))).toBe(false)
			w.lead = "m_7_2"
			expect((w.press:Do(w.p, "medal"))).toBe(false)
			expect(w.line.medal).toBe(1)
			w.lead, w.line.medal = "m_7_1", 0
			expect((w.press:Do(w.p, "medal"))).toBe(false)
			expect(w.global.medals).toEqual({})
		end)
	end)

	describe("Press, the dominoes", function()
		it("twelve bricks of home stand before her; one set, one row", function()
			local w = world()
			w.at.z = 24
			local ok, news = w.press:Do(w.p, "dominoes")
			expect({ ok, news.n, #w.added, w.added[1].recipe }).toEqual({ true, 12, 12, "home_brick" })
			expect((w.press:Do(w.p, "dominoes"))).toBe(false)
			expect(#w.added).toBe(12)
		end)

		it(
			"not on somebody else's ranch, not on a full one, not where no row fits: they stay on the line",
			function()
				local w = world()
				w.at.z, w.owner = 24, false
				expect((w.press:Do(w.p, "dominoes"))).toBe(false)
				w.owner = true
				for i = 1, 100 do -- step 4 holds 110
					w.pieces["x" .. i] = { recipe = "home_brick", x = 0, z = 0, size = 1 }
				end
				local ok, why = w.press:Do(w.p, "dominoes")
				expect({ ok, why }).toEqual({ false, "The hill is full. Put something away first." })
				w.pieces = {}
				for x = -40, 40, 8 do
					for z = -40, 40, 8 do
						w.pieces["y" .. x .. "_" .. z] = { recipe = "work_oven", x = x, z = z, size = 1 }
					end
				end
				expect((w.press:Do(w.p, "dominoes"))).toBe(false)
				expect({ w.line.dominoes, #w.added }).toEqual({ 1, 0 })
			end
		)
	end)

	describe("Press, stones against stars", function()
		local function shop(stars)
			local w = world()
			w.owner = false
			w.pieces.s = { recipe = "work_press", x = 10, z = 0, size = 1 }
			w.stars = stars
			return w
		end

		it("ten a day at each price, then none; the next day from the start", function()
			local w = shop(100000)
			local paid = {}
			for i = 1, 30 do
				local ok, news = w.press:Stone(w.p)
				expect({ i, ok, news.price }).toEqual({ i, true, ({ 150, 300, 600 })[(i - 1) // 10 + 1] })
				paid[#paid + 1] = news.price
			end
			local ok, news = w.press:Stone(w.p)
			expect({ ok, news.done, w.stones, w.stars }).toEqual({ true, true, 30, 100000 - 10500 })
			w.now += 86400
			expect(select(2, w.press:Stone(w.p)).price).toBe(150)
		end)

		it(
			"never out of the stars of the next step, not from afar, not with nobody at it, not without a press",
			function()
				-- step 4, the next one costs 4,000
				local w = shop(4149)
				local ok, news = w.press:Stone(w.p)
				expect({ ok, news.short, w.stars, w.stones }).toEqual({ true, true, 4149, 0 })
				w.stars = 4150
				expect(select(2, w.press:Stone(w.p)).price).toBe(150)
				expect({ w.stars, w.stones }).toEqual({ 4000, 1 })
				w.stars, w.far = 9000, true
				expect((w.press:Stone(w.p))).toBe(false)
				w.far, w.idle = false, true
				expect((w.press:Stone(w.p))).toBe(false)
				w.idle, w.pieces.s = false, nil
				expect((w.press:Stone(w.p))).toBe(false)
				expect({ w.stars, w.stones }).toEqual({ 9000, 1 })
			end
		)
	end)

	describe("Press, the bridge", function()
		local function ready()
			local w = world()
			w.owner = false
			w.pieces.b = { recipe = "made_bridge", size = 3 }
			w.press:Fresh(w.p)
			return w
		end

		it(
			"is laid from her feet, the great one in the yard becomes small, and it is gone after a day",
			function()
				local w = ready()
				local ok, news = w.press:Do(w.p, "bridge")
				expect({ ok, news.till }).toEqual({ true, 1000 + Config.BRIDGE.seconds })
				expect({ w.pieces.b.size, w.save.bridge }).toEqual({ 0, nil })
				local row = w.global.bridges.u7
				expect({ row.x, row.y, row.z, row.rise }).toEqual({ 0, 20, -60, 10 })
				-- asked again: the same one, not a second
				w.at = { x = 500, y = 20, z = 0, r = 0 }
				local again, same = w.press:Do(w.p, "bridge")
				expect({ again, same.till, w.global.bridges.u7.z }).toEqual({ true, news.till, -60 })
				w.press:Go(w.p)
				expect(w.global.bridges.u7).toBeNil()
				w.press:Come(w.p) -- it lies there again, on whatever server
				expect(w.global.bridges.u7.z).toBe(-60)
				w.now += Config.BRIDGE.seconds + 1
				w.press:Step()
				expect(w.global.bridges.u7).toBeNil()
				expect((w.press:Do(w.p, "bridge"))).toBe(false) -- used up
			end
		)

		it("not without one, not twice, not while small, not over a home, not in a fight", function()
			local w = world()
			w.owner = false
			expect((w.press:Do(w.p, "bridge"))).toBe(false)
			w.pieces.b = { recipe = "made_bridge", size = 3 }
			expect((w.press:Do(w.p, "bridge"))).toBe(false) -- nobody made this one whole
			w.press:Fresh(w.p)
			w.pieces.b.size = 1
			expect((w.press:Do(w.p, "bridge"))).toBe(false)
			w.pieces.b.size, w.busy = 3, "ring"
			expect((w.press:Do(w.p, "bridge"))).toBe(false)
			w.busy, w.homes["0 -120"] = nil, true
			local ok, why = w.press:Do(w.p, "bridge")
			expect({ ok, why }).toEqual({ false, "Not over a home." })
			expect({ w.save.bridge, w.global.bridges.u7 }).toEqual({ "fresh" })
		end)

		it("shrinking that does not work at once is tried again", function()
			local w = ready()
			w.stuck = true
			expect((w.press:Do(w.p, "bridge"))).toBe(true)
			expect(w.save.bridge).toBe("laid")
			w.stuck = false
			w.press:Step()
			expect({ w.save.bridge, w.pieces.b.size }).toEqual({ nil, 0 })
		end)

		it("each new one who crosses waves once; not the owner, not who walks underneath", function()
			local w = ready()
			w.press:Do(w.p, "bridge")
			local under, over = { UserId = 9 }, { UserId = 8 }
			w.at = { x = 0, y = 30, z = -60, r = 0 }
			w.others =
				{ [w.p] = w.at, [under] = { x = 0, y = 2, z = -60 }, [over] = { x = 0, y = 31, z = -60 } }
			w.press:Step()
			w.press:Step()
			expect(#w.fired).toBe(1)
			expect({ w.fired[1][1] == w.p, w.fired[1][2], w.fired[1][3].user }).toEqual({ true, "Waved", 8 })
		end)
	end)
end
