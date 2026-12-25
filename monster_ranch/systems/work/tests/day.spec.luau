-- An evening and a morning: her lights go into what she has made, she sleeps on it, and gets them back when it is made small.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Day = t.Server("Work", "Day")
	local Big = t.Content("Big")

	-- A home of `lights`, the real rules of work, and as little else as there can be.
	local function world(lights)
		local p = { UserId = 7 }
		local w = { p = p, time = 1000, size = {}, team = { "m1" }, lights = lights }
		local save = { places = {}, crate = {}, line = {}, at = 0, first = true }
		local pieces = {
			p1 = { recipe = "work_garden", x = -10, z = 0, turn = 0, size = 1 },
			p2 = { recipe = "work_mill", x = 10, z = 0, turn = 0, size = 1 },
			p3 = { recipe = "work_oven", x = 0, z = 12, turn = 0, size = 1 },
		}
		local monsters = {
			m1 = { line = "cometkit" }, -- the trick of the oven
			m2 = { line = "budling" },
			m3 = { line = "inklet" },
		}
		local day
		local global = { crews = {}, heaps = {}, lines = {} }
		local function key(id)
			return "m_7_" .. string.sub(id, 2)
		end
		local function piece(k)
			return pieces["p" .. (string.match(k, "^h_7_(%d+)$") or "")]
		end
		local function free()
			local n = w.lights
			for k, size in w.size do
				if not table.find(w.team, "m" .. (string.match(k, "^m_7_(%d+)$") or "")) then
					n -= Big.cost(size)
				end
			end
			return n
		end
		local Bigs = {}
		function Bigs:Size(k)
			return w.size[k] or 0
		end
		function Bigs:Free()
			return free()
		end
		function Bigs:SetSize(_, k, size)
			local was = w.size[k] or 0
			if Big.cost(size) - Big.cost(was) > free() then
				return false
			end
			w.size[k] = size
			if piece(k) then
				piece(k).size = size
				day:Stands(p)
			else
				day:Sized(p, day:Where(p, "m" .. string.match(k, "%d+$")), size)
			end
			return true
		end
		function Bigs:Pour(_, from, to, size)
			local was = w.size[from]
			w.size[from] = 0
			if Bigs:SetSize(p, to, size) then
				return true
			end
			w.size[from] = was
			return false
		end
		local ctx = {}
		function ctx:Section()
			return save
		end
		function ctx:Session()
			return w
		end
		function ctx:Global()
			return global
		end
		function ctx:Now()
			return w.time
		end
		function ctx:Dirty() end
		ctx.DirtySession, ctx.DirtyGlobal = ctx.Dirty, ctx.Dirty
		day = Day.new(ctx, {
			Big = Bigs,
			Home = {
				Pieces = function()
					return pieces
				end,
				Step = function()
					return 2
				end,
				Find = function(_, _, recipe)
					for slot, one in pieces do
						if one.recipe == recipe then
							return slot, one
						end
					end
					return nil
				end,
				Add = function(_, _, recipe, x, z, turn)
					if w.full then
						return nil
					end
					pieces.p9 = { recipe = recipe, x = x, z = z, turn = turn, size = 0 }
					return "p9"
				end,
			},
			Friends = {
				Get = function(_, _, id)
					return monsters[id]
				end,
				Team = function()
					return table.clone(w.team)
				end,
				Key = function(_, _, id)
					return key(id)
				end,
				Holds = function(_, _, id)
					return if id == "m1" then 3 else 2
				end,
				Leave = function(_, _, id)
					if #w.team > 1 then
						table.remove(w.team, table.find(w.team, id))
						w.size[key(id)] = 0
						day:Again(p)
						return true
					end
					return false
				end,
			},
		})
		day:Come(p)
		function w.wait(hours)
			w.time += hours * 3600
			day:Again(p)
		end
		function w.away(hours)
			day:Go(p)
			w.time += hours * 3600
			day:Come(p)
		end
		function w.show(place, id, size)
			w.team = { id, "m9" }
			w.size[key(id)] = size
			day:Show(p, place, id)
		end
		w.day, w.save, w.pieces, w.crews = day, save, pieces, global.crews
		return w
	end

	describe("The day of work", function()
		it(
			"Mama as a hill at the oven: in the morning a cake as large as a hill, and she sleeps on it",
			function()
				local w = world(8)
				w.show("oven", "m1", 3)
				expect(w.size.m_7_1).toBe(3)
				w.away(2.5) -- the very first one does not need its eight hours
				expect(w.pieces.p9.recipe).toBe("made_cake")
				expect(w.pieces.p9.size).toBe(3)
				expect(w.size.m_7_1).toBe(0)
				local row = w.crews.u7.oven
				expect({ row.size, row.done, row.on }).toEqual({ 0, 3, "p9" })
				expect(row.name).toBeNil() -- her name for him is nobody else's business
				expect(w.save.first).toBe(false)
				-- Asleep she makes nothing more, however long it takes.
				w.away(100)
				expect(w.pieces.p9.size).toBe(3)
				-- Small again: she gets up as the hill she was, and begins the next one.
				w.day.Big:SetSize(w.p, "h_7_9", 0)
				expect(w.size.m_7_1).toBe(3)
				expect({ w.save.places.oven.done, w.save.places.oven.on }).toEqual({})
				w.wait(1)
				expect(w.save.places.oven.work > 0).toBe(true)
				-- And the same cake grows again: there is never a second one.
				w.away(20)
				expect(w.pieces.p9.size).toBe(3)
			end
		)

		it("a small one waits on its table for a peg, then the next is begun", function()
			local w = world(4)
			w.show("mill", "m2", 0)
			w.wait(0.4)
			expect(w.save.places.mill.done).toBe(0)
			w.wait(5)
			expect(w.day:Take(w.p)).toEqual({ { id = "pinwheel", uses = w.save.line.pinwheel } })
			expect(w.save.places.mill.done).toBe(nil)
			expect(w.day:Take(w.p)).toEqual({})
		end)

		it(
			"the lantern: slid from afar, she stays at home, and nobody is lent light that is not there",
			function()
				local w = world(8)
				w.show("oven", "m1", 0)
				w.show("mill", "m2", 0)
				w.team, w.size.m_7_1 = { "m1", "m9" }, 2 -- she is out with her player just now
				w.day:Again(w.p)
				expect(w.crews.u7.oven.away).toBe(true)
				expect((w.day:Tonight(w.p, "mill", 3))).toBe(false) -- three memories are not enough for a hill
				expect(w.day:Tonight(w.p, "oven", 3)).toBe(true)
				expect(w.team).toEqual({ "m9" })
				expect({ w.size.m_7_1, w.save.places.oven.size }).toEqual({ 3, 3 })
				expect((w.day:Tonight(w.p, "mill", 1))).toBe(false) -- all eight are in her
				expect(w.day:Tonight(w.p, "oven", 2)).toBe(true)
				expect(w.day:Tonight(w.p, "mill", 1)).toBe(true)
				expect((w.day:Tonight(w.p, "garden", 1))).toBe(false)
			end
		)

		it("the only one who walks with her is told its size and goes to work when she leaves", function()
			local w = world(8)
			w.show("oven", "m1", 0)
			w.team = { "m1" }
			w.day:Again(w.p)
			expect(w.day:Tonight(w.p, "oven", 3)).toBe(true)
			expect(w.team).toEqual({ "m1" })
			w.away(2.5)
			expect(w.pieces.p9 and w.pieces.p9.recipe).toBe("made_cake")
		end)

		it("the morning tells what is new, and only that", function()
			local w = world(8)
			w.show("oven", "m1", 3)
			expect(w.morning).toBe(false)
			w.away(0.1)
			expect(w.morning).toBe(false)
			w.away(3)
			expect(w.morning).toEqual({ works = { { place = "oven", size = 3 } }, short = false })
			w.save.mornings = 3
			w.away(3) -- she was gone again before she had seen it
			expect(w.morning).toEqual({ works = { { place = "oven", size = 3 } }, short = true })
			w.save.woke = nil -- what Work.Seen does
			w.away(3)
			expect(w.morning).toBe(false) -- the cake is no news any more
		end)

		it("a kitten that has nearly finished does not become a hill that has", function()
			local w = world(8)
			w.show("mill", "m2", 0)
			w.wait(0.2)
			local work = w.save.places.mill.work
			w.day.Big:SetSize(w.p, "m_7_2", 3)
			expect(w.save.places.mill.size).toBe(3)
			expect(w.save.places.mill.work < work / 20).toBe(true)
		end)

		it(
			"whoever has been along goes on as large as it was there, or as large as there is light for",
			function()
				local w = world(8)
				w.show("mill", "m2", 2)
				local function along(size: number)
					w.team = { "m1", "m2" }
					w.day:Again(w.p)
					w.day.Big:SetSize(w.p, "m_7_2", size)
				end
				local function home()
					w.team = { "m1" }
					w.day.Big:SetSize(w.p, "m_7_2", 0) -- it gives her back the lights of her hand
					w.day:Again(w.p)
				end
				along(0)
				home()
				expect({ w.size.m_7_2, w.save.places.mill.size, w.crews.u7.mill.size }).toEqual({ 2, 2, 2 })
				along(1)
				home()
				expect({ w.size.m_7_2, w.save.places.mill.size }).toEqual({ 2, 2 })
				along(0)
				w.lights = 1 -- meanwhile somebody else has them
				home()
				expect({ w.size.m_7_2, w.save.places.mill.size }).toEqual({ 1, 1 })
				-- and at its place it can still be made another size
				w.day.Big:SetSize(w.p, "m_7_2", 0)
				expect(w.save.places.mill.size).toBe(0)
			end
		)

		it("nobody works larger than there is light for", function()
			local w = world(3)
			w.show("oven", "m1", 3) -- the hand had eight, the home has three
			expect(w.save.places.oven.size).toBe(2)
			w.team = { "m2" }
			w.save.places.garden = { id = "m2", size = 3, since = 1, work = 0 } -- she walks along as a hill
			w.away(1)
			expect(w.save.places.garden.size).toBe(0)
		end)

		it("no room for something great: she sits beside it until there is", function()
			local w = world(8)
			w.full = true
			w.show("oven", "m1", 3)
			w.away(3)
			expect({ w.save.places.oven.done, w.save.places.oven.on }).toEqual({ 3 })
			expect(w.size.m_7_1).toBe(3)
			w.full = false
			w.wait(0.01)
			expect(w.pieces.p9.size).toBe(3)
			expect(w.size.m_7_1).toBe(0)
		end)

		it("only as many work as the step of the home says, who came first", function()
			local w = world(9)
			w.show("mill", "m2", 0)
			w.time += 1
			w.show("garden", "m3", 0)
			w.time += 1
			w.show("oven", "m1", 0)
			w.wait(0.1)
			local n = 0
			for _ in w.speed do
				n += 1
			end
			expect(n).toBe(3) -- step 2
			w.day:Rest(w.p, "mill")
			expect(w.day:Works(w.p, "mill")).toBe(false)
		end)
	end)
end
