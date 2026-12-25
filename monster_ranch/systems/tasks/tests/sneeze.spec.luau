-- Sneeze: only small ones who run about tickle, then the size decides who flies, who tumbles, who stands and who hides; a Hill that is up has no itch.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Fit = t.Shared("Tasks", "Fit")
	local Plan = t.Shared("Tasks", "Kinds.Sneeze")
	local Hills, Forms, Form =
		t.Shared("Hills", "Config"), t.Shared("Hills", "Forms"), t.Shared("Hills", "Form")
	local Config = t.Shared("Tasks", "Config")
	local ID = "bolster_nose"

	describe("The wind", function()
		it("blows forward, wider the farther, and ends", function()
			expect(Plan.wind(0, 5) > Plan.wind(0, 80)).toBe(true)
			expect({ Plan.wind(40, 5), Plan.wind(0, -20), Plan.wind(0, 200) }).toEqual({ 0, 0, 0 })
			expect(Plan.wind(40, 80) > 0).toBe(true)
		end)

		it("does to each what its size says, and a house is a wall for whoever is behind it", function()
			local what, back = Plan.judge({
				{ key = "kitten", x = 20, z = 10, size = 0 },
				{ key = "horse", x = -18, z = 12, size = 1 },
				{ key = "house", x = 0, z = 14, size = 2 },
				{ key = "behind", x = 3, z = 40, size = 0 },
				{ key = "beside", x = 90, z = 10, size = 0 },
			})
			expect(back).toBe(false)
			expect(what).toEqual({ kitten = "fly", horse = "roll", house = "stand", behind = "safe" })
		end)

		it("comes back from a Hill, and nobody flies", function()
			local what, back = Plan.judge({
				{ key = "kitten", x = 0, z = 5, size = 0 },
				{ key = "hill", x = 0, z = 60, size = 3 },
			})
			expect(back).toBe(true)
			expect(what).toEqual({ kitten = "safe", hill = "back" })
		end)

		it("throws to the side on which one stood, further than one jumps", function()
			local up, right, ahead = Plan.throw(-12, 4, "fly")
			expect(up > 120 and right < 0 and ahead > 50).toBe(true)
			local small = Plan.throw(-12, 4, "roll")
			expect(small < up / 2).toBe(true)
		end)
	end)

	describe("The noses", function()
		it("are those of Hills that lie with the chin on the earth, one in each land", function()
			local lands = {}
			for land, places in Config.PLACES do
				for _, place in places do
					if place.kind ~= "sneeze" then
						continue
					end
					local row = Hills.ByKey[place.hill]
					local form, turn = Forms[row.form], math.rad(row.turn)
					expect({ place.id, row.land }).toEqual({ place.id, land })
					expect(
						math.abs(math.atan2(math.sin(turn - place.turn), math.cos(turn - place.turn))) < 0.01
					).toBe(true)
					expect(form.head[2] <= 15).toBe(true)
					-- the earth begins shortly behind the feather
					local base = t.Shared("Tasks", "Rules").places()
					for _, there in base do
						if there.id == place.id then
							local dx, dz = there.x - row.x, there.z - row.z
							local c, s = math.cos(turn), math.sin(turn)
							local x, z = c * dx - s * dz, s * dx + c * dz
							expect(math.abs(x - form.head[1]) < 3).toBe(true)
							expect(Form.feet(form, x, z)).toBe(0)
							expect(Form.feet(form, x, z - 16) > 0).toBe(true)
						end
					end
					lands[land] = true
				end
			end
			expect(lands).toEqual({ toon = true, plush = true, jelly = true })
		end)
	end)

	-- To and fro as the hint says, until it holds its breath.
	local function tickle(w, p, most)
		for n = 1, (most or 40) * 5 do
			if w:State(ID).now.at then
				return n / 5
			end
			local hint = w.Tasks:Hint(p, ID)
			w:Go(p, hint.x, hint.z)
			w.h:Advance(0.2)
		end
		return nil
	end

	describe("The nose", function()
		it(
			"sneezes after three breaths, and pays the one who flies, the one who stands, not the one who looks on",
			function()
				local w = World.new()
				local place = w.Tasks:Place(ID)
				local small, wall, idle = w:Join(3), w:Join(3), w:Join(3)
				w:Go(wall, Fit.out(place, 30, 40))
				w:Size(wall, 2)
				w:Go(idle, Fit.out(place, 0, -60))
				w:Size(small, 0)
				local seconds = tickle(w, small)
				expect(seconds ~= nil and seconds > 4).toBe(true)
				w:Go(small, Fit.out(place, -10, 4))
				w.h:Advance(Plan.WARN + 0.6)
				local ends = w:State(ID).now.ends
				expect(ends.who).toEqual({ ["u" .. small.UserId] = "fly", ["u" .. wall.UserId] = "stand" })
				expect(w.lent[small]).toBe(300)
				w:Go(small, Fit.out(place, Plan.land(w:State(ID).now.seed)))
				w.h:Advance(1)
				expect(w:State(ID).now.landed["u" .. small.UserId]).toBe(true)
				w.h:Advance(Plan.AFTER)
				expect(w:State(ID).till ~= false).toBe(true)
				expect(w.paid.star).toBe(2 * Config.KINDS.sneeze.stars)
				expect(w.paid.treat).toBe(2)
				expect(w.h:Section(idle, "Tasks").done[ID]).toBeNil()
			end
		)

		it("is not tickled by whoever stands there, nor by somebody large", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place(ID)
			w:Go(p, place.x, place.z)
			w:Size(p, 0)
			w.h:Advance(12)
			expect({ w:State(ID).now.step, w:State(ID).now.fill }).toEqual({ 0, 0 })
			w:Size(p, 1)
			expect(tickle(w, p, 12)).toBeNil()
			expect(w:State(ID).now.step).toBe(0)
			expect(w.paid.star).toBe(0)
		end)

		it("two tickle twice as quickly", function()
			local w = World.new()
			local one, two = w:Join(1), w:Join(1)
			local place = w.Tasks:Place(ID)
			w:Go(one, place.x, place.z)
			w.h:Advance(1)
			local alone = tickle(w, one)
			w = World.new()
			one, two = w:Join(1), w:Join(1)
			w:Go(one, place.x, place.z)
			w.h:Advance(1)
			local both
			for n = 1, 200 do
				if w:State(ID).now.at then
					both = n / 5
					break
				end
				local hint = w.Tasks:Hint(one, ID)
				w:Go(one, hint.x, hint.z)
				w:Go(two, hint.x, hint.z + 2)
				w.h:Advance(0.2)
			end
			expect(both < alone).toBe(true)
		end)

		it(
			"turns away when its Hill will not have it, is off the shelf for a while, and then itches again",
			function()
				local w, may = World.make(), false
				w.stubs.Hills = {
					Awake = function()
						return nil
					end,
					Keep = function()
						return may
					end,
				}
				w:Use(t.TestKernel.new({ systems = World.SYSTEMS, stubs = w.stubs }))
				local function listed(): boolean
					for _, row in w.Tasks:Open("toon") do
						if row.id == ID then
							return true
						end
					end
					return false
				end
				local p, place = w:Join(1), w.Tasks:Place(ID)
				w:Go(p, place.x, place.z)
				w.h:Advance(1)
				expect(listed()).toBe(true)
				expect(tickle(w, p, 6)).toBeNil()
				local now = w:State(ID).now
				expect({ now.step, now.fill, now.shut ~= nil and now.shut > w.h.adapters.Clock.Unix() }).toEqual({
					0,
					0,
					true,
				})
				expect(listed()).toBe(false)
				may = true
				expect(tickle(w, p, 6)).toBeNil() -- not yet
				w.h:Advance(50)
				expect(listed()).toBe(true)
				expect(tickle(w, p) ~= nil).toBe(true)
			end
		)

		it("forgets it when everybody has gone in the middle", function()
			local w = World.new()
			local p, place = w:Join(1), w.Tasks:Place(ID)
			w:Go(p, place.x, place.z)
			w.h:Advance(1)
			tickle(w, p)
			w:Go(p, place.x + 900, place.z)
			w.h:Advance(3)
			local now = w:State(ID).now
			expect({ now.step, now.at, now.ends }).toEqual({ 0, false, false })
			expect(w.paid.star).toBe(0)
		end)
	end)
end
