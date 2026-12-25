--# selene: allow(mixed_table)
-- One visit from the horizon to the horizon, with simple players who do what is to be seen.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Visit, Wishes =
		t.Shared("Dusk", "Config"), t.Shared("Dusk", "Visit"), t.Shared("Dusk", "Wishes")
	local Lands, Rng = t.Content("Lands"), t.Package("Rng")
	local Joy, Big = t.Shared("Dusk", "Joy"), t.Content("Big")
	local Bots = require("./bots")(Wishes)

	local function play(giant: string, count: number, seed: number, pool: number?): any
		local visit = Visit.new(giant, "toon", 1000, Rng.new(seed))
		local see, wished, granted = visit.see, {}, {}
		local folk = Bots.new(see, count, pool)
		local now = 1000
		while not visit.over and now < 1000 + 600 do
			now += 0.25
			Bots.step(folk, see, now, 0.25)
			for _, fact in Visit.step(visit, now, 0.25, folk) do
				if fact.what == "wish" then
					table.insert(wished, fact.id)
				elseif fact.what == "glad" and fact.granted then
					table.insert(granted, fact.id)
				end
			end
		end
		return { visit = visit, granted = #granted, wished = wished, had = granted, long = now - 1000 }
	end

	describe("A giant at dusk", function()
		it("comes at every third sunset", function()
			local at, n = Visit.due(1797000000)
			local again, next = Visit.due(at + 1)
			expect(again - at).toBe(Config.EVERY)
			expect(next).toBe(n + 1)
			expect(math.abs(at % Lands.DAY / Lands.DAY * 24 - Config.HOUR) < 0.01).toBe(true)
		end)

		it("is another one every time, everybody once before anybody comes again", function()
			for count = 1, #Config.Giants do
				local open, was, met = {}, nil, {}
				for i = 1, count do
					open[i] = Config.Giants[i]
				end
				for n = 0, count * 40 - 1 do
					local one = Visit.who(n, open, was)
					expect(count == 1 or one.id ~= was).toBe(true)
					was = one.id
					met[was] = (met[was] or 0) + 1
				end
				for _, row in open do
					expect(met[row.id]).toBe(40)
				end
			end
			-- On the evening another one is there for the first time the rounds are laid out anew.
			for n = 1, 60 do
				for i = 1, #Config.Giants - 1 do
					local few = table.move(Config.Giants, 1, i, 1, {})
					local was = Visit.who(n - 1, few).id
					expect(Visit.who(n, table.move(Config.Giants, 1, i + 1, 1, {}), was).id ~= was).toBe(true)
				end
			end
		end)

		it("gets the wishes from one, from three and from twenty, and is gone in time", function()
			for _, giant in Config.Giants do
				for _, count in { 1, 3, 20 } do
					local granted, long, never = 0, 0, {}
					for seed = 1, 12 do
						local one = play(giant.id, count, seed)
						expect(one.visit.over).toBe(true)
						expect(Visit.share(one.visit, 1) > 0).toBe(true)
						granted += one.granted
						long = math.max(long, one.long)
						for _, id in one.wished do
							if not table.find(one.had, id) then
								never[id] = (never[id] or 0) + 1
							end
						end
					end
					local miss = {}
					for id, n in never do
						table.insert(miss, id .. " " .. n)
					end
					print(
						string.format(
							"%s, %d players: %.1f of 3 wishes, %d s; not: %s",
							giant.id,
							count,
							granted / 12,
							long,
							table.concat(miss, ", ")
						)
					)
					expect(granted / 12 >= 2.3).toBe(true)
					expect(long <= Config.LONG).toBe(true)
				end
			end
		end)

		it("has one wish for somebody small and one for large ones together every time", function()
			for _, giant in Config.Giants do
				local met = {}
				for seed = 1, 30 do
					local list, small, large =
						Visit.new(giant.id, "toon", 1000, Rng.new(seed)).list, false, false
					expect(#list).toBe(Config.WISHES)
					for i, id in list do
						met[id] = true
						expect(table.find(list, id)).toBe(i)
						small = small or Wishes.ById[id].any or Wishes.ById[id].size == 0
						large = large or Wishes.ById[id].any or Wishes.ById[id].size >= 2
					end
					expect(small and large).toBe(true)
				end
				for _, some in giant.order do
					for _, id in some do
						expect(met[id] and id).toBe(id)
					end
				end
			end
		end)

		it("has two wishes that nobody else has, but for the king", function()
			local whose = {}
			for _, giant in Config.Giants do
				local own = 0
				for _, some in giant.order do
					for _, id in some do
						if Wishes.ById[id].own then
							expect(Wishes.ById[id].own).toBe(giant.id)
							expect(#some).toBe(1) -- at every visit
							own += 1
						end
					end
				end
				whose[giant.id] = own
				expect(own).toBe(if giant.id == "king" then 0 else 2)
			end
		end)

		it(
			"gives a small part to whoever ran along when it went too fast for her, none to whoever only stood there",
			function()
				local visit = Visit.new("king", "toon", 1000, Rng.new(1))
				local see = visit.see
				local me = {
					user = 1,
					x = see.x + 200,
					z = see.z,
					up = 0,
					size = 0,
					lights = 0,
					pool = 1,
					moved = 1,
				}
				local idle = {
					user = 2,
					x = see.x + 100,
					z = see.z,
					up = 0,
					size = 0,
					lights = 0,
					pool = 1,
					moved = 0,
				}
				see.at -= Config.COMES
				for tick = 1, 200 do
					Visit.step(visit, 1000 + Config.COMES + tick / 4, 0.25, { me, idle })
				end
				visit.work = 1e9
				Visit.step(visit, 1000 + Config.COMES + 51, 0.25, { me, idle })
				see.share = 1
				Visit.step(visit, 1000 + Config.COMES + 51.25, 0.25, { me, idle })
				expect(visit.help[1]).toBe(1)
				expect(visit.help[2]).toBe(nil)
			end
		)

		it("wants a hill and a house at the same time only where there are eleven lights", function()
			expect(Wishes.ById.cradle.pool).toBe(Big.SIZES[4].cost + Big.SIZES[3].cost)
			for seed = 1, 6 do
				local few, many = play("kitten", 1, seed, 10), play("kitten", 1, seed, 11)
				expect(table.find(few.wished, "cradle")).toBe(nil)
				expect(table.find(few.wished, "tower") ~= nil).toBe(true)
				expect(table.find(many.had, "cradle") ~= nil).toBe(true)
			end
		end)

		it("throws nobody in the joy from where nothing comes down", function()
			for _, giant in Config.Giants do
				local see = Visit.new(giant.id, "toon", 1000, Rng.new(1)).see
				see.mood, see.since, see.till = "joy", 2000, 2000 + Config.JOY
				local last = Joy.beat(see, 2000 + Config.JOY - 0.01)
				expect(last >= 20).toBe(true)
				for n = 1, last do
					local hit = Joy.hit(see, n)
					expect(math.sqrt((hit.x - see.x) ^ 2 + (hit.z - see.z) ^ 2) + hit.reach <= 240).toBe(true)
					expect(hit.up > 20 and hit.up <= 80).toBe(true)
				end
			end
		end)

		it("is as tall as three houses that stand over each other, whoever comes", function()
			expect(Wishes.HOUSE).toBe(Big.SIZES[3].studs)
			for _, giant in Config.Giants do
				local see = {
					giant = giant.id,
					x = 0,
					z = 0,
					fx = 0,
					fz = -1,
					wish = "tower",
					mood = "wish",
					plates = 3,
				}
				see.lifts = { { on = true, at = 5 }, { on = true, at = 5 }, { on = true, at = 5 } }
				local x, z = Wishes.plate(see, 3)
				local tall = Wishes.top(see, x, z, 20) + Wishes.HOUSE
				expect(math.abs(tall - giant.high) < 6).toBe(true)
				for i = 2, 3 do -- each looks over the head of the one before her, or nearly
					expect(Wishes.lift(see, i, 20) - Wishes.lift(see, i - 1, 20) > 24).toBe(true)
				end
				expect(Wishes.top(see, x, z, 5)).toBe(Wishes.THICK) -- they rise, they do not jump
				see.lifts[3] = { on = false, at = 20 }
				expect(Wishes.top(see, x, z, 20) > 60).toBe(true)
				expect(Wishes.top(see, x, z, 23)).toBe(Wishes.THICK)
				expect(Wishes.top(see, 60, z, 23)).toBe(nil)
				local _, first = Wishes.plate(see, 1)
				expect(first - Wishes.WAFER > giant.foot).toBe(true) -- not in his belly
			end
		end)

		it("helps himself when nobody comes", function()
			local one = play("king", 0, 3)
			expect(one.visit.over).toBe(true)
			expect(one.granted).toBe(0)
			expect(one.long <= Config.LONG).toBe(true)
		end)

		it("hops over the horizon without a jerk, and stands where he is awaited", function()
			for _, giant in Config.Giants do
				local visit = Visit.new(giant.id, "plush", 1000, Rng.new(2))
				local see, landed = visit.see, 0
				local x, z = Visit.at(see, 1000)
				for t = 1000, 1000 + Config.COMES - 0.05, 0.05 do
					local nx, nz, high = Visit.at(see, t)
					expect(math.sqrt((nx - x) ^ 2 + (nz - z) ^ 2) < 8 and high >= 0).toBe(true)
					landed += if Visit.landed(see, t, t + 0.05) then 1 else 0
					x, z = nx, nz
				end
				expect(landed).toBe(giant.gait.hops)
				expect(math.abs(x - see.x) < 2 and math.abs(z - see.z) < 2).toBe(true)
			end
		end)

		it("gives only what there is", function()
			local known = {}
			for _, row in t.Content("Decor").List do
				known[row.id] = true
			end
			for _, giant in Config.Giants do
				for _, id in giant.gifts do
					expect(known[id] and id).toBe(id)
				end
			end
		end)
	end)
end
