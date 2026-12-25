-- Showing a place by riding there, who then stands at it, and taking along what is ready; visitors come to say hello.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Home", "Rules")
	local Config = t.Shared("Work", "Config")
	local Vector2, CFrame, Enum = t.Roblox.Vector2, t.Roblox.CFrame, t.Roblox.Enum
	local FRAME = 1 / 30

	local function boot()
		local at, state = {}, { lead = "m1", offers = {}, puts = {} }
		local monsters = {
			m1 = { line = "staticat", stuff = "ink", coat = false, hat = false, name = "Mama" },
			m2 = { line = "budling", stuff = "ink", coat = false, hat = false, name = "" },
		}
		local function key(p, id)
			return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
		end
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home", "work" },
			stubs = {
				Land = {
					Height = function()
						return 0
					end,
				},
				Mount = {
					Where = function()
						return at.x and at or nil
					end,
					Near = function(_, _, x, z, reach)
						return at.x ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 < reach * reach
					end,
					Busy = function()
						return nil
					end,
					Lead = function(_, p)
						return state.lead and key(p, state.lead)
					end,
					Within = function()
						return {}
					end,
				},
				Friends = {
					List = function()
						return { "m1", "m2" }
					end,
					Team = function()
						return state.lead and { state.lead } or {}
					end,
					Get = function(_, _, id)
						return monsters[id]
					end,
					Key = function(_, p, id)
						return key(p, id)
					end,
					Of = function(_, body)
						local user, n = string.match(body, "^m_(%d+)_(%d+)$")
						return tonumber(user), n and "m" .. n
					end,
					Leave = function()
						state.lead = nil
						return true
					end,
					Order = function(_, _, ids)
						state.lead = ids[1]
						return true
					end,
					Holds = function()
						return 3
					end,
					Join = function()
						return "m3"
					end,
					Remember = function()
						return 1
					end,
				},
			},
		})
		local p = h:Join()
		h:Step()
		-- as friends does it: who works at home is large with the lights of the home
		h:System("Big"):RegisterKind("m", {
			Look = function(body)
				local user, n = string.match(body, "^m_(%d+)_(%d+)$")
				local id = n and "m" .. n
				if tonumber(user) ~= p.UserId or not monsters[id] then
					return nil
				end
				local home = state.lead ~= id and h:System("Work"):Busy(p, id) ~= nil
				return {
					natural = 0,
					cap = 3,
					owner = p.UserId,
					purse = if home then "home" else "hand",
					may = true,
				}
			end,
		})
		local c = t.ClientHarness.new(h, p, { viewport = Vector2.new(568, 320) })
		-- The client halves of those that are not here.
		local kernel = c.kernel
		local get = kernel.Get
		local others = {
			Mount = {
				Lead = function()
					return state.lead and key(p, state.lead)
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
					return state.taken
				end,
				Take = function(_, why)
					state.taken = why
				end,
				Give = function()
					state.taken = nil
				end,
				Carry = function() end,
			},
			Friends = {
				Team = function()
					return state.lead and { state.lead } or {}
				end,
				Key = function(_, id)
					return key(p, id)
				end,
				Holds = function()
					return 3
				end,
				List = function()
					return { "m1", "m2" }
				end,
				Get = function(_, id)
					return monsters[id]
				end,
				Body = function()
					return nil -- none of them stands about beside her
				end,
			},
			Wild = {
				Near = function()
					return state.wild or {}
				end,
				Row = function()
					return (state.wild or {})[1]
				end,
			},
			Hud = {
				Put = function(_, id, build, how)
					state.puts[id] = { build = build, back = how and how.Back }
					return function()
						state.puts[id] = nil
					end
				end,
				Door = function(_, leave)
					state.door = leave
					return function()
						state.door = nil
					end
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
		kernel.Get = function(self, name)
			return others[name] or get(self, name)
		end
		c:Advance(1.2, FRAME)
		return h,
			p,
			c,
			state,
			function(x, z)
				local site = c.kernel:Get("Home"):Mine()
				local place = Rules.frame(site) * CFrame.new(x, 3, z)
				at.x, at.z = place.X, place.Z
				c.character.PrimaryPart.CFrame = place
				c:Advance(0.7, FRAME)
			end
	end
	local function take(c, state, id)
		local offer = state.offers[id] or error("nothing is offered: " .. id)
		c.world:Run(offer.fn)
		c:Advance(2.5, FRAME)
	end

	describe("Work, client", function()
		it("shows a place by riding there once, and takes along what lies ready", function()
			local h, p, c, state, stand = boot()
			local Home, Work = h:System("Home"), h:System("Work")
			local _, piece = Home:Find(p, "work_mill")
			expect(piece ~= nil).toBe(true)
			stand(0, 45)
			expect(state.offers["work.show"]).toBeNil()
			stand(piece.x, piece.z + 4)
			take(c, state, "work.show")
			expect(Work:Busy(p, "m1")).toBe("mill")
			local crew = c.kernel:Get("Work"):Crew()
			expect(crew.workers.mill.row.id).toBe("m1")
			c:Advance(6, FRAME)
			expect(state.offers["work.show"]).toBeNil() -- nobody is ridden now
			-- What is finished is seen, and comes along as one walks up to it.
			local save = h:Section(p, "Work")
			Home:Add(p, "work_oven", 14, 0)
			save.places.oven = { id = "m2", size = 0, since = 1, work = 0, done = 0 }
			stand(40, 40)
			h:Advance(21)
			c:Advance(1, FRAME)
			local where
			crew:Tables(function(place, work, spot)
				if place == "oven" and work.id == "biscuit" then
					where = spot
				end
			end)
			expect(where ~= nil).toBe(true)
			local _, oven = Home:Find(p, "work_oven")
			stand(oven.x, oven.z + 5)
			c:Advance(2, FRAME)
			expect(Work:Line(p).biscuit).toBe(1)
			expect(save.places.oven.done).toBeNil()
			c:Advance(1, FRAME)
			local left = 0
			crew:Tables(function()
				left += 1
			end)
			expect(left).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it("shows workers of all four sizes at all twelve places, and nothing stays when they go", function()
			local h, p, c, _, stand = boot()
			local Home = h:System("Home")
			h:Section(p, "Home").step = 10
			for index, row in Config.List do
				if not Home:Find(p, "work_" .. row.id) then
					Home:Add(p, "work_" .. row.id, -40 + 16 * (index % 6), if index > 6 then 12 else -12)
				end
			end
			local save = h:Section(p, "Work")
			stand(0, 30)
			for size = 0, 3 do
				for _, row in Config.List do
					save.places[row.id] = { id = "m2", size = size, since = 0, work = 0 }
				end
				for _, good in { "fruit", "flour", "bale" } do
					save.crate[good] = 4
				end
				h:Advance(21)
				c:Advance(8, FRAME)
				local count = 0
				for _, worker in c.kernel:Get("Work"):Crew().workers do
					expect(worker.row.size).toBe(size)
					count += 1
				end
				expect(count).toBe(#Config.List)
				expect(c:Problems()).toEqual({})
			end
			table.clear(save.places)
			h:Advance(21)
			c:Advance(1, FRAME)
			expect(next(c.kernel:Get("Work"):Crew().workers)).toBeNil()
		end)
	end)

	describe("Evening and morning", function()
		it("on a pad: left and right choose who sleeps there, up and down drag it, A lets go", function()
			local h, p, c, _, stand = boot()
			local Home, save = h:System("Home"), h:Section(p, "Work")
			Home:RegisterLights("spec", function()
				return 4
			end)
			save.places.mill = { id = "m2", size = 0, since = 1, work = 0 }
			stand(0, 40)
			h:Advance(21)
			c:Advance(2, FRAME)
			local evening = c.kernel:Get("Work"):Evening()
			c.world:Run(function()
				evening:Open()
			end)
			c:Advance(1.5, FRAME)
			c:UseGamepad(true)
			c:Press(Enum.KeyCode.DPadRight)
			expect(evening.pick).toBe("mill")
			c:Press(Enum.KeyCode.DPadUp)
			c:Advance(1.5, FRAME)
			expect({ evening:Size("mill"), save.places.mill.size }).toEqual({ 1, 1 })
			c:Press(Enum.KeyCode.DPadDown)
			c:Advance(1.5, FRAME)
			expect(save.places.mill.size).toBe(0)
			c:Press(Enum.KeyCode.ButtonA)
			expect(evening.pick).toBeNil()
			expect(evening.On).toBe(true)
			c.world:Run(function()
				evening:Close()
			end)
			c:Advance(1, FRAME)
			expect(c:Problems()).toEqual({})
		end)

		it("from the lantern a finger makes the baker large, and the line shows what was fetched", function()
			local h, p, c, state, stand = boot()
			local Home = h:System("Home")
			local save = h:Section(p, "Work")
			Home:RegisterLights("spec", function()
				return 4
			end)
			save.places.mill = { id = "m2", size = 0, since = 1, work = 0 }
			stand(0, 40)
			h:Advance(21)
			c:Advance(2, FRAME)
			local Work = c.kernel:Get("Work")
			local evening = Work:Evening()
			expect(evening ~= nil).toBe(true)
			local lantern = state.offers["work.lantern"] -- for a pad and for keys, right before it
			expect(lantern ~= nil).toBe(true)
			c.world:Run(lantern.fn)
			c:Advance(1.5, FRAME)
			expect(evening.thoughts:Shown("mill").id).toBe("pinwheel")
			c.world:Run(function()
				expect(evening:Slide("mill", 1)).toBe(true)
			end)
			expect(evening:Size("mill")).toBe(1) -- at once
			c:Advance(1, FRAME)
			expect(save.places.mill.size).toBe(1)
			expect(evening.thoughts:Shown("mill").id).toBe("leaves")
			c.world:Run(function()
				evening:Close(true)
			end)
			c:Advance(1, FRAME)
			expect(c.kernel:Get("Mount"):Busy()).toBeNil()
			-- On the line everybody sees it.
			save.line.leaves = 3
			h:System("Work"):Use(p, "leaves")
			c:Advance(3, FRAME)
			expect(Work:Lines():Order()).toEqual({ "leaves" })
			expect(c:Problems()).toEqual({})
		end)

		it("a morning goes by itself, sets everything free again and is not told twice", function()
			local h, p, c, _, stand = boot()
			local save = h:Section(p, "Work")
			save.places.mill = { id = "m2", size = 0, since = 1, work = 0, done = 0 }
			stand(0, 52)
			h:Advance(21)
			h:Session(p, "Work").morning = { works = { { place = "mill", size = 0 } }, short = true }
			h:System("Work"):Use(p, "flower")
			h:Advance(21)
			c:Advance(1.5, FRAME)
			local morning = c.kernel:Get("Work"):Morning()
			expect(morning.On).toBe(true)
			c:Advance(8, FRAME)
			expect(morning.On).toBe(false)
			expect(save.line.pinwheel).toBe(1)
			expect(save.mornings).toBe(1)
			expect(c.kernel:Get("Mount"):Busy()).toBeNil()
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("The party cake", function()
		it(
			"its flame is offered at the cake; lit, everybody at home runs up and dances until it is eaten",
			function()
				local h, p, c, state, stand = boot()
				local Home, save = h:System("Home"), h:Section(p, "Work")
				Home:RegisterLights("spec", function()
					return 8
				end)
				local slot = Home:Add(p, "made_party", 0, 20)
				h:System("Big"):SetSize(p, Rules.key(p.UserId, slot), 2)
				save.places.mill, save.cake = { id = "m2", size = 0, since = 1, work = 0 }, "fresh"
				h.kernel.State:Dirty(p, { "profile", "Work", "cake" })
				local cake = Home:Pieces(p)[slot]
				h:Advance(21)
				stand(cake.x, cake.z + 30)
				c:Advance(1.5, FRAME)
				take(c, state, "work.party")
				c:Advance(8, FRAME)
				expect(state.offers["work.party"]).toBeNil()
				local worker = c.kernel:Get("Work"):Crew().workers.mill
				local yard = c.kernel:Get("Home"):Yard()
				local far = (
					(worker.critter.place.Position - yard:Frame(yard.want[slot]).Position)
					* t.Roblox.Vector3.new(1, 0, 1)
				).Magnitude
				expect({ far < 20, worker.guest ~= nil }).toEqual({ true, true })
				h:Advance(Config.PARTY.seconds)
				c:Advance(2, FRAME)
				expect({ Home:Pieces(p)[slot].size, save.cake == nil }).toEqual({ 0, true })
				expect(c:Problems()).toEqual({})
			end
		)
	end)

	describe("Taking one off", function()
		it(
			"the prompt over a place with somebody at it takes it off on foot, and changes seats from the saddle",
			function()
				local h, p, c, state, stand = boot()
				local Home, Work = h:System("Home"), h:System("Work")
				local _, piece = Home:Find(p, "work_mill")
				stand(piece.x, piece.z + 4)
				take(c, state, "work.show")
				expect(Work:Busy(p, "m1")).toBe("mill")
				-- Nobody under her now: the prompt is for the one at the mill.
				c:Advance(1.2, FRAME)
				expect({ state.offers["work.show"] == nil, state.offers["work.off"] ~= nil }).toEqual({
					true,
					true,
				})
				take(c, state, "work.off")
				expect(Work:Busy(p, "m1")).toBeNil()
				expect(state.lead).toBe("m1")
				-- Back to work, and ridden there with the other one: they change seats.
				take(c, state, "work.show")
				state.lead = "m2"
				c:Advance(1.2, FRAME)
				expect(state.offers["work.off"]).toBeNil()
				take(c, state, "work.show")
				expect({ Work:Busy(p, "m2"), state.lead }).toEqual({ "mill", "m1" })
				expect(c:Problems()).toEqual({})
			end
		)
	end)

	describe("Out of the press", function()
		-- the engine of the body, as far as the press asks it
		local function legs(c)
			local Mount, thrown, frames = c.kernel:Get("Mount"), {}, {}
			Mount.Fling = function(_, vy)
				table.insert(thrown, vy)
			end
			Mount.Frames = function(_, name, where)
				frames[name] = where
			end
			Mount.Deck = function()
				return nil
			end
			c.kernel:Get("Friends").Body = function()
				return nil
			end
			return thrown, frames
		end

		it("a spring in the yard throws whoever steps into it, and nobody who passes", function()
			local h, p, c, _, stand = boot()
			local Home = h:System("Home")
			local thrown = legs(c)
			Home:RegisterLights("spec", function()
				return 8
			end)
			local slot = Home:Add(p, "made_spring", 0, 20)
			h:System("Big"):SetSize(p, Rules.key(p.UserId, slot), 2)
			h:Advance(21)
			local spring = Home:Pieces(p)[slot]
			stand(spring.x, spring.z + 30)
			c:Advance(1.5, FRAME)
			expect(#thrown).toBe(0)
			stand(spring.x, spring.z)
			expect(#thrown >= 1).toBe(true)
			expect(thrown[1] > 120).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("stones against stars: the first touch names the price, the second buys one", function()
			local h, p, c, state, stand = boot()
			local Home, Work, Bag, save =
				h:System("Home"), h:System("Work"), h:System("Bag"), h:Section(p, "Work")
			legs(c)
			Home:Add(p, "work_press", -30, 30)
			h:Advance(2)
			c:Advance(1, FRAME)
			local _, piece = Home:Find(p, "work_press")
			stand(piece.x, piece.z + 4)
			take(c, state, "work.show")
			expect(Work:Busy(p, "m1")).toBe("press")
			Bag:Add(p, "star", "all", 100000, "test")
			c:Advance(1, FRAME)
			local before = Bag:Count(p, "star", "all")
			take(c, state, "work.press")
			expect({ save.bought == nil, Bag:Count(p, "star", "all") - before }).toEqual({ true, 0 })
			take(c, state, "work.press")
			expect({ save.bought.n, before - Bag:Count(p, "star", "all") }).toEqual({ 1, 300 })
			expect(c:Problems()).toEqual({})
		end)

		it("the medal hangs on its chest, the laid bridge is drawn, walked on and gone again", function()
			local h, p, c, state, stand = boot()
			local Home, save = h:System("Home"), h:Section(p, "Work")
			local _, frames = legs(c)
			save.places.mill = { id = "m2", size = 0, since = 1, work = 0 }
			h:Advance(21)
			stand(0, 30)
			c:Advance(1, FRAME)
			local press = c.kernel:Get("Work"):Press()

			-- The medal: the one at the mill was ridden for a moment and got it.
			h:System("Friends"):Get(p, "m2").memories = { swim = "toon 0 1" }
			save.line.medal, state.lead = 1, "m2"
			h:Call(p, "Work.Use", { what = "medal" })
			state.lead = "m1"
			c:Advance(1, FRAME)
			local worker = c.kernel:Get("Work"):Crew().workers.mill
			expect(press.hung[worker.critter] ~= nil).toBe(true)

			-- The bridge: out in the land, from where she stands.
			Home:RegisterLights("spec", function()
				return 8
			end)
			local slot = Home:Add(p, "made_bridge", 0, 0)
			h:System("Big"):SetSize(p, Rules.key(p.UserId, slot), 3)
			save.bridge = "fresh"
			stand(0, 300)
			local at = h:System("Mount"):Where(p)
			at.y, at.r = 0, 0
			h:Advance(1.1)
			h:Call(p, "Work.Use", { what = "bridge" })
			c:Advance(1, FRAME)
			local one = press.bridges["u" .. p.UserId]
			expect({ one ~= nil and #one.things, frames["work_bridge_u" .. p.UserId] ~= nil }).toEqual({
				12,
				true,
			})
			expect(Home:Pieces(p)[slot].size).toBe(0)
			save.span.till = 0
			h:Advance(1.1)
			c:Advance(1, FRAME)
			expect({ next(press.bridges) == nil, next(frames) == nil }).toEqual({ true, true })
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Joining in", function()
		for _, place in { "garden", "mill", "oven" } do
			it(
				"a round at the " .. place .. ": its hands, the feast, and what she makes is finished",
				function()
					local h, p, c, state, stand = boot()
					local Home, save = h:System("Home"), h:Section(p, "Work")
					if not Home:Find(p, "work_" .. place) then
						Home:Add(p, "work_" .. place, 14, 0)
					end
					save.places[place] = { id = "m2", size = 0, since = 1, work = 0 }
					save.first, save.soon = false, false
					h:Advance(21)
					local _, piece = Home:Find(p, "work_" .. place)
					stand(piece.x, piece.z + 8)
					c:Advance(1, FRAME)
					take(c, state, "work.join")
					local rounds = c.kernel:Get("Work"):Rounds()
					expect({ rounds.On, state.taken }).toEqual({ place, "round" })
					local seconds = 0
					while rounds.On and seconds < 60 do
						local want = rounds:Want()
						c.world:Run(function()
							if want.x then
								rounds:Steer(want.x)
							end
							if want.down and not rounds.pressed then
								rounds.pressed = true
								rounds:Down()
							elseif not want.down and rounds.pressed then
								rounds.pressed = nil
								rounds:Up()
							end
						end)
						c:Advance(0.1, FRAME)
						h:Advance(0.1)
						seconds += 0.1
					end
					expect({ rounds.On == nil, seconds > 8, seconds < 40 }).toEqual({ true, true, true })
					expect({ state.taken == nil, next(rounds.things) == nil }).toEqual({ true, true })
					c:Advance(1, FRAME)
					expect({ save.places[place].joined ~= nil, h:Session(p, "Work").round == nil }).toEqual({
						true,
						true,
					})
					expect(c:Problems()).toEqual({})
				end
			)
		end

		it("ends with a touch of the cross, and nothing is worth something that was not played", function()
			local h, p, c, state, stand = boot()
			local save = h:Section(p, "Work")
			save.places.mill = { id = "m2", size = 2, since = 1, work = 0 }
			save.first = false
			h:Advance(21)
			local _, piece = h:System("Home"):Find(p, "work_mill")
			stand(piece.x, piece.z + 8)
			c:Advance(1, FRAME)
			take(c, state, "work.join")
			expect(h:Reject(p, "Work.Joined", { place = "mill" })).toBe("Not just now.")
			c.world:Run(state.door)
			c:Advance(1, FRAME)
			expect({ c.kernel:Get("Work"):Rounds().On == nil, state.taken == nil }).toEqual({ true, true })
			expect({ save.places.mill.helps == nil, save.places.mill.joined == nil }).toEqual({ true, true })
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Out in the land", function()
		it(
			"the flower is taken at the line and worn; a biscuit is offered to one beside her, who thinks of what it loves",
			function()
				local h, p, c, state, stand = boot()
				local save = h:Section(p, "Work")
				stand(0, 52)
				save.line.flower, save.line.biscuit = 2, 1
				h:System("Work"):Use(p, "flower")
				c:Advance(1.2, FRAME)
				local Work = c.kernel:Get("Work")
				local at = Work:Lines():Middle()
				state.wild = {
					{
						key = "w_1",
						line = "staticat",
						stuff = "ink",
						size = 1,
						studs = 8,
						x = at.X,
						y = 0,
						z = at.Z + 200,
						r = 0,
						way = false,
					},
				}
				c.character.PrimaryPart.CFrame = CFrame.new(at.X, 3, at.Z + 4)
				c:Advance(0.7, FRAME)
				expect(state.offers["work.use"].icon).toBe("leaf")
				take(c, state, "work.use")
				expect(c:Problems()).toEqual({})
				expect(save.line.flower).toBeNil()
				expect(h.kernel.State:GlobalRoot("Work").out["u" .. p.UserId].id).toBe("flower")
				c.world.workspace.CurrentCamera.CFrame = CFrame.new(at.X, 8, at.Z + 24)
				c:Advance(0.3, FRAME)
				local worn = Work:Uses().worn["u" .. p.UserId]
				expect({ c.kernel.Core.World.Kit:Has("toon/made_flower"), worn and worn.id }).toEqual({
					true,
					"flower",
				})
				c.character.PrimaryPart.CFrame = CFrame.new(at.X, 3, at.Z + 190)
				c:Advance(0.7, FRAME)
				expect(state.offers["work.use"] ~= nil).toBe(true)
				expect(state.offers["work.use"].icon).toBe("candy")
				expect(c:Problems()).toEqual({})
			end
		)
	end)

	describe("The pinwheel", function()
		it("stands still far from everything, turns quicker the nearer, and forgets what rests", function()
			local h, _, c = boot()
			local Pinwheel = c:require(c.systems:FindFirstChild("Work").Pinwheel)
			expect(Pinwheel.pace(121)).toBe(0)
			expect(Pinwheel.pace(100) > 0 and Pinwheel.pace(30) > 2 * Pinwheel.pace(100)).toBe(true)
			local at = t.Roblox.Vector3.new(0, 0, 0)
			local one, far = Pinwheel.nearest(at, {
				near = { x = 10, z = 0, till = 99 },
				open = { x = 30, z = 40 },
			})
			expect(one.x).toBe(30)
			expect(far).toBe(50)
			expect(h ~= nil).toBe(true)
		end)
	end)

	describe("Home, visitors", function()
		it("come running with a present and are thanked once; the ground grows with a step", function()
			local h, p, c, state, stand = boot()
			local save, Bag = h:Section(p, "Home"), h:System("Bag")
			local slot = h:System("Home"):Add(p, "toon/cottage", 12, 10)
			save.guests.g1 =
				{ line = "budling", stuff = "ink", slot = slot, gift = { kind = "star", id = "all", n = 40 } }
			h.kernel.State:Dirty(p, { "profile", "Home", "guests" })
			stand(0, 25)
			c:Advance(10, FRAME)
			local yard = c.kernel:Get("Home"):Yard()
			local one = yard.extras.folk.all.g1
			expect(one ~= nil and one.present ~= nil).toBe(true)
			-- The friend who is not in the team lives here, and was glad to see her.
			for _ = 1, 20 do
				if yard.extras.folk.all.m2 and yard.extras.folk.all.m2.met then
					break
				end
				c:Advance(1, FRAME)
			end
			expect({ yard.extras.folk.all.m2 ~= nil, yard.extras.folk.all.m2.met }).toEqual({ true, true })
			expect(yard.extras.folk.all.m1).toBeNil()
			local before = Bag:Count(p, "star", "all")
			c.world:Run(state.offers["home.visitor"].fn)
			c:Advance(1, FRAME)
			expect(c.playerGui:FindFirstChild("Got_star", true) ~= nil).toBe(true) -- what came in is seen
			c:Advance(2, FRAME)
			expect(c.playerGui:FindFirstChild("Got_star", true)).toBeNil()
			expect(Bag:Count(p, "star", "all") - before).toBe(40)
			expect(save.likes.budling).toBe(1)
			expect(one.present).toBeNil()
			expect(state.offers["home.visitor"]).toBeNil()
			-- A step: the eye offers it only when one has enough.
			local place = yard.extras.place
			expect(state.offers["home.step"]).toBeNil()
			local rim = place.pieces.rim
			local was = rim.Scale
			Bag:Add(p, "star", "all", 300, "test")
			Bag:Add(p, "stuff", "ink", 20, "test")
			c:Advance(1, FRAME)
			take(c, state, "home.step")
			expect(save.step).toBe(2)
			expect(rim.Scale > was).toBe(true)
			expect(state.offers["home.step"]).toBeNil()
			expect(c:Problems()).toEqual({})
		end)
	end)
end
