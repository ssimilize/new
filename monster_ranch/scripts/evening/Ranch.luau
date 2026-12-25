--[[
	What a week has besides the open land: the cap that hangs for her today, wherever it is; the egg that hops after her, the eggs in their
	beds; one more workplace and somebody who is shown the work there.

		local ranch = Ranch(bot, t)
		ranch(add)        add(kind, id, x, z, run, verb?) of Free. "under a cap" is what the light on her shoulder shows before all else
]]

return function(bot, t)
	local Lands, Config = t.Content("Lands"), t.Shared("Work", "Config")
	-- Dearest last, as somebody buys who has just seen the sign.
	local JOBS = { "garden", "oven", "fetch", "press", "dye" }

	local function eggs(add: any)
		local Nests = bot.h:System("Nests")
		local place = Nests and bot:Client("session.Nests.place")
		local save = Nests and bot.h:Section(bot.player, "Nests")
		if not save then
			return
		end
		local at, now = bot:At(), bot:Unix()
		local tail = save.tail and save.eggs[save.tail]
		if tail and tail.sits and tail.sits >= t.Shared("Nests", "Config").LOST.sits then
			add("an egg hatches", save.tail, at.x, at.z, function()
				bot:Ask("Nests.Open", { egg = save.tail })
				bot:Wait(8) -- it looks at her
			end)
		end
		if not place then
			return
		end
		local beds, free = 0, nil
		for id, egg in save.eggs do
			if egg.bed and now >= egg.till then
				add("an egg hatches", id, place.x, place.z, function()
					bot:Walk(place.x, place.z, 6)
					bot:Ask("Nests.Open", { egg = id })
					bot:Wait(8)
				end)
			elseif egg.bed then
				beds += 1
			elseif not egg.sits then
				free = id
			end
		end
		-- Two who have seen enough of the world together.
		local Friends, C, R = bot:Sys("Friends"), t.Shared("Nests", "Config"), t.Shared("Nests", "Rules")
		if
			bot:Sys("Big"):Pool(bot.player) >= C.LIGHTS
			and R.lying(save) < R.nests(bot:Sys("Home"):Step(bot.player))
		then
			local all = Friends:List(bot.player)
			for i, a in all do
				for j = i + 1, #all do
					local b = all[j]
					local one, two = Friends:Get(bot.player, a), Friends:Get(bot.player, b)
					local first, second = if a < b then one else two, if a < b then two else one
					if R.shared(one, two) >= C.SHARED and R.news(first, second, save.lived[R.pair(a, b)]) then
						add("two at the nest", "lay " .. R.pair(a, b), place.x, place.z, function()
							bot:Walk(place.x, place.z, 6)
							bot:Ask("Nests.Lay", { a = a, b = b })
							bot:Wait(6)
						end)
						free, all = nil, {}
						break
					end
				end
				if #all == 0 then
					break
				end
			end
		end
		if free and beds < (place.count or 1) then
			local most, soft = 0, nil
			for stuff, n in bot.h:Section(bot.player, "Bag").stuff or {} do
				if n > most then
					most, soft = n, stuff
				end
			end
			if soft and most >= t.Shared("Nests", "Config").BED.stuff then
				add("a bed for an egg", free, place.x, place.z, function()
					bot:Walk(place.x, place.z, 6)
					bot:Ask("Nests.Bed", { egg = free, stuff = soft })
					bot:Wait(3)
				end)
			end
		end
	end

	-- Somebody who has nothing to do yet and does not walk with her.
	local function idle(): string?
		local Friends, works = bot:Sys("Friends"), {}
		for _, row in bot.h:Section(bot.player, "Work").places do
			works[row.id] = true
		end
		for _, id in Friends:List(bot.player) do
			if not works[id] and not table.find(Friends:Team(bot.player), id) then
				return id
			end
		end
		return nil
	end

	local function jobs(add: any)
		local Work, Home = bot.h:System("Work"), bot:Sys("Home")
		local site = Work and bot:Site()
		if not site or not bot.before then -- in the first evening she shows it once, and that is the written step
			return
		end
		local have, who = 0, idle()
		for _, piece in Home:Pieces(bot.player) do
			have += if string.match(piece.recipe, "^work_%l+$") then 1 else 0
		end
		local places = bot.h:Section(bot.player, "Work").places
		for _, job in JOBS do
			local _, piece = Home:Find(bot.player, "work_" .. job)
			if not piece then
				if bot:Sys("Bag"):Count(bot.player, "star", "all") >= Config.PRICE[job] + 200 then
					add("a new workplace", "place " .. job, site.x, site.z, function()
						bot:Walk(site.x, site.z, 20)
						bot:Ask("Work.Build", { place = job, have = have })
						bot.diary:New(bot:Now(), "workplace " .. job, true)
						bot:Wait(2)
					end)
					return
				end
			elseif not places[job] and who then
				add("shows somebody a job", "job " .. job, site.x, site.z, function()
					local Friends = bot:Sys("Friends")
					local team = Friends:Team(bot.player)
					bot:Up()
					bot:Ask("Friends.Team", { ids = { who, team[1] } })
					bot:Be(1)
					local x, z = Home:Spot(bot.player, piece.x, piece.z)
					bot:Walk(x, z, 10)
					bot:Ask("Work.Show", { place = job, id = who })
					bot.diary:New(bot:Now(), "job " .. job, true)
					bot:Wait(3)
					bot:Try("Friends.Team", { ids = team })
				end)
				return
			end
		end
	end

	-- The light goes there first. Another land is over the border, on the board or on her own feet.
	local function cap(add: any)
		local Caps = bot.h:System("Caps")
		local up = Caps and Caps:Up(bot.player)
		if not up then
			return
		end
		add("under a cap", "cap " .. up.id, up.x, up.z, function()
			bot:Walk(up.x, up.z, 20)
			bot:Need(
				bot:Wait(5, function()
					local now = Caps:Up(bot.player)
					return not now or now.id ~= up.id
				end),
				"caps",
				string.format(
					"she stands under the cap of %s in %s, and it goes on hanging there",
					up.id,
					up.land
				)
			)
			-- The endless row hangs over things she may know: they count as new when they are (a page, a friend, a wonder), not as a cap.
			if not string.find(up.id, "^news ") then
				bot.diary:New(bot:Now(), "cap " .. up.id, true)
			end
			for _, one in bot:Sys("Tasks"):Open(Lands.at(up.x, up.z)) do
				if one.kind == up.id and bot:Far(one.x, one.z) < 120 then
					if one.kind == "pond" and not bot.h:Section(bot.player, "Tasks").ponds[one.id] then
						-- A print in soft ground, and it fills while she is elsewhere.
						bot:Be(1)
						bot:Walk(one.x, one.z, 8)
						bot:Ask("Tasks.Begin", { task = one.id })
						bot:Wait(4)
					else
						bot.hands.solve(one)
					end
					break
				end
			end
		end)
	end

	return function(add: any)
		cap(add)
		eggs(add)
		jobs(add)
	end
end
