-- Way 14, one lamp too many: put there while she is away, found out by a shake, and nothing she has built is touched.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local new = require("./World")
	local WAY = "extraLamp"

	local function home(n)
		local w = new(t)
		for i = 1, n do
			w.pieces["p" .. i] = {
				recipe = if i <= 4 then "film_lamp" else "plush_clock",
				x = (i % 5) * 16 - 32,
				z = (i // 5) * 14 - 30,
				turn = 0,
				size = 0,
			}
		end
		return w
	end

	local function there(w)
		return w.h:Section(w.p, "Odd").lamp
	end

	describe("One lamp too many", function()
		it("is put up while she is away, one more of what she has most of", function()
			local w = home(20)
			for i = 5, 20 do
				w.pieces["p" .. i].recipe = "c" .. i -- things nobody knows are left alone
			end
			w:Go(w.p, 20, 0)
			w:Ask()
			expect(there(w)).toBe(false) -- she would see it
			w:Go(w.p, 400, 0)
			w:Ask()
			local lamp = there(w)
			expect(lamp.recipe).toBe("film_lamp")
			local n = 0
			for _, piece in w.pieces do
				n += 1
				expect((piece.x - lamp.x) ^ 2 + (piece.z - lamp.z) ^ 2 > 4).toBe(true)
			end
			expect(n).toBe(20) -- the plan of her ranch is as it was
		end)

		it("needs twenty pieces, or its cap", function()
			local w = home(6)
			w:Go(w.p, 400, 0)
			w:Ask()
			expect(there(w)).toBe(false)
			expect(w.caps[WAY](w.p, "toon")).toEqual({ x = 0, z = 0 })
			w.up = { id = WAY, land = "toon", x = 0, z = 0 }
			w:Ask()
			expect(there(w) ~= false).toBe(true)
		end)

		it("holds on when somebody grows to a house in the middle; a tap then, and it is hers", function()
			local w = home(8)
			expect(w.h:System("Odd"):Begin(w.p, WAY)).toBe(true)
			local lamp = there(w)
			w:Go(w.p, lamp.x, lamp.z)
			w.h:Advance(1)
			expect(w.h:Call(w.p, "Odd.Tap", {}).right).toBe(false) -- it goes on, as a lamp does
			w:Go(w.p, 0, 0)
			w:Size(w.p, 1)
			expect(w:Told(w.p, "shake")).toBe(nil)
			w:Size(w.p, 2)
			expect(w:Told(w.p, "shake").shakes).toBe(1)
			w:Go(w.p, lamp.x, lamp.z)
			w.h:Advance(1)
			expect(w.h:Call(w.p, "Odd.Tap", {}).right).toBe(true)
			expect(there(w)).toBe(false)
			w.h:Advance(4)
			expect(#w.given).toBe(1)
			expect(w.given[1].line).toBe("lanternling")
		end)

		it("does not count far from the middle, from afar, or when it has let go again", function()
			local w = home(8)
			w.h:System("Odd"):Begin(w.p, WAY)
			local lamp = there(w)
			w:Go(w.p, 50, 0)
			w:Size(w.p, 2)
			expect(w:Told(w.p, "shake")).toBe(nil)
			w:Size(w.p, 0)
			w:Go(w.p, 0, 0)
			w:Size(w.p, 2)
			w:Go(w.p, 300, 0)
			w.h:Advance(1)
			w.h:Reject(w.p, "Odd.Tap", {})
			w:Go(w.p, lamp.x, lamp.z)
			w.h:Advance(8)
			expect(w.h:Call(w.p, "Odd.Tap", {}).right).toBe(false)
			expect(there(w) ~= false).toBe(true) -- another shake, another try
		end)

		it("stands somewhere else tomorrow when nobody has noticed", function()
			local w = home(8)
			w.h:System("Odd"):Begin(w.p, WAY)
			local day = there(w).day
			w:Go(w.p, 400, 0)
			w:Ask()
			expect(there(w).day).toBe(day)
			w.h.adapters.advance(86400)
			w:Ask()
			expect(there(w).day).toBe(day + 1)
		end)
	end)
end
