-- The server of the cords with the real ledger of lights: who may pull what, and what comes of it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Pull = t.Shared("Plush", "Config"), t.Shared("Plush", "Pull")
	local Print, Wash = t.Shared("Plush", "Print"), t.Shared("Plush", "Wash")

	local function world()
		local where, taken, out, puts = {}, {}, {}, {}
		local Mount = {
			Where = function(_, p)
				return where[p]
			end,
			Lead = function(_, p)
				return "m_" .. p.UserId .. "_1"
			end,
			Behind = function() end,
			Busy = function(_, p)
				return taken[p]
			end,
			Take = function(_, p, why)
				if taken[p] then
					return false
				end
				taken[p] = why
				return true
			end,
			Give = function(_, p, why)
				if taken[p] == why then
					taken[p] = nil
				end
			end,
			Put = function(_, p, x, y, z, why)
				where[p] = { x = x, y = y, z = z, r = 0, land = "plush" }
				table.insert(puts, { why = why, x = x, y = y, z = z })
			end,
		}
		local h = t.TestKernel.new({
			systems = { "big", "plush" },
			stubs = {
				Mount = Mount,
				Friends = {
					Out = function(_, p)
						return out[p] or {}
					end,
				},
				Land = {
					Floor = function()
						return 24
					end,
					Height = function()
						return 24
					end,
					RegisterTop = function() end,
				},
			},
		})
		local Big = h:System("Big")
		Big:RegisterKind("m", {
			Look = function(key)
				local user = string.match(key, "^m_(%d+)_")
				return { natural = 0, cap = 3, owner = tonumber(user), purse = "hand", may = true }
			end,
		})
		local w: any = { h = h, Big = Big, where = where, taken = taken, out = out, puts = puts }
		local walkers, watcher = {}, nil
		function w.put(p, x, z, y)
			local wx, wz = Config.at(x, z)
			where[p] = { x = wx, y = y or 24, z = wz, r = 0, land = "plush" }
		end
		function w.join(size)
			local p = h:Join()
			watcher = watcher or p
			for _, why in
				{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
			do
				Big:Grant(p, why)
			end
			w.put(p, 0, 0)
			w.size(p, size)
			return p
		end
		function w.size(p, size)
			expect((Big:SetSize(p, "m_" .. p.UserId .. "_1", size))).toBe(true)
		end
		function w.cord(id)
			return h:System("Plush"):Out(id)
		end
		function w.stand(p, id)
			local row = Config.ById[id]
			w.put(p, row.x, row.z, 24 + (row.up or 0))
		end
		-- Grabs it and from then on walks away from it as far as it lets her.
		function w.pull(p, id, seconds)
			w.stand(p, id)
			local answer = h:Call(p, "Plush.Grab", { cord = id })
			walkers[p] = if answer.slips then nil else id
			w.go(seconds or 0)
			return answer
		end
		function w.go(seconds)
			for _ = 1, math.floor(seconds / 0.1 + 0.5) do
				for p, id in walkers do
					local row, size = Config.ById[id], Big:Size("m_" .. p.UserId .. "_1")
					local state = Pull.new(row)
					state.out = w.cord(id)
					local x, z, far = Pull.leash(state, Config.WIDE[size + 1])
					local dir = row.dir or { 0, 1 }
					w.put(p, x + dir[1] * far, z + dir[2] * far, 24 + (row.up or 0))
				end
				h:Advance(0.1)
			end
		end
		function w.stop(p)
			walkers[p] = nil
		end
		function w.global()
			return h:Client(watcher).global.Plush
		end
		return w
	end

	describe("Plush, server", function()
		it("lets a hill open the zip and a house one yard of it; from afar nobody", function()
			local w = world()
			local p = w.join(3)
			w.put(p, 300, 300)
			w.h:Reject(p, "Plush.Grab", { cord = "zip" })
			w.go(1)
			w.pull(p, "zip", 3)
			expect(w.cord("zip") >= 0.99).toBe(true)
			local q = world()
			local small = q.join(2)
			q.pull(small, "zip", 3)
			expect(math.abs(q.cord("zip") - 0.08) < 0.01).toBe(true)
		end)

		it("shows a cord only while something is with it", function()
			local w = world()
			local p = w.join(1)
			w.pull(p, "line_spools", 3)
			expect(w.global().cords.line_spools.by["u" .. p.UserId]).toBe(true)
			w.stop(p)
			w.h:Call(p, "Plush.Let", {})
			w.go(1)
			expect(w.global().cords.line_spools).toBe(nil)
		end)

		it("takes the cord away from whoever rides off or is taken", function()
			local w = world()
			local p = w.join(1)
			w.pull(p, "line_spools", 1)
			w.stop(p)
			w.put(p, 300, 0)
			w.go(0.3)
			expect(w.h:Session(p, "Plush").cord).toBe(false)
		end)

		it("closes the footprint with a kitten and two friends who stand there, once for ever", function()
			local w = world()
			local p, prints = w.join(0), 0
			w.h.kernel.Bus:Subscribe("Plush.Print", function()
				prints += 1
			end)
			local wx, wz = Config.at(0, 0)
			local a, b = Config.ById.print_2, Config.ById.print_3
			w.out[p] = {
				{ id = "2", key = "m_9_2", size = 1, x = wx + a.x + 5, z = wz + a.z },
				{ id = "3", key = "m_9_3", size = 2, x = wx + b.x, z = wz + b.z - 8 },
			}
			for _ = 1, 2 do
				w.pull(p, Print.CORDS[1], 4)
				w.stop(p)
				w.go(3)
			end
			expect(prints).toBe(1)
			expect(w.h:Section(p, "Plush").print).toBe(true)
		end)

		it("kicks whoever rubs the toe and puts her down where her size lands", function()
			for size, spot in { [0] = Config.TOE.kicks[1], [1] = Config.TOE.kicks[2] } do
				local w = world()
				local p = w.join(size)
				local flew = false
				for i = 1, 60 do
					if w.taken[p] == "kick" then
						flew = true
					elseif not flew then
						w.put(p, Config.TOE.x + (i % 2) * 4, Config.TOE.z)
					end
					w.go(0.1)
				end
				expect(flew).toBe(true)
				w.go(2)
				local x, z = Config.at(spot.x, spot.z)
				expect(w.where[p].x == x and w.where[p].z == z and w.taken[p] == nil).toBe(true)
			end
		end)

		it("does not kick whoever stands still under it", function()
			local w = world()
			local p = w.join(1)
			w.put(p, Config.TOE.x, Config.TOE.z)
			w.go(8)
			expect(#w.puts).toBe(0)
		end)

		it("washes: a horse opens, goes in, holds on, and flies out at the back wet", function()
			local w, held = world(), 0
			local p = w.join(1)
			w.pull(p, "washer", 2)
			expect(w.global().wash ~= false).toBe(true)
			w.stop(p)
			w.h:Call(p, "Plush.Let", {})
			w.put(p, Config.WASH.mouth.x, Config.WASH.mouth.z)
			w.go(0.3)
			expect(w.taken[p]).toBe("wash")
			expect(w.puts[1].y).toBe(0)
			for _ = 1, (Config.WASH.door + 7 * Config.WASH.round + 0.5) * 10 do
				w.go(0.1)
				local wash = w.global().wash
				if wash then
					local _, _, share = Wash.phase({ shuts = wash.shuts }, w.h.adapters.Clock.Unix())
					if share > 0.65 and share < 0.75 then
						held = math.max(held, w.h:Call(p, "Plush.Hold").held)
					end
				end
			end
			expect(held).toBe(7)
			expect(w.taken[p]).toBe(nil)
			expect(w.global().wash).toBe(false)
			local x, z = Config.at(Config.WASH.out.x, Config.WASH.out.z)
			expect(w.where[p].x == x and w.where[p].z == z).toBe(true)
		end)

		it(
			"lets the sheep win against a horse, and a duck go along until its string is pulled again",
			function()
				local w = world()
				local p, over = w.join(1), nil
				w.h.kernel.Bus:Subscribe("Plush.Tug", function(_, news)
					over = news.won
				end)
				w.put(p, Config.TUG.x, Config.TUG.z)
				w.h:Call(p, "Plush.Grab", { cord = "tug" })
				w.h:Call(p, "Plush.Lean", { walk = true })
				w.go(15)
				expect(over).toBe(false)
				w.pull(p, "duck_1", 2)
				expect(w.h:System("Plush"):Follows(p)).toBe("duck_1")
				w.stop(p)
				w.go(2)
				w.pull(p, "duck_1", 2)
				expect(w.h:System("Plush"):Follows(p)).toBe(false)
			end
		)

		it("lets go of whoever turns small on a taut cord that springs", function()
			local w = world()
			local p = w.join(1)
			w.pull(p, "line_spools", 3)
			w.stop(p)
			w.size(p, 0)
			expect(w.h:Session(p, "Plush").cord).toBe(false)
		end)

		it("costs nothing while nobody is in the land, and little with twenty", function()
			local w = world()
			local all = {}
			for i = 1, 20 do
				all[i] = w.join(1)
				w.pull(all[i], Config.Cords[i % 8 + 4].id, 0)
			end
			local start = os.clock()
			w.go(5)
			expect((os.clock() - start) / 50 < 0.02).toBe(true)
		end)
	end)
end
