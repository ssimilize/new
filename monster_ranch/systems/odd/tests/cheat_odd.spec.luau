-- Whoever carries the stowaway leaves and comes back: the friend who points was thanked once, and that is all for today.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local new = require("./World")
	local WAY = "onYourBack"

	describe("Somebody on your back, and a cheat", function()
		-- The carrier with a new one on her back, and the friend points at it; then the carrier is gone and here again.
		local function round(w, carrier, friend)
			local since = 0
			while not w.h:System("Odd"):Now(carrier, WAY) and since < 120 do
				w.h:Advance(5)
				w:Ask()
				since += 5
			end
			expect(w.h:System("Odd"):Now(carrier, WAY) ~= nil).toBe(true)
			w.h:Advance(1)
			w.h:Call(friend, "Odd.Point", { user = carrier.UserId })
			w:Leave(carrier)
			w.h:Advance(5)
			local back = w.h:Join(carrier.UserId, carrier.Name)
			w.at[back] = { x = 0, y = 8, z = 0, r = 0 }
			w.h:Advance(1)
			return back
		end

		it("one friend is thanked once a day for pointing at the same back", function()
			local w = new(t)
			local friend, carrier = w:Join(), w.p
			for _ = 1, 5 do
				carrier = round(w, carrier, friend)
			end
			expect(#w.bag).toBe(1)
			expect(#w.trusted).toBe(1)
			w.h.adapters.advance(86400) -- tomorrow it is news again
			round(w, carrier, friend)
			expect(#w.bag).toBe(2)
		end)

		it("the day of the thanks turns at five, with the game, not at midnight", function()
			local w = new(t)
			local friend, carrier = w:Join(), w.p
			local function till(hour) -- the next time a real clock in UTC shows this
				w.h.adapters.advance((hour * 3600 - w.h.adapters.Clock.Now()) % 86400)
			end
			till(23)
			carrier = round(w, carrier, friend)
			till(1)
			carrier = round(w, carrier, friend)
			expect(#w.bag).toBe(1)
			till(6)
			round(w, carrier, friend)
			expect(#w.bag).toBe(2)
		end)

		it("nor does it help when the friend leaves as well: it stands in her save", function()
			local w = new(t)
			local friend, carrier = w:Join(), w.p
			carrier = round(w, carrier, friend)
			w:Leave(friend)
			w.h:Advance(5)
			local again = w.h:Join(friend.UserId, friend.Name)
			w.at[again] = { x = 4, y = 8, z = 0, r = 0 }
			w.h:Advance(1)
			round(w, carrier, again)
			expect(#w.bag).toBe(1)
			expect(#w.trusted).toBe(1)
		end)

		it("whoever was thanked already does not take the thanks from the next one", function()
			local w = new(t)
			local friend, carrier = w:Join(), w.p
			carrier = round(w, carrier, friend)
			local other = w:Join()
			w.h:System("Odd"):Begin(carrier, WAY)
			w.h:Advance(1)
			w.h:Call(friend, "Odd.Point", { user = carrier.UserId })
			w.h:Call(other, "Odd.Point", { user = carrier.UserId })
			expect(#w.bag).toBe(2)
			expect(w.bag[2].player).toBe(other)
		end)
	end)
end
