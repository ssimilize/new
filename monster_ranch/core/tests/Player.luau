--[[
	Player: somebody who plays the whole core loop on the real servers. Jumps, taps, steers, picks a nest, opens the egg,
	collects the pile, feeds, buys places, with a thumb as good as you say and the seconds a person needs in between.

		local Player = require("./Player")(t)
		local run = Player.play({ minutes = 10, thumb = "USUAL", seed = 3 })
		run.rows      one row a flight          run.beats   { [marker] = second } as named in design/fathom/spine.json
		run.h, run.player                       run.stars   { earned, eaten, spent }

	lune run scripts/play -- --minutes 60 prints the same as a report.
]]

return function(t)
	local Pilot = require("../../systems/flight/tests/Pilot")(t)
	local Rng = t.Package("Rng")
	local Laws = t.Content("Laws")
	local Lines = t.Content("Lines")
	local PetRules = t.Shared("Pets", "Rules")
	local SeesawRules = t.Shared("Seesaw", "Rules")

	local DAY = 86400
	local SECONDS = { new = 6, twin = 2, collect = 3, feed = 3, buy = 3, team = 4, touch = 1 }
	local BEAT = { NEW = 0.13, USUAL = 0.07, GOOD = 0.045, BEST = 0.01, NONE = 1 } -- how far beside a landing it taps

	local Player = {}

	-- The heaviest jump, the best tricks of the others fly along.
	local function bestTeam(Pets, player, places: number, seats: number)
		local lines = Pets:Lines(player)
		table.sort(lines, function(a, b)
			local ka, kb = Pets:Kg(player, a), Pets:Kg(player, b)
			return if ka ~= kb then ka > kb else a < b
		end)
		local jump, rest = {}, {}
		for index, line in lines do
			table.insert(if index <= places then jump else rest, line)
		end
		table.sort(rest, function(a, b)
			local fa, fb = Pets:Form(player, a), Pets:Form(player, b)
			local ra, rb = Lines.ById[a].rarity, Lines.ById[b].rarity
			return if fa ~= fb then fa > fb elseif ra ~= rb then ra > rb else a < b
		end)
		return { jump = jump, fly = table.move(rest, 1, seats, 1, {}) }
	end

	local function same(a: { string }, b: { string }): boolean
		return table.concat(a, " ") == table.concat(b, " ")
	end

	--[[
		options = { minutes, thumb = "NEW" | "USUAL" | "GOOD" | "BEST" | "NONE", seed, startTime?, adapters?,
			rejoin = minutes between two breaks?, away = seconds of such a break?, row = fn(row)? }
	]]
	function Player.play(options)
		local h = t.TestKernel.new({
			systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch" },
			startTime = options.startTime or DAY * 20000 + 15 * 3600,
			adapters = options.adapters,
		})
		local p = h:Join()
		local Pets, Worlds, Eggs = h:System("Pets"), h:System("Worlds"), h:System("Eggs")
		local Flight, Seesaw, Ranch = h:System("Flight"), h:System("Seesaw"), h:System("Ranch")
		local rng = Rng.new(options.seed or 1)
		local how = options.thumb or "USUAL"
		local thumb = Pilot[how]
		local clock = h.kernel.Clock
		local begin, away = clock.Now(), 0
		local run = {
			h = h,
			player = p,
			rows = {},
			beats = {},
			stars = { earned = 0, eaten = 0, spent = 0 },
			wishes = 0,
			mamas = 0,
			breaks = 0,
		}

		local function at(): number -- seconds of playing
			return clock.Now() - begin - away
		end
		local function beat(name: string, reached: boolean?)
			if reached and not run.beats[name] then
				run.beats[name] = at()
			end
		end
		local function look()
			local heaviest = select(2, Pets:Heaviest(p))
			local lines, open = #Pets:Lines(p), Worlds:Highest(p)
			beat("kitten", lines >= 1)
			beat("seat1", lines >= 2)
			beat("coat1", Pets:Coats(p) >= 1)
			beat("teen", heaviest >= 100)
			beat("adult", heaviest >= 1000)
			beat("mega", heaviest >= 10000)
			for place = 2, open do
				beat("open" .. place, true)
			end
			for n = 2, Seesaw:Places(p) do
				beat("place" .. n, true)
			end
			for n = 2, Seesaw:Seats(p) do
				beat("seat" .. n, true)
			end
		end

		local function gauss(): number
			return rng:Float(-1, 1) + rng:Float(-1, 1) + rng:Float(-1, 1) -- spread of 1
		end

		local function fly(plan)
			local result = Pilot.play(h, p, plan, {
				thumb = thumb,
				seed = rng:Int(1, 1e6),
				tap = if thumb.still
					then nil
					else math.clamp(math.floor(gauss() * BEAT[how] * 1500), -999, 999),
			})
			look()
			run.stars.earned += result.stars
			table.insert(run.rows, {
				at = at(),
				by = result.by,
				metres = result.metres,
				place = result.place,
				rings = result.rings,
				fevers = result.fevers,
				glow = result.glow,
				bullseye = result.bullseye,
				stars = result.stars,
				line = result.egg and result.egg.line,
				new = result.egg and result.egg.new,
				coat = result.egg and result.egg.coat,
				record = result.record,
				opened = result.opened,
				lines = #Pets:Lines(p),
			})
			if options.row then
				options.row(run.rows[#run.rows], run)
			end
			return result
		end

		-- Everything between two flights.
		local function home()
			local shell = Eggs:Shell(p)
			if shell then
				h:Advance(if shell.new then SECONDS.new else SECONDS.twin)
				h:Call(p, "Eggs.Open")
			end
			local last = math.max(1, Flight:Last(p))
			if Ranch:Pile(p) >= 0.1 * last then
				h:Advance(SECONDS.collect)
				run.stars.earned += h:Call(p, "Ranch.Collect").stars
			end
			local saving = false
			for what, has in { place = Seesaw:Places(p), seat = h:Section(p, "Seesaw").seats } do
				local price = SeesawRules.price(what, has + 1)
				if price and price.place <= Worlds:Highest(p) then
					if Pets:Stars(p) >= price.stars then
						h:Advance(SECONDS.buy)
						h:Call(p, "Seesaw.Buy", { what = what, n = has + 1 })
						run.stars.spent += price.stars
					elseif price.stars <= 4 * last then
						saving = true
					end
				end
			end
			look()
			local team, best = Pets:Team(p), bestTeam(Pets, p, Seesaw:Places(p), Seesaw:Seats(p))
			if not same(team.jump, best.jump) or not same(team.fly, best.fly) then
				h:Advance(SECONDS.team)
				h:Call(p, "Pets.Team", best)
			end
			if not saving and Pets:Stars(p) > 0 then
				local line = PetRules.suggest(h:Section(p, "Pets").pets, Pets:Team(p))
				h:Advance(SECONDS.feed)
				run.stars.eaten += h:Call(p, "Pets.Feed", { line = line, stars = Pets:Stars(p) }).fed
			end
			look()
			h:Advance(SECONDS.touch)
		end

		local function jump()
			local id = h:Client(p).session.Flight.next.id
			local mama = #run.rows >= 12 and Ranch:MamaAwake(p)
			run.mamas += if mama then 1 else 0
			local launch = h:Call(p, if mama then "Ranch.Mama" else "Seesaw.Jump", { id = id })
			h:Advance(launch.last + 0.1)
			local taps = {}
			for index = 1, #launch.jumpers do
				taps[index] = if thumb.still
					then 999
					else math.clamp(math.floor(gauss() * BEAT[how] * 1000), -999, 999)
			end
			return h:Call(p, "Seesaw.Taps", { id = launch.id, taps = taps }).flight
		end

		h.kernel.Bus:Subscribe("Ranch.WishGranted", function(_, detail)
			run.wishes += 1
			run.stars.earned += detail.stars
		end)

		-- The first flight is a show with a fixed price and a fixed egg.
		h:Advance(2)
		fly(
			Flight:Fly(
				p,
				{ by = "opening", base = 90, pay = 240, opens = false, egg = { line = "staticat", size = 1 } }
			)
		)
		Ranch:SpendMama(p) -- as systems/opening does: that throw was her jump of the day
		local seconds, pause = options.minutes * 60, options.rejoin and options.rejoin * 60
		while at() < seconds do
			home()
			if pause and at() > pause * (run.breaks + 1) then
				run.breaks += 1
				local gone = options.away or 3600
				p = h:Rejoin(p, gone)
				run.player = p
				away += gone
			end
			fly(jump())
		end
		run.seconds = at()
		return run
	end

	Player.BEATS = { -- marker of design/fathom/spine.json -> name of the beat here
		kitten = "kitten",
		seat1 = "seat1",
		world_lagoon = "open2",
		place2 = "place2",
		teen = "teen",
		world_canyon = "open3",
		seat2 = "seat2",
		coat1 = "coat1",
		world_hills = "open4",
		adult = "adult",
		world_fair = "open5",
		seat3 = "seat3",
		world_forest = "open6",
		place4 = "place4",
		world_city = "open7",
		mega = "mega",
		world_peaks = "open8",
		world_moon = "open9",
		deep1 = "open10",
		place5 = "place5",
		deep2 = "open11",
	}
	Player.Laws = Laws
	return Player
end
