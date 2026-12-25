--[[
	Care, server: which giant needs what today, who is there with what body, and the thanks. What happens in one of the three stands in
	shared/Breakfast, Bath, Thorn; this file knows none of them by name.

	Save      paid = { [key of the giant] = the sun of which it was paid to the end }, part = { [key] = { sun, stars } } paid on the way out, count = { [kind] = how often she has helped }
	Global    [land] = { key, kind, sun, stage = "asks" | "play" | "shines", at, play }      shines: until the next sunrise

	API
	  Care:Now(land) -> that row | nil
	  Care:Need(land, key, kind)          scenes and specs: this one, this need, now

	Lights    from her first deed in the ring on (or Hand) everybody has the same; leaving the ring or the end of it gives her own back (Big:Play).
	          Whoever only walks through keeps her size (row 19 of bugs_new_plays), and she stays as large as she has chosen
	Pay       STARS a minute of doing something, in full once a care day for each giant, then a tenth and no treats. Whoever has to go is paid on the way out.
	Flight    fact.take seconds, fact.x, fact.z: that player is held (Mount:Take) and put down there afterwards
	Cheat     nobody says what she has done: where somebody is and how large says the server itself.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Firsts = require(ReplicatedStorage.Content.Firsts)
local Foods = require(ReplicatedStorage.Content.Foods)
local Lands = require(ReplicatedStorage.Content.Lands)
local Opening = require(ReplicatedStorage.Content.Opening)
local HillRows = require(ReplicatedStorage.Systems.Hills.Config)
local Shared = ReplicatedStorage.Systems.Care
local Config = require(Shared.Config)
local Kinds = require(Shared.Kinds)
local Need = require(Shared.Need)
local Site = require(Shared.Site)

local Care = {
	Name = "Care",
	Dependencies = { "Bag", "Big", "Hills", "Land", "Mount" },
	OptionalDependencies = { "Friends" },
	Profile = {
		Version = 1,
		Default = function()
			return { paid = {}, part = {}, count = {} }
		end,
	},
}

local STEP = 0.1
local TOUCH = { pick = true, creep = true } -- a first hand on it that is no deed yet
local KEEP = 40 -- seconds: somebody is busy with it, so it does not go for a walk

local ctx, Bag, Big, Friends, Hills, Land, Mount
local cares: { [string]: any } = {} -- [land] = { see = what everybody has, site, deeds, secs, hands, paid, empty }
local rings: { [any]: string } = {} -- who has equal lights, and in which land
local before: { [any]: any } = {} -- where and how large everybody was a step ago
local flying: { [any]: any } = {} -- [player] = { at, x, z }: hanging on something until then, and where she comes down
local last = 0

function Care:Now(land: string): any
	return ctx:Global()[land] or nil
end

local function tell(land: string)
	ctx:Global()[land] = if cares[land] then cares[land].see else false
	ctx:DirtyGlobal(land)
end

local function start(land: string, key: string, kind: string, sun: number): any
	local site = Site.of(key)
	local care = {
		see = {
			key = key,
			kind = kind,
			sun = sun,
			stage = "asks",
			at = ctx:Exact(),
			play = Kinds[kind].new(ctx.Rng, site),
		},
		site = site,
		deeds = {},
		secs = {},
		hands = {},
		joined = {}, -- [user] = she has laid a hand on it since she came
		paid = {},
		empty = 0,
	}
	cares[land] = care
	tell(land)
	return care
end

local function taken(now: number): { [string]: boolean }
	local not_, awake, coming = {}, Hills:Awake(), Hills:Next()
	if awake then
		not_[awake.key] = true
	end
	if coming then
		for _, row in HillRows.Rows do
			if row.land == coming.land and row.n == coming.hill and coming.at - now < 2 * Lands.DAY then
				not_[row.key] = true
			end
		end
	end
	return not_
end

local function near(site: any, reach: number): boolean
	return #Mount:Within(site.x, site.z, reach) > 0
end

local function fire(care: any, name: string, what: any)
	for _, player in Mount:Within(care.site.x, care.site.z, Config.FAR) do
		ctx.Net:Fire(player, name, what)
	end
end

-- What she had already on the way out is taken off, so whoever loses the line and comes back gets the rest and the treats.
local function thank(land: string, care: any, player: any, done: boolean)
	local user = player.UserId
	local had = care.paid[user]
	if (care.deeds[user] or 0) < 1 or (had and had.done) then
		return
	end
	local save, see = ctx:Section(player), care.see
	had = had or { stars = 0, full = save.paid[see.key] ~= see.sun }
	care.paid[user] = had -- by user: whoever goes out and comes back is not thanked twice
	local part = save.part[see.key]
	local today = if part and part.sun == see.sun then part.stars else 0
	local stars =
		math.clamp(Config.STARS * (care.secs[user] or 0) / 60, if done then Config.LEAST else 0, Config.MOST)
	stars = math.floor(stars * (if had.full then 1 else Config.AGAIN) / 10 + 0.5) * 10 - had.stars
	if had.full then
		stars = math.min(stars, Config.MOST - today) -- the same giant on two servers is still one giant
	end
	stars = math.max(stars, 0)
	if not done and stars == 0 then
		return
	end
	had.stars += stars
	had.done = done
	if had.full then
		save.part[see.key] = { sun = see.sun, stars = today + stars }
	end
	stars = if stars > 0 then Bag:Add(player, "star", "all", stars, "care") else 0
	local treats, thing = 0, nil
	if done then
		if had.full then
			save.paid[see.key] = see.sun
			local many = 0
			for _ in care.deeds do
				many += 1
			end
			local foods = {}
			for _, food in Foods.List do
				if food.world == land then
					table.insert(foods, food.id)
				end
			end
			thing = foods[see.sun % #foods + 1]
			treats = Bag:Add(player, "treat", thing, math.max(1, Config.TREATS // many), "care")
		end
		save.count[see.kind] = (save.count[see.kind] or 0) + 1
		ctx.Bus:Publish("Done", player, { land = land, key = see.key, kind = see.kind })
	end
	for _, field in { "paid", "part", "count" } do
		ctx:Dirty(player, field)
	end
	ctx.Net:Fire(
		player,
		"Thanks",
		{ land = land, kind = see.kind, stars = stars, treats = treats, thing = thing }
	)
	ctx:RequestSave(player)
end

local function thankAll(land: string, care: any, done: boolean)
	for _, player in ctx:Players() do
		thank(land, care, player, done)
	end
end

function Care:Need(land: string, key: string, kind: string): any
	if cares[land] then
		thankAll(land, cares[land], false)
	end
	return start(land, key, kind, Firsts.sun(ctx:Exact())).see
end

-- Sunrise, a gong for the one that was chosen, or nobody left to finish what was begun.
local function choose(land: string, now: number, not_: { [string]: boolean })
	local care, sun = cares[land], Firsts.sun(now)
	local old = nil
	if care then
		local see = care.see
		local busy = near(care.site, Config.NEAR)
		if see.stage == "play" then
			local awake = Hills:Awake()
			if awake and awake.key == see.key then
				thankAll(land, care, false) -- it gets up in the middle of it: what was done is paid
				fire(care, "Fact", { land = land, what = "woke" })
				old = see.kind
			elseif care.empty > Config.REST then
				thankAll(land, care, false)
				old = see.kind
			else
				return
			end
		elseif (care.shines or see.sun) == sun and (see.stage == "shines" or not not_[see.key] or busy) then
			return
		end
		cares[land] = nil
	end
	local key = Need.pick(land, sun, not_)
	if key then
		start(land, key, old or Need.kind(land, sun), sun)
	elseif care then
		tell(land)
	end
end

local function leave(player: any)
	if rings[player] and not Mount:Busy(player) then -- in somebody else's ring by now: his lights are not mine to take
		rings[player] = nil
		if not Big:Givers(player) then
			Big:Play(player, nil, "stay") -- she only walked by: nobody changes her size but she
		end
	end
end

-- Who is there, as the steps want it: in the frame of the pan and in the frame of the giant.
local function gather(land: string, care: any): { any }
	local list, kind, site = {}, Kinds[care.see.kind], care.site
	for _, player in Mount:Within(site.x, site.z, Config.FAR) do
		local at, key = Mount:Where(player), Mount:Lead(player)
		if at and key then
			local x, z = Site.into(site, at.x, at.z)
			local hx, hz = Site.hill(site, at.x, at.z)
			local joined = care.joined[player.UserId]
			local out = if joined then Config.OUT else 0
			local inside = kind.inside(site, x, z, hx, hz, out)
			if not inside then
				care.joined[player.UserId] = nil
				if rings[player] == land then
					leave(player)
				end
			elseif joined and Big:Givers(player) and not Mount:Busy(player) then -- in no round: not somebody else's, and ours may have ended in a fight
				rings[player] = land
				Big:Play(player, Config.LIGHTS, "care")
			end
			if inside and not Mount:Busy(player) then
				local size = Big:Size(key)
				local was = before[player]
				local pals = {}
				for _, pal in if Friends then Friends:Out(player) else {} do
					local px, pz = Site.into(site, pal.x, pal.z)
					local phx, phz = Site.hill(site, pal.x, pal.z)
					table.insert(pals, { key = pal.key, x = px, z = pz, hx = phx, hz = phz, size = pal.size })
				end
				table.insert(list, {
					user = player.UserId,
					x = x,
					z = z,
					hx = hx,
					hz = hz,
					y = at.y,
					up = at.y - Land:Height(at.x, at.z),
					swims = Land:Water(at.x, at.z) > Land:Height(at.x, at.z) + 0.5,
					size = size,
					was = if was then was.size else size,
					moved = if was then math.sqrt((at.x - was.x) ^ 2 + (at.z - was.z) ^ 2) else 0,
					pals = pals,
				})
				before[player] = { x = at.x, z = at.z, size = size }
			end
		end
	end
	return list
end

local function play(land: string, care: any, now: number, dt: number)
	local see = care.see
	local kind = Kinds[see.kind]
	if see.stage == "shines" then
		return
	end
	local people = gather(land, care)
	care.empty = if #people > 0 then 0 else care.empty + dt
	if #people > 0 and see.stage == "play" and now > (care.kept or 0) then
		care.kept = now + KEEP / 2
		Hills:Keep(see.key, now + KEEP)
	end
	local hands = 0
	for _, p in people do
		if now - (care.hands[p.user] or -99) < Config.HANDS then
			hands += 1
			care.secs[p.user] = (care.secs[p.user] or 0) + dt
		end
	end
	hands = math.max(hands, 1)
	see.play.news = if hands ~= see.play.hands then true else nil -- the phones reckon with it: how many berries, how many spots
	see.play.hands = hands
	if #people == 0 and see.stage == "asks" then
		return
	end
	for _, fact in kind.step(see.play, now, dt, people, ctx.Rng, care.site) do
		local who = if fact.help == true then fact.user else fact.help
		if who then
			care.deeds[who] = (care.deeds[who] or 0) + 1
			care.hands[who] = now
			if see.stage == "asks" then
				see.stage, see.at, see.play.news = "play", now, true
				ctx.Bus:Publish("Began", nil, { land = land, key = see.key, kind = see.kind })
			end
		end
		if who or TOUCH[fact.what] then
			care.joined[who or fact.user] = true
		end
		if fact.take then
			for _, player in ctx:Players() do
				if player.UserId == fact.user and Mount:Take(player, "care") then
					flying[player] = { at = now + fact.take, x = fact.x, z = fact.z }
				end
			end
		end
		fact.help, fact.land = nil, land
		fire(care, "Fact", fact)
		if fact.what == "done" then
			see.stage, see.at, see.play.news = "shines", now, true
			thankAll(land, care, true) -- of the sun it was begun under
			care.shines = Firsts.sun(now) -- the sun may have risen meanwhile: this one shines until the next
			for player, where in table.clone(rings) do
				if where == land then
					leave(player)
				end
			end
		end
	end
	if see.play.news then
		see.play.news = nil
		tell(land)
	end
end

local function step()
	local now = ctx:Exact()
	local dt = math.clamp(now - last, 0, 1)
	last = now
	if not Opening.open("care", now) then
		return
	end
	for player, way in flying do
		if now >= way.at then
			flying[player] = nil
			if Mount:Where(player) then
				Mount:Put(player, way.x, Land:Height(way.x, way.z), way.z, "care")
			end
			Mount:Give(player, "care")
		end
	end
	local not_ = taken(now)
	for _, row in Lands.List do
		if Lands.open(row.id) then
			choose(row.id, now, not_)
			if cares[row.id] then
				play(row.id, cares[row.id], now, dt)
			end
		end
	end
	for player, land in table.clone(rings) do -- far away at once: fetched by a friend, or gone home
		local care, at = cares[land], Mount:Where(player)
		local far = care and at and (at.x - care.site.x) ^ 2 + (at.z - care.site.z) ^ 2 > Config.FAR ^ 2
		if not care or care.see.stage == "shines" or not at or far then
			leave(player)
		elseif Big:Givers(player) then
			rings[player] = nil -- whoever fetched her has ended the round: the next one is not ours
		end
	end
end

-- E at the giant: she wants to help, so she gets the lights before there is anything a kitten could do.
local function hand(player: any): any
	local at = Mount:Where(player)
	for _, care in if at then cares else {} do
		local site, see = care.site, care.see
		local x, z = Site.into(site, at.x, at.z)
		local hx, hz = Site.hill(site, at.x, at.z)
		if see.stage ~= "shines" and Kinds[see.kind].inside(site, x, z, hx, hz, Config.OUT) then
			care.joined[player.UserId] = true
			return { on = true }
		end
	end
	return { on = false }
end

function Care.Init(context)
	ctx = context
	Bag, Big, Friends = ctx:GetSystem("Bag"), ctx:GetSystem("Big"), ctx:GetSystem("Friends")
	Hills, Land, Mount = ctx:GetSystem("Hills"), ctx:GetSystem("Land"), ctx:GetSystem("Mount")
	cares, rings, before, flying, last = {}, {}, {}, {}, 0
	for _, row in Lands.List do
		ctx:Global()[row.id] = false
	end
	Site.tops(Land, function(land)
		return cares[land] and cares[land].see
	end, function()
		return ctx:Exact()
	end)
	ctx.Net:Handle("Hand", hand)
	ctx:Every(STEP, step)
end

function Care.PlayerRemoving(player)
	for land, care in cares do
		thank(land, care, player, false)
		care.joined[player.UserId] = nil
	end
	rings[player], before[player], flying[player] = nil, nil, nil
end

return Care
