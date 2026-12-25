--# selene: allow(mixed_table)
-- One visit from the horizon to the horizon, with simple players who do what is to be seen.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Visit, Wishes =
		t.Shared("Dusk", "Config"), t.Shared("Dusk", "Visit"), t.Shared("Dusk", "Wishes")
	local Lands, Rng = t.Content("Lands"), t.Package("Rng")
	local SPEED = { [0] = 20, 60, 36, 44 }

	local function play(count: number, seed: number): any
		local visit = Visit.new("king", "toon", 1000, Rng.new(seed))
		local see, folk, granted = visit.see, {}, 0
		for n = 1, count do
			folk[n] = { user = n, x = see.x + 200 + n, z = see.z, size = 1, lights = 1, moved = 0 }
		end
		local now = 1000
		while not visit.over and now < 1000 + 600 do
			now += 0.25
			for n, me in folk do
				if see.mood == "wish" and now - see.since > 3 then
					local row = Wishes.ById[see.wish]
					me.size, me.lights = row.size, ({ [0] = 0, 1, 3, 8 })[row.size]
					local x, z
					if row.id == "wobble" then
						x, z = Wishes.seat(see, n % Wishes.SEATS + 1)
					elseif row.id == "race" then
						x, z = Wishes.star(see, now + 0.5)
					elseif row.id == "hug" then
						x, z = Wishes.biscuit(see)
					elseif row.id == "tower" then
						x, z = Wishes.plate(see, (n - 1) % see.plates + 1)
						if count == 1 then -- alone: her second house stays on the other one
							local px, pz = Wishes.plate(see, 2)
							me.pals = { { x = px, z = pz, size = 2 } }
						end
					else
						x, z = Wishes.cake(see, (n + math.floor(now / 9)) % Wishes.CAKES + 1)
					end
					local dx, dz = x - me.x, z - me.z
					local far = math.sqrt(dx * dx + dz * dz)
					local go = math.min(far, SPEED[row.size] * 0.25)
					me.moved = go
					if far > 0.1 then
						me.x += dx / far * go
						me.z += dz / far * go
					end
				end
			end
			for _, fact in Visit.step(visit, now, 0.25, folk) do
				granted += if fact.what == "glad" and fact.granted then 1 else 0
			end
		end
		return { visit = visit, granted = granted, long = now - 1000 }
	end

	describe("A giant at dusk", function()
		it("comes at every third sunset", function()
			local at, n = Visit.due(1797000000)
			local again, next = Visit.due(at + 1)
			expect(again - at).toBe(Config.EVERY)
			expect(next).toBe(n + 1)
			expect(math.abs(at % Lands.DAY / Lands.DAY * 24 - Config.HOUR) < 0.01).toBe(true)
		end)

		it("gets his wishes from one, from three and from twenty, and is gone in time", function()
			for _, count in { 1, 3, 20 } do
				local granted, long = 0, 0
				for seed = 1, 12 do
					local one = play(count, seed)
					expect(one.visit.over).toBe(true)
					expect(Visit.share(one.visit, 1) > 0).toBe(true)
					granted += one.granted
					long = math.max(long, one.long)
				end
				print(string.format("%d players: %.1f of 3 wishes, %d s", count, granted / 12, long))
				expect(granted / 12 >= 2.3).toBe(true)
				expect(long <= Config.LONG).toBe(true)
			end
		end)

		it(
			"has one wish for a kitten and one for houses together every time, the third is a new one",
			function()
				local others = {}
				for seed = 1, 30 do
					local list = Visit.new("king", "toon", 1000, Rng.new(seed)).list
					expect(#list).toBe(Config.WISHES)
					expect(table.find(list, "cherry") ~= nil and table.find(list, "tower") ~= nil).toBe(true)
					for _, id in list do
						others[id] = true
					end
				end
				for _, row in Wishes.List do
					expect(others[row.id]).toBe(true)
				end
			end
		)

		it("is as tall as three houses that stand over each other, whoever comes", function()
			local Big = t.Content("Big")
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
			local one = play(0, 3)
			expect(one.visit.over).toBe(true)
			expect(one.granted).toBe(0)
			expect(one.long <= Config.LONG).toBe(true)
		end)

		it("hops over the horizon without a jerk, and stands where he is awaited", function()
			local visit = Visit.new("king", "plush", 1000, Rng.new(2))
			local see, landed = visit.see, 0
			local x, z = Visit.at(see, 1000)
			for t = 1000, 1000 + Config.COMES - 0.05, 0.05 do
				local nx, nz, high = Visit.at(see, t)
				expect(math.sqrt((nx - x) ^ 2 + (nz - z) ^ 2) < 6 and high >= 0).toBe(true)
				landed += if Visit.landed(see, t, t + 0.05) then 1 else 0
				x, z = nx, nz
			end
			expect(landed).toBe(Config.HOPS)
			expect(math.abs(x - see.x) < 2 and math.abs(z - see.z) < 2).toBe(true)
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
