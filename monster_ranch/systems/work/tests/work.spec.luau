-- One place, one work each time, in the real server: shown, finished, taken to the line; a great one stands in the yard with her light in it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Tables = t.Shared("Work", "Tables")
	local Rounds = t.Shared("Work", "Rounds")

	local function boot()
		local monsters = {
			m1 = { line = "cometkit", stuff = "ink", coat = false, hat = false, name = "" },
			m2 = { line = "budling", stuff = "ink", coat = false, hat = false, name = "Bud" },
			m3 = { line = "inklet", stuff = "ink", coat = false, hat = false, name = "" },
		}
		local sky = "clear"
		local at, team = {}, { "m2", "m1" }
		local posts = {}
		local h
		local function key(user, id)
			return "m_" .. user .. "_" .. string.sub(id, 2)
		end
		local Friends = {
			List = function()
				return { "m1", "m2", "m3" }
			end,
			Team = function()
				return table.clone(team)
			end,
			Get = function(_, _, id)
				return monsters[id]
			end,
			Remember = function()
				return 1
			end,
			Key = function(_, p, id)
				return key(p.UserId, id)
			end,
			Of = function(_, body)
				local user, n = string.match(body, "^m_(%d+)_(%d+)$")
				return tonumber(user), n and "m" .. n
			end,
			RegisterPost = function(_, _, fn)
				table.insert(posts, fn)
			end,
		}
		function Friends:Order(_, ids)
			table.clear(team)
			for _, id in ids do
				table.insert(team, id)
			end
			return true
		end
		function Friends:Leave(p, id)
			h:System("Big"):SetSize(p, key(p.UserId, id), 0)
			table.remove(team, table.find(team, id))
			return true
		end
		h = t.TestKernel.new({
			systems = { "big", "bag", "home", "work" },
			stubs = {
				Land = {
					Height = function()
						return 20
					end,
					WeatherAt = function()
						return sky
					end,
				},
				Mount = {
					Where = function()
						return at.x and at or nil
					end,
					Near = function(_, _, x, z, reach)
						return at.x ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 < reach * reach
					end,
					Lead = function(_, p)
						return team[1] and key(p.UserId, team[1])
					end,
					Busy = function()
						return nil
					end,
				},
				Friends = Friends,
			},
		})
		h:System("Big"):RegisterKind("m", {
			Look = function(body)
				local user, id = Friends:Of(body)
				local p = user and h.kernel:PlayerByUserId(user)
				if not p or not monsters[id] then
					return nil
				end
				local home = false
				for _, fn in posts do
					home = home or not table.find(team, id) and fn(p, id)
				end
				return {
					natural = 0,
					cap = 3,
					owner = user,
					purse = if home then "home" else "hand",
					may = true,
				}
			end,
		})
		local w = { h = h, at = at, team = team, key = key, monsters = monsters }
		function w.sky(now)
			sky = now
		end
		function w.go(p, place)
			local _, piece = h:System("Home"):Find(p, "work_" .. place)
			at.x, at.z = h:System("Home"):Spot(p, piece.x, piece.z)
		end
		return w
	end

	describe("Work, server", function()
		it("a pinwheel at the mill: shown from there, by the one she rides, and taken once", function()
			local w = boot()
			local h = w.h
			local p, Work = h:Join(), h:System("Work")
			expect(h:Reject(p, "Work.Show", { place = "mill", id = "m2" })).toBe("It is too far away.")
			w.go(p, "mill")
			h:Advance(1.1)
			expect(h:Reject(p, "Work.Show", { place = "mill", id = "m1" })).toBe("Ride it there first.")
			h:Advance(1.1)
			expect(h:Call(p, "Work.Show", { place = "mill", id = "m2" })).toEqual({
				size = 0,
				hours = Tables.TIME[1],
			})
			expect(Work:Busy(p, "m2")).toBe("mill")
			h:Advance(1)
			expect(h:Client(p).global.Work.crews["u" .. p.UserId].mill.line).toBe("budling")
			expect(h:Call(p, "Work.Fetch").works).toEqual({}) -- not yet
			h:Advance(40) -- the very first one is quick
			expect(h:Call(p, "Work.Fetch").works).toEqual({ { id = "pinwheel", uses = 1 } })
			h:Advance(1.1)
			expect(h:Call(p, "Work.Fetch").works).toEqual({})
			expect(Work:Line(p)).toEqual({ pinwheel = 1 })
			expect(Work:Use(p, "pinwheel")).toBe(true)
			expect(Work:Use(p, "pinwheel")).toBe(false)
			h:Advance(60)
			expect(h:Call(p, "Work.Fetch").works).toEqual({}) -- the second takes its time
			p = h:Rejoin(p, 1800)
			h:Advance(1.1)
			expect(#h:Call(p, "Work.Fetch").works).toBe(1)
		end)

		it(
			"a round is worth something once a game day at each place, whoever is shown there meanwhile",
			function()
				local w = boot()
				local h = w.h
				local p = h:Join()
				local save = h:Section(p, "Work")
				w.go(p, "mill")
				local function round()
					h:Advance(1.1)
					h:Call(p, "Work.Show", { place = "mill", id = "m2" })
					h:Advance(1.1)
					h:Call(p, "Work.Join", { place = "mill" })
					h:Advance(Rounds.LEAST + 1)
					return h:Call(p, "Work.Joined", { place = "mill" }).gave
				end
				save.soon = false
				expect(round()).toBe("done")
				h:Advance(1.1)
				expect(#h:Call(p, "Work.Fetch").works).toBe(1)
				table.insert(w.team, 1, "m2")
				expect(round()).toBe(false)
				expect(save.places.mill.done).toBeNil()
			end
		)

		it("the weather over the ranch gives a note, and somebody of a lost family works on", function()
			local w = boot()
			local h = w.h
			local p = h:Join()
			w.go(p, "mill")
			h:Advance(1.1)
			h:Call(p, "Work.Show", { place = "mill", id = "m2" })
			h:Advance(21)
			local before = h:Session(p, "Work").speed.mill
			w.sky("ember")
			h:Advance(21)
			expect(math.abs(h:Session(p, "Work").speed.mill - before - Tables.NOTE) < 0.01).toBe(true)
			w.monsters.m2.line = "nobody_knows_it"
			h:Advance(21)
			expect(h:Session(p, "Work").speed.mill > 0).toBe(true)
		end)

		it("a house at the oven: the light of the baker stands in the yard until it is made small", function()
			local w = boot()
			local h = w.h
			local p = h:Join()
			local Home, Big, Bag = h:System("Home"), h:System("Big"), h:System("Bag")
			-- An oven costs stars, and what is not there yet cannot be built.
			expect(h:Reject(p, "Work.Build", { place = "oven", have = 1 })).toBe("Not enough for that yet.")
			Bag:Add(p, "star", "all", 500, "test")
			h:Advance(1.1)
			expect(h:Reject(p, "Work.Build", { place = "copier", have = 1 })).toBe("Not just now.")
			h:Advance(1.1)
			h:Call(p, "Work.Build", { place = "oven", have = 1 })
			w.go(p, "oven")
			table.remove(w.team, 1)
			local her = w.key(p.UserId, "m1")
			h:Advance(1.1)
			expect(h:Call(p, "Work.Show", { place = "oven", id = "m1" }).size).toBe(0)
			expect(Big:SetSize(p, her, 2)).toBe(true)
			expect(h:Section(p, "Work").places.oven.size).toBe(2)
			local free = Big:Free(p, "home")
			p = h:Rejoin(p, 7 * 3600)
			h:Advance(1)
			local slot, piece = Home:Find(p, "made_party")
			expect(piece and piece.size).toBe(2)
			expect(Big:Size(her)).toBe(0)
			expect(Big:Free(p, "home")).toBe(free) -- the same three lights, somewhere else
			local row = h:Client(p).global.Work.crews["u" .. p.UserId].oven
			expect({ row.size, row.done, row.on }).toEqual({ 0, 2, slot })
			expect(Big:SetSize(p, "h_" .. p.UserId .. "_" .. string.sub(slot, 2), 0)).toBe(true)
			expect(Big:Size(her)).toBe(2)
			expect(h:Section(p, "Work").places.oven.done).toBeNil()
		end)

		it("a night for the film: she never leaves the server and finds a morning", function()
			local w = boot()
			local h = w.h
			local p, Work = h:Join(), h:System("Work")
			h:System("Bag"):Add(p, "star", "all", 500, "test")
			h:Advance(1.1)
			h:Call(p, "Work.Build", { place = "oven", have = 1 })
			h:Section(p, "Work").places = { oven = { id = "m3", size = 2, since = 1, work = 0 } }
			Work:_night(p, 0)
			h:Advance(1)
			expect(h:Client(p).global.Work.crews["u" .. p.UserId].oven.size).toBe(2)
			expect(h:Session(p, "Work").morning).toBe(false)
			Work:_night(p, 9 * 3600)
			h:Advance(1)
			expect(h:Session(p, "Work").morning.works).toEqual({ { place = "oven", size = 2 } })
			expect(h:System("Home"):Find(p, "made_party") ~= nil).toBe(true)
			-- She did not come home in this visit: it waits for her until she has seen it.
			p = h:Rejoin(p, 100)
			h:Advance(1)
			expect(h:Session(p, "Work").morning.works).toEqual({ { place = "oven", size = 2 } })
			h:Call(p, "Work.Woken")
			p = h:Rejoin(p, 100)
			h:Advance(1)
			expect(h:Session(p, "Work").morning).toBe(false)
		end)

		it(
			"the press: built like any place, the spring in the yard, what hangs on the line used once, stones paid with",
			function()
				local w = boot()
				local h = w.h
				local p = h:Join()
				local Home, Big, Bag, Work =
					h:System("Home"), h:System("Big"), h:System("Bag"), h:System("Work")
				Bag:Add(p, "star", "all", 500, "test")
				h:Advance(1.1)
				expect(h:Reject(p, "Work.Build", { place = "copier", have = 1 })).toBe("Not just now.") -- still shut
				h:Advance(1.1)
				h:Call(p, "Work.Build", { place = "press", have = 1 })
				expect(Bag:Count(p, "star", "all")).toBe(200) -- its own price, however many stand
				w.go(p, "press")
				table.remove(w.team, 1)
				h:Advance(1.1)
				h:Call(p, "Work.Show", { place = "press", id = "m1" })
				expect(Big:SetSize(p, w.key(p.UserId, "m1"), 2)).toBe(true)
				p = h:Rejoin(p, 7 * 3600)
				h:Advance(1)
				local _, piece = Home:Find(p, "made_spring")
				expect(piece and piece.size).toBe(2)
				local save = h:Section(p, "Work")
				-- Stones: whole ones, all or none.
				save.crate.stone = 5.5
				expect({ Work:Stones(p), Work:Pay(p, 6), Work:Pay(p, 3), Work:Stones(p) }).toEqual({
					5,
					false,
					true,
					2,
				})
				expect(Work:Pay(p, -1)).toBe(false)

				-- Dominoes: not without them, not away from home, twelve bricks once.
				local function bricks()
					local n = 0
					for _, one in Home:Pieces(p) do
						n += if one.recipe == "home_brick" then 1 else 0
					end
					return n
				end
				local x, z = Home:Spot(p, 0, 24)
				w.at.x, w.at.y, w.at.z, w.at.r = x, 20, z, 0
				local frame = Home:Frame(p)
				w.at.r = math.atan2(-frame.LookVector.X, -frame.LookVector.Z) -- into the ranch
				h:Advance(1.1)
				expect(h:Reject(p, "Work.Use", { what = "dominoes" })).toBe("Not just now.")
				save.line.dominoes = 1
				w.at.x = x + 500
				h:Advance(1.1)
				expect(h:Reject(p, "Work.Use", { what = "dominoes" })).toBe("Only on your own ranch.")
				w.at.x = x
				h:Advance(1.1)
				expect(h:Call(p, "Work.Use", { what = "dominoes" }).n).toBe(12)
				expect({ bricks(), save.line.dominoes }).toEqual({ 12 })
				h:Advance(1.1)
				expect(h:Reject(p, "Work.Use", { what = "dominoes" })).toBe("Not just now.")

				-- A medal: onto the one she rides, seen by everybody, once.
				w.team[1] = "m2"
				w.monsters.m2.memories = { swim = "toon 1 3" }
				save.line.medal = 2
				h:Advance(1.1)
				h:Call(p, "Work.Use", { what = "medal" })
				h:Advance(1)
				local key = w.key(p.UserId, "m2")
				expect(h:Client(p).global.Work.medals[key]).toEqual({ kind = "swim", land = "toon", size = 1 })
				h:Advance(1.1)
				expect(h:Reject(p, "Work.Use", { what = "medal" })).toBe("It wears one already.")
				expect(save.line.medal).toBe(1)
				p = h:Rejoin(p, 60)
				h:Advance(1)
				expect(h:Client(p).global.Work.medals[key].kind).toBe("swim")

				-- No bridge without the great one that carries it.
				expect(h:Reject(p, "Work.Use", { what = "bridge" })).toBe("Not just now.")
			end
		)

		it("taken off it comes along; another one ridden there changes seats with it", function()
			local w = boot()
			local h = w.h
			local p = h:Join()
			local Work = h:System("Work")
			w.go(p, "mill")
			h:Advance(1.1)
			h:Call(p, "Work.Show", { place = "mill", id = "m2" })
			expect(w.team).toEqual({ "m1" })
			-- Another one ridden there: m1 goes to work, m2 comes down and takes its seat.
			h:Advance(1.1)
			h:Call(p, "Work.Show", { place = "mill", id = "m1" })
			expect({ Work:Busy(p, "m1"), Work:Busy(p, "m2") == nil }).toEqual({ "mill", true })
			expect(w.team).toEqual({ "m2" })
			-- Taken off: not from afar, not where nobody is; then it walks at the end of the team.
			local x = w.at.x
			w.at.x = x + 500
			h:Advance(1.1)
			expect(h:Reject(p, "Work.Rest", { place = "mill" })).toBe("It is too far away.")
			w.at.x = x
			h:Advance(1.1)
			h:Call(p, "Work.Rest", { place = "mill" })
			expect(w.team).toEqual({ "m2", "m1" })
			expect(Work:Busy(p, "m1")).toBeNil()
			h:Advance(1.1)
			expect(h:Reject(p, "Work.Rest", { place = "mill" })).toBe("Not just now.")
		end)

		it("keeps who worked where from the first version of the save", function()
			local spec = t.Server("Work").Profile
			local new = spec.Migrate({
				places = { mill = { id = "m2", size = 1, since = 5 } },
				store = { crop = 2, treat = 9 },
				at = 77,
				given = 3,
			}, 1)
			expect(new).toEqual({
				places = { mill = { id = "m2", size = 1, since = 5, work = 0 } },
				crate = { fruit = 2 },
				line = {},
				at = 77,
				first = true,
				soon = false,
			})
		end)
	end)
end
