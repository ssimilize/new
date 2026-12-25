-- A night on the server: the bell, the table, five waves, a guest with her lantern, morning, and whoever cheats.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Field, Crowd, Rules =
		t.Shared("Night", "Config"),
		t.Shared("Night", "Field"),
		t.Shared("Night", "Crowd"),
		t.Shared("Night", "Rules")

	local function boot(more)
		local at = {}
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home", "night" },
			stubs = {
				Land = {
					Thing = function() end,
					Pocket = function() end,
					Height = function()
						return 20
					end,
				},
				Mount = {
					Where = function(_, p)
						return at[p.UserId]
					end,
					Near = function(_, p, x, z, reach)
						local one = at[p.UserId]
						return one ~= nil and (one.x - x) ^ 2 + (one.z - z) ^ 2 < reach * reach
					end,
					Busy = function() end,
					Lead = function() end,
					Put = function(_, p, x, _, z)
						at[p.UserId] = { x = x, z = z }
					end,
				},
				Story = {
					Did = function()
						return false
					end,
				},
				Caps = more and more.Caps,
				Hud = more and more.Hud,
				Folk = more and more.Folk,
				Friends = {
					Families = function()
						return 4
					end,
					List = function()
						return { "m1" }
					end,
					Get = function() end,
					Key = function(_, p, id)
						return "m_" .. p.UserId .. "_" .. id
					end,
					Home = function()
						return {}
					end,
				},
			},
		})
		-- The harness makes one beat of a second; the night has ten.
		local beat = h.Advance
		function h:Advance(seconds)
			for _ = 1, math.max(1, math.floor(seconds / Config.STEP + 0.5)) do
				beat(self, Config.STEP)
			end
		end
		local w = { h = h, at = at }
		local Home = h:System("Home")
		function w.join()
			local p = h:Join()
			h:Advance(1)
			at[p.UserId] = { x = 0, z = 0 }
			h:Section(p, "Home").step = 3 -- from here on there is a bell
			h:Section(p, "Home").gate = "all" -- guests may in; who may not is a test of its own
			return p
		end
		-- She stands in the frame of that ranch.
		function w.stand(p, owner, x, z)
			local wx, wz = Home:Spot(owner, x, z)
			at[p.UserId] = { x = wx, z = wz }
		end
		function w.bell(p)
			w.stand(p, p, Field.bell(Home:Pieces(p)))
		end
		function w.ring(p, bell)
			w.bell(p)
			return h:Call(p, "Night.Ring", { bell = bell or 1 })
		end
		function w.row(p)
			return h:Client(p).global.Night.open["u" .. p.UserId]
		end
		-- A thing somebody can still put a light into, and how large it is then: the emptiest one.
		function w.room(seen)
			local best, least, all = nil, math.huge, {}
			for id, thing in seen.things do
				local has = thing.lights + thing.coming -- one that sleeps, if there is any: a stranger may wake no other
				table.insert(
					all,
					string.format("%s size %d of %d, %d lights", id, thing.size, thing.cap, has)
				)
				if thing.size < thing.cap and (has < least or has == least and id < best) then
					best, least = id, has
				end
			end
			assert(best, "no thing has room: " .. table.concat(all, "; "))
			return best, seen.things[best].size + 1
		end
		-- Advances until this is so.
		function w.till(seconds, fn)
			for _ = 1, seconds do
				h:Advance(1)
				if fn() then
					return true
				end
			end
			return false
		end
		return w
	end

	describe("Night, server", function()
		it("has a bell from the third step of the home on, once the release is so far", function()
			local w = boot()
			local p = w.join()
			local Opening = t.Content("Opening")
			w.h:Section(p, "Home").step = 2
			w.bell(p)
			expect(w.h:Reject(p, "Night.Ring", { bell = 1 })).toBe("There is no bell here yet.")
			w.h:Section(p, "Home").step = 3
			w.h:Advance(2)
			Opening.pretend(13)
			expect(w.h:Reject(p, "Night.Ring", { bell = 1 })).toBe("There is no bell here yet.")
			w.h:Advance(2)
			Opening.pretend(14)
			expect(w.ring(p).night).toBe(1)
			Opening.pretend(nil)
		end)

		it("the first one: rung, set, played by the yard alone, and it is morning again", function()
			local w = boot()
			local p = w.join()
			w.stand(p, p, 0, 55)
			expect(w.h:Reject(p, "Night.Ring", { bell = 1 })).toBe("Come to the bell.")
			w.h:Advance(2)
			expect(w.ring(p).night).toBe(1)
			w.h:Advance(2)
			local seen = w.h:Call(p, "Night.Look", { user = p.UserId })
			expect(seen.night).toBe(1)
			expect(#seen.ways).toBe(2)
			local awake = 0
			for _, one in seen.things do
				awake += one.lights + one.coming
			end
			for _, n in seen.hands do
				awake += n
			end
			expect(awake).toBe(12) -- six of hers, the rest lent by the one below
			local dawn = w.till(180, function()
				local row = w.row(p)
				return row and row.phase == "dawn"
			end)
			assert(dawn, "no morning in three minutes")
			expect(w.row(p).won).toBe(true)
			expect(w.h:Section(p, "Night").best).toBe(1)
			local last = w.h:LastEvent(p, "Night.Dawn").payload
			expect(last.first).toBe(true)
			expect(last.stars).toBe(0) -- she has only watched
			expect(w.h:System("Bag"):Count(p, "stuff", "ink")).toBe(Config.STUFFS)
			w.h:Advance(Config.DAWN + 1)
			expect(w.row(p)).toBe(nil)
			expect(w.h:Session(p, "Night").night).toBe(false)
			expect(w.ring(p).night).toBe(2)
		end)

		it("pays a wave to whoever has moved a light in it, and only her", function()
			local w = boot()
			local p, q = w.join(), w.join()
			w.bell(p)
			w.stand(q, p, 20, 20)
			w.ring(p)
			w.h:Advance(2)
			expect(w.h:Session(q, "Night").night).toBe(p.UserId)
			local seen = w.h:Call(q, "Night.Look", { user = p.UserId })
			expect(seen.hands["u" .. q.UserId]).toBe(Rules.GUEST)
			w.till(30, function()
				return w.row(p).phase == "on"
			end)
			local id, size = w.room(w.h:Call(q, "Night.Look", { user = p.UserId }))
			expect(w.h:Call(q, "Night.Draw", { user = p.UserId, from = "me", to = id, size = size }).ok).toBe(
				true
			)
			expect(w.h:Call(q, "Night.Draw", { user = p.UserId, from = "me", to = "zzz", size = 1 }).ok).toBe(
				nil
			)
			assert(
				w.till(90, function()
					return w.h:System("Bag"):Count(q, "star", "all") > 0
				end),
				"the wave pays nothing"
			)
			expect(w.h:System("Bag"):Count(q, "star", "all")).toBe(75)
			expect(w.h:System("Bag"):Count(p, "star", "all")).toBe(0)
			-- She goes, and her light with her.
			w.stand(q, p, 300, 0)
			w.h:Advance(Config.GONE + 2)
			expect(w.h:Session(q, "Night").night).toBe(false)
			w.h:Advance(2)
			expect(w.h:Call(p, "Night.Look", { user = p.UserId }).hands["u" .. q.UserId]).toBe(nil)
		end)

		it("tells where they are, and nobody outside may touch anything", function()
			local w = boot()
			local p, q = w.join(), w.join()
			w.stand(q, p, 200, 0)
			w.ring(p)
			w.h:Advance(2)
			expect(w.h:Call(q, "Night.Look", { user = p.UserId }).night).toBe(1) -- one sees it from afar
			expect(w.h:Reject(q, "Night.Shrink", { user = p.UserId, id = "l1" })).toBe(
				"You are not in this night."
			)
			w.h:Advance(2)
			expect(w.h:Reject(q, "Night.Bump", { user = p.UserId, who = 1 })).toBe(
				"You are not in this night."
			)
			w.till(40, function()
				local stream = w.h.adapters.log.streams[q]
				return stream ~= nil and stream["Night.Crowd"] ~= nil
			end)
			local list = Crowd.read(w.h.adapters.log.streams[q]["Night.Crowd"].packet, 4)
			expect(#list >= 1).toBe(true)
			expect(list[1].x ^ 2 + list[1].z ^ 2 < 62 ^ 2).toBe(true)
			expect(list[1].size).toBe(0)
		end)

		it(
			"has a place for the sleeper of the first night: beside the bell of whoever has a ranch",
			function()
				local fn
				local w = boot({
					Caps = {
						Register = function(_, id, where)
							expect(id).toBe("night")
							fn = where
						end,
					},
				})
				local p = w.join()
				local spot = fn(p)
				local x, z = w.h:System("Home"):Spot(p, Field.bell(w.h:System("Home"):Pieces(p)))
				expect((spot.x - x) ^ 2 + (spot.z - z) ^ 2 < Config.REACH ^ 2).toBe(true)
			end
		)

		it("a stranger rides up to the gate and can do nothing", function()
			local w = boot()
			local p, q = w.join(), w.join()
			local Home = w.h:System("Home")
			local OUTSIDE = "You are not in this night."
			local mine = { user = p.UserId, id = "l1" }
			local function gate(who)
				w.h:Advance(2)
				w.h:Call(p, "Home.Gate", { who = who })
			end
			local function tries()
				w.h:Advance(2)
				expect(w.h:Reject(q, "Night.Shrink", mine)).toBe(OUTSIDE)
				expect(w.h:Reject(q, "Night.Bump", { user = p.UserId, who = 1 })).toBe(OUTSIDE)
				expect(w.h:Reject(q, "Night.Draw", { user = p.UserId, from = "l1", to = "me", size = 0 })).toBe(
					OUTSIDE
				)
			end
			gate("none")
			w.stand(q, p, 0, 50)
			w.ring(p)
			w.h:Advance(3)
			expect(w.h:Session(q, "Night").night).toBe(false)
			tries()
			-- For friends only, and she is none.
			gate("friends")
			w.h:Advance(1)
			expect(w.h:Session(q, "Night").night).toBe(false)
			tries()
			-- Open: she is in, helps with her own light, and what is the owner's she leaves alone.
			-- The home has walked her out (80 studs away) when the gate closed: she comes in again.
			gate("all")
			w.stand(q, p, 0, 50)
			w.h:Advance(1)
			expect(w.h:Session(q, "Night").night).toBe(p.UserId)
			w.till(30, function()
				return w.row(p).phase == "on"
			end)
			local id, size = w.room(w.h:Call(p, "Night.Look", { user = p.UserId }))
			expect(w.h:Call(p, "Night.Draw", { user = p.UserId, from = "me", to = id, size = size }).ok).toBe(
				true
			)
			w.h:Advance(2)
			expect(w.h:Call(q, "Night.Shrink", { user = p.UserId, id = id }).ok).toBe(false)
			expect(w.h:Call(q, "Night.Draw", { user = p.UserId, from = id, to = "me", size = 0 }).why).toBe(
				"theirs"
			)
			-- Whoever may build here may do that too.
			w.h:Section(p, "Home").invited["u" .. q.UserId] = true
			w.h:Advance(2)
			expect(w.h:Call(q, "Night.Shrink", { user = p.UserId, id = id }).ok).toBe(true)
			w.h:Section(p, "Home").invited["u" .. q.UserId] = nil
			-- The gate closes while she stands inside: out in the same moment, and her light with her.
			gate("none")
			expect(w.h:Reject(q, "Night.Shrink", mine)).toBe(OUTSIDE)
			expect(w.h:Session(q, "Night").night).toBe(false)
			expect(w.h:Call(p, "Night.Look", { user = p.UserId }).hands["u" .. q.UserId]).toBe(nil)
			tries()
			-- Walked out through an open gate, 80 studs away: she can do nothing there either.
			w.stand(q, p, 0, 10)
			gate("all")
			w.h:Advance(1)
			expect(w.h:Session(q, "Night").night).toBe(p.UserId)
			w.h:Call(p, "Home.Out", { user = q.UserId })
			tries()
			w.h:Advance(Config.GONE + 1)
			expect(w.h:Session(q, "Night").night).toBe(false)
			expect(Home:Open(q, p)).toBe(false) -- out is out, until tomorrow
		end)

		it("leaves the ranch as it was: nothing of it is saved, and it ends with its owner", function()
			local w = boot()
			local p, q = w.join(), w.join()
			w.stand(q, p, 10, 10)
			local before = t.Loader and w.h:Section(p, "Home").pieces
			w.ring(p)
			w.h:Advance(20)
			expect(w.h:Section(p, "Home").pieces).toEqual(before)
			expect(w.h:Session(q, "Night").night).toBe(p.UserId)
			w.h:Leave(p)
			w.h:Advance(1)
			expect(next(w.h:Client(q).global.Night.open)).toBe(nil)
			expect(w.h:Session(q, "Night").night).toBe(false)
		end)

		it("stops when its owner has enough, without a price", function()
			local w = boot()
			local p = w.join()
			w.ring(p)
			w.h:Advance(20)
			w.h:Call(p, "Night.Stop")
			expect(w.row(p).phase).toBe("dawn")
			expect(w.h:Section(p, "Night").best).toBe(0)
			w.h:Advance(Config.DAWN + 1)
			expect(w.ring(p).night).toBe(1)
		end)

		it("lets a friend who has won three nights knock, and the owner says yes or no", function()
			local w = boot()
			local owner, guest = w.join(), w.join()
			w.h:Advance(2)
			w.stand(owner, owner, 0, 0)
			local function knock()
				w.stand(guest, owner, Field.bell(w.h:System("Home"):Pieces(owner)))
			end
			local ask = { user = owner.UserId }
			knock()
			expect(w.h:Reject(guest, "Night.Knock", ask)).toBe("Win three nights at your own home first.")
			w.h:Section(guest, "Night").best = 4
			w.h:Advance(2)
			expect(w.h:Reject(guest, "Night.Knock", ask)).toBe("Only friends open the door to you yet.")
			w.h.adapters.friends[guest.UserId] = { [owner.UserId] = true }
			w.stand(guest, guest, 0, 0)
			w.h:Advance(2)
			expect(w.h:Reject(guest, "Night.Knock", ask)).toBe("Come to the bell.")
			knock()
			w.h:Advance(2)
			w.h:Call(guest, "Night.Knock", ask)
			expect(w.h:LastEvent(owner, "Night.Knocks").payload.user).toBe(guest.UserId)
			-- Nobody rings for her, and nobody answers for her.
			w.h:Reject(guest, "Night.Answer", { user = guest.UserId, yes = true })
			expect(w.row(owner)).toBe(nil)
			w.h:Call(owner, "Night.Answer", { user = guest.UserId, yes = false })
			expect(w.h:LastEvent(guest, "Night.Answered").payload.yes).toBe(false)
			w.h:Advance(30)
			w.h:Reject(guest, "Night.Knock", ask) -- ten minutes of quiet
			w.h:Advance(Config.QUIET)
			w.h:Call(guest, "Night.Knock", ask)
			w.h:Advance(2)
			w.h:Call(owner, "Night.Answer", { user = guest.UserId, yes = true })
			-- She has won four: the night is harder than the owner's first.
			expect(w.row(owner).night).toBe(4)
			w.h:Advance(2)
			expect(w.h:Session(guest, "Night").night).toBe(owner.UserId)
		end)

		it(
			"is not knocked at by whom she hides or does not let ask, and that costs nobody her quiet time",
			function()
				local hides, asks = true, true
				local w = boot({
					Hud = {
						Hidden = function()
							return hides
						end,
					},
					Folk = {
						MayAsk = function()
							return asks
						end,
					},
				})
				local owner, guest = w.join(), w.join()
				w.h:Section(guest, "Night").best = 4
				w.h.adapters.friends[guest.UserId] = { [owner.UserId] = true }
				w.h.adapters.friends[owner.UserId] = { [guest.UserId] = true }
				w.stand(owner, owner, 0, 0)
				w.stand(guest, owner, Field.bell(w.h:System("Home"):Pieces(owner)))
				local ask = { user = owner.UserId }
				local function knocks(): boolean
					w.h:Advance(2)
					w.stand(guest, owner, Field.bell(w.h:System("Home"):Pieces(owner))) -- the gate walks out who hides
					return w.h:Invoke(guest, "Night.Knock", ask).ok
				end
				expect(knocks()).toBe(false)
				hides, asks = false, false
				expect(knocks()).toBe(false)
				expect(w.h:LastEvent(owner, "Night.Knocks") == nil).toBe(true)
				asks = true
				-- Three no on one day, each after ten minutes; the fourth time she is not asked at all.
				for _ = 1, Config.NOES do
					expect(knocks()).toBe(true)
					w.h:Call(owner, "Night.Answer", { user = guest.UserId, yes = false })
					w.h.adapters.advance(Config.QUIET + 1)
				end
				expect(knocks()).toBe(false)
			end
		)

		it("remembers whose home she has saved, once, and hangs the night on both walls", function()
			local w = boot()
			local owner, guest = w.join(), w.join()
			w.h:Advance(2)
			local Night = w.h:System("Night")
			for round = 1, 2 do
				w.stand(guest, owner, 0, 10)
				w.ring(owner)
				w.h:Advance(2)
				Night._dawn(owner.UserId, guest)
				local last = w.h:LastEvent(guest, "Night.Dawn").payload
				expect(last.home ~= nil).toBe(round == 1)
				w.h:Advance(Config.DAWN + 2)
			end
			expect(w.h:Section(guest, "Night").homes[tostring(owner.UserId)]).toBe(2)
			expect(w.h:Section(guest, "Night").wall[1]).toEqual({ user = owner.UserId, night = 2 })
			expect(w.h:Section(owner, "Night").wall[1]).toEqual({ user = guest.UserId, night = 2 })
		end)
	end)
end
