-- Ways to a new friend on the shelf: the one with the short cuts at the race, the shy one on the plank.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Rival = t.Shared("Tasks", "Kinds.Rival")
	local Race = t.Shared("Tasks", "Kinds.Race")
	local Scales = t.Shared("Tasks", "Kinds.Scales")
	local Big = t.Content("Big")
	local Fit = t.Shared("Tasks", "Fit")

	-- friends = how many she has; given = { "way line stuff size" }
	local function world(friends: number)
		local w = World.make()
		local given, rests = {}, {}
		w.stubs.Friends.List = function()
			return table.create(friends, "x")
		end
		w.stubs.Friends.Wish = function(_, _, lines, land)
			return { line = lines[1], stuff = land == "toon" and "ink" or "wool" }
		end
		w.stubs.Wild = {
			Ready = function(_, _, way)
				return not rests[way]
			end,
			Played = function()
				return 0
			end,
			Rest = function(_, _, way)
				rests[way] = true
			end,
			Give = function(_, _, way, who, size)
				table.insert(given, `{way} {who.line} {who.stuff} {size}`)
			end,
			Near = function()
				return {}
			end,
		}
		w:Use(t.TestKernel.new({ systems = World.SYSTEMS, stubs = w.stubs }))
		return w, given, w:Join(3)
	end

	local function run(w, p, slow: number)
		local gates = w:State("round_dog").now.gates
		w:Go(p, 90, 345)
		w.h:Advance(3)
		w.h:Call(p, "Tasks.Begin", { task = "round_dog" })
		for _, gate in gates do
			w.h:Advance(slow)
			w:Go(p, gate.x, gate.z)
			w:Size(p, gate.size)
			w.h:Advance(0.4)
		end
	end

	describe("The one with the short cuts", function()
		it(
			"is slower each time it has won, passes every hoop in its size, and stops at a flower the fifth time",
			function()
				local place = World.new().Tasks:Place("round_dog")
				for seed = 1, 20 do
					local gates, last = Race.make(seed, place), 0
					for tries = 0, 3 do
						local time = Rival.time(place, gates, tries)
						expect(time > last and time < 60).toBe(true)
						last = time
						local passed = 0
						for s = 0, time, 0.05 do
							local now = Rival.at(place, gates, tries, s)
							local gate = gates[passed + 1]
							if gate and (now.x - gate.x) ^ 2 + (now.z - gate.z) ^ 2 < 9 then
								expect(now.size).toBe(gate.size)
								passed += 1
							end
						end
						expect(passed).toBe(#gates)
						expect(Rival.at(place, gates, tries, time + 1).state).toBe("there")
					end
					expect(Rival.time(place, gates, 4)).toBe(math.huge)
					expect(Rival.at(place, gates, 4, 500).state).toBe("smells")
				end
			end
		)

		it("waits only for whom the way is open", function()
			local w, _, p = world(3)
			w:Go(p, 90, 345)
			w.h:Advance(3)
			expect(w.h:Session(p, "Tasks").ways).toEqual({})
		end)

		it("comes along with whoever is there before it, once", function()
			local w, given, p = world(12)
			run(w, p, 0.5)
			expect(given).toEqual({ "race cindlet ink 1" })
			expect(w.paid.star).toBe(135)
			w.h:Advance(3)
			expect(w.h:Session(p, "Tasks").ways.race).toBeNil()
		end)

		it("laughs when it has won, and is certain the fifth time however slow one is", function()
			local w, given, p = world(12)
			for n = 1, 4 do
				run(w, p, 9)
				expect(given).toEqual({})
				expect(w.h:Section(p, "Tasks").tries.race).toBe(n)
				w.h:Advance(12)
			end
			run(w, p, 9)
			expect(given).toEqual({ "race cindlet ink 1" })
			expect(w.h:Section(p, "Tasks").tries.race).toBeNil()
		end)
	end)

	describe("The house that breathes", function()
		local function row(w, p)
			return w.h:Session(p, "Tasks").ways.house
		end
		local function start(friends: number)
			local w, given, p = world(friends)
			w:Go(p, -332, -300)
			w:Size(p, 0)
			w.h:Advance(4)
			return w, given, p
		end

		it("stands in the book under every name a way of this shelf gives", function()
			local Ways, Config = t.Content("Ways"), t.Shared("Tasks", "Config")
			for way, rule in Config.WAYS do
				expect({ way, Ways.ById[rule.id or way] ~= nil }).toEqual({ way, true })
			end
		end)

		it(
			"is one of the street, waits when its Big is out, and comes along with whoever sits down",
			function()
				local w, given, p = start(4)
				local key = row(w, p).key
				local house = w.h:System("Land"):Thing(key)
				expect(string.match(house.recipe, "cottage$")).toBe("cottage")
				w.h:Call(p, "Big.Size", { key = key, size = 0 })
				local wait = row(w, p).wait
				expect(wait.size).toBe(0)
				w.h:Advance(3)
				expect(given).toEqual({})
				w:Go(p, wait.x, wait.z)
				w.h:Advance(3)
				expect(given).toEqual({ "breathingHouse castlet ink 0" })
				expect(row(w, p)).toBeNil()
			end
		)

		it(
			"sneezes when two real ones have been made small, and wears another one when nobody came",
			function()
				local w, given, p = start(4)
				local Land, key, small = w.h:System("Land"), row(w, p).key, 0
				for _, one in Land:Things(-332, -300, 90) do
					if small < 2 and one.key ~= key and string.match(one.recipe, "/cottage$") then
						small += 1
						w.h:Call(p, "Big.Size", { key = one.key, size = 0 })
						w.h:Advance(3)
						expect(w.Big:Size(one.key)).toBe(one.natural) -- it shakes itself, and the hand is free again
					end
				end
				expect({ row(w, p).wrong, row(w, p).sneezes }).toEqual({ 2, true })
				w.h:Call(p, "Big.Size", { key = key, size = 0 })
				expect(row(w, p).wait ~= nil).toBe(true)
				w:Go(p, -332, -150)
				w.h:Advance(80)
				expect({ row(w, p).wait == nil, row(w, p).key ~= key, row(w, p).tries, #given }).toEqual({
					true,
					true,
					1,
					0,
				})
			end
		)

		it("is not there for a beginner", function()
			local w, _, p = start(2)
			expect(row(w, p)).toBeNil()
		end)
	end)

	describe("The herd one has led", function()
		local ID = "goose_crossing"
		local function lead(w, p)
			local place = w.Tasks:Place(ID)
			w:Go(p, place.x, place.z)
			w.h:Advance(3)
			w:Play(p, ID, 150)
		end

		it("one of them turns round and wants somebody of its own size who stays", function()
			local w, given, p = world(13)
			lead(w, p)
			local wait = w.h:Session(p, "Tasks").ways.herd.wait
			w:Go(p, wait.x, wait.z)
			w:Size(p, wait.size + 1)
			w.h:Advance(4)
			expect(given).toEqual({}) -- far too large
			w:Size(p, wait.size)
			for step = 1, 8 do -- and nobody runs circles around it
				w:Go(p, wait.x + step % 2 * 4, wait.z)
				w.h:Advance(0.4)
			end
			expect(given).toEqual({})
			w.h:Advance(2)
			expect(given).toEqual({ "herd mossbun ink " .. wait.size })
			expect(w.h:Session(p, "Tasks").ways.herd).toBeNil()
		end)

		it("goes on with the herd when nobody comes, and turns round again the next time", function()
			local w, given, p = world(13)
			lead(w, p)
			w:Go(p, 0, 0)
			w.h:Advance(80)
			expect(given).toEqual({})
			expect(w.h:Session(p, "Tasks").ways.herd.wait).toBeNil()
			w.h:Advance(120)
			lead(w, p)
			expect(w.h:Session(p, "Tasks").ways.herd.wait ~= nil).toBe(true)
		end)
	end)

	describe("The footprint pond", function()
		local Pond = t.Shared("Tasks", "Kinds.Pond")
		local ID = "soft_ground"
		local function stamp(w, p, size: number)
			local place = w.Tasks:Place(ID)
			w:Go(p, place.x, place.z)
			w:Size(p, size)
			w.h:Advance(1)
			return w.h:Call(p, "Tasks.Begin", { task = ID }).fit
		end

		-- so many seconds go by for the print, without playing every step of them
		local function wait(w, p, seconds: number)
			w.h:Section(p, "Tasks").ponds[ID].at -= seconds
			w.h:Advance(1)
		end

		it("fills in two hours and gives somebody of the size of the print to who sits still", function()
			for size, line in { "bubblin", "jellow", "gulperling" } do
				local w, given, p = world(20)
				w:Join(8, p) -- as large as a hill
				expect(stamp(w, p, size)).toBe("fits")
				wait(w, p, Pond.WAIT / 2)
				w:Size(p, 0)
				w.h:Advance(20)
				expect({ w.paid.star, #given }).toEqual({ 0, 0 }) -- half full: nobody lives there
				wait(w, p, Pond.WAIT / 2)
				w:Go(p, 118, 248)
				w.h:Advance(1)
				w:Go(p, 121, 251)
				w.h:Advance(Pond.STILL + 1)
				expect(given).toEqual({ `footprint {line} ink {size}` })
				expect(w.paid.star).toBe(100)
				w.h:Advance(30)
				expect({ #given, w.paid.star }).toEqual({ 1, 100 }) -- the pond is gone
			end
		end)

		it("dives from everybody who is large, and from whoever wobbles", function()
			local w, given, p = world(20)
			stamp(w, p, 2)
			wait(w, p, Pond.WAIT + 60) -- she stands there as a house all the time
			expect(w.h:LastEvent(p, "Tasks.Oops").payload.what).toBe("splash")
			w:Size(p, 0)
			for n = 1, 30 do
				w:Go(p, 120 + n % 2 * 3, 250)
				w.h:Advance(1)
			end
			expect(#given).toBe(0)
			w.h:Advance(Pond.STILL + 1)
			expect(#given).toBe(1)
		end)

		it("keeps nothing of a kitten, and a second stamp costs no time", function()
			local w, given, p = world(20)
			w:Join(8, p) -- as large as a hill
			expect(stamp(w, p, 0)).toBe("small")
			stamp(w, p, 1)
			wait(w, p, Pond.WAIT - 60)
			stamp(w, p, 3)
			wait(w, p, 120)
			w:Size(p, 0)
			w.h:Advance(Pond.DIVES + Pond.STILL + 2)
			expect(given).toEqual({ "footprint gulperling ink 3" })
		end)

		it("pays its stars and a duck to who is too new for a friend", function()
			local w, given, p = world(0)
			stamp(w, p, 1)
			wait(w, p, Pond.WAIT)
			w:Size(p, 0)
			w.h:Advance(Pond.DIVES + Pond.STILL + 2)
			expect({ #given, w.paid.star }).toEqual({ 0, 100 })
		end)
	end)

	describe("The shy one on the plank", function()
		it("never begins level, and is never as heavy the second time", function()
			for seed = 1, 100 do
				local plan, sizes = Scales.make(seed, true), {}
				for n, row in plan.things do
					sizes[n] = row.natural
				end
				expect(Scales.weigh(sizes) ~= plan.want).toBe(true)
				expect(plan.want).toBe(Big.cost(plan.big[1]))
				expect(plan.big[1] + plan.big[2]).toBe(3)
			end
		end)

		it("has climbed up before she comes near, changes once, and slides over to her", function()
			local w, given, p = world(12)
			local place = w.Tasks:Place("snail_scale")
			w:Go(p, place.x + 200, place.z)
			w.h:Advance(3)
			expect(w:State("snail_scale").now.shy).toEqual({ line = "mochibun", stuff = "ink" })
			w:Go(p, Fit.out(place, 0, 24))
			w:Play(p, "snail_scale", 40)
			expect(w:State("snail_scale").now.turn).toBe(2)
			expect(given).toEqual({ "plank mochibun ink 1" })
			w.h:Advance(300)
			expect(w:State("snail_scale").now.shy).toBeNil()
		end)

		it("gives nobody anything who only stands by while it is not level", function()
			local w, given, p = world(12)
			local place = w.Tasks:Place("snail_scale")
			w:Go(p, place.x + 200, place.z)
			w.h:Advance(3)
			w:Go(p, Fit.out(place, 0, 24))
			w.h:Advance(20)
			expect(given).toEqual({})
			w:Go(p, place.x + 900, place.z)
			w.h:Advance(2)
			expect(w:State("snail_scale").now.shy).toBeNil() -- climbs down when nobody is there
		end)
	end)
end
