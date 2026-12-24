-- The clouds: where they are, what they drink, who may touch one, when it rains.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Sky, Config = t.Shared("Clouds", "Sky"), t.Shared("Clouds", "Config")
	local Skies, Lands = t.Content("Skies"), t.Content("Lands")

	local function row(more: any?): any
		local one = {
			land = "toon",
			x = 0,
			z = 0,
			at = 100,
			path = false,
			hop = 0,
			coat = false,
			full = 0,
			since = false,
			by = false,
		}
		for key, value in more or {} do
			one[key] = value
		end
		return one
	end

	describe("A cloud", function()
		it("rolls as far as it should, never jumps, and stays in its land", function()
			for _, way in { { 1, 0 }, { 0.6, -0.8 }, { -1, 1 } } do
				local one = row({ x = 500, z = -520 })
				one.path = Sky.push("toon", one.x, one.z, way[1], way[2], Config.ROLL)
				local x, _, z = Sky.at(one, one.at)
				expect(math.abs(x - 500) < 0.01 and math.abs(z + 520) < 0.01).toBe(true)
				local far = 0
				for n = 1, 60 * 12 do
					local nx, y, nz = Sky.at(one, one.at + n / 60)
					local step = math.sqrt((nx - x) ^ 2 + (nz - z) ^ 2)
					expect(step < 2.2).toBe(true)
					expect(y > 100 and y < 200).toBe(true)
					expect(math.max(math.abs(nx), math.abs(nz)) < Lands.SIDE / 2).toBe(true)
					far += step
					x, z = nx, nz
				end
				expect(far > Config.ROLL and far < Config.ROLL * 1.2).toBe(true)
				expect(Sky.rests(one, one.at + 1)).toBe(false)
				expect(Sky.rests(one, one.at + 6)).toBe(true)
			end
		end)
		it("goes to the other one when she means it, and only then", function()
			local others = { b = { 200, 20 }, c = { -100, 200 } }
			local path, hit = Sky.bat(row(), 100, 1, 0, others)
			expect(hit).toBe("b")
			local last = path[#path]
			local gap = math.sqrt((last[1] - 200) ^ 2 + (last[2] - 20) ^ 2)
			expect(math.abs(gap - Config.TOUCH) < 1).toBe(true)
			local _, none = Sky.bat(row(), 100, 0, -1, others)
			expect(none).toBe(nil)
		end)
		it("knows ten weathers, each at its place and hour, and none elsewhere", function()
			local place = {
				rainbow = { hour = 12, water = true },
				golden = { hour = 18, still = true },
				shadow = { hour = 12, still = true },
				aurora = { hour = 23, still = true },
				frost = { hour = 9, hill = true },
				ember = { hour = 9, smoke = true },
				candy = { hour = 9, bloom = true },
			}
			local count = 0
			for coat, facts in place do
				count += 1
				expect(Sky.source(facts).coat).toBe(coat)
			end
			expect(count + 3).toBe(#Skies.List)
			for _, facts in
				{ { hour = 9, still = true }, { hour = 21, water = true }, { hour = 18 }, { hour = 3 } }
			do
				expect(Sky.source(facts)).toBe(nil)
			end
			expect(Sky.clash(row(), row())).toBe("thunder")
			expect(Sky.clash(row({ full = 1, coat = "frost" }), row({ full = 1, coat = "candy" }))).toBe(
				"prism"
			)
			expect(Sky.clash(row({ full = 1, coat = "frost" }), row({ full = 1, coat = "frost" }))).toBe(nil)
			expect(Sky.clash(row({ full = 1, coat = "frost" }), row())).toBe(nil)
			for _, sky in Skies.List do
				expect(t.Content("Coats").ById[sky.coat] ~= nil).toBe(true)
				expect(type(sky.law)).toBe("string") -- the book says what each changes
				expect(#sky.law <= 45).toBe(true)
			end
		end)
	end)

	describe("The clouds on the server", function()
		local function world()
			local at, size, hour, dress = {}, {}, { now = 9 }, {}
			local ground = { floor = 0, water = 0 }
			local h = t.TestKernel.new({
				systems = { "bag", "clouds" },
				stubs = {
					Big = {
						Size = function(_, key)
							return size[key]
						end,
					},
					Mount = {
						Lead = function(_, player)
							return "x" .. player.UserId
						end,
						Busy = function()
							return nil
						end,
						Where = function(_, player)
							return at[player]
						end,
					},
					Land = {
						Hour = function()
							return hour.now
						end,
						Floor = function()
							return ground.floor
						end,
						Water = function()
							return ground.water
						end,
						Weather = function()
							return "clear"
						end,
						SetWeather = function(_, land, coat, seconds)
							table.insert(dress, { land, coat, seconds })
						end,
					},
				},
			})
			local function join(big: number): any
				local p = h:Join()
				size["x" .. p.UserId] = big
				return p
			end
			-- Her head right under a cloud, wherever it is by now.
			local function under(p, id)
				local x, _, z = Sky.at(h:System("Clouds")._row(id), h:System("Clouds")._now())
				at[p] = { x = x, y = 0, z = z + Config.HEAD, r = 0 }
			end
			return h,
				{
					at = at,
					size = size,
					hour = hour,
					ground = ground,
					dress = dress,
					join = join,
					under = under,
				}
		end

		it("nobody smaller than a hill touches one, and nobody from afar", function()
			local h, w = world()
			for size = 0, 2 do
				local p = w.join(size)
				w.under(p, "toon_1")
				expect(h:Reject(p, "Clouds.Bat", { id = "toon_1", x = 1, z = 0 })).toBe(
					"Only a hill reaches the clouds."
				)
				expect(h:Reject(p, "Clouds.Take", { id = "toon_1" })).toBe("Only a hill reaches the clouds.")
			end
			local p = w.join(3)
			w.at[p] = { x = 0, y = 0, z = 0, r = 0 }
			expect(h:Reject(p, "Clouds.Take", { id = "toon_1" })).toBe("It is too far away.")
			expect(h:Reject(p, "Clouds.Take", { id = "nothing" })).toBe("It has drifted away.")
			expect(h:Reject(p, "Clouds.Wring")).toBe("Not now.")
		end)

		it("held up against the low sun it fills, and wrung out it is gold for four minutes", function()
			local h, w = world()
			local p = w.join(3)
			local Clouds, Bag = h:System("Clouds"), h:System("Bag")
			w.under(p, "toon_1")
			h:Call(p, "Clouds.Take", { id = "toon_1" })
			h:Advance(6)
			expect(Clouds._row("toon_1").coat).toBe(false) -- nine o'clock: nothing
			w.hour.now = 18
			h:Advance(11)
			expect(Clouds._row("toon_1").coat).toBe("golden")
			expect(Clouds._row("toon_1").full).toBe(1)
			local stars = Bag:Count(p, "star", "all")
			local rained = {}
			h.kernel.Bus:Subscribe("Clouds.Rain", function(_, what)
				table.insert(rained, what)
			end)
			expect(h:Call(p, "Clouds.Wring").stars).toBe(Config.STARS)
			expect(Bag:Count(p, "star", "all")).toBe(stars + Config.STARS)
			expect(#rained).toBe(1)
			expect(w.dress[1]).toEqual({ "toon", "golden", Config.RAIN })
			expect(Clouds:Made(p).golden).toBe(1)
			expect(Clouds:Maker("toon")).toBe(p)
			-- it is white again; the next one has to wait
			expect(Clouds._row("toon_1").full).toBe(0)
			h:Advance(11)
			expect(h:Call(p, "Clouds.Wring").later).toBe(true) -- a few drops, and it stays full
			expect(#w.dress).toBe(1)
			expect(Clouds._row("toon_1").full).toBe(1)
			h:Advance(Config.RAIN + Config.REST)
			expect(h:Call(p, "Clouds.Wring").stars).toBe(0) -- the same day
			expect(#w.dress).toBe(2)
			-- somebody won one in her weather
			local q = w.join(0)
			expect(Clouds:Thank(p, q)).toBe(true)
			expect(Clouds:Thank(p, p)).toBe(false)
			expect(Bag:Count(q, "star", "all") >= Config.THANKS.stars).toBe(true)
		end)

		it("walking about in the light is not holding it up; the lake counts while she walks", function()
			local h, w = world()
			local p = w.join(3)
			w.hour.now = 18
			w.under(p, "toon_1")
			h:Call(p, "Clouds.Take", { id = "toon_1" })
			for _ = 1, 24 do
				w.at[p].x += 20
				h:Advance(0.5)
			end
			expect(h:System("Clouds")._row("toon_1").coat).toBe(false)
			w.ground.floor = -8
			for _ = 1, 24 do
				w.at[p].x -= 20
				h:Advance(0.5)
			end
			expect(h:System("Clouds")._row("toon_1").coat).toBe("rainbow")
			w.ground.floor = 0
			h:Advance(1)
			h:Call(p, "Clouds.Drop")
			expect(h:System("Clouds")._row("toon_1").by).toBe(false)
			expect(h:System("Clouds")._row("toon_1").full).toBe(1) -- it stays in it
		end)

		it("one white cloud into another is thunder, two hills on one rain twice as long", function()
			local h, w = world()
			local Clouds = h:System("Clouds")
			local p, q = w.join(3), w.join(3)
			local a, b = Clouds._row("toon_1"), Clouds._row("toon_2")
			a.x, a.z, b.x, b.z = 0, 0, 180, 0
			a.at, b.at = Clouds._now(), Clouds._now()
			w.under(p, "toon_1")
			expect(h:Call(p, "Clouds.Bat", { id = "toon_1", x = 1, z = 0 }).other).toBe("toon_2")
			expect(h:Reject(p, "Clouds.Bat", { id = "toon_1", x = 1, z = 0 })).toBe("Not now.")
			h:Advance(6)
			expect(a.coat).toBe("thunder")
			expect(a.full).toBe(1)
			expect(b.coat).toBe(false)
			h:Advance(4)
			w.under(p, "toon_1")
			w.under(q, "toon_1")
			h:Call(p, "Clouds.Take", { id = "toon_1" })
			expect(h:Call(q, "Clouds.Take", { id = "toon_1" }).both).toBe(true)
			h:Call(q, "Clouds.Wring")
			expect(w.dress[1]).toEqual({ "toon", "thunder", Config.RAIN * 2 })
			expect(Clouds:Made(p).thunder).toBe(1)
			-- she shrinks: it floats out of her paws, the other one keeps it
			w.size["x" .. p.UserId] = 1
			h:Advance(1)
			expect(Clouds:Held(p)).toBe(nil)
			expect(a.by).toEqual({ q.UserId })
			w.size["x" .. q.UserId] = 1
			h:Advance(1)
			expect(a.by).toBe(false)
		end)

		it("three taps at night, before it comes to rest, knock a star loose", function()
			local h, w = world()
			local Clouds = h:System("Clouds")
			local p = w.join(3)
			w.hour.now = 21
			for n = 1, 3 do
				w.under(p, "toon_1")
				expect(h:Call(p, "Clouds.Bat", { id = "toon_1", x = 0, z = 1 }).taps).toBe(n)
				h:Advance(1.5)
			end
			expect(Clouds._row("toon_1").coat).toBe("comet")
		end)

		it(
			"a third tap that comes a breath after it has stopped still counts, a late one begins anew",
			function()
				local h, w = world()
				local Clouds = h:System("Clouds")
				local p = w.join(3)
				w.hour.now = 21
				Clouds._row("toon_1", { x = 0, z = -300, at = Clouds._now() })
				local function hit(z: number): number
					w.under(p, "toon_1")
					return h:Call(p, "Clouds.Bat", { id = "toon_1", x = 0, z = z }).taps
				end
				expect(hit(1)).toBe(1)
				h:Advance(Config.FLIGHT + 0.7)
				expect(Sky.rests(Clouds._row("toon_1"), Clouds._now())).toBe(true)
				expect(hit(-1)).toBe(2)
				h:Advance(Config.FLIGHT + 2)
				expect(hit(1)).toBe(1)
			end
		)
	end)
end
