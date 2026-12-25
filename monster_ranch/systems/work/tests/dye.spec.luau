-- The dye tub and its four works: the pot of dye, war paint, the paint fountain and the hill's new colour, each used and each with its
-- cheats. The first block needs no kernel.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("The dye tub, rules", function()
		local Rules = t.Shared("Work", "Dye")
		local Config = t.Shared("Work", "Config")
		local HomeConfig = t.Shared("Home", "Config")
		local Coats = t.Content("Coats")

		it("gives one colour after the other, never the one the monster wears by itself", function()
			local seen = {}
			for n = 0, #Config.DYE.coats - 1 do
				local coat = Rules.coat(n, false)
				expect({ coat, Coats.ById[coat] ~= nil, seen[coat] }).toEqual({ coat, true })
				seen[coat] = true
				expect(Rules.coat(n, coat) ~= coat).toBe(true)
			end
			expect(Rules.coat(#Config.DYE.coats, false)).toBe(Rules.coat(0, false))
			expect(Coats.ById[Config.DYE.fountain.coat] ~= nil).toBe(true)
		end)

		it("keeps a colour until its hour, and knows who stands in the fountain", function()
			expect({ Rules.on(nil, 1), Rules.on({ till = 5 }, 4), Rules.on({ till = 5 }, 5) }).toEqual({
				false,
				true,
				false,
			})
			expect(Rules.fountain(0, 0, 0, 2)).toBe(true)
			expect(Rules.fountain(9, 0, 1, 2)).toBe(true)
			expect(Rules.fountain(10, 0, 0, 2)).toBe(false)
			expect(Rules.fountain(0, 0, 20, 2)).toBe(false) -- flying over it
		end)

		it("changes the hill's colour in turn and grows it along the fence only", function()
			local first, look = Rules.hill(nil)
			expect({ first, look }).toEqual({ 1, Config.DYE.hill.looks[1] })
			expect((Rules.hill(#Config.DYE.hill.looks))).toBe(1)
			local spots, trees = Rules.garden(), 0
			expect(#spots > 12).toBe(true)
			for _, one in spots do
				trees += if one.tree then 1 else 0
				expect(math.sqrt(one.x ^ 2 + one.z ^ 2) < HomeConfig.FENCE).toBe(true)
				for _, kept in { HomeConfig.GATE, Config.LINE, HomeConfig.NEST } do
					expect((one.x - kept.x) ^ 2 + (one.z - kept.z) ^ 2 > 100).toBe(true)
				end
			end
			expect(trees > 2 and trees < #spots).toBe(true)
		end)
	end)

	local function boot()
		local monsters = {
			m1 = { line = "cometkit", stuff = "ink", coat = false, hat = false, name = "" },
			m2 = { line = "budling", stuff = "ink", coat = false, hat = false, name = "" },
			m3 = { line = "mudpuff", stuff = "ink", coat = false, hat = false, name = "" },
		}
		local w = { at = {}, team = { "m2", "m1" }, ridden = true, afoot = false, wild = {} }
		local posts = {}
		local h
		local function key(user, id)
			return "m_" .. user .. "_" .. string.sub(id, 2)
		end
		local Friends = {
			List = function()
				return { "m1", "m2", "m3" }
			end,
			Families = function()
				return 20
			end,
			Team = function()
				return table.clone(w.team)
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
			table.clear(w.team)
			for _, id in ids do
				table.insert(w.team, id)
			end
			return true
		end
		function Friends:Leave(p, id)
			h:System("Big"):SetSize(p, key(p.UserId, id), 0)
			table.remove(w.team, table.find(w.team, id))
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
						return "clear"
					end,
				},
				Mount = {
					Where = function()
						return w.at.x and w.at or nil
					end,
					Near = function(_, _, x, z, reach)
						return w.at.x ~= nil and (w.at.x - x) ^ 2 + (w.at.z - z) ^ 2 < reach * reach
					end,
					-- w.lead = a body that is not the asker's own
					Lead = function(_, p)
						return w.lead or (w.ridden and key(p.UserId, w.team[1])) or nil
					end,
					Afoot = function()
						return w.afoot
					end,
					Busy = function()
						return w.busy
					end,
				},
				Wild = {
					Near = function()
						return w.wild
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
					home = home or not table.find(w.team, id) and fn(p, id)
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
		w.h = h
		return w
	end

	-- A player whose dye tub stands, with a mudpuff at it.
	local function tub()
		local w = boot()
		local h = w.h
		local p = h:Join()
		h:System("Bag"):Add(p, "star", "all", 500, "test")
		h:Section(p, "Home").step = 8 -- room for a great one
		h:Advance(1.1)
		h:Call(p, "Work.Build", { place = "dye", have = 1 })
		h:Section(p, "Work").places.dye = { id = "m3", size = 0, since = 1, work = 0 }
		h:Section(p, "Work").soon = false
		return w, p
	end

	-- So large is the worker now; a night passes, and what was made is there.
	local function made(w, p, size)
		local h = w.h
		local row = h:Section(p, "Work").places.dye
		row.size, row.done, row.work, row.on = size, nil, 0.9, nil
		h:System("Work"):_night(p, 9 * 3600)
		h:Advance(1.1)
		return h:Call(p, "Work.Fetch").works
	end

	local function use(w, p, what)
		w.h:Advance(1.1)
		return w.h:Invoke(p, "Work.Use", { what = what })
	end

	-- Puts her at a spot in the frame of an owner's ranch.
	local function stand(w, owner, x, z)
		local wx, wz = w.h:System("Home"):Spot(owner, x, z)
		w.at = { x = wx, z = wz, r = 0 }
	end

	-- At a piece of hers, or so many studs from it toward the middle: so she is still on that ranch.
	local function beside(w, owner, recipe, off)
		local _, piece = w.h:System("Home"):Find(owner, recipe)
		local x = piece.x + (if piece.x > 0 then -1 else 1) * (off or 0)
		stand(w, owner, x, piece.z)
		return piece
	end

	local function seen(w, p, kind)
		return (w.h:Client(p).global.Work[kind] or {})["u" .. p.UserId]
	end

	describe("The dye tub", function()
		it("is open, costs its price, and what is used has its shapes", function()
			local Config = t.Shared("Work", "Config")
			expect({ Config.OPEN.dye, Config.PRICE.dye }).toEqual({ true, 350 })
			local Recipes = t.Package("Craft.Recipes")
			local list = Recipes.collect(t.Loader.game:GetService("ReplicatedStorage").Systems)
			local byName = {}
			for _, entry in list do
				byName[entry.name] = entry
			end
			local names = { "toon/work_dye", "toon/dyed_face" }
			for _, id in { "dye", "paint", "fountain", "hillcolour" } do
				table.insert(names, "toon/made_" .. id)
			end
			for _, look in Config.DYE.hill.looks do
				table.insert(names, "toon/dyed_" .. look)
				table.insert(names, "toon/dyed_" .. look .. "_tree")
			end
			for _, name in names do
				expect({ name, byName[name] ~= nil }).toEqual({ name, true })
			end
		end)

		it(
			"a kitten fills the pot: at the washing line the one she rides wears a colour for a day",
			function()
				local w, p = tub()
				local h = w.h
				local Config = t.Shared("Work", "Config")
				expect(made(w, p, 0)).toEqual({ { id = "dye", uses = 1 } })
				stand(w, p, Config.LINE.x, Config.LINE.z)
				expect(use(w, p, "dye").ok).toBe(true)
				expect(h:System("Work"):Line(p).dye).toBeNil()
				local row = seen(w, p, "dyes")
				expect({ row.key, row.coat, row.trail }).toEqual({ "m_" .. p.UserId .. "_2", "candy", false })
				p = h:Rejoin(p, 60)
				h:Advance(1.1)
				expect(seen(w, p, "dyes").coat).toBe("candy")
				h:Advance(Config.DYE.seconds)
				expect(seen(w, p, "dyes")).toBeNil()
				expect(h:Section(p, "Work").dye).toBeNil()
			end
		)

		it("a horse paints war paint for three: near a wild one, one face at a time", function()
			local w, p = tub()
			local h = w.h
			local Config = t.Shared("Work", "Config")
			expect(made(w, p, 1)).toEqual({ { id = "paint", uses = 3 } })
			w.at = { x = 0, z = 0, r = 0 }
			expect(use(w, p, "paint").err).toBe("It is too far away.") -- no wild one near
			w.wild = { { key = "w_1", held = true }, { key = "w_2" } }
			expect(use(w, p, "paint").ok).toBe(true)
			expect(seen(w, p, "faces").wild).toBe("w_2")
			expect(h:System("Work"):Line(p).paint).toBe(2)
			expect(use(w, p, "paint").err).toBe("Not just now.") -- the face is still on
			h:Advance(Config.DYE.face.seconds)
			expect(seen(w, p, "faces")).toBeNil()
			expect(use(w, p, "paint").ok).toBe(true)
			expect(h:System("Work"):Line(p).paint).toBe(1)
		end)

		it("a house builds the fountain: whoever runs through wears its colours and a trail", function()
			local w, p = tub()
			local h = w.h
			expect(made(w, p, 2)).toEqual({}) -- a great one does not go onto the line
			local piece = beside(w, p, "made_fountain")
			expect(piece.size).toBe(2)
			expect(use(w, p, "fountain").ok).toBe(true)
			local row = seen(w, p, "dyes")
			expect({ row.coat, row.trail }).toEqual({ "rainbow", true })
			-- somebody else on her ranch, on foot and with nobody: the trail only
			local q = h:Join(2002, "Other")
			w.ridden = false
			expect(use(w, q, "fountain").ok).toBe(true)
			expect({ seen(w, q, "dyes").key, seen(w, q, "dyes").trail }).toEqual({ false, true })
			local _, still = h:System("Home"):Find(p, "made_fountain")
			expect(still.size).toBe(2) -- it stays
		end)

		it("a hill pours a new colour over her ranch, once, and the great one becomes small", function()
			local w, p = tub()
			local h = w.h
			expect(made(w, p, 3)).toEqual({})
			local piece = beside(w, p, "made_hillcolour", 20)
			expect(piece.size).toBe(3)
			expect(use(w, p, "hillcolour").ok).toBe(true)
			expect(seen(w, p, "hills")).toBe(1)
			local _, small = h:System("Home"):Find(p, "made_hillcolour")
			expect(small.size).toBe(0)
			expect(use(w, p, "hillcolour").err).toBe("Not just now.")
			p = h:Rejoin(p, 60)
			h:Advance(1.1)
			expect(seen(w, p, "hills")).toBe(1) -- it stays until the next
		end)
	end)

	describe("The dye tub, cheats", function()
		it("nothing without one, not for another's monster, not from afar", function()
			local w, p = tub()
			local h = w.h
			local Config = t.Shared("Work", "Config")
			stand(w, p, Config.LINE.x, Config.LINE.z)
			expect(use(w, p, "dye").err).toBe("Not just now.") -- none on the line
			w.wild = { { key = "w_1" } }
			expect(use(w, p, "paint").err).toBe("Not just now.")
			expect(use(w, p, "hillcolour").err).toBe("Not just now.")
			expect(use(w, p, "fountain").err).toBe("There is no such place here.")

			made(w, p, 0)
			w.lead = "m_999_2" -- somebody else's
			expect(use(w, p, "dye").err).toBe("Ride the one who will wear it.")
			w.lead = nil
			stand(w, p, Config.LINE.x + Config.LINE.near + 4, Config.LINE.z)
			expect(use(w, p, "dye").err).toBe("It is too far away.")
			expect(h:System("Work"):Line(p).dye).toBe(1)
			expect(seen(w, p, "dyes")).toBeNil()

			made(w, p, 1)
			w.afoot = true
			expect(use(w, p, "paint").err).toBe("Ride the one who will wear it.")
			w.afoot = false
			expect(h:System("Work"):Line(p).paint).toBe(3)

			made(w, p, 2)
			beside(w, p, "made_fountain", 40)
			expect(use(w, p, "fountain").err).toBe("It is too far away.")
			w.at = { x = 9000, z = 9000, r = 0 } -- on nobody's ranch
			expect(use(w, p, "fountain").err).toBe("There is no such place here.")
		end)

		it("the hill's colour is hers alone and is not poured from afar", function()
			local w, p = tub()
			local h = w.h
			made(w, p, 3)
			beside(w, p, "made_hillcolour", 80)
			expect(use(w, p, "hillcolour").err).toBe("It is too far away.")
			beside(w, p, "made_hillcolour", 20)
			local q = h:Join(2002, "Other")
			expect(use(w, q, "hillcolour").err).toBe("Not just now.")
			expect({ seen(w, p, "hills"), seen(w, q, "hills") }).toEqual({})
			local _, piece = h:System("Home"):Find(p, "made_hillcolour")
			expect(piece.size).toBe(3)
		end)

		it("asked twice at once, one is spent", function()
			local w, p = tub()
			local h = w.h
			local Config = t.Shared("Work", "Config")
			local function twice(what)
				h:Advance(1.1)
				local first = h:Invoke(p, "Work.Use", { what = what })
				local second = h:Invoke(p, "Work.Use", { what = what })
				return { first.ok, second.ok }
			end
			made(w, p, 0)
			stand(w, p, Config.LINE.x, Config.LINE.z)
			expect(twice("dye")).toEqual({ true, false })
			made(w, p, 1)
			w.at, w.wild = { x = 0, z = 0, r = 0 }, { { key = "w_1" } }
			expect(twice("paint")).toEqual({ true, false })
			expect(h:System("Work"):Line(p).paint).toBe(2)
			made(w, p, 3)
			beside(w, p, "made_hillcolour", 20)
			expect(twice("hillcolour")).toEqual({ true, false })
			expect(seen(w, p, "hills")).toBe(1)
		end)
	end)
end
