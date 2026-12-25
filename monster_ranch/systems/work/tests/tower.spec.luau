-- The call tower and its four works: the lullaby shell, the fanfares, the great dinner bell and the horn, each used and each with its
-- cheats, and the shell through the client. The first block needs no kernel.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("The call tower, rules", function()
		local Rules = t.Shared("Work", "Tower")
		local Config = t.Shared("Work", "Config")

		it("has three pictures, each with its cloud and its button", function()
			expect(#Config.TOWER.shell.wishes).toBe(3)
			for _, wish in Config.TOWER.shell.wishes do
				expect({ wish, Rules.wish(wish), Rules.PICTURES[wish] ~= nil, Rules.ICONS[wish] ~= nil }).toEqual({
					wish,
					true,
					true,
					true,
				})
			end
			expect({ Rules.wish("sock"), Rules.wish(nil), Rules.wish(1) }).toEqual({ false, false, false })
		end)

		it(
			"keeps a lullaby until its hour and finds the hill nearest the gate, of her own land only",
			function()
				expect({ Rules.dreams(nil, 1), Rules.dreams({ till = 5 }, 4), Rules.dreams({ till = 5 }, 5) }).toEqual({
					false,
					true,
					false,
				})
				local rows = {
					{ land = "a", n = 1, x = 100, z = 0 },
					{ land = "a", n = 2, x = -10, z = 0 },
					{ land = "b", n = 1, x = 0, z = 0 },
				}
				expect(Rules.hill(rows, "a", 0, 0).n).toBe(2)
				expect(Rules.hill(rows, "a", 90, 5).n).toBe(1)
				expect(Rules.hill(rows, "c", 0, 0)).toBeNil()
			end
		)
	end)

	local function monsters()
		return {
			m1 = { line = "cometkit", stuff = "ink", coat = false, hat = false, name = "" },
			m2 = { line = "budling", stuff = "ink", coat = false, hat = false, name = "" },
			m3 = { line = "mudpuff", stuff = "ink", coat = false, hat = false, name = "" },
		}
	end

	local function key(user, id)
		return "m_" .. user .. "_" .. string.sub(id, 2)
	end

	-- What the systems that are not here answer; w turns their answers.
	local function stubs(w, kinds, posts)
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
				return kinds[id]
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
			w.h:System("Big"):SetSize(p, key(p.UserId, id), 0)
			table.remove(w.team, table.find(w.team, id))
			return true
		end
		return {
			Land = {
				Height = function()
					return 0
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
					return w.lead or key(p.UserId, w.team[1])
				end,
				Afoot = function()
					return w.afoot
				end,
				Busy = function()
					return w.busy
				end,
				Friendly = function()
					return w.friendly
				end,
				Within = function()
					return {}
				end,
			},
			Wild = {
				Near = function()
					return w.wild
				end,
			},
			Ring = {
				Of = function()
					return w.fighting
				end,
				Slow = function(_, _, seconds)
					table.insert(w.slowed, seconds)
				end,
			},
			Hills = {
				Awake = function()
					return w.awake
				end,
				Next = function()
					return w.coming
				end,
				-- w.turning = one that somebody else has made turn over already
				Want = function(_, _, land, n, within)
					w.wanted = { land = land, n = n, within = within }
					w.coming = w.turning or { land = land, hill = n, at = 500 }
					return w.coming.at
				end,
			},
			Dreams = {
				Wish = function(_, _, id, wish)
					table.insert(w.wished, { id, wish })
				end,
			},
			Friends = Friends,
		}
	end

	local function world()
		return {
			at = {},
			team = { "m2", "m1" },
			afoot = false,
			friendly = false,
			wild = {},
			slowed = {},
			wished = {},
		}
	end

	local function boot()
		local w, kinds, posts = world(), monsters(), {}
		local others = stubs(w, kinds, posts)
		local h = t.TestKernel.new({ systems = { "big", "bag", "home", "work" }, stubs = others })
		w.h = h
		h:System("Big"):RegisterKind("m", {
			Look = function(body)
				local user, id = others.Friends:Of(body)
				local p = user and h.kernel:PlayerByUserId(user)
				if not p or not kinds[id] then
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
		return w
	end

	-- A player whose call tower stands, with a mudpuff at it.
	local function tower()
		local w = boot()
		local h = w.h
		local p = h:Join()
		h:System("Bag"):Add(p, "star", "all", 1000, "test")
		h:Section(p, "Home").step = 8 -- room for a great one
		h:Advance(1.1)
		h:Call(p, "Work.Build", { place = "tower", have = 1 })
		h:Section(p, "Work").places.tower = { id = "m3", size = 0, since = 1, work = 0 }
		h:Section(p, "Work").soon = false
		return w, p
	end

	-- So large is the worker now; a night passes, and what was made is there.
	local function made(w, p, size)
		local h = w.h
		local row = h:Section(p, "Work").places.tower
		row.size, row.done, row.work, row.on = size, nil, 0.9, nil
		h:System("Work"):_night(p, 9 * 3600)
		h:Advance(1.1)
		return h:Call(p, "Work.Fetch").works
	end

	local function use(w, p, what, wish)
		w.h:Advance(1.1)
		return w.h:Invoke(p, "Work.Use", { what = what, key = wish })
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

	local function began(w, p)
		w.h.kernel.Bus:Publish("Ring.Began", p, { fight = 1, kind = "wild" })
		w.h:Step()
	end

	describe("The call tower", function()
		it("is open, costs its price, and what is used has its shapes", function()
			local Config = t.Shared("Work", "Config")
			local Rules = t.Shared("Work", "Tower")
			expect({ Config.OPEN.tower, Config.PRICE.tower }).toEqual({ true, 600 })
			local Recipes = t.Package("Craft.Recipes")
			local list = Recipes.collect(t.Loader.game:GetService("ReplicatedStorage").Systems)
			local byName = {}
			for _, entry in list do
				byName[entry.name] = entry
			end
			local names = { "toon/work_tower" }
			for _, id in { "shell", "fanfares", "dinnerbell", "horn" } do
				table.insert(names, "toon/made_" .. id)
			end
			for _, recipe in Rules.PICTURES do
				table.insert(names, recipe)
			end
			for _, name in names do
				expect({ name, byName[name] ~= nil }).toEqual({ name, true })
			end
		end)

		it("a kitten tunes the shell: the one she rides dreams of the picture for a day", function()
			local w, p = tower()
			local h = w.h
			local Config = t.Shared("Work", "Config")
			expect(made(w, p, 0)).toEqual({ { id = "shell", uses = 1 } })
			stand(w, p, Config.LINE.x, Config.LINE.z)
			expect(use(w, p, "shell", "moon").ok).toBe(true)
			expect(h:System("Work"):Line(p).shell).toBeNil()
			local row = seen(w, p, "lullabies")
			expect({ row.key, row.wish }).toEqual({ key(p.UserId, "m2"), "moon" })
			expect(w.wished).toEqual({ { "m2", "moon" } })
			p = h:Rejoin(p, 60)
			h:Advance(1.1)
			expect(seen(w, p, "lullabies").wish).toBe("moon")
			h:Advance(Config.TOWER.shell.seconds)
			expect(seen(w, p, "lullabies")).toBeNil()
			expect(h:Section(p, "Work").lullaby).toBeNil()
		end)

		it("a horse blows three fanfares: spent when the fight begins, not before", function()
			local w, p = tower()
			local h = w.h
			local Config = t.Shared("Work", "Config")
			expect(made(w, p, 1)).toEqual({ { id = "fanfares", uses = 3 } })
			w.at = { x = 0, z = 0, r = 0 }
			expect(use(w, p, "fanfares").err).toBe("It is too far away.") -- no wild one near
			w.wild = { { key = "w_1" } }
			expect(use(w, p, "fanfares").ok).toBe(true)
			expect({ h:System("Work"):Line(p).fanfares, seen(w, p, "songs") }).toEqual({ 3 })
			expect(use(w, p, "fanfares").err).toBe("Not just now.") -- they are ready already
			began(w, p)
			expect(h:System("Work"):Line(p).fanfares).toBe(2)
			expect(seen(w, p, "songs") ~= nil).toBe(true)
			expect(w.slowed).toEqual({ Config.TOWER.song.beat })
			w.h.kernel.Bus:Publish("Ring.Over", p, { won = true })
			h:Step()
			expect(seen(w, p, "songs")).toBeNil()
			-- ready, but no fight in time: nothing is spent
			expect(use(w, p, "fanfares").ok).toBe(true)
			h:Advance(Config.TOWER.song.armed + 1)
			began(w, p)
			expect({ h:System("Work"):Line(p).fanfares, seen(w, p, "songs") }).toEqual({ 2 })
		end)

		it("a house hangs the great bell: friends here hear it once and learn the way to the gate", function()
			local w, p = tower()
			local h = w.h
			local HomeConfig = t.Shared("Home", "Config")
			expect(made(w, p, 2)).toEqual({}) -- a great one does not go onto the line
			local piece = beside(w, p, "made_dinnerbell")
			expect(piece.size).toBe(2)
			expect(use(w, p, "dinnerbell").err).toBe("Nobody is here to hear it.")
			local q = h:Join(2002, "Other")
			expect(use(w, p, "dinnerbell").err).toBe("Nobody is here to hear it.") -- not a friend
			expect(h:Section(p, "Work").bell).toBe("fresh")
			w.friendly = true
			local answer = use(w, p, "dinnerbell")
			expect({ answer.ok, answer.data.n }).toEqual({ true, 1 })
			local x, z = h:System("Home"):Spot(p, HomeConfig.GATE.x, HomeConfig.GATE.z)
			expect(h:LastEvent(q, "Work.Rung").payload).toEqual({ user = p.UserId, x = x, z = z })
			expect(h:LastEvent(p, "Work.Rung")).toBeNil()
			local _, small = h:System("Home"):Find(p, "made_dinnerbell")
			expect(small.size).toBe(0)
			expect(use(w, p, "dinnerbell").err).toBe("Not just now.")
		end)

		it(
			"a hill raises the horn: the next Hill is one of her own land, and it is not spent for nothing",
			function()
				local w, p = tower()
				local h = w.h
				local HomeConfig = t.Shared("Home", "Config")
				local Lands = t.Content("Lands")
				expect(made(w, p, 3)).toEqual({})
				local piece = beside(w, p, "made_horn", 20)
				expect(piece.size).toBe(3)
				w.awake = { key = "g_toon_1" }
				expect(use(w, p, "horn").err).toBe("One is awake already.")
				w.awake = nil
				w.turning = { land = "nowhere", hill = 1, at = 100 }
				expect(use(w, p, "horn").err).toBe("Not just now.")
				expect(h:Section(p, "Work").horn).toBe("fresh")
				w.turning = nil
				expect(use(w, p, "horn").ok).toBe(true)
				local x, z = h:System("Home"):Spot(p, HomeConfig.GATE.x, HomeConfig.GATE.z)
				expect({ w.wanted.land, w.wanted.within }).toEqual({ Lands.at(x, z), math.huge })
				expect(h:LastEvent(p, "Work.Blown").payload.user).toBe(p.UserId)
				local _, small = h:System("Home"):Find(p, "made_horn")
				expect(small.size).toBe(0)
				expect(use(w, p, "horn").err).toBe("Not just now.")
			end
		)
	end)

	describe("The call tower, cheats", function()
		it("nothing without one, not another's monster, not a picture of her own, not from afar", function()
			local w, p = tower()
			local h = w.h
			local Config = t.Shared("Work", "Config")
			stand(w, p, Config.LINE.x, Config.LINE.z)
			expect(use(w, p, "shell", "moon").err).toBe("Not just now.") -- none on the line
			w.wild = { { key = "w_1" } }
			for _, what in { "fanfares", "dinnerbell", "horn" } do
				expect(use(w, p, what).err).toBe("Not just now.")
			end

			made(w, p, 0)
			expect(use(w, p, "shell", "sock").err).toBe("Not just now.")
			expect(use(w, p, "shell").err).toBe("Not just now.")
			w.lead = "m_999_2" -- somebody else's
			expect(use(w, p, "shell", "moon").err).toBe("Ride the one who shall dream.")
			w.lead, w.afoot = nil, true
			expect(use(w, p, "shell", "moon").err).toBe("Ride the one who shall dream.")
			w.afoot = false
			stand(w, p, Config.LINE.x + Config.LINE.near + 4, Config.LINE.z)
			expect(use(w, p, "shell", "moon").err).toBe("It is too far away.")
			expect(h:System("Work"):Line(p).shell).toBe(1)
			expect({ seen(w, p, "lullabies"), #w.wished }).toEqual({ nil, 0 })

			made(w, p, 1)
			w.fighting = { fight = 1 }
			expect(use(w, p, "fanfares").err).toBe("Not just now.")
			w.fighting = nil
			began(w, p) -- never made ready
			expect({ h:System("Work"):Line(p).fanfares, #w.slowed }).toEqual({ 3, 0 })
		end)

		it("the great ones are hers alone and are not used from afar", function()
			local w, p = tower()
			local h = w.h
			w.friendly = true
			made(w, p, 2)
			local q = h:Join(2002, "Other")
			beside(w, p, "made_dinnerbell", 80)
			expect(use(w, p, "dinnerbell").err).toBe("It is too far away.")
			beside(w, p, "made_dinnerbell")
			expect(use(w, q, "dinnerbell").err).toBe("Not just now.")
			expect(h:LastEvent(q, "Work.Rung")).toBeNil()
			local _, piece = h:System("Home"):Find(p, "made_dinnerbell")
			expect(piece.size).toBe(2)
		end)

		it("asked twice at once, one is spent", function()
			local w, p = tower()
			local h = w.h
			local Config = t.Shared("Work", "Config")
			made(w, p, 0)
			stand(w, p, Config.LINE.x, Config.LINE.z)
			h:Advance(1.1)
			local first = h:Invoke(p, "Work.Use", { what = "shell", key = "moon" })
			local second = h:Invoke(p, "Work.Use", { what = "shell", key = "party" })
			expect({ first.ok, second.ok }).toEqual({ true, false })
			expect(seen(w, p, "lullabies").wish).toBe("moon")
		end)
	end)

	describe("The call tower, client", function()
		local Config = t.Shared("Work", "Config")
		local Rules = t.Shared("Home", "Rules")
		local FRAME = 1 / 30

		it(
			"at the washing line the shell is tapped, then a picture, and a cloud holds it over her",
			function()
				local Vector2, CFrame = t.Roblox.Vector2, t.Roblox.CFrame
				local w, kinds = world(), monsters()
				local others = stubs(w, kinds, {})
				local h = t.TestKernel.new({ systems = { "big", "bag", "home", "work" }, stubs = others })
				w.h = h
				local p = h:Join()
				h:Step()
				local c = t.ClientHarness.new(h, p, { viewport = Vector2.new(568, 320) })
				local state = { offers = {}, puts = {}, buttons = {} }
				local body
				local client = {
					Mount = {
						Lead = function()
							return key(p.UserId, "m2")
						end,
						Body = function()
							return nil
						end,
						Place = function()
							return c.character.PrimaryPart.CFrame
						end,
						Eye = function()
							return nil
						end,
						Solids = function()
							return { Set = function() end, Drop = function() end }
						end,
						Seen = function()
							return nil
						end,
						Size = function()
							return 1
						end,
						Busy = function()
							return nil
						end,
						Take = function() end,
						Give = function() end,
						Carry = function() end,
					},
					Friends = {
						Team = function()
							return { "m2" }
						end,
						Key = function(_, id)
							return key(p.UserId, id)
						end,
						Holds = function()
							return 3
						end,
						List = function()
							return { "m1", "m2" }
						end,
						Get = function(_, id)
							return kinds[id]
						end,
						Body = function(_, of)
							return of == key(p.UserId, "m2") and body or nil
						end,
					},
					Wild = {
						Near = function()
							return {}
						end,
						Row = function()
							return nil
						end,
					},
					Hud = {
						Kit = {
							Button = function(props)
								state.buttons[props.Name] = props.Do
								return nil
							end,
						},
						Put = function(_, id, build)
							state.puts[id] = build
							return function()
								state.puts[id] = nil
							end
						end,
						Door = function()
							return function() end
						end,
						Mark = function()
							return function() end
						end,
						Offer = function(_, id, offer)
							state.offers[id] = offer
							return function()
								if state.offers[id] == offer then
									state.offers[id] = nil
								end
							end
						end,
					},
				}
				local get = c.kernel.Get
				c.kernel.Get = function(self, name)
					return client[name] or get(self, name)
				end
				c:Advance(1.2, FRAME)

				h:Section(p, "Work").line.shell = 1
				h:System("Work"):Use(p, "nothing") -- no such thing: nothing happens
				h:System("Bag"):Add(p, "star", "all", 1000, "test")
				h:Call(p, "Work.Build", { place = "tower", have = 1 })
				h:Section(p, "Work").line.shell = 2
				h:System("Work"):Use(p, "shell") -- one is left, and the client is told
				local site = c.kernel:Get("Home"):Mine()
				local place = Rules.frame(site) * CFrame.new(Config.LINE.x, 3, Config.LINE.z)
				w.at = { x = place.X, z = place.Z, r = 0 }
				c.character.PrimaryPart.CFrame = place
				body = { gone = false, height = 8, place = place }
				c:Advance(1.5, FRAME)

				local offer = state.offers["work.tower"] or error("the shell is not offered")
				expect(offer.icon).toBe("moon")
				c.world:Run(offer.fn)
				c:Advance(0.5, FRAME)
				expect(state.offers["work.tower"]).toBeNil() -- the pictures are up instead
				c.world:Run(state.puts.tray)
				c.world:Run(state.buttons.WorkWish_choir)
				c:Advance(2.5, FRAME)
				expect(h:Section(p, "Work").lullaby.wish).toBe("choir")
				expect(state.puts.tray).toBeNil()
				expect(c.kernel:Get("Work"):Tower().clouds[key(p.UserId, "m2")].wish).toBe("choir")
				expect(c:Problems()).toEqual({})
			end
		)
	end)
end
