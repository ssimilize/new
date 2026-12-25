-- The post and its four works: the invitation, the parcels, the flying chest and the camp, each used and each with its cheats, and the
-- invitation through the client. The first block needs no kernel.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("The post, rules", function()
		local Rules = t.Shared("Work", "Post")
		local lines = {
			budling = { rarity = 1, world = "toon" },
			staticat = { rarity = 3, world = "toon" },
			inklet = { rarity = 2, world = "toon" },
			cometkit = { rarity = 4, world = "toon" },
			mudpuff = { rarity = 1, world = "moon" },
		}
		local function open(land)
			return land == "toon"
		end

		it("asks only those she has met, no legend and nobody from a folded land", function()
			expect({
				Rules.invitable("budling", lines, open),
				Rules.invitable("cometkit", lines, open),
				Rules.invitable("mudpuff", lines, open),
				Rules.invitable("nobody", lines, open),
				Rules.invitable(nil, lines, open),
			}).toEqual({ true, false, false, false, false })
			local met = { "staticat", "budling", "staticat", "cometkit", "inklet" }
			expect(Rules.faces(met, lines, open, 3, 0)).toEqual({ "budling", "inklet", "staticat" })
			expect(Rules.faces(met, lines, open, 2, 1)).toEqual({ "staticat", "budling" }) -- another time, others
			expect(Rules.faces({}, lines, open, 3, 0)).toEqual({})
		end)

		it("sends the treat she has most of and brings back another", function()
			expect(Rules.treat({ apple = 1, carrot = 3, honey = 3 })).toBe("carrot")
			expect(Rules.treat({ apple = 0 })).toBeNil()
			local foods = { "apple", "carrot", "honey" }
			for turn = 0, 4 do
				expect(Rules.back(foods, "apple", turn) ~= "apple").toBe(true)
			end
			expect(Rules.back({ "apple" }, "apple", 1)).toBe("apple")
		end)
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

	local function world()
		return { at = {}, team = { "m2", "m1" }, friendly = false, met = {}, spawned = {}, alive = {} }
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
			Has = function(_, _, line)
				return w.met[line] == true
			end,
			Trust = function()
				return 0, false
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
				Lead = function(_, p)
					return key(p.UserId, w.team[1])
				end,
				Afoot = function()
					return false
				end,
				Busy = function()
					return nil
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
					return {}
				end,
				Spawn = function(_, want)
					table.insert(w.spawned, want)
					local name = "w_" .. #w.spawned
					w.alive[name] = true
					return name
				end,
				Get = function(_, name)
					return w.alive[name] and { key = name } or nil
				end,
				Remove = function(_, name)
					w.alive[name] = nil
				end,
			},
			Friends = Friends,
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

	-- A player whose post stands, with a mudpuff at it.
	local function postoffice()
		local w = boot()
		local h = w.h
		local p = h:Join()
		h:System("Bag"):Add(p, "star", "all", 500, "test")
		h:Section(p, "Home").step = 8 -- room for a great one
		h:Advance(1.1)
		h:Call(p, "Work.Build", { place = "post", have = 1 })
		h:Section(p, "Work").places.post = { id = "m3", size = 0, since = 1, work = 0 }
		h:Section(p, "Work").soon = false
		return w, p
	end

	-- So large is the worker now; a night passes, and what was made is there.
	local function made(w, p, size)
		local h = w.h
		local row = h:Section(p, "Work").places.post
		row.size, row.done, row.work, row.on = size, nil, 0.9, nil
		h:System("Work"):_night(p, 9 * 3600)
		h:Advance(1.1)
		return h:Call(p, "Work.Fetch").works
	end

	local function use(w, p, what, line)
		w.h:Advance(1.1)
		return w.h:Invoke(p, "Work.Use", { what = what, key = line })
	end

	local function stand(w, owner, x, z)
		local wx, wz = w.h:System("Home"):Spot(owner, x, z)
		w.at = { x = wx, y = 3, z = wz, r = 0 }
	end

	local function atLine(w, p)
		local Config = t.Shared("Work", "Config")
		stand(w, p, Config.LINE.x, Config.LINE.z)
	end

	-- Far out, where no ranch lies.
	local function away(w)
		w.at = { x = 5000, y = 3, z = 5000, r = 0 }
	end

	local function seen(w, p, kind)
		return (w.h:Client(p).global.Work[kind] or {})["u" .. p.UserId]
	end

	describe("The post", function()
		it("is open, costs its price, and what is used has its shapes", function()
			local Config = t.Shared("Work", "Config")
			expect({ Config.OPEN.post, Config.PRICE.post }).toEqual({ true, 250 })
			local Recipes = t.Package("Craft.Recipes")
			local list = Recipes.collect(t.Loader.game:GetService("ReplicatedStorage").Systems)
			local byName = {}
			for _, entry in list do
				byName[entry.name] = entry
			end
			local names = { "toon/work_post", "toon/made_invitation_top", "toon/made_chest_top" }
			for _, id in { "invitation", "parcels", "chest", "camp" } do
				table.insert(names, "toon/made_" .. id)
			end
			for _, name in names do
				expect({ name, byName[name] ~= nil }).toEqual({ name, true })
			end
		end)

		it(
			"a kitten folds the invitation: one she has met waits outside her gate, for her eyes only",
			function()
				local w, p = postoffice()
				local h = w.h
				local Config = t.Shared("Work", "Config")
				expect(made(w, p, 0)).toEqual({ { id = "invitation", uses = 1 } })
				atLine(w, p)
				table.clear(h:Section(p, "Home").guests)
				expect(use(w, p, "invitation", "budling").err).toBe("You have not met that one.")
				w.met.budling = true
				expect(use(w, p, "invitation", "budling").ok).toBe(true)
				local want = w.spawned[1]
				local x, z = h:System("Home"):Spot(p, 0, Config.POST.invitation.out)
				expect({ want.line, want.only, want.x, want.z }).toEqual({ "budling", p.UserId, x, z })
				expect(h:System("Work"):Line(p).invitation).toBeNil()
				made(w, p, 0)
				expect(use(w, p, "invitation", "budling").err).toBe("Somebody is coming already.")
				expect(h:System("Work"):Line(p).invitation).toBe(1)
				h:Leave(p)
				expect(w.alive).toEqual({})
			end
		)

		it("a horse packs three parcels: a treat goes to a friend and another comes back", function()
			local w, p = postoffice()
			local h = w.h
			local Bag = h:System("Bag")
			expect(made(w, p, 1)).toEqual({ { id = "parcels", uses = 3 } })
			atLine(w, p)
			expect(use(w, p, "parcels").err).toBe("No friend is here to get it.")
			local q = h:Join(2002, "Other")
			expect(use(w, p, "parcels").err).toBe("No friend is here to get it.") -- not a friend
			w.friendly = true
			expect(use(w, p, "parcels").err).toBe("Your basket is empty.")
			Bag:Add(p, "treat", "apple", 2, "test")
			local answer = use(w, p, "parcels")
			expect({ answer.ok, answer.data.user }).toEqual({ true, 2002 })
			expect({ Bag:Count(q, "treat", "apple"), Bag:Count(p, "treat", "apple") }).toEqual({ 1, 1 })
			expect({ Bag:Count(p, "treat"), answer.data.id ~= "apple" }).toEqual({ 2, true })
			expect(h:LastEvent(q, "Work.Parcel").payload).toEqual({ user = p.UserId, id = "apple" })
			expect(h:System("Work"):Line(p).parcels).toBe(2)
			expect(use(w, p, "parcels").err).toBe("Every friend here has one already.")
			local r = h:Join(3003, "Third")
			Bag:Add(r, "treat", "carrot", 30, "test")
			expect(use(w, p, "parcels").err).toBe("Their baskets are full.")
			expect({ h:System("Work"):Line(p).parcels, Bag:Count(p, "treat") }).toEqual({ 2, 2 })
		end)

		it(
			"a house raises the flying chest: whistled down anywhere, six things more find room for a day",
			function()
				local w, p = postoffice()
				local h = w.h
				local Config = t.Shared("Work", "Config")
				local Bag = h:System("Bag")
				local before = Bag:Room(p, "thing")
				expect(made(w, p, 2)).toEqual({}) -- a great one does not go onto the line
				away(w)
				expect(use(w, p, "chest").ok).toBe(true)
				expect(Bag:Room(p, "thing")).toBe(before + Config.POST.chest.room)
				expect(seen(w, p, "chests") ~= nil).toBe(true)
				expect(use(w, p, "chest").err).toBe("It is down already.")
				local _, piece = h:System("Home"):Find(p, "made_chest")
				expect(piece.size).toBe(2) -- it stays
				p = h:Rejoin(p, 60)
				h:Advance(1.1)
				expect(seen(w, p, "chests") ~= nil).toBe(true)
				h:Advance(Config.POST.chest.seconds)
				expect({ seen(w, p, "chests"), Bag:Room(p, "thing") }).toEqual({ nil, before })
			end
		)

		it("a hill lifts a house: it comes down in the land for a day and a friend learns the way", function()
			local w, p = postoffice()
			local h = w.h
			local Config = t.Shared("Work", "Config")
			local q = h:Join(2002, "Other")
			w.friendly = true
			expect(made(w, p, 3)).toEqual({})
			stand(w, p, 0, 0)
			expect(use(w, p, "camp").err).toBe("Not over a home.")
			away(w)
			expect(use(w, p, "camp").ok).toBe(true)
			local row = seen(w, p, "camps")
			expect({ row.x, row.z }).toEqual({ 5000, 5000 })
			expect(h:LastEvent(q, "Work.Camped").payload).toEqual({ user = p.UserId, x = 5000, z = 5000 })
			local _, small = h:System("Home"):Find(p, "made_camp")
			expect(small.size).toBe(0)
			expect(use(w, p, "camp").err).toBe("Not just now.")
			p = h:Rejoin(p, 60)
			h:Advance(1.1)
			expect(seen(w, p, "camps") ~= nil).toBe(true)
			h:Advance(Config.POST.camp.seconds)
			expect(seen(w, p, "camps")).toBeNil()
		end)
	end)

	describe("The post, cheats", function()
		it("nothing without one, not a legend, not from afar, not with another's great one", function()
			local w, p = postoffice()
			local h = w.h
			local Config = t.Shared("Work", "Config")
			w.friendly = true
			atLine(w, p)
			w.met.budling, w.met.cometkit = true, true
			for _, what in { "invitation", "parcels", "chest", "camp" } do
				expect(use(w, p, what, "budling").err).toBe("Not just now.")
			end

			made(w, p, 0)
			expect(use(w, p, "invitation", "nobody").err).toBe("Not just now.")
			expect(use(w, p, "invitation").err).toBe("Not just now.")
			stand(w, p, Config.LINE.x + Config.LINE.near + 4, Config.LINE.z)
			expect(use(w, p, "invitation", "budling").err).toBe("It is too far away.")
			expect({ h:System("Work"):Line(p).invitation, #w.spawned }).toEqual({ 1, 0 })

			made(w, p, 3)
			local q = h:Join(2002, "Other")
			away(w)
			expect(use(w, q, "camp").err).toBe("Not just now.")
			expect(use(w, q, "chest").err).toBe("Not just now.")
		end)

		it("asked twice at once, one parcel goes", function()
			local w, p = postoffice()
			local h = w.h
			made(w, p, 1)
			atLine(w, p)
			h:Join(2002, "Other")
			w.friendly = true
			h:System("Bag"):Add(p, "treat", "apple", 5, "test")
			h:Advance(1.1)
			local first = h:Invoke(p, "Work.Use", { what = "parcels" })
			local second = h:Invoke(p, "Work.Use", { what = "parcels" })
			expect({ first.ok, second.ok }).toEqual({ true, false })
			expect(h:System("Work"):Line(p).parcels).toBe(2)
		end)
	end)

	describe("The post, client", function()
		local FRAME = 1 / 30

		it("at the washing line the two faces are tapped, then one of them, and it is on its way", function()
			local Config = t.Shared("Work", "Config")
			local Rules = t.Shared("Home", "Rules")
			local Vector2, CFrame = t.Roblox.Vector2, t.Roblox.CFrame
			local w, kinds = world(), monsters()
			local others = stubs(w, kinds, {})
			local h = t.TestKernel.new({ systems = { "big", "bag", "home", "work" }, stubs = others })
			w.h = h
			local p = h:Join()
			h:Step()
			local c = t.ClientHarness.new(h, p, { viewport = Vector2.new(568, 320) })
			local state = { offers = {}, puts = {}, buttons = {}, pictured = {}, marks = {} }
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
					Body = function()
						return nil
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
						Picture = function(props)
							table.insert(state.pictured, props.Line)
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
					Mark = function(_, id, mark)
						state.marks[id] = mark
						return function()
							state.marks[id] = nil
						end
					end,
					Pals = function()
						return {}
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
			w.met.budling = true
			c.kernel:Get("Work"):Post()._known = function()
				return { "budling" }
			end

			h:System("Bag"):Add(p, "star", "all", 500, "test")
			h:Call(p, "Work.Build", { place = "post", have = 1 })
			h:Section(p, "Work").line.invitation = 2
			h:System("Work"):Use(p, "invitation") -- one is left, and the client is told
			local site = c.kernel:Get("Home"):Mine()
			local place = Rules.frame(site) * CFrame.new(Config.LINE.x, 3, Config.LINE.z)
			w.at = { x = place.X, z = place.Z, r = 0 }
			c.character.PrimaryPart.CFrame = place
			c:Advance(1.5, FRAME)

			local offer = state.offers["work.post"] or error("the invitation is not offered")
			expect(offer.icon).toBe("friends")
			c.world:Run(offer.fn)
			c:Advance(0.5, FRAME)
			c.world:Run(state.puts.tray)
			expect(state.pictured).toEqual({ "budling" })
			c.world:Run(state.buttons.WorkFace_1)
			c:Advance(2.5, FRAME)
			expect(w.spawned[1].line).toBe("budling")
			expect(state.marks.work_guest ~= nil).toBe(true)
			expect(state.puts.tray).toBeNil()
			expect(c:Problems()).toEqual({})
		end)
	end)
end
