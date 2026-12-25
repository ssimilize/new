-- Two players on the pancake: who pushes whom, who has the round, and that stepping off wins nothing.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Duel, Sumo = t.Shared("Tasks", "Duel"), t.Shared("Tasks", "Kinds.Sumo")
	local ID = "big_pan"

	local function still(x: number, size: number): any
		return { x = x, z = 0, vx = 0, vz = 0, size = size }
	end
	local function runs(x: number, size: number, speed: number): any
		return { x = x, z = 0, vx = speed, vz = 0, size = size }
	end

	describe("Two on the pancake, the rules", function()
		it("the faster one pushes, by the table of the wild one", function()
			for _, row in
				{
					{ 1, 0, "flies" },
					{ 2, 1, "flies" },
					{ 2, 0, "under" },
					{ 1, 1, "bump" },
					{ 0, 1, "wall" },
				}
			do
				local hit = Duel.meet(runs(0, row[1], 30), still(4, row[2]))
				expect({ row, hit and hit.by, hit and hit.what, hit and hit.dx }).toEqual({
					row,
					1,
					row[3],
					1,
				})
				local other = Duel.meet(still(4, row[2]), runs(0, row[1], 30))
				expect({ row, other.by, other.what, other.dx }).toEqual({ row, 2, row[3], 1 })
			end
		end)

		it("nobody pushes who stands, runs away, or is too far", function()
			expect(Duel.meet(still(0, 1), still(4, 0))).toBeNil()
			expect(Duel.meet(runs(0, 1, -30), still(4, 0))).toBeNil()
			expect(Duel.meet(runs(0, 1, 30), still(20, 0))).toBeNil()
			expect(Duel.meet(runs(0, 1, 30), runs(4, 0, 30))).toBeNil() -- she runs before her as fast
		end)

		it(
			"whoever is thrown leaves the pancake, and the one who slides over a kitten too when it is near the rim",
			function()
				local up, along = Duel.throws("flies", false)
				expect(up and along and along > 40).toBe(true)
				expect({ Duel.throws("flies", true) }).toEqual({})
				local _, slides = Duel.throws("under", true)
				expect(slides > 40).toBe(true)
				local _, back = Duel.throws("wall", true)
				expect(back < 0).toBe(true)
			end
		)

		it("the pancake only gets smaller, never to nothing", function()
			local was = math.huge
			for since = 0, Duel.LONG do
				local wide = Duel.wide(since)
				expect(wide <= was and wide > 5).toBe(true)
				was = wide
			end
			expect({ Duel.wide(0), was < 12 }).toEqual({ Sumo.wide(1), true })
		end)
	end)

	describe("Two on the pancake", function()
		local function two(): (any, any, any, any, any)
			local w = World.new()
			local p, q = w:Join(8), w:Join(8)
			local place = w.Tasks:Place(ID)
			w:Go(p, place.x - 15, place.z)
			w:Go(q, place.x + 15, place.z)
			w:Wait(2.6)
			return w, p, q, place, w:State(ID).now
		end
		-- a runs at b in this size and b flies out of the pan, as her phone would do it
		local function push(w: any, a: any, b: any, place: any, now: any)
			w:Size(a, 2)
			w:Size(b, 1)
			w:Go(b, place.x + 12, place.z)
			for n = 0, 8 do
				w:Go(a, place.x - 14 + n * 4, place.z)
				w:Wait(0.2)
				if now.duel.hit then
					break
				end
			end
			w:Go(b, place.x + 60, place.z)
			w:Wait(0.4)
		end

		it(
			"he steps aside, and the last one on it has the round; two of them win, and both are paid once",
			function()
				local w, p, q, place, now = two()
				expect(now.duel ~= false and now.n == 0).toBe(true)
				for round = 1, Duel.WIN do
					w:Go(p, place.x - 15, place.z)
					w:Go(q, place.x + 15, place.z)
					w:Wait(Duel.READY + 0.4)
					expect({ round, now.duel.n, next(now.duel.inn) ~= nil }).toEqual({ round, round, true })
					push(w, p, q, place, now)
					expect({ round, now.duel.hit.what, now.duel.hit.by, now.duel.points["u" .. p.UserId] }).toEqual({
						round,
						"flies",
						p.UserId,
						round,
					})
					if round < Duel.WIN then
						w:Wait(Duel.PAUSE)
					end
				end
				expect(w:State(ID).till ~= false).toBe(true)
				expect(w.paid.star).toBe(180)
			end
		)

		it("stepping off without a push wins nothing, for nobody", function()
			local w, p, q, place, now = two()
			for _ = 1, Duel.DRAWS do
				w:Go(p, place.x - 15, place.z)
				w:Go(q, place.x + 15, place.z)
				w:Wait(Duel.READY + 0.4)
				w:Go(q, place.x + 80, place.z)
				w:Wait(Duel.PAUSE + 0.4)
			end
			expect({ now.duel, w.paid.star, w:State(ID).till }).toEqual({ false, 0, false })
		end)

		it("when the other one rides off he pushes again himself", function()
			local w, p, q, place, now = two()
			w:Go(q, 5000, 5000)
			w:Wait(Duel.READY + Duel.LATE + 1)
			expect(now.duel).toBe(false)
			w:Go(p, place.x + 10, place.z)
			w:Wait(4)
			expect(now.n > 0).toBe(true)
		end)

		it("a friend who sits behind her is nobody to push against", function()
			local w = World.new()
			local p, q = w:Join(3), w:Join(3)
			local place = w.Tasks:Place(ID)
			w.Mount.Behind = function(_, player)
				return if player == q then p else nil
			end
			w:Go(p, place.x + 15, place.z)
			w:Go(q, place.x + 15, place.z)
			w:Wait(4)
			expect({ w:State(ID).now.duel, w:State(ID).now.n > 0 }).toEqual({ false, true })
		end)

		it("somebody beside the pan does not disturb whoever plays with him", function()
			local w = World.new()
			local p, q = w:Join(3), w:Join(3)
			local place = w.Tasks:Place(ID)
			w:Go(p, place.x + 15, place.z)
			w:Go(q, place.x + 60, place.z)
			w:Wait(4)
			expect({ w:State(ID).now.duel, w:State(ID).now.n > 0 }).toEqual({ false, true })
		end)

		it("is played to its end by two who know the game", function()
			local w, p, q = two()
			local seconds = 0
			while not w:State(ID).till and seconds < 150 do
				for _, one in { p, q } do
					local hint, at = w.Tasks:Hint(one, ID), w.where[one]
					w:Size(one, hint.size)
					local x, z = hint.x - at.x, hint.z - at.z
					local far = math.sqrt(x * x + z * z)
					local step = math.min(far, 8) / math.max(far, 0.01)
					w:Go(one, at.x + x * step, at.z + z * step)
					local hit = (w:State(ID).now.duel or {}).hit
					if hit and w.h.adapters.Clock.Unix() - hit.at < 0.25 then
						local _, along = Duel.throws(hit.what, hit.by == one.UserId)
						if along then
							w:Go(
								one,
								w.where[one].x + hit.dx * along * 0.8,
								w.where[one].z + hit.dz * along * 0.8
							)
						end
					end
				end
				w:Wait(0.2)
				seconds += 0.2
			end
			expect({ w:State(ID).till ~= false, seconds < 150 }).toEqual({ true, true })
		end)
	end)
end
