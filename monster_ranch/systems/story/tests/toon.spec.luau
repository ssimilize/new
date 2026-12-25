-- The underpants: four ropes in any order, eight lights to the mill, and whoever gives up halfway has lost nothing.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Story", "Config")
	local world = require("./World")(t)
	local C = Config.TOON

	-- Somebody who has seen the film, has three lights, and stands somewhere in a size.
	local function begin(options)
		local w, h = world(options)
		local p = h:Join()
		h:Call(p, "Story.Seen", { step = "mama" })
		w.Big:Grant(p, "friend")
		h:Advance(1)
		local me = { w = w, h = h, p = p, lead = "m_" .. p.UserId .. "_1" }
		function me.be(size, spot)
			expect(w.Big:SetSize(p, me.lead, size)).toBe(true)
			w.go(p, spot)
		end
		function me.ask(id)
			h:Advance(1)
			return h:Call(p, "Story.Do", { id = id })
		end
		function me.land()
			return w.Story:Land(p, "toon")
		end
		function me.sizes()
			return w.Big:Size("s_mill", p) .. " " .. w.Big:Size("s_pants", p)
		end
		function me.wind(size, power, x)
			h.kernel.Bus:Publish(
				"Powers.Cast",
				p,
				{ power = power, size = size, x = Config.WASHING.x + (x or 0), z = Config.WASHING.z }
			)
		end
		function me.ropes()
			me.be(0, C.PLACES.mole)
			me.ask("mole")
			me.be(0, C.PLACES.snail)
			me.ask("snail")
			me.be(1, C.PLACES.rope)
			me.ask("rope")
			w.go(p, { x = C.PLACES.rope.x + 85, z = C.PLACES.rope.z })
			h:Advance(1)
			me.be(2, Config.WASHING)
			me.wind(2, "updraft")
		end
		return me
	end

	describe("Toon", function()
		it("turns the mill for a look, and the lights fly home", function()
			local me = begin()
			expect(me.sizes()).toBe("0 3")
			me.be(0, Config.MILL)
			me.h:Call(me.p, "Big.Size", { key = "s_mill", size = 2 })
			expect(me.land().step).toBe(1)
			me.h:Advance(C.TURNS + 1)
			expect(me.sizes()).toBe("0 3")
			expect(me.w.Big:Free(me.p)).toBe(3)
		end)

		it("wants four bodies for four ropes", function()
			local me = begin()
			local h, p = me.h, me.p
			me.be(1, C.PLACES.mole)
			expect(h:Reject(p, "Story.Do", { id = "mole" })).toBe("Not just now.")
			me.be(0, C.PLACES.rope)
			h:Advance(1)
			expect(h:Reject(p, "Story.Do", { id = "rope" })).toBe("Not just now.")
			me.be(1, C.PLACES.rope)
			me.ask("rope")
			h:Advance(C.PULL.seconds + 1) -- took it and stood there
			me.w.go(p, { x = C.PLACES.rope.x + 85, z = C.PLACES.rope.z })
			h:Advance(1)
			expect(me.land().done.rope).toBe(nil)
			me.wind(1, "updraft")
			me.wind(2, "bolt")
			me.wind(2, "updraft", 200)
			expect(me.land().done.wind).toBe(nil)
			h:Advance(1)
			expect(h:Reject(p, "Big.Size", { key = "s_pants", size = 0 })).toBeTruthy()
			me.ropes()
			expect(me.land().done).toEqual({ mole = true, snail = true, rope = true, wind = true })
			expect(me.land().step).toBe(4)
		end)

		it("comes down as well when she has just made something small and her hand is full", function()
			local me = begin()
			me.ropes()
			local house = nil
			for _, thing in me.h:System("Land"):Things(Config.WASHING.x, Config.WASHING.z, 400) do
				if me.w.Big:Size(thing.key) == 2 and me.w.Big:May(me.p, thing.key, 0, true) then
					house = house or thing.key
				end
			end
			expect(me.w.Big:SetSize(me.p, house, 0, true)).toBe(true)
			expect(me.w.Big:May(me.p, "s_pants", 0, true)).toBe(false)
			me.ask("pants")
			expect(me.sizes()).toBe("0 0")
			expect(me.w.Big:Size(house)).toBe(2) -- its lights have flown home

			local you = begin()
			you.ropes()
			you.w.Big:SetSize(you.p, house, 0, true)
			you.w.Big:Forget(house) -- it is in her pocket: nobody has these lights any more
			expect(you.w.Big:May(you.p, "s_pants", 0, true)).toBe(false)
			you.ask("pants")
			expect(you.sizes()).toBe("0 0")
		end)

		it("carries eight lights to the mill, for good, and somebody was in the leg", function()
			local me = begin()
			local w, h, p = me.w, me.h, me.p
			me.ropes()
			me.ask("pants")
			expect(me.sizes()).toBe("0 0")
			expect(w.Big:Size(me.lead)).toBe(3)
			w.go(p, Config.MILL)
			me.ask("pour")
			expect(me.sizes()).toBe("3 0")
			expect(me.land().step).toBe(5)
			expect(w.Big:Free(p)).toBe(3)
			expect(w.Story:Sewn(p, "toon", "baron")).toBe(true)
			h:Advance(200)
			expect(me.sizes()).toBe("3 0")
			expect(w.Big:Free(p)).toBe(3)
			w.go(p, C.STOLEN)
			h:Advance(1)
			expect(w.fights[p]).toBe(nil) -- it has jumped out of the leg and hops: first they look at each other
			h:Advance(2)
			expect(w.fights[p].foe.line).toBe(C.STOLEN.line)
			w.over(p, false)
			h:Advance(Config.AGAIN + 3)
			w.over(p, true)
			expect(me.land().step).toBe(6)
			expect(w.friends[p][#w.friends[p]].way).toBe("freed")
			local friends = #w.friends[p]
			h:Advance(60)
			expect(#w.friends[p]).toBe(friends)
			p = h:Rejoin(p, 5)
			expect(w.Big:Size("s_mill", p) .. " " .. w.Big:Size("s_pants", p)).toBe("3 0")
		end)

		it("comes along once, also when it sat in her hands first", function()
			for _, trusts in { true, false } do
				local me = begin()
				local w, h, p = me.w, me.h, me.p
				me.ropes()
				me.ask("pants")
				w.go(p, Config.MILL)
				me.ask("pour")
				w.go(p, C.STOLEN)
				h:Advance(3)
				local before = #(w.friends[p] or {})
				local now: any = { key = w.fights[p].foe.key }
				w.stubs.Hold.Now = function()
					return now
				end
				w.over(p, true)
				h:Advance(5)
				expect(#(w.friends[p] or {})).toBe(before) -- she is still stroking it
				expect(me.land().step).toBe(5)
				if trusts then
					w.stubs.Friends.Join(nil, p, { line = C.STOLEN.line, way = "giveBack" })
				end
				now = nil
				h:Advance(5)
				expect(#w.friends[p]).toBe(before + 1)
				expect(me.land().step).toBe(6)
				h:Advance(60)
				expect(#w.friends[p]).toBe(before + 1)
			end
		end)

		it("lets one try again when the ninety seconds are over", function()
			local me = begin()
			me.ropes()
			me.ask("pants")
			me.h:Advance(95)
			expect(me.sizes()).toBe("0 3")
			expect(me.w.Big:Size(me.lead)).toBe(2) -- a hill no more, but her own three lights are a house
			expect(me.land().step).toBe(4)
			me.w.go(me.p, Config.WASHING)
			me.ask("pants")
			me.w.go(me.p, Config.MILL)
			me.ask("pour")
			expect(me.sizes()).toBe("3 0")
		end)

		it("is each player's own", function()
			local me = begin()
			local other = me.h:Join()
			me.ropes()
			me.ask("pants")
			me.w.go(me.p, Config.MILL)
			me.ask("pour")
			expect(me.w.Big:Size("s_mill", other)).toBe(0)
			expect(me.w.Story:Land(other, "toon").step).toBe(0)
		end)

		it("gives the stolen one also without a ring", function()
			local me = begin({ noRing = true })
			me.ropes()
			me.ask("pants")
			me.w.go(me.p, Config.MILL)
			me.ask("pour")
			me.w.go(me.p, C.STOLEN)
			me.h:Advance((Config.AGAIN + 3) * Config.TRIES)
			expect(me.land().step).toBe(6)
		end)
	end)
end
