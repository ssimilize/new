--[[
	MockAdapters: an in-memory replacement for core/server/Adapters.luau.
	Time is manual, DataStore writes are deep-copied (so non-serializable data is caught),
	and every outward call is recorded so tests can assert on it.
]]

local Storable = require("../../core/server/Storable")

local MockAdapters = {}

local function deepCopy(v)
	if type(v) ~= "table" then
		return v
	end
	local out = {}
	for k, x in v do
		assert(type(k) == "string" or type(k) == "number", "non-serializable key type: " .. type(k))
		assert(type(x) ~= "function", "functions cannot be saved or sent: key " .. tostring(k))
		out[k] = deepCopy(x)
	end
	return out
end
MockAdapters.deepCopy = deepCopy

--[[
	options.network: a table shared by several MockAdapters to act as one Roblox universe
	(tests for cross-server features create it with MockAdapters.network()). It carries the
	club store and MessagingService subscribers.
]]
local jobCounter = 0

function MockAdapters.network()
	return {
		clubs = {},
		subscribers = {},
		clubsDown = false,
		clubWars = {}, -- [week] = { [clubId] = points }
		market = { listings = {}, mail = {} }, -- listings[id] = record (item included)
		prices = {}, -- price history records by item key
		marketDown = false,
		arena = {}, -- Arena records by userId
		arenaIndex = {}, -- [IndexName(season)] = { [userId] = rating }
		arenaDown = false,
		teleports = {}, -- { { userId, placeId, jobId? } } in call order
		designs = {}, -- Workshop design records by id
		designFeed = {}, -- design ids, newest first
		shelf = {}, -- [key] = a record of everybody
		shelfDown = false,
		royalties = {}, -- [userId] = ribbons owed
		reported = {}, -- design ids hidden by reports, oldest first
		designReads = 0, -- Designs.Get calls, to check caching
		designsDown = false,
		designWeekEntries = {}, -- [week] = { designId }
		designWeekResults = {}, -- [week] = { week, theme, winners = { designId }, finalizedAt } | nil
		editions = {}, -- [editionId] = how many are claimed
		editionsDown = false,
		ranches = {}, -- [userId] = the ranch snapshot others visit
		presence = {}, -- [userId] = { placeId, jobId } while they play somewhere in this universe
		ranchesDown = false,
		reminders = { queue = {}, caps = {} }, -- [map][key] = { value, sortKey }
		titan = {}, -- Titan invasion pool records by key
		titanDown = false,
	}
end

function MockAdapters.new(options: { startTime: number?, network: any? }?)
	local opts = options or {}
	local network = opts.network or MockAdapters.network()
	local now = opts.startTime or 1790000000 -- a Thursday in Sept 2026 (UTC)
	local precise = 0

	local a = {}
	a.log = {
		kicks = {},
		events = {},
		states = {},
		streams = {},
		arrived = {},
		folded = {},
		analytics = {},
		published = {},
		ads = {},
	}
	jobCounter += 1
	a.JobId = "test-job-" .. tostring(jobCounter)
	a.PlaceId = 0
	a.IsStudio = false
	a.OfflineMaxSeconds = 7 * 24 * 3600

	a.Clock = {
		Now = function()
			return math.floor(now)
		end,
		Precise = function()
			return precise
		end,
		-- Unfloored unix time; the client harness uses it as workspace:GetServerTimeNow().
		Unix = function()
			return now
		end,
	}
	-- Client harnesses register here to receive events and state as they are sent.
	a.clients = {}
	function a.advance(seconds: number)
		-- Rounded to microseconds so many small frame steps add up exactly (0.1 × 10 = 1).
		now = math.floor((now + seconds) * 1e6 + 0.5) / 1e6
		precise = math.floor((precise + seconds) * 1e6 + 0.5) / 1e6
	end
	function a.setTime(unix: number)
		now = unix
	end
	a.Seed = function()
		return 1234567
	end
	a.Wait = function(_seconds) end
	a.Spawn = function(fn, ...)
		fn(...)
	end
	a._step = nil
	a.OnStep = function(fn)
		a._step = fn
	end
	a._close = nil
	a.BindToClose = function(fn)
		a._close = fn
	end

	-- Players
	a._onAdded, a._onRemoving = nil, nil
	a.friends = {} -- [userId] = { [userId] = true }
	a.groups = {} -- [userId] = { [groupId] = true }
	a.ranks = {} -- [userId] = { [groupId] = rank }
	a.Players = {
		OnAdded = function(fn)
			a._onAdded = fn
		end,
		OnRemoving = function(fn)
			a._onRemoving = fn
		end,
		GetPlayers = function()
			return {}
		end,
		-- adapters.log.arrived[player] = { cframe, gone }: calls gone() yourself to let her fall
		Arrive = function(player, cframe, gone)
			a.log.arrived[player] = { cframe = cframe, gone = gone }
		end,
		Kick = function(player, message)
			player.kicked = message
			table.insert(a.log.kicks, { player = player, message = message })
		end,
		IsFriendsWith = function(player, userId)
			local f = a.friends[player.UserId]
			return f ~= nil and f[userId] == true
		end,
		FriendsOf = function(userId, most)
			local out = {}
			for id in a.friends[userId] or {} do
				table.insert(out, id)
			end
			table.sort(out)
			return table.move(out, 1, math.min(most, #out), 1, {})
		end,
		IsInGroup = function(player, groupId)
			local g = a.groups[player.UserId]
			return g ~= nil and g[groupId] == true
		end,
		RankInGroup = function(player, groupId)
			local r = a.ranks[player.UserId]
			return r and r[groupId] or 0
		end,
		NameOf = function(userId)
			return a.names[userId]
		end,
	}
	a.names = {} -- [userId] = name, for players who are not on the server

	-- Global leaderboards: boards[key][userId] = value. Set a.leaderboardsDown to fail calls.
	a.boards = {}
	a.leaderboardsDown = false
	a.Leaderboards = {
		Submit = function(key, userId, value)
			if a.leaderboardsDown then
				return false
			end
			assert(value == math.floor(value), "leaderboard values must be whole numbers")
			a.boards[key] = a.boards[key] or {}
			a.boards[key][userId] = value
			return true
		end,
		Top = function(key, count)
			if a.leaderboardsDown then
				return nil
			end
			local list = {}
			for userId, value in a.boards[key] or {} do
				table.insert(list, { userId = userId, value = value })
			end
			table.sort(list, function(x, y)
				if x.value ~= y.value then
					return x.value > y.value
				end
				return x.userId < y.userId
			end)
			while #list > count do
				table.remove(list)
			end
			return list
		end,
	}

	-- Transport
	a._onRequest = nil
	a.Transport = {
		OnRequest = function(_, fn)
			a._onRequest = fn
		end,
		Fire = function(_, player, name, payload)
			local list = a.log.events[player]
			if not list then
				list = {}
				a.log.events[player] = list
			end
			table.insert(list, { name = name, payload = deepCopy(payload) })
			local client = a.clients[player]
			if client then
				client("event", name, deepCopy(payload))
			end
		end,
		-- Streams are not logged, only the last packet of each: adapters.log.streams[player][name] = { count, packet }
		Stream = function(_, player, name, packet)
			local of = a.log.streams[player] or {}
			a.log.streams[player] = of
			local row = of[name] or { count = 0 }
			of[name] = row
			row.count += 1
			row.packet = packet
			local client = a.clients[player]
			if client then
				client("stream", name, packet)
			end
		end,
		SendState = function(_, player, message)
			local list = a.log.states[player]
			if not list then
				list = {}
				a.log.states[player] = list
			end
			table.insert(list, deepCopy(message))
			local client = a.clients[player]
			if client then
				client("state", deepCopy(message))
			end
		end,
	}
	-- Replaces the first `count` state messages sent to `player` with one snapshot of `tree`,
	-- so a week-long Advance does not keep every message. TestKernel folds the messages its
	-- client view has applied, passing that view; log.folded[player] = { count, snapshot }.
	function a.foldStates(player, count: number, tree)
		local list = a.log.states[player]
		local folded = a.log.folded[player] or { count = 0 }
		folded.count += count
		folded.snapshot = { kind = "snapshot", tree = tree }
		a.log.folded[player] = folded
		a.log.states[player] = table.move(list, count + 1, #list, 1, {})
	end

	-- DataStore
	a.store = {}
	a.failNextUpdates = 0
	a.DataStore = {
		Update = function(_, key, transform)
			if a.failNextUpdates > 0 then
				a.failNextUpdates -= 1
				return false, "simulated DataStore failure"
			end
			local current = deepCopy(a.store[key])
			local result = transform(current)
			local refused = result ~= nil and Storable.refuses(result) -- as the real one: nothing of it is written
			if refused then
				return false, "104: Cannot store " .. refused
			end
			if result ~= nil then
				a.store[key] = deepCopy(result)
			end
			return true, deepCopy(result)
		end,
	}

	-- Marketplace
	a.ownedPasses = {} -- [userId] = { [gamePassId] = true }
	a.Marketplace = {
		OwnsPass = function(player, id)
			local owned = a.ownedPasses[player.UserId]
			return owned ~= nil and owned[id] == true
		end,
		SetProcessReceipt = function(fn)
			a._processReceipt = fn
		end,
		OnPassPurchased = function(fn)
			a._onPassPurchased = fn
		end,
		PurchaseGranted = "PurchaseGranted",
		NotProcessedYet = "NotProcessedYet",
	}

	a.restrictedPaidRandom = {} -- [userId] = true
	a.Policy = {
		PaidRandomItemsAllowed = function(player)
			return not a.restrictedPaidRandom[player.UserId]
		end,
	}

	a.adResult = true
	a.adAvailable = true
	a.Ads = {
		CheckAvailable = function()
			return a.adAvailable, if a.adAvailable then "Available" else "mock unavailable"
		end,
		ShowRewarded = function(player, placement)
			table.insert(a.log.ads, { player = player, placement = placement })
			return a.adResult
		end,
	}

	a._subscribers = network.subscribers -- shared across servers on the same network
	a.Messaging = {
		Publish = function(topic, data)
			table.insert(a.log.published, { topic = topic, data = deepCopy(data) })
			for _, fn in a._subscribers[topic] or {} do
				fn(deepCopy(data))
			end
		end,
		Subscribe = function(topic, fn)
			a._subscribers[topic] = a._subscribers[topic] or {}
			table.insert(a._subscribers[topic], fn)
		end,
	}

	-- Shared records that belong to nobody. network.shelfDown fails the calls.
	a.Shelf = {
		Get = function(key)
			if network.shelfDown then
				return false, nil
			end
			return true, deepCopy(network.shelf[key])
		end,
		Update = function(key, transform)
			if network.shelfDown then
				return false, nil
			end
			local result = transform(deepCopy(network.shelf[key]))
			if result ~= nil then
				network.shelf[key] = deepCopy(result)
			end
			return true, deepCopy(result)
		end,
	}

	-- Clubs store (shared through options.network). Set network.clubsDown to fail calls.
	a.network = network
	a.Clubs = {
		Get = function(id)
			if network.clubsDown then
				return false, nil
			end
			return true, deepCopy(network.clubs[id])
		end,
		Update = function(id, transform)
			if network.clubsDown then
				return false, nil
			end
			local result = transform(deepCopy(network.clubs[id]))
			if result ~= nil then
				network.clubs[id] = deepCopy(result)
			end
			return true, deepCopy(result)
		end,
		IndexWar = function(week, id, points)
			if network.clubsDown then
				return false
			end
			network.clubWars[week] = network.clubWars[week] or {}
			network.clubWars[week][id] = math.floor(points)
			return true
		end,
		TopWar = function(week, count)
			if network.clubsDown then
				return false, {}
			end
			local rows = {}
			for id, points in network.clubWars[week] or {} do
				table.insert(rows, { id = id, points = points })
			end
			table.sort(rows, function(x, y)
				if x.points ~= y.points then
					return x.points > y.points
				end
				return x.id < y.id
			end)
			while #rows > count do
				table.remove(rows)
			end
			return true, rows
		end,
	}

	-- Arena, shared through options.network; network.arenaDown fails every call.
	-- Ratings live in one index per season (network.arenaIndex[IndexName(season)]), like the
	-- real OrderedDataStores; Near only reads the season it is asked for.
	network.arena = network.arena or {}
	network.arenaIndex = network.arenaIndex or {}
	local function arenaIndexName(season)
		local n = tonumber(season) or 0
		return if n > 0
			then "MonsterRanch2_ArenaRatings_s" .. tostring(n)
			else "MonsterRanch2_ArenaRatings_v1"
	end
	a.Arena = {
		IndexName = arenaIndexName,
		Get = function(userId)
			if network.arenaDown then
				return false, nil
			end
			return true, deepCopy(network.arena[userId])
		end,
		Update = function(userId, transform)
			if network.arenaDown then
				return false, nil
			end
			local result = transform(deepCopy(network.arena[userId]))
			if result ~= nil then
				network.arena[userId] = deepCopy(result)
			end
			return true, deepCopy(result)
		end,
		Index = function(userId, rating, season)
			if network.arenaDown then
				return false
			end
			local name = arenaIndexName(season)
			network.arenaIndex[name] = network.arenaIndex[name] or {}
			network.arenaIndex[name][userId] = math.floor(rating)
			return true
		end,
		Near = function(rating, window, count, season)
			if network.arenaDown then
				return false, {}
			end
			local list = {}
			for userId, value in network.arenaIndex[arenaIndexName(season)] or {} do
				if math.abs(value - rating) <= window then
					table.insert(list, { userId = userId, rating = value })
				end
			end
			table.sort(list, function(x, y)
				return x.userId < y.userId
			end)
			while #list > count do
				table.remove(list)
			end
			return true, list
		end,
	}

	-- Teleports are only recorded, in network.teleports.
	a.Teleport = {
		ToPlace = function(player, placeId)
			table.insert(network.teleports, { userId = player.UserId, placeId = placeId })
			return true, nil
		end,
		ToServer = function(player, placeId, jobId)
			table.insert(network.teleports, { userId = player.UserId, placeId = placeId, jobId = jobId })
			return true, nil
		end,
	}
	-- Workshop designs, shared through options.network; designsDown fails every call.
	a.Designs = {
		Create = function(record)
			if network.designsDown or network.designs[record.id] ~= nil then
				return false
			end
			network.designs[record.id] = deepCopy(record)
			table.insert(network.designFeed, 1, record.id)
			return true
		end,
		Get = function(id)
			if network.designsDown then
				return false, nil
			end
			network.designReads += 1
			return true, deepCopy(network.designs[id])
		end,
		Owe = function(userId, amount)
			if network.designsDown then
				return false
			end
			network.royalties[userId] = (network.royalties[userId] or 0) + amount
			return true
		end,
		Collect = function(userId)
			if network.designsDown then
				return false, 0
			end
			local owed = network.royalties[userId] or 0
			network.royalties[userId] = nil
			return true, owed
		end,
		Flag = function(id)
			if network.designsDown then
				return false
			end
			if not table.find(network.reported, id) then
				table.insert(network.reported, id)
			end
			return true
		end,
		Unflag = function(id)
			if network.designsDown then
				return false
			end
			local at = table.find(network.reported, id)
			if at then
				table.remove(network.reported, at)
			end
			return true
		end,
		Flagged = function(count)
			if network.designsDown then
				return false, {}
			end
			local ids = {}
			for i = 1, math.min(count, #network.reported) do
				ids[i] = network.reported[i]
			end
			return true, ids
		end,
		Update = function(id, transform)
			if network.designsDown then
				return false, nil
			end
			local result = transform(deepCopy(network.designs[id]))
			if result ~= nil then
				network.designs[id] = deepCopy(result)
			end
			return true, deepCopy(result)
		end,
		Index = function(_id, _likes)
			return not network.designsDown
		end,
		Top = function(count)
			if network.designsDown then
				return false, {}
			end
			local list = {}
			for id, record in network.designs do
				table.insert(list, { id = id, likes = record.likes or 0 })
			end
			table.sort(list, function(x, y)
				if x.likes ~= y.likes then
					return x.likes > y.likes
				end
				return x.id < y.id
			end)
			local ids = {}
			for i = 1, math.min(count, #list) do
				ids[i] = list[i].id
			end
			return true, ids
		end,
		Recent = function(count)
			if network.designsDown then
				return false, {}
			end
			local ids = {}
			for i = 1, math.min(count, #network.designFeed) do
				ids[i] = network.designFeed[i]
			end
			return true, ids
		end,
		-- Design Week, shared through options.network.
		EnterWeek = function(week, id)
			if network.designsDown then
				return false
			end
			local list = network.designWeekEntries[week]
			if not list then
				list = {}
				network.designWeekEntries[week] = list
			end
			if not table.find(list, id) then
				table.insert(list, id)
			end
			return true
		end,
		WeekEntries = function(week)
			if network.designsDown then
				return false, {}
			end
			return true, deepCopy(network.designWeekEntries[week] or {})
		end,
		Rollover = function(week, transform)
			if network.designsDown then
				return false, nil
			end
			local result = transform(deepCopy(network.designWeekResults[week]))
			if result ~= nil then
				network.designWeekResults[week] = deepCopy(result)
			end
			return true, deepCopy(result)
		end,
		Results = function(week)
			if network.designsDown then
				return false, nil
			end
			return true, deepCopy(network.designWeekResults[week])
		end,
	}

	-- Market and price history (shared through options.network). Set network.marketDown to
	-- fail every call. Browse returns open listings only, like the MemoryStore index.
	local market = network.market
	local function marketUp()
		return not network.marketDown
	end
	a.Market = {
		Create = function(listing)
			if not marketUp() or market.listings[listing.id] ~= nil then
				return false
			end
			market.listings[listing.id] = deepCopy(listing)
			return true
		end,
		Get = function(id)
			if not marketUp() then
				return false, nil
			end
			return true, deepCopy(market.listings[id])
		end,
		Update = function(id, transform)
			if not marketUp() then
				return false, nil
			end
			local result = transform(deepCopy(market.listings[id]))
			if result ~= nil then
				market.listings[id] = deepCopy(result)
			end
			return true, deepCopy(result)
		end,
		Browse = function(query)
			if not marketUp() then
				return false, nil
			end
			local scope = query.scope or "all"
			local list = {}
			for _, l in market.listings do
				local inScope = if scope == "all" then not l.club else l.club == scope
				if
					l.state == "open"
					and inScope
					and (query.kind == nil or l.kind == query.kind)
					and (query.key == nil or l.key == query.key)
				then
					local copy = deepCopy(l)
					copy.item = nil
					table.insert(list, copy)
				end
			end
			table.sort(list, function(x, y)
				if x.price ~= y.price then
					return if query.sort == "-price" then x.price > y.price else x.price < y.price
				end
				return x.id < y.id
			end)
			return true, list
		end,
		-- Two-phase, deduplicated mailbox (see Adapters.luau): mail[userId] = { entries, acked }.
		MailAdd = function(userId, entry)
			if not marketUp() then
				return false
			end
			local box = market.mail[userId] or { entries = {}, acked = {} }
			market.mail[userId] = box
			if entry.id ~= nil then
				if table.find(box.acked, entry.id) then
					return true
				end
				for _, e in box.entries do
					if e.id == entry.id then
						return true
					end
				end
			end
			table.insert(box.entries, deepCopy(entry))
			return true
		end,
		MailPeek = function(userId)
			if not marketUp() then
				return false, nil
			end
			local box = market.mail[userId]
			return true, deepCopy(if box then box.entries else {})
		end,
		MailAck = function(userId, ids)
			if not marketUp() then
				return false
			end
			local box = market.mail[userId]
			if not box then
				return true
			end
			local drop = {}
			for _, id in ids do
				drop[id] = true
			end
			local kept = {}
			for _, e in box.entries do
				if e.id ~= nil and drop[e.id] then
					table.insert(box.acked, e.id)
				else
					table.insert(kept, e)
				end
			end
			box.entries = kept
			while #box.acked > 200 do
				table.remove(box.acked, 1)
			end
			return true
		end,
	}
	a.PriceHistory = {
		Get = function(key)
			if not marketUp() then
				return false, nil
			end
			return true, deepCopy(network.prices[key])
		end,
		Update = function(key, transform)
			if not marketUp() then
				return false, nil
			end
			local result = transform(deepCopy(network.prices[key]))
			if result ~= nil then
				network.prices[key] = deepCopy(result)
			end
			return true, deepCopy(result)
		end,
	}

	a.Text = {
		Filter = function(text, _userId)
			if string.find(string.lower(text), "badword") then
				return string.rep("#", #text)
			end
			return text
		end,
	}

	a.Analytics = {
		Custom = function(player, name, value, fields)
			table.insert(
				a.log.analytics,
				{ kind = "custom", player = player, name = name, value = value, fields = fields }
			)
		end,
		Economy = function(player, isSource, currency, amount, balance, transactionType, sku)
			table.insert(a.log.analytics, {
				kind = "economy",
				player = player,
				isSource = isSource,
				currency = currency,
				amount = amount,
				balance = balance,
				transactionType = transactionType,
				sku = sku,
			})
		end,
		Onboarding = function(player, step, stepName)
			table.insert(
				a.log.analytics,
				{ kind = "onboarding", player = player, step = step, name = stepName }
			)
		end,
	}

	-- Titan invasions, shared through options.network; network.titanDown fails calls.
	a.Titan = {
		Get = function(key)
			if network.titanDown then
				return false, nil
			end
			return true, deepCopy(network.titan[key])
		end,
		Update = function(key, transform)
			if network.titanDown then
				return false, nil
			end
			local result = transform(deepCopy(network.titan[key]))
			if result ~= nil then
				network.titan[key] = deepCopy(result)
			end
			return true, deepCopy(result)
		end,
		Remove = function(key)
			if network.titanDown then
				return false
			end
			network.titan[key] = nil
			return true
		end,
	}

	-- Badges: a.badges[userId][badgeId] = true. Set a.badgesDown to fail the call.
	a.badges = {}
	a.badgesDown = false
	a.Badges = {
		Award = function(userId, badgeId)
			if a.badgesDown then
				return false
			end
			a.badges[userId] = a.badges[userId] or {}
			a.badges[userId][badgeId] = true
			return true
		end,
	}

	-- Limited editions, shared through options.network; network.editionsDown fails every call.
	a.Editions = {
		Claim = function(editionId, size)
			if network.editionsDown then
				return false, nil
			end
			local count = network.editions[editionId] or 0
			if count >= size then
				return true, nil
			end
			network.editions[editionId] = count + 1
			return true, count + 1
		end,
	}

	-- Ranch snapshots and where a friend plays, shared through options.network.
	a.Ranches = {
		Save = function(userId, snap)
			if network.ranchesDown then
				return false
			end
			network.ranches[userId] = deepCopy(snap)
			return true
		end,
		Load = function(userId)
			if network.ranchesDown then
				return false, nil
			end
			return true, deepCopy(network.ranches[userId])
		end,
		Locate = function(userId)
			if network.ranchesDown then
				return false, nil
			end
			return true, deepCopy(network.presence[userId])
		end,
	}

	-- Offline reminders (core/server/RemindersAdapter), the maps shared through options.network. Posts
	-- are recorded in log.posts and answer a.postResult; a.country is every player's country.
	a.remindersAvailable = true
	a.postResult = { true, 200 }
	a.country = nil
	a.log.posts = {}
	a.Reminders = {
		Available = function()
			return a.remindersAvailable
		end,
		Put = function(map, key, value, sortKey, _ttl)
			network.reminders[map][key] = { value = deepCopy(value), sortKey = sortKey }
			return true
		end,
		Remove = function(map, key)
			network.reminders[map][key] = nil
			return true
		end,
		Update = function(map, key, transform, _ttl)
			local current = network.reminders[map][key]
			local new = transform(if current then deepCopy(current.value) else nil)
			if new == nil then
				return true, nil
			end
			network.reminders[map][key] =
				{ value = deepCopy(new), sortKey = if current then current.sortKey else nil }
			return true, deepCopy(new)
		end,
		Due = function(map, upTo, limit)
			local rows = {}
			for key, entry in network.reminders[map] do
				if entry.sortKey and entry.sortKey < upTo then
					table.insert(rows, { key = key, value = deepCopy(entry.value), sortKey = entry.sortKey })
				end
			end
			table.sort(rows, function(x, y)
				return x.sortKey < y.sortKey
			end)
			while #rows > limit do
				table.remove(rows)
			end
			return true, rows
		end,
		Post = function(url, body, secret)
			table.insert(a.log.posts, { url = url, body = deepCopy(body), secret = secret })
			return table.unpack(a.postResult)
		end,
		Country = function(_player)
			return a.country
		end,
		UniverseId = function()
			return 4242
		end,
		JobId = function()
			return a.JobId
		end,
	}

	a.CreateMeshPart = function(_uri)
		return nil -- as when a mesh does not load; the client harness has real (mock) instances
	end
	a.Workspace = nil
	return a
end

return MockAdapters
