-- From bed to waking on the server, with the real ledger of lights and stand-ins for the neighbours that are still being built.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local function shared(name)
		return t.Shared("Dreams", name)
	end
	local Config, Make, Judge, Solver = shared("Config"), shared("Make"), shared("Judge"), shared("Solver")
	local Wishes, Lines = shared("Wishes"), t.Content("Lines")

	local TEAM = {
		{ line = "staticat", stuff = "ink", hold = 3 },
		{ line = "pebblet", stuff = "clay", hold = 2 },
		{ line = "mochibun", stuff = "plush", hold = 2 },
	}

	local function world(team)
		team = team or TEAM
		local where, taken, notes =
			{}, {}, {
				memories = {},
				offers = {},
				trust = {},
				joined = {},
				sewn = {},
				site = {},
				invited = {},
				shut = {},
			}
		local out = {}
		local h
		local Friends = {}
		function Friends:Team()
			local ids = {}
			for index in team do
				ids[index] = "m" .. index
			end
			return ids
		end
		Friends.List = Friends.Team
		function Friends:Get(_, id)
			return team[tonumber(string.sub(id, 2))]
		end
		function Friends:Key(player, id)
			return "m_" .. player.UserId .. "_" .. string.sub(id, 2)
		end
		function Friends:Holds(_, id)
			return team[tonumber(string.sub(id, 2))].hold
		end
		function Friends:Remember(_, kind)
			notes.memories[kind] = true
			return 1
		end
		function Friends:Trust(_, line, hearts)
			notes.trust[line] = (notes.trust[line] or 0) + hearts
			return notes.trust[line], false
		end
		function Friends:Join(_, row)
			table.insert(notes.joined, row)
			return "m9"
		end
		function Friends:Out(player)
			return out[player] or {}
		end
		local Mount = {}
		function Mount:Where(player)
			return where[player]
		end
		function Mount:Near(player, x, z, reach)
			local at = where[player]
			return (at.x - x) ^ 2 + (at.z - z) ^ 2 <= reach * reach
		end
		function Mount:Lead(player)
			return "m_" .. player.UserId .. "_1"
		end
		function Mount:Stuff()
			return team[1].stuff
		end
		function Mount:Put(player, x, y, z)
			where[player] = { x = x, y = y, z = z, r = 0 }
		end
		function Mount:Take(player, why)
			if taken[player] then
				return false
			end
			taken[player] = why
			return true
		end
		function Mount:Give(player)
			taken[player] = nil
		end
		h = t.TestKernel.new({
			systems = { "big", "bag", "dreams" },
			stubs = {
				Friends = Friends,
				Mount = Mount,
				Wild = {},
				Home = {
					Site = function(_, player)
						return notes.site[player] or false
					end,
					May = function(_, player, owner)
						return notes.invited[player] == owner
					end,
					Open = function(_, _, owner)
						return not notes.shut[owner]
					end,
				},
				Story = {
					Sewn = function(_, _, land, piece)
						return notes.sewn[land .. " " .. piece] == true
					end,
					Sew = function(_, _, land, piece)
						notes.sewn[land .. " " .. piece] = true
					end,
				},
				Hold = {
					Offer = function(_, _, row)
						table.insert(notes.offers, row)
						return true
					end,
				},
			},
		})
		local Big = h:System("Big")
		Big:RegisterKind("m", {
			Look = function(key, player)
				local user, n = string.match(key, "^m_(%d+)_(%d+)$")
				return {
					natural = 0,
					cap = team[tonumber(n)].hold,
					owner = tonumber(user),
					purse = "hand",
					may = player == nil or player.UserId == tonumber(user),
				}
			end,
		})
		local w = { h = h, Big = Big, where = where, taken = taken, notes = notes, out = out }
		function w.join(lights)
			local p = h:Join()
			where[p] = { x = 5, y = 0, z = 5, r = 0 }
			h.kernel.Data:Get(p)._meta.created -= 15 * 86400 -- her own day 15
			h:Session(p, "Dreams").came -= 15
			for index, land in
				{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
			do
				if index <= (lights or 0) then
					Big:Grant(p, land)
				end
			end
			return p
		end
		function w.friends(p, q)
			h.adapters.friends[q.UserId] = { [p.UserId] = true }
			h.adapters.friends[p.UserId] = { [q.UserId] = true }
		end
		function w.row(p)
			return h:System("Dreams"):Of(p)
		end
		function w.made(p)
			local row = w.row(p)
			return Make.floor(row, row.floor, row.door or nil)
		end
		function w.stand(p, frame, right, ahead)
			local x, z = Config.slot(w.row(p).slot)
			local a, b = Make.point(frame, right, ahead)
			where[p] = { x = x + a, y = 0, z = z + b, r = 0 }
		end
		-- Does each room in a way that the solver knows, as a player would, and stands before the doors.
		function w.solve(p, only)
			local made = w.made(p)
			for index, room in made.rooms do
				if only and index > only then
					break
				end
				local id = w.row(p).id
				Big:SetSize(p, Friends:Key(p, "m1"), 0) -- all lights in the hand again
				if room.weight then
					w.stand(p, room, 0, 80)
					local set = false
					for _, one in { "m2", "m3" } do
						local key = Friends:Key(p, one)
						if not set and Big:SetSize(p, key, room.weight) then
							local x, z = Config.slot(w.row(p).slot)
							local a, b = Make.point(room, Judge.AT.plate.right, Judge.AT.plate.ahead)
							out[p] = { { id = one, key = key, size = room.weight, x = x + a, z = z + b } }
							set = true
						end
					end
					expect(set).toBe(true)
				elseif room.id == "guard" then
					for turn = w.row(p).guard, #room.bodies do
						for size = 0, 3 do
							if
								Judge.guard(room, turn, size) == "won"
								and Big:SetSize(p, Friends:Key(p, "m1"), size)
							then
								w.stand(p, room, 0, Judge.AT.guard.ahead)
								h:Advance(3) -- the clock of the test steps in whole seconds
								break
							end
						end
						if w.row(p).guard <= turn then
							error(
								string.format(
									"guard %d of {%s}: size %d, floor %d, room %d",
									turn,
									table.concat(room.bodies, " "),
									Big:Size(Friends:Key(p, "m1")),
									made.floor,
									index
								)
							)
						end
					end
				elseif room.id == "hush" then
					Big:SetSize(p, Friends:Key(p, "m1"), 0)
				end
				h:Advance(0.5)
				w.stand(p, room, 0, Config.ROOM.long)
				h:Advance(0.5)
				if not w.row(p).done[index] then
					error(string.format("%s: room %d (%s) is not done", id, index, room.id))
				end
				if out[p] then
					Big:SetSize(p, out[p][1].key, 0)
					out[p] = nil
				end
			end
		end
		function w.door(p, size)
			local made = w.made(p)
			Big:SetSize(p, Friends:Key(p, "m1"), size)
			w.stand(p, made.doors, (size - 1.5) * 38, 60)
		end
		return w
	end

	local IDS = { ids = { "m1", "m2", "m3" } }

	describe("Dreams, server", function()
		it("dreams once of what was sung to one of them, and says no to a wish that is none", function()
			local w = world()
			local p = w.join(3)
			local Dreams = w.h:System("Dreams")
			expect(Dreams:Wish(p, "m1", "treasure")).toBe(false)
			expect(Dreams:Wish(p, "m99", "moon")).toBe(false)
			for _, wish in { "moon", "choir", "party" } do
				expect(Dreams:Wish(p, "m1", wish)).toBe(true)
				w.h:Advance(2)
				w.h:Call(p, "Dreams.Begin", IDS)
				expect(w.row(p).wish).toBe(wish)
				expect(w.h:Section(p, "Dreams").lullaby).toBe(nil)
				w.h:Advance(2)
				w.h:Call(p, "Dreams.Wake")
				w.h:Advance(2)
			end
		end)

		it("knows which places hers would dream of where she has never been", function()
			local w = world()
			local p = w.join(2)
			local Dreams, Places = w.h:System("Dreams"), shared("Places")
			local first, all = Places.of(TEAM[1].line).id, {}
			for _, one in TEAM do
				all[Places.of(one.line).id] = true
			end
			local list, before = Dreams:Fresh(p), 0
			for _, place in list do
				expect(all[place]).toBe(true)
			end
			for _ in all do
				before += 1
			end
			expect(#list).toBe(before)
			w.h:Call(p, "Dreams.Begin", IDS)
			expect(table.find(Dreams:Fresh(p), first)).toBe(nil)
			expect(#Dreams:Fresh(p)).toBe(before - 1)
		end)

		it("goes from bed through three floors to the morning, and keeps everything", function()
			local w = world()
			local p = w.join(2)
			local id = w.h:Call(p, "Dreams.Begin", IDS).dream
			local row = w.row(p)
			expect(row.place).toBe("halls")
			expect(row.trouble).toBe(Lines.ById.pebblet.trick)
			expect(row.wish).toBe(Wishes.of("mochibun").id)
			expect(w.taken[p]).toBe("dream")
			expect(w.where[p].x > 7000).toBe(true)
			for floor = 1, 3 do
				expect(w.row(p).floor).toBe(floor)
				w.solve(p)
				w.h:Advance(60)
				w.door(p, 1)
				w.h:Advance(1)
				local got = w.h:Call(p, "Dreams.Reach", { dream = id, floor = floor + 1, door = 1 })
				expect(got.woke).toBe(floor == 3)
			end
			expect(w.row(p)).toBe(nil)
			expect(w.taken[p]).toBe(nil)
			expect(w.where[p].x).toBe(5)
			expect(w.h:Section(p, "Dreams").depth).toBe(3)
			expect(w.h:System("Bag"):Count(p, "star", "all")).toBe(330)
			expect(w.notes.memories.dream).toBe(true)
			expect(w.h:LastEvent(p, "Dreams.Morning").payload.floors).toBe(3)
			expect(next(w.h:Client(p).global.Dreams.open)).toBe(nil)
			-- Next time she starts deeper, and the sleepers are fresh.
			w.h:Advance(3)
			w.h:Call(p, "Dreams.Begin", IDS)
			expect(w.row(p).first).toBe(3)
		end)

		it("pays each floor number once a real day: the same one again only the next day", function()
			local w = world()
			local p = w.join(2)
			local Bag = w.h:System("Bag")
			local function first()
				local id = w.h:Call(p, "Dreams.Begin", IDS).dream
				local floor = w.row(p).floor
				w.solve(p)
				w.h:Advance(60)
				w.door(p, 0)
				w.h:Call(p, "Dreams.Reach", { dream = id, floor = floor + 1, door = 0 })
				w.h:Call(p, "Dreams.Wake")
				w.h:Advance(3)
				return floor
			end
			local one = first()
			expect(Bag:Count(p, "star", "all")).toBe(110)
			expect(first()).toBe(one)
			expect(Bag:Count(p, "star", "all")).toBe(110)
			-- And the first dream of a day sews a quarter of a heart, where she had lain down.
			local land = t.Content("Lands").at(5, 5)
			expect(w.notes.sewn).toEqual({ [land .. " dream1"] = true })
			w.h:Advance(86400)
			first()
			expect(Bag:Count(p, "star", "all")).toBe(220)
			expect(w.notes.sewn).toEqual({ [land .. " dream1"] = true, [land .. " dream2"] = true })
			-- Lain down and up again is no dream.
			w.h:Advance(86400)
			w.h:Call(p, "Dreams.Begin", IDS)
			w.h:Call(p, "Dreams.Wake")
			expect(w.notes.sewn[land .. " dream3"]).toBe(nil)
		end)

		it("does not open a door for the lazy", function()
			local w = world()
			local p = w.join(2)
			local id = w.h:Call(p, "Dreams.Begin", IDS).dream
			local function ask(floor, door)
				w.h:Advance(1)
				return w.h:Reject(p, "Dreams.Reach", { dream = id, floor = floor, door = door })
			end
			w.door(p, 0)
			expect(ask(2, 0)).toBe("Not just now.") -- at once
			w.h:Advance(25)
			expect(ask(3, 0)).toBe("Not just now.") -- two floors in one
			expect(ask(2, 0)).toBe("There is still something in the way.")
			w.solve(p)
			w.h:Advance(2)
			w.stand(p, w.made(p).start, 0, 0)
			expect(ask(2, 0)).toBe("This door is for another size.") -- from afar
			w.door(p, 0)
			expect(ask(2, 2)).toBe("This door is for another size.")
			expect(w.h:Reject(p, "Dreams.Begin", IDS)).toBe("You are dreaming already.")
			w.h:Advance(1)
			w.h:Call(p, "Dreams.Reach", { dream = id, floor = 2, door = 0 })
			expect(w.row(p).door).toBe(0)
		end)

		it("wakes any time, and nothing is lost when somebody just leaves", function()
			local w = world()
			local p = w.join(2)
			local id = w.h:Call(p, "Dreams.Begin", IDS).dream
			w.solve(p)
			w.h:Advance(60)
			w.door(p, 0)
			w.h:Call(p, "Dreams.Reach", { dream = id, floor = 2, door = 0 })
			w.h:Call(p, "Dreams.Wake")
			expect(w.h:Section(p, "Dreams").depth).toBe(1)
			expect(w.h:System("Bag"):Count(p, "star", "all")).toBe(110)
			w.h:Advance(3)
			w.h:Call(p, "Dreams.Begin", IDS)
			w.h:Leave(p)
			expect(w.taken[p]).toBe(nil)
			local q = w.join(2)
			expect(next(w.h:Client(q).global.Dreams.open)).toBe(nil)
		end)

		it(
			"lets a friend in, lets him open rooms for all, and lets go what is too much for who is left",
			function()
				local w = world()
				local p, q = w.join(9), w.join(0)
				w.friends(p, q)
				local id = w.h:Call(p, "Dreams.Begin", IDS).dream
				w.h:Call(q, "Dreams.Enter", { dream = id })
				expect(#w.row(p).users).toBe(2)
				expect(w.row(q)).toBe(w.row(p))
				w.solve(p, 1)
				expect(w.row(q).done[1]).toBe(true)
				w.h:Leave(p)
				expect(#w.row(q).users).toBe(1)
				local row, made = w.row(q), w.made(q)
				for index, room in made.rooms do
					local kit = { lights = 1, team = row.kit.team, calls = {} }
					expect(row.done[index] or #Solver.ways(room, made.troubles, kit) > 0).toBe(true)
				end
			end
		)

		it("opens on her own day 15 and with the release; as a guest she may dream from the first", function()
			local w = world()
			local p, q = w.join(9), w.join(0)
			w.friends(p, q)
			w.h:Session(q, "Dreams").came += 1 -- it is only her day 14
			expect(w.h:Reject(q, "Dreams.Begin", IDS)).toBe(
				"Your friends do not dream yet. Jump into the dream of somebody else!"
			)
			local id = w.h:Call(p, "Dreams.Begin", IDS).dream
			w.h:Call(q, "Dreams.Enter", { dream = id })
			expect(w.row(q)).toBe(w.row(p))
			w.h:Session(q, "Dreams").came -= 1
			w.h:Call(q, "Dreams.Wake")
			w.h:Advance(2)
			local Opening = t.Content("Opening")
			Opening.pretend(34)
			expect(w.h:Reject(q, "Dreams.Begin", IDS)).toBe(
				"Your friends do not dream yet. Jump into the dream of somebody else!"
			)
			w.h:Advance(2)
			Opening.pretend(35)
			expect(w.h:Call(q, "Dreams.Begin", IDS).dream ~= nil).toBe(true)
			Opening.pretend(nil)
		end)

		it(
			"dreams the dream of the week at home, the same for everybody, and tells friends how deep",
			function()
				local w = world()
				local Weekly, Calendar = shared("Weekly"), t.Content("Calendar")
				local p, q = w.join(9), w.join(9)
				local ids = { ids = IDS.ids, week = true }
				w.notes.site[p] = { x = 900, z = 0 }
				w.h:Call(p, "Dreams.Begin", ids)
				expect(w.row(p).week).toBe(false) -- not at home: her own
				w.h:Call(p, "Dreams.Wake")
				w.h:Advance(3)
				w.notes.site[p], w.notes.site[q] = { x = 0, z = 0 }, { x = 0, z = 0 }
				local id = w.h:Call(p, "Dreams.Begin", ids).dream
				w.h:Call(q, "Dreams.Begin", ids)
				local a, b, week = w.row(p), w.row(q), Calendar.week(w.h.adapters.Clock.Unix())
				expect(a.week).toBe(week)
				for _, key in { "seed", "place", "trouble", "wish", "first", "allows", "kit" } do
					expect(a[key]).toEqual(b[key])
				end
				expect(a.floor).toBe(1)
				expect(Weekly.of(week).seed).toBe(a.seed)
				w.solve(p)
				w.h:Advance(40)
				w.door(p, 0)
				w.h:Call(p, "Dreams.Reach", { dream = id, floor = 2, door = 0 })
				w.h:Call(p, "Dreams.Wake")
				local save = w.h:Section(p, "Dreams")
				expect(save.week).toEqual({ id = week, depth = 1 })
				expect(save.depth).toBe(0) -- her own dreams begin where they did
				expect(w.h.adapters.boards[Weekly.board(week)][p.UserId]).toBe(1)
				-- A stranger sees nothing of it, a friend does; also when she has gone.
				expect(#w.h:Call(q, "Dreams.Lamps").lamps).toBe(0)
				local r = w.join(0)
				w.h.adapters.friends[r.UserId] = { [p.UserId] = true }
				local user = p.UserId
				w.h:Leave(p)
				expect(w.h:Call(r, "Dreams.Lamps").lamps).toEqual({ { user = user, depth = 1 } })
			end
		)

		it("lets in only who stands at the bubble, and leaves the sleepers to their friend", function()
			local w = world()
			local p, q = w.join(9), w.join(9)
			w.friends(p, q)
			local id = w.h:Call(p, "Dreams.Begin", IDS).dream
			w.where[q] = { x = 900, y = 0, z = 5, r = 0 }
			expect(w.h:Reject(q, "Dreams.Enter", { dream = id })).toBe("Too far away.")
			w.where[q] = { x = 20, y = 0, z = 5, r = 0 }
			w.h:Advance(2)
			w.h:Call(q, "Dreams.Enter", { dream = id })
			local before = w.row(p).sleepers[1].calls
			expect(w.h:Reject(q, "Dreams.Call", { dream = id, id = "m1" })).toBe(
				"Only its friend can call it."
			)
			expect(w.row(p).sleepers[1].calls).toBe(before)
		end)

		it("does not lose whom she woke kindly when her connection breaks", function()
			local w = world()
			local p = w.join(9)
			local id = w.h:Call(p, "Dreams.Begin", IDS).dream
			w.solve(p)
			w.h:Advance(60)
			w.door(p, 0)
			w.h:Call(p, "Dreams.Reach", { dream = id, floor = 2, door = 0 })
			w.row(p).wished = true
			w.h:Leave(p)
			expect(#w.notes.joined).toBe(1)
			expect(w.notes.joined[1].line).toBe(TEAM[1].line)
			expect(#w.notes.offers).toBe(0)
		end)

		it(
			"lets in friends and whoever is invited, nobody through a shut gate, and says so on the row",
			function()
				local w = world()
				local p, friend, guest, stranger = w.join(9), w.join(0), w.join(0), w.join(0)
				w.friends(p, friend)
				w.notes.invited[guest] = p
				local id = w.h:Call(p, "Dreams.Begin", IDS).dream
				expect(w.row(p).asked).toEqual({ ["u" .. guest.UserId] = true })
				expect(w.h:Reject(stranger, "Dreams.Enter", { dream = id })).toBe(
					"Only friends come into this dream."
				)
				w.notes.shut[p] = true
				expect(w.h:Reject(friend, "Dreams.Enter", { dream = id })).toBe(
					"Only friends come into this dream."
				)
				w.notes.shut[p] = nil
				w.h:Advance(2)
				w.h:Call(friend, "Dreams.Enter", { dream = id })
				w.h:Call(guest, "Dreams.Enter", { dream = id })
				expect(#w.row(p).users).toBe(3)
			end
		)

		it(
			"gives the presents of a wish for a floor one has walked, once a real day from each sleeper",
			function()
				local w = world()
				local p, q = w.join(9), w.join(0)
				w.friends(p, q)
				local id = w.h:Call(p, "Dreams.Begin", IDS).dream
				w.row(p).wished = true
				for _ = 1, 3 do -- in and out
					w.h:Call(q, "Dreams.Enter", { dream = id })
					w.h:Call(q, "Dreams.Wake")
					w.h:Advance(2)
				end
				expect(#w.notes.offers).toBe(0)
				-- She comes in and stands where she was put: the floor is not hers.
				w.h:Call(q, "Dreams.Enter", { dream = id })
				w.solve(p)
				w.h:Advance(60)
				w.door(p, 0)
				w.h:Call(p, "Dreams.Reach", { dream = id, floor = 2, door = 0 })
				expect(w.h:System("Bag"):Count(p, "star", "all") > 0).toBe(true)
				expect(w.h:System("Bag"):Count(q, "star", "all")).toBe(0)
				-- The next one she walks as well.
				w.solve(p, 1)
				w.stand(q, w.made(q).rooms[1], 0, Config.ROOM.long)
				w.h:Advance(1)
				w.solve(p)
				w.h:Advance(60)
				w.door(p, 0)
				w.h:Call(p, "Dreams.Reach", { dream = id, floor = 3, door = 0 })
				for _ = 1, 3 do
					w.h:Call(q, "Dreams.Wake")
					w.h:Advance(2)
					w.where[q] = { x = 5, y = 0, z = 5, r = 0 }
					w.h:Call(q, "Dreams.Enter", { dream = id })
				end
				expect(#w.notes.offers).toBe(1)
				-- Tomorrow it has something for her again.
				w.h:Section(q, "Dreams").woken.day -= 1
				w.h:Call(q, "Dreams.Wake")
				expect(#w.notes.offers).toBe(2)
			end
		)

		it("keeps the last door for the dreamer while she is there", function()
			local w = world()
			local p, q = w.join(9), w.join(0)
			w.friends(p, q)
			local id = w.h:Call(p, "Dreams.Begin", IDS).dream
			w.h:Call(q, "Dreams.Enter", { dream = id })
			w.row(p).first = w.row(p).floor - (Make.last(w.row(p).first, false) - w.row(p).first)
			w.solve(p)
			w.h:Advance(60)
			w.door(q, 0)
			local go = { dream = id, floor = w.row(p).floor + 1, door = 0 }
			expect(w.h:Reject(q, "Dreams.Reach", go)).toBe("The last door is for whoever dreams this.")
			expect(w.row(p) ~= nil).toBe(true)
			w.h:Call(p, "Dreams.Wake")
			w.h:Advance(1)
			w.door(q, 0)
			expect(w.h:Call(q, "Dreams.Reach", go).woke).toBe(true)
		end)

		it("counts in the dream of the week only the floors one has walked", function()
			local w = world()
			local p, q = w.join(9), w.join(9)
			w.friends(p, q)
			w.notes.site[p] = { x = 0, z = 0 }
			local id = w.h:Call(p, "Dreams.Begin", { ids = IDS.ids, week = true }).dream
			for floor = 1, 2 do
				if floor == 2 then
					w.h:Call(q, "Dreams.Enter", { dream = id })
					w.stand(q, w.made(q).rooms[1], 0, Config.ROOM.long / 2)
				end
				w.solve(p)
				w.h:Advance(40)
				w.door(p, 0)
				w.h:Call(p, "Dreams.Reach", { dream = id, floor = floor + 1, door = 0 })
			end
			w.h:Call(q, "Dreams.Wake")
			w.h:Call(p, "Dreams.Wake")
			expect(w.h:Section(p, "Dreams").week.depth).toBe(2)
			expect(w.h:Section(q, "Dreams").week.depth).toBe(1)
		end)

		it("gives the lights of a floor and not one more", function()
			local w = world()
			local p = w.join(10)
			w.h:Call(p, "Dreams.Begin", IDS)
			expect(w.Big:Free(p)).toBe(12)
			w.row(p).allows = 4
			expect(w.Big:Free(p)).toBe(4)
			w.h:Call(p, "Dreams.Wake")
			expect(w.Big:Free(p)).toBe(12)
		end)

		it("lends a sleeper's power for three seconds, and when all are awake the dream is over", function()
			local w = world({ TEAM[1] })
			local p = w.join(2)
			local id = w.h:Call(p, "Dreams.Begin", { ids = { "m1" } }).dream
			for left = 7, 0, -1 do
				w.h:Advance(4)
				expect(w.h:Call(p, "Dreams.Call", { dream = id, id = "m1" }).calls).toBe(left)
				expect(w.row(p).power.id).toBe("bolt")
			end
			w.h:Advance(4)
			expect(w.row(p)).toBe(nil)
		end)

		-- Dreams until the first room is one of `ids`; the first friend has the power that is asked for.
		local function find(power, ids)
			local line
			for _, one in Lines.List do
				if one.trick == power then
					line = one.id
				end
			end
			local w = world({ { line = line, stuff = "clay", hold = 3 }, TEAM[2], TEAM[3] })
			local p = w.join(5)
			for _ = 1, 80 do
				w.h:Advance(4)
				local id = w.h:Call(p, "Dreams.Begin", IDS).dream
				local room = w.made(p).rooms[1]
				if ids[room.id] then
					return w, p, id, room
				end
				w.h:Call(p, "Dreams.Wake")
			end
			error("no such room: " .. power)
		end

		it("grows the thing in the room with the garden's power, and it stays grown", function()
			local w, p, id, room = find("bloom", { plate = true, scale = true, ledge = true, gap = true })
			w.h:Call(p, "Dreams.Call", { dream = id, id = "m1" })
			expect(w.row(p).grown[1]).toBe(room.toy.needs)
			if room.weight then
				w.h:Advance(1)
				expect(w.row(p).gate[1]).toBe(true)
			end
			w.h:Advance(5)
			expect(w.row(p).power).toBe(false)
			expect(w.row(p).grown[1]).toBe(room.toy.needs)
		end)

		it("takes a body off the guard with the storm's power", function()
			local w, p, id = find("bolt", { guard = true })
			local was = w.row(p).guard
			w.h:Call(p, "Dreams.Call", { dream = id, id = "m1" })
			expect(w.row(p).guard).toBe(was + 1)
		end)

		it("opens a gate with the double's weight, only while it stands there", function()
			local w, p, id, room = find("copy", { plate = true })
			w.Big:SetSize(p, "m_" .. p.UserId .. "_1", room.weight)
			w.stand(p, room, 0, 100)
			w.h:Advance(1)
			expect(w.row(p).gate[1]).toBe(false)
			w.h:Call(p, "Dreams.Call", { dream = id, id = "m1" })
			w.h:Advance(1)
			expect(w.row(p).gate[1]).toBe(true)
			w.h:Advance(6)
			expect(w.row(p).gate[1]).toBe(false)
		end)

		it("keeps a power that would be of no use", function()
			local w, p, id =
				find("cloud", { gap = true, crack = true, ledge = true, plate = true, river = true })
			local calls = w.row(p).sleepers[1].calls
			local ok = pcall(function()
				w.h:Call(p, "Dreams.Call", { dream = id, id = "m1" })
			end)
			expect(ok).toBe(false)
			expect(w.row(p).sleepers[1].calls).toBe(calls)
			expect(w.row(p).power).toBe(false)
		end)

		it("dreams of a day that really was, and whoever stops there is remembered once", function()
			local Past = shared("Past")
			local team = table.clone(TEAM)
			team[2] = table.clone(team[2])
			team[2].memories = { swim = "pirate 1 20811", nap = "toon 0 20812" }
			local w = world(team)
			local p = w.join(10)
			w.h:Call(p, "Dreams.Begin", IDS)
			local row, made = w.row(p), w.made(p)
			local past = Past.of(row, made)
			expect(past.sleeper).toBe(2)
			expect(past.kind == "swim" or past.kind == "nap").toBe(true)
			expect(past.room ~= made.hide.room).toBe(true)
			expect(w.notes.trust.pebblet).toBeNil()
			w.stand(p, made.rooms[past.room], past.side * Past.SIDE, Past.AHEAD)
			w.h:Advance(3)
			expect(w.notes.trust.pebblet).toBe(1)
		end)

		it("strikes the tallest in a storm, unless somebody taller stands about", function()
			local w = world({ TEAM[2], TEAM[1], TEAM[3] })
			local p = w.join(9)
			w.h:Call(p, "Dreams.Begin", IDS)
			expect(w.row(p).trouble).toBe("bolt")
			local me = "m_" .. p.UserId .. "_1"
			w.stand(p, w.made(p).start, 0, -10)
			w.Big:SetSize(p, me, 2)
			w.h:Advance(7)
			expect(w.Big:Size(me)).toBe(1)
			local rod = "m_" .. p.UserId .. "_2"
			w.Big:SetSize(p, me, 2)
			w.Big:SetSize(p, rod, 3)
			w.out[p] = { { id = "m2", key = rod, size = 3, x = w.where[p].x, z = w.where[p].z } }
			w.h:Advance(6)
			expect(w.Big:Size(me)).toBe(2)
			expect(w.Big:Size(rod)).toBe(2)
		end)
	end)
end
