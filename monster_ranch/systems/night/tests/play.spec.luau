-- Whole nights, played by three pairs of hands: one that never moves a light, one that taps anywhere, one that looks who comes.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Waves, Light, Yard =
		t.Shared("Night", "Waves"), t.Shared("Night", "Light"), t.Shared("Night", "Yard")
	local Play, Rules, Acts = t.Shared("Night", "Play"), t.Shared("Night", "Rules"), t.Shared("Night", "Acts")
	local Big, Rng = t.Content("Big"), t.Package("Rng")

	local ACTS = {}
	for id, act in Acts.ById do
		if not act.dull then
			table.insert(ACTS, id)
		end
	end
	table.sort(ACTS)

	-- A yard as a child would set it: gates in a ring, things along the ways, three of the kittens asleep.
	local function start(night: number, seed: number)
		local plan, rng = Waves.of(night), Rng.new(seed * 101 + night)
		local gates = {}
		for i = 1, plan.ways do
			local a = i / plan.ways * 2 * math.pi + 0.4
			gates[i] = { x = math.cos(a) * 56, z = math.sin(a) * 56 }
		end
		local places, natural, acts, things = {}, {}, {}, {}
		local n = 0
		for i, gate in gates do
			for step = 1, 7 do
				n += 1
				local far, side = 0.12 + step * 0.115, if step % 2 == 0 then 5 else -5
				local id = "t" .. n
				places[id] = { x = gate.x * far - gate.z / 56 * side, z = gate.z * far + gate.x / 56 * side }
				natural[id] = if step == 7 then 0 else 1
				acts[id] = ACTS[(n * 5 + seed + i) % #ACTS + 1]
				table.insert(things, { x = places[id].x, z = places[id].z, size = 0 })
			end
		end
		local lights = Light.awake(12, 0, night)
		local book = Light.new({ hands = { me = lights }, things = natural })
		local play = Play.new({
			plan = plan,
			yard = Yard.new({ bell = { x = 0, z = 0 }, gates = gates, things = things }),
			book = book,
			acts = acts,
			places = places,
			seed = seed,
		})
		play.riders.me = { x = 0, z = 0 }
		-- The table is set before the bell: houses and horses over the ways, near the middle first. Everybody sets it the same.
		for i, want in { 2, 1, 1, 2, 1, 1, 1, 1, 1 } do
			local way, step = (i - 1) % #gates, 4 + ({ 0, -1, 1, -2, 2 })[(i - 1) // #gates + 1]
			play:Draw("me", "me", "t" .. way * 7 + step, want)
		end
		return play, book, rng
	end

	-- Will it be beside the thing when the thing is ready?
	local function meets(play: any, id: string, one: any, size: number, lead: number): boolean
		local d = play.near[id][one.way][if one.size >= 2 then "large" else "small"]
		if not d or one.to then
			return play:_far(id, one) < Rules.REACH[size + 1]
		end
		local pace = Rules.PACE[one.size + 1] * one.kind.pace * play.fast
		local there = one.d + (if one.out then 1 else -1) * pace * lead
		return math.abs(there - d) < Rules.REACH[size + 1] + 3
	end

	local function well(play: any, book: any): number
		local best, bestId, bestSize = 0.5, nil, nil
		if play.asks and play.asks[1] then
			for _, size in play.asks[1] do
				local wants, has = 0, 0
				for _, other in play.asks[1] do
					wants += if other == size then 1 else 0
				end
				for id, thing in book.things do
					has += if (thing.size == size and thing.awake or thing.coming > 0)
							and play.ready[id] <= play.t + 1
						then 1
						else 0
				end
				if has < wants then
					local least = math.huge
					for id, thing in book.things do
						local off = math.abs(Big.cost(thing.size) - Big.cost(size))
						if
							thing.size ~= size
							and thing.coming == 0
							and play.ready[id] <= play.t + 1
							and off < least
						then
							least = off
							best, bestId, bestSize = if play.till - play.t < 7 then 9 else 3, id, size
						end
					end
				end
			end
		end
		for id in play.places do
			local thing = book.things[id]
			if play.ready[id] > play.t + 1.5 or thing.coming > 0 then
				continue
			end
			local act = play.acts[id]
			for size = 0, 3 do
				if size == thing.size then
					continue
				end
				local worth, lead = 0, 0.5 + Rules.GROW[size + 1] + 0.12 * Big.cost(size)
				for _, one in play.crowd do
					if
						Rules.beats(size, one.size)
						and one.last ~= act
						and meets(play, id, one, size, lead)
					then
						worth += (if one.kind.loves == act then 2 elseif one.kind.never == act then 0 else 1) * (if book.sacks[one.who]
							then 1.6
							else 1)
						worth -= if Rules.beats(thing.size, one.size) and thing.awake then 1.2 else 0
					end
				end
				worth = math.min(worth, Rules.MOST[size + 1]) - 0.12 * Big.cost(size)
				if worth > best then
					best, bestId, bestSize = worth, id, size
				end
			end
		end
		if not bestId then
			return 0
		elseif bestSize == 0 then
			play:Shrink("me", bestId)
			return 0
		end
		-- Out of what is out of breath, or stands where nobody comes.
		local givers = {}
		for id, thing in book.things do
			if id ~= bestId and thing.lights > 0 and thing.coming == 0 then
				local busy = 0
				for _, one in play.crowd do
					if Rules.beats(thing.size, one.size) and meets(play, id, one, 2, 0) then
						busy = 1
					end
				end
				if play.ready[id] > play.t or busy == 0 then
					table.insert(givers, {
						id = id,
						worth = (if play.ready[id] > play.t then 0 else 10) + busy * 5 + thing.lights,
					})
				end
			end
		end
		table.sort(givers, function(a, b)
			return if a.worth ~= b.worth then a.worth < b.worth else a.id < b.id
		end)
		local spent = 0
		for _, giver in givers do
			if book.hands.me + book.things[bestId].lights >= Big.cost(bestSize) then
				break
			end
			play:Shrink("me", giver.id)
			spent += 0.35
		end
		if book.hands.me + book.things[bestId].lights >= Big.cost(bestSize) then
			play:Draw("me", "me", bestId, bestSize)
		end
		return spent
	end

	local function run(who: string, night: number, seed: number): (any, number)
		local play, book, rng = start(night, seed)
		local hands, bump, paid = 0, 0, 0
		while not play.over do
			for _, news in play:Step(0.25) do
				if news.what == "wave" and news.moved.me then
					paid += 1
				end
			end
			assert(book:Sum() == book.total, "a light was made or lost")
			if play.t >= 900 then
				local left = {}
				for id, one in play.crowd do
					table.insert(
						left,
						`{id} {one.kind.id} size {one.size} trick {one.trick} d {math.floor(one.d)} out {one.out} thing {one.thing}`
					)
				end
				error(
					`{who} {night}/{seed}: no end, wave {play.wave}, queue {#play.queue}, crowd [{table.concat(
						left,
						"; "
					)}]`
				)
			end
			if play.t > bump then
				bump = play.t + 3.8
				local near, far = nil, math.huge
				for id, one in play.crowd do
					if one.d < far then
						near, far = id, one.d
					end
				end
				if near then
					play:Bump("me", near, if play.crowd[near].size == 0 then 1 else 0) -- kitten and horse she is at will
				end
			end
			if who ~= "never" and play.t > hands then
				hands = play.t + (if who == "well" then 1.5 else 1)
				if who == "well" then
					hands += well(play, book)
				else
					play:Draw("me", "t" .. rng:Int(1, #ACTS), "t" .. rng:Int(1, #ACTS), rng:Int(1, 2))
				end
			end
		end
		return play.over, paid
	end

	local function won(who: string, nights: { number }, seeds: number): number
		local sum = 0
		for _, night in nights do
			for seed = 1, seeds do
				sum += if run(who, night, seed).won then 1 else 0
			end
		end
		return sum / (#nights * seeds)
	end

	describe("A night, played", function()
		it("the first one is won by everybody, and pays only who moved a light", function()
			for _, who in { "never", "mash", "well" } do
				expect(won(who, { 1 }, 4)).toBe(1)
			end
			local _, watched = run("never", 1, 1)
			local _, moved = run("well", 1, 1)
			expect(watched <= 1).toBe(true) -- setting the table counts for nothing: it is before the first wave
			expect(moved >= 1).toBe(true)
		end)

		it(
			"takes no light away in the first night: he trips at the gate, and the machine only asks",
			function()
				for seed = 1, 4 do
					local play, book = start(1, seed)
					local carts = 0
					while not play.over do
						for _, news in play:Step(0.25) do
							carts += if news.what == "home" and news.lights > 0
									or news.what == "take"
								then 1
								else 0
							end
					end
					expect(carts).toBe(0)
					expect(book:Home()).toBe(book.total)
					expect(play.over.won).toBe(true)
					end
			end
		)

		it("lets a kitten tickle the machine herself, one wish at a time, and nobody larger", function()
			local play = start(2, 1)
			play.asks, play.asked, play.till = { { 0 }, { 0 }, { 2 } }, 0, 99
			play.t = 1
			expect(play:Poke("me", 1)).toBe(false)
			expect(play:Poke("me", 0)).toBe(true)
			expect(#play.asks).toBe(2)
			expect(play:Poke("me", 0)).toBe(false) -- out of breath
			play.t += Rules.BUMP + 0.1
			expect(play:Poke("me", 0)).toBe(true)
			play.t += Rules.BUMP + 0.1
			expect(play:Poke("me", 0)).toBe(false) -- now it wants a house
			expect(#play.asks).toBe(1)
		end)

		it("shows that the coat was three, and does not laugh at the same bump twice", function()
			local play = start(7, 1)
			play.plan.rule.size = nil
			play:_enter({ kind = "coat", size = 2, way = 1 })
			local coat = play.names
			play.crowd[coat].d = 20
			expect(play:Bump("me", coat, 1)).toBe("stop") -- a horse makes no house laugh
			play.t += Rules.BUMP + 0.1
			expect(play:Bump("me", coat, 0)).toBe("laugh")
			play.t += Rules.BUMP + 0.1
			if play.crowd[coat] then
				expect(play:Bump("me", coat, 0)).toBe("stop")
				play:_roll(play.crowd[coat], nil)
			end
			local pips = 0
			for _, one in play.crowd do
				pips += if one.kind.id == "pip" and one.size == 0 then 1 else 0
			end
			expect(pips).toBe(2)
		end)

		it(
			"looking hands win most nights, tapping and sitting there hardly any later on; and each night ends",
			function()
				for _, nights in { { 7, 9, 12 }, { 16, 20, 24 }, { 28, 35, 45 }, { 55, 80, 120 } } do
					local well, never, mash =
						won("well", nights, 8), won("never", nights, 8), won("mash", nights, 8)
					local say = string.format(
						"nights %d-%d: looks %.2f, sits %.2f, taps %.2f",
						nights[1],
						nights[3],
						well,
						never,
						mash
					)
					print(say)
					assert(well >= 0.58 and well <= 0.95, say)
					assert(well > never and well > mash, say)
					assert(nights[1] < 16 or never <= 0.3, say)
				end
			end
		)
	end)
end
