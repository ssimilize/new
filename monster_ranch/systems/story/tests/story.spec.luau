-- The first evening as the server sees it: nothing blocks, nothing is counted twice, nobody is stuck on a bridge.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Rules = t.Shared("Story", "Config"), t.Shared("Story", "Rules")

	-- Real story, big, land and bag; the rider, the friends, the ring and the wild ones are played by the test.
	local function world(options)
		options = options or {}
		local w: any = { at = {}, busy = {}, friends = {}, spawned = {}, fights = {}, put = {}, sites = {} }
		local stubs = {
			Mount = {
				Where = function(_, p)
					return w.at[p]
				end,
				Near = function(_, p, x, z, reach)
					local at = w.at[p]
					return at ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 <= reach * reach
				end,
				Lead = function(_, p)
					return "m_" .. p.UserId .. "_1"
				end,
				Busy = function(_, p)
					return w.busy[p]
				end,
				Take = function(_, p, why)
					if w.busy[p] then
						return false
					end
					w.busy[p] = why
					return true
				end,
				Give = function(_, p, why)
					if w.busy[p] == why then
						w.busy[p] = nil
					end
				end,
				Put = function(_, p, x, y, z, why)
					w.at[p] = { x = x, y = y, z = z, land = "toon" }
					w.put[p] = why
				end,
			},
			Friends = {
				Join = function(_, p, new)
					if w.closed then
						return nil
					end
					local list = w.friends[p] or {}
					w.friends[p] = list
					table.insert(list, new)
					w.h.kernel.Bus:Publish(
						"Friends.Joined",
						p,
						{ id = "m" .. #list + 1, line = new.line, way = new.way }
					)
					return "m" .. #list + 1
				end,
				List = function(_, p)
					local ids = {}
					for n in w.friends[p] or {} do
						table.insert(ids, tostring(n))
					end
					return ids
				end,
				Get = function(_, p, id)
					return w.friends[p][tonumber(id)]
				end,
				Team = function(_, p)
					return w.friends[p] or {}
				end,
				Of = function(_, key)
					return tonumber(string.match(key, "^m_(%d+)_")), "m1"
				end,
				Remember = function()
					w.remembered = (w.remembered or 0) + 1
					return 1
				end,
			},
			Home = {
				Site = function(_, p)
					return w.sites[p]
				end,
			},
			Hold = {},
			Wild = {
				Spawn = function(_, row)
					w.spawned["w_" .. row.only] = row
					return "w_" .. row.only
				end,
				Get = function(_, key)
					return w.spawned[key]
				end,
				Remove = function(_, key)
					w.spawned[key] = nil
				end,
			},
			Ring = {
				Start = function(_, players, foe)
					w.asked = (w.asked or 0) + 1
					if options.noRing then
						return nil, "Not just now."
					end
					w.fights[players[1]] = { id = "f" .. players[1].UserId, foe = foe }
					return "f" .. players[1].UserId
				end,
				Of = function(_, p)
					return w.fights[p]
				end,
			},
		}
		w.h = t.TestKernel.new({ systems = { "big", "land", "bag", "story" }, stubs = stubs })
		w.Story, w.Big = w.h:System("Story"), w.h:System("Big")
		w.Big:RegisterKind("m", {
			Look = function(key)
				local user = tonumber(string.match(key, "^m_(%d+)_"))
				return { natural = 0, cap = 3, owner = user, purse = "hand", may = true }
			end,
		})
		function w.go(p, spot)
			w.at[p] = { x = spot.x, y = 0, z = spot.z, land = "toon" }
		end
		function w.over(p, won)
			local fight = w.fights[p]
			w.fights[p] = nil
			w.h.kernel.Bus:Publish(
				"Ring.Over",
				p,
				{ fight = fight.id, kind = "wild", won = won, foe = fight.foe }
			)
		end
		return w, w.h
	end

	describe("Story", function()
		it("holds a new player for the film, and lets go when it was seen", function()
			local w, h = world()
			local p = h:Join()
			expect(w.busy[p]).toBe("film")
			expect(w.at[p].z).toBe(Config.START.z)
			expect(w.Story:Step(p)).toBe("mama")
			expect(h:Reject(p, "Story.Seen", { step = "horse" })).toBe("Not just now.")
			h:Advance(1)
			expect(h:Reject(p, "Story.Seen", { step = "eye" })).toBe("Not just now.")
			h:Advance(1)
			h:Call(p, "Story.Seen", { step = "mama" })
			expect(w.busy[p]).toBe(nil)
			expect(w.at[p].x).toBe(Config.SNEEZE.x)
			expect(w.Story:Step(p)).toBe("horse")
			w.go(p, { x = 5, z = 5 })
			h:Advance(1)
			h:Call(p, "Story.Seen", { step = "mama" }) -- seen again: nobody is carried back
			expect(w.at[p].x).toBe(5)
		end)

		it("who leaves in the film sees it from the start, who has seen it never again", function()
			local w, h = world()
			local p = h:Join()
			h:Advance(5)
			p = h:Rejoin(p, 60)
			expect(w.busy[p]).toBe("film")
			h:Call(p, "Story.Seen", { step = "mama" })
			p = h:Rejoin(p, 60)
			expect(w.busy[p]).toBe(nil)
			expect(w.Story:Did(p, "mama")).toBe(true)
		end)

		it("plays the bridge: a tap, a fight, a friend, three lights", function()
			local w, h = world()
			local p = h:Join()
			h:Call(p, "Story.Seen", { step = "mama" })
			h:Call(p, "Big.Size", { key = "m_" .. p.UserId .. "_1", size = 1 })
			expect(w.Story:Did(p, "horse")).toBe(true)
			h:Advance(1)
			local key = "w_" .. p.UserId
			expect(w.spawned[key].x).toBe(Config.BRIDGE.x) -- seen from afar
			expect(w.asked).toBe(nil)
			w.go(p, Config.BRIDGE)
			h:Advance(1)
			expect(w.fights[p].foe.brain).toBe("first")
			expect(w.fights[p].foe.key).toBe(key)
			w.over(p, false) -- lost: it wants to play once more
			h:Advance(1)
			expect(w.fights[p]).toBe(nil)
			h:Advance(Config.AGAIN)
			w.over(p, true)
			expect(w.Story:Step(p)).toBe("friend")
			h.kernel.Bus:Publish("Hold.Given", p, { key = key, lights = 1 })
			h:Advance(4)
			expect(#w.friends[p]).toBe(1)
			expect(w.Big:Pool(p)).toBe(3)
			expect(w.Story:Step(p)).toBe("touch")
			h:Advance(60)
			expect(#w.friends[p]).toBe(1) -- it comes along once
			expect(w.spawned[key]).toBe(nil)
			expect(w.Story:Hearts(p, "toon")).toBe(0) -- a fight and a family: five twelfths
			expect(h:Section(p, "Story").twelfths.toon).toBe(Config.FIGHT + Config.FAMILY)
		end)

		it("nobody is stuck on the bridge when the ring says no or the hands stay empty", function()
			local w, h = world({ noRing = true })
			local p = h:Join()
			h:Call(p, "Story.Seen", { step = "mama" })
			w.go(p, Config.BRIDGE)
			h:Advance(Config.TRIES * (Config.AGAIN + 1) + 3)
			expect(w.asked).toBe(Config.TRIES)
			expect(w.Story:Did(p, "friend")).toBe(true)

			local v, k = world()
			local q = k:Join()
			k:Call(q, "Story.Seen", { step = "mama" })
			v.go(q, Config.BRIDGE)
			k:Advance(1)
			v.over(q, true)
			v.closed = true
			k:Advance(Config.WAIT + 2) -- the door of Friends is closed just now
			expect(v.Story:Did(q, "friend")).toBe(false)
			v.closed = false
			k:Advance(Config.WAIT + 2)
			expect(v.Story:Did(q, "friend")).toBe(true)
		end)

		it("gives two players in the same first evening one each", function()
			local w, h = world()
			local a, b = h:Join(), h:Join()
			h:Call(a, "Story.Seen", { step = "mama" })
			h:Call(b, "Story.Seen", { step = "mama" })
			w.go(a, Config.BRIDGE)
			w.go(b, Config.BRIDGE)
			h:Advance(1)
			expect(w.spawned["w_" .. a.UserId].only).toBe(a.UserId)
			expect(w.spawned["w_" .. b.UserId].only).toBe(b.UserId)
			w.over(a, true)
			h:Leave(a)
			expect(w.spawned["w_" .. a.UserId]).toBe(nil)
			h:Advance(30)
			expect(w.Story:Did(b, "bridge")).toBe(false)
			w.over(b, true)
			h:Advance(Config.WAIT + 1)
			expect(w.Story:Did(b, "friend")).toBe(true)
		end)

		it("counts what comes first, in whatever order", function()
			local w, h = world()
			local p = h:Join()
			h:Call(p, "Story.Seen", { step = "mama" })
			local bus = h.kernel.Bus
			bus:Publish("Tasks.Done", p, { task = "x", kind = "race", land = "toon" })
			expect(w.Story:Did(p, "gap")).toBe(false)
			bus:Publish("Tasks.Done", p, { task = "x", kind = "bridge", land = "toon" })
			bus:Publish("Tasks.Done", p, { task = "x", kind = "hole", land = "toon" })
			bus:Publish("Home.Placed", p, { slot = "p1" })
			expect(w.Story:Did(p, "gap") and w.Story:Did(p, "hole") and w.Story:Did(p, "place")).toBe(true)
			expect(w.Story:Step(p)).toBe("horse")
			w.h:System("Friends"):Join(p, { line = "staticat", way = "giveBack" }) -- a friend before the bridge
			expect(w.Story:Did(p, "bridge")).toBe(true)
			expect(w.Story:Step(p)).toBe("touch")
			p = h:Rejoin(p, 10)
			expect(w.Story:Step(p)).toBe("touch")
		end)

		it("opens the eye at home, in the evening, and only then", function()
			local w, h = world()
			local p = h:Join()
			h:Call(p, "Story.Seen", { step = "mama" })
			w.sites[p] = { id = "s20", x = -540, z = -270 }
			w.go(p, w.sites[p])
			w.h:System("Friends"):Join(p, { line = "budling", way = "giveBack" })
			h.kernel.Bus:Publish("Home.Placed", p, {})
			h:Advance(Config.EYE.minutes * 60 + 5)
			expect(h:LastEvent(p, "Story.Film")).toBe(nil) -- no Hill yet
			h.kernel.Bus:Publish("Hills.Over", p, {})
			h:Advance(3)
			expect(h:LastEvent(p, "Story.Film").payload.id).toBe("eye")
			h:Call(p, "Story.Seen", { step = "eye" })
			expect(w.Story:Did(p, "eye")).toBe(true)
		end)

		it("counts hearts once for each full one and never over ten", function()
			local w, h = world()
			local p, heard = h:Join(), {}
			h.kernel.Bus:Subscribe("Story.Heart", function(_, what)
				table.insert(heard, what.hearts)
			end)
			for _ = 1, 24 do
				w.Story:AddHeart(p, "toon", 6, "test")
			end
			expect(w.Story:Hearts(p, "toon")).toBe(10)
			expect(heard).toEqual({ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 })
			expect(w.Story:Hearts(p, "moon")).toBe(0)
		end)

		it("finds the footprint with eight hearts, in the lake, with any body that has room", function()
			local w, h = world()
			local p = h:Join()
			h:Call(p, "Story.Seen", { step = "mama" })
			local lake = h:System("Land"):Spots("toon", "print")[1]
			w.go(p, lake)
			h:Advance(3)
			expect(h:Section(p, "Story").prints.toon).toBe(nil)
			w.Story:AddHeart(p, "toon", 8 * Config.HEART, "test")
			w.go(p, { x = lake.x + lake.r + 5, z = lake.z })
			h:Advance(3)
			expect(h:Section(p, "Story").prints.toon).toBe(nil)
			w.go(p, lake)
			h:Advance(3)
			expect(h:Section(p, "Story").prints.toon).toBe(true)
			expect(w.remembered).toBe(1)
			expect(Rules.fits(3, 130) and Rules.fits(0, 0.5)).toBe(true)
			expect(Rules.fits(1, 0.5) or Rules.fits(3, 22)).toBe(false)
		end)

		it("keeps the story of a land for each player, and only forward", function()
			local w, h = world()
			local a, b = h:Join(), h:Join()
			expect(w.Story:Turn(a, "toon", 2, "peg1")).toBe(true)
			expect(w.Story:Turn(a, "toon", 1)).toBe(false)
			expect(w.Story:Turn(a, "toon", 1, "peg2")).toBe(true)
			expect(w.Story:Turn(a, "toon", 2, "peg2")).toBe(false)
			expect(w.Story:Land(a, "toon")).toEqual({ step = 2, done = { peg1 = true, peg2 = true } })
			expect(w.Story:Land(b, "toon").step).toBe(0)
			expect(h:Client(a).profile.Story.lands.toon.step).toBe(2)
			a = h:Rejoin(a, 5)
			expect(w.Story:Land(a, "toon").done.peg1).toBe(true)
		end)
	end)
end
