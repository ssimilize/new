-- Hitch: only who has nothing but a road before her meets him; his wish is one she can fulfil; a day pays only so often.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Plan = t.Shared("Tasks", "Hitch")

	local function world(lights)
		local w = World.make()
		w:Use(t.TestKernel.new({ systems = World.SYSTEMS, stubs = w.stubs }))
		local p = w:Join(lights)
		local tasks = w.h:System("Tasks")
		local x, z, dx = -200, 60, 1
		w:Go(p, x, z)
		local function ride(seconds, speed, till)
			for _ = 1, seconds * 5 do
				local hitch = tasks:Hitch(p)
				if till and till(hitch) then
					break
				end
				if x > 200 then
					dx = -1
				elseif x < -200 then
					dx = 1
				end
				-- towards whoever waits
				if hitch and hitch.act == "waits" then
					local far = math.max(1, math.sqrt((hitch.x - x) ^ 2 + (hitch.z - z) ^ 2))
					x += (hitch.x - x) / far * math.min(far, speed / 5)
					z += (hitch.z - z) / far * math.min(far, speed / 5)
				else
					x += dx * speed / 5
				end
				w:Go(p, x, z)
				w.h:Advance(0.2)
			end
			return tasks:Hitch(p)
		end
		return w, p, ride
	end
	local function on(hitch)
		return hitch and hitch.act == "rides"
	end

	describe("Hitch", function()
		it("waits only for somebody who has ridden for a while", function()
			local w, p, ride = world(3)
			w.h:Advance(60)
			expect(w.h:System("Tasks"):Hitch(p)).toBe(nil)
			expect(ride(Plan.WAIT - 5, 20)).toBe(nil)
			local hitch = ride(8, 20, function(it_)
				return it_
			end)
			expect(hitch.act).toBe("waits")
		end)

		it("hops on in passing, is glad about the size he wished for, and pays once he is off", function()
			local w, p, ride = world(3)
			local hitch = ride(60, 20, on)
			expect(hitch.act).toBe("rides")
			local size = hitch.wish
			expect(size == 1).toBe(true) -- a kitten with three lights: he wants up
			ride(3, 20)
			expect(w.paid.star).toBe(0)
			w:Size(p, size)
			hitch = ride(15, 20, function(it_)
				return it_ and it_.act == "off"
			end)
			expect({ hitch.act, hitch.glad }).toEqual({ "off", true })
			expect({ w.paid.star, w.paid.treat }).toEqual({ Plan.STARS, 1 })
			-- he knows where something is to be done, and runs ahead
			expect(hitch.to ~= nil).toBe(true)
			expect(ride(Plan.OFF + 2, 20)).toBe(nil)
		end)

		it("gets off without a word when his wish is not granted, and that costs nothing", function()
			local w, p, ride = world(3)
			ride(60, 20, on)
			local hitch = ride(Plan.LONG + 5, 20, function(it_)
				return it_ and it_.act == "off"
			end)
			expect({ hitch.act, hitch.glad == true, w.paid.star }).toEqual({ "off", false, 0 })
			expect(w.h:System("Tasks"):Hitch(p) ~= nil).toBe(true)
		end)

		it("pays only so often a day", function()
			local w, p, ride = world(3)
			for _ = 1, Plan.TIMES + 2 do
				ride(260, 20, on)
				local hitch = w.h:System("Tasks"):Hitch(p)
				w:Size(p, hitch.wish)
				ride(20, 20, function(it_)
					return not it_ or it_.act == "off"
				end)
				ride(Plan.OFF + 2, 20)
			end
			local days = math.ceil((Plan.TIMES + 2) * 140 / t.Content("Lands").DAY)
			expect(w.paid.star <= Plan.STARS * Plan.TIMES * (days + 1)).toBe(true)
			expect(w.paid.star >= Plan.STARS * 2).toBe(true)
		end)

		it("never wishes for what she cannot do", function()
			for seed = 1, 60 do
				for size = 0, 3 do
					for most = size, 3 do
						local wish = Plan.wish(seed, size, most)
						expect(wish >= 0 and wish <= most and math.abs(wish - size) <= 1).toBe(true)
					end
				end
			end
		end)
	end)
end
