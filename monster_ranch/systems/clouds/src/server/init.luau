--[[
	Clouds, server: three over every open land. It decides who may touch one, what it drinks, and when it rains.

	Save      made = { [coat] = count }      thanks = how many won a friend in her weathers
	          paid = { [land] = day }        60 stars once a game day and land
	          used = { [coat] = true }       the laws of the weathers that were good for something she did
	Global    clouds = { [id] = row }        see shared/Sky; one row is sent when somebody touches it, nothing in between
	          glass = { [u<userId>] = { x, y, z, r, size, till, user } }      the body she has just left, under a prism sky
	          rain = { [land] = { coat, at, till, x, z, by = { userId } } }      made weather, for the front that runs over the land
	Hears     Big.Sized: who is no hill any more lets go at once
	A held cloud is looked at every half second: what does it drink here, is she still a hill?
	API
	  Clouds:Rain(land, coat, by?, seconds?, at?) -> boolean, why?     the one door to a made weather. by = { player }, at = { x, z }
	  Clouds:Busy(land) -> unix | nil                                  until when it takes no other one
	  Clouds:Made(player) -> { [coat] = count }
	  Clouds:Thank(maker, player) -> boolean                           somebody has won one in a weather that has a maker
	  Clouds:Maker(land) -> player | nil                               whose weather it is just now
	  Clouds:Use(player, coat)                                         the law of this weather was good for something she did: whoever
	                                                                   makes the law says it, every time; the first one is told (Used)
	  Clouds:Held(player) -> id | nil
	  Clouds:Glass(x, z, reach) -> { { key, x, y, z, r, size, till, user, player } }      bodies of glass that stand there now: whatever weighs or
	                                                                   counts who is there counts them too, and says Clouds:Use(player, "prism")
	  Clouds:Ear(land, on?) -> id | nil                                somebody is asleep in one of them (WAYS 30): it gets two ears, for everybody.
	                                                                   One a land; that it has one already, or none is free, does no harm. false: off
	  Clouds:Eared(land) -> { id, x, y, z, coat, full, pushed, waits, by } | nil      by = player | nil: who holds it

	The cloud with two ears is wrung out like every other one; whoever was in it sits in the puddle then (Soaked). Batted, it goes forty
	studs on and says so (Pushed); the third time it lies down on a hilltop and waits. Who it is and when the next one comes is not known here.

	A weather is a law (design/wild/NUMBERS.md 21.2). Here are three: the comet (who is in the land has two lights more, Big:Shine), the
	rainbow (every water is a bath in another stuff, Mount:Dip) and the prism (the body she has left stays for ten seconds and counts; Laws).
	Thunder and ember are in powers, the others where they work.

	The laziest cheats: touching one from afar or as a kitten (Mount and Big say what she is), wringing one that is not full (its row
	says it), standing in the light without standing still (measured here).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Skies = require(ReplicatedStorage.Content.Skies)
local Config = require(ReplicatedStorage.Systems.Clouds.Config)
local Sky = require(ReplicatedStorage.Systems.Clouds.Sky)
local Laws = require(script.Laws)
local Lie = require(ReplicatedStorage.Systems.Hills.Lie)

type Any = any

local Clouds = {
	Name = "Clouds",
	Dependencies = { "Big", "Mount", "Land", "Bag" },
	OptionalDependencies = { "Hills", "Folk" },
	Profile = {
		Version = 1,
		Default = function()
			return { made = {}, thanks = 0, paid = {}, used = {} }
		end,
	},
}

local ctx: Any, Big: Any, Mount: Any, Land: Any, Bag: Any
local held: { [Any]: string } = {} -- [player] = id
local stood: { [Any]: Any } = {} -- [player] = where she was at the last look
local meets: { Any } = {} -- { at, id, other, dx, dz }: two that will touch
local touched: { [string]: number } = {} -- [id] = the last bat
local rests: { [string]: number } = {} -- [land] = until when it takes no other weather
local lit: { [Any]: boolean } = {} -- [player] = the sky has two lights in her hand
local laws: Any -- rainbow and prism
local makers: { [string]: Any } = {} -- [land] = { player, till, thanks }

local function rows(): { [string]: Any }
	return ctx:Global().clouds
end

local function dirty(id: string)
	ctx:DirtyGlobal("clouds", id)
end

-- She sits on a monster as big as a hill and nobody else has her.
local function giant(player: Any): boolean
	local lead = Mount:Lead(player)
	return lead ~= nil
		and Big:Size(lead) == 3
		and not Mount:Busy(player)
		and not (Mount.Behind and Mount:Behind(player))
end

local function head(player: Any): (number?, number, Any)
	local at = Mount:Where(player)
	if not at then
		return nil, 0, nil
	end
	local r = at.r or 0
	return at.x - math.sin(r) * Config.HEAD, at.z - math.cos(r) * Config.HEAD, at
end

local function spot(id: string, now: number): (number, number)
	local row = rows()[id]
	if row.by then
		local player = ctx:PlayerByUserId(row.by[1])
		local x, z = nil, 0
		if player then
			x, z = head(player)
		end
		if x then
			return x, z
		end
	end
	local x, _, z = Sky.at(row, now)
	return x, z
end

local function reaches(player: Any, id: string, now: number): boolean
	local hx, hz = head(player)
	if not hx or not giant(player) then
		return false
	end
	local x, z = spot(id, now)
	local far = Config.REACH + Config.SLACK
	return (hx - x) ^ 2 + (hz - z) ^ 2 <= far * far
end

-- What it has drunk so far is written down, and it drinks no more.
local function settle(row: Any, now: number)
	row.full = Sky.full(row, now)
	row.since = false
end

local function send(id: string, x: number, z: number, now: number, path: Any, hop: number, low: number?)
	local row = rows()[id]
	row.x, row.z, row.at, row.path, row.hop, row.low = x, z, now, path, hop, low or false
	dirty(id)
end

-- Out of her paws. Whoever holds it with her keeps it.
local function let(player: Any, now: number)
	local id = held[player]
	held[player], stood[player] = nil, nil
	local row = id and rows()[id]
	if not row or not row.by then
		return
	end
	local x, z = spot(id, now)
	local index = table.find(row.by, player.UserId)
	if index then
		table.remove(row.by, index)
	end
	if #row.by == 0 then
		settle(row, now)
		row.by = false
		local land = Lands.ById[row.land]
		local half = Lands.SIDE / 2 - Config.RIM
		x = math.clamp(x, land.x - half, land.x + half)
		z = math.clamp(z, land.z - half, land.z + half)
		send(id, x, z, now, false, 0)
	else
		dirty(id)
	end
end

local function id(player: Any, args: Any): string
	if not rows()[args.id] then
		ctx:Fail("It has drifted away.")
	elseif not giant(player) then
		ctx:Fail("Only a hill reaches the clouds.")
	elseif not reaches(player, args.id, ctx:Exact()) then
		ctx:Fail("It is too far away.")
	end
	return args.id
end

-- The highest place of the land that is not far from here: there the one with the ears lies down.
local function top(land: string, x: number, z: number): (number, number, number)
	local row, half = Lands.ById[land], Lands.SIDE / 2 - Config.EARS.rim
	local best, bx, bz, by = -math.huge, x, z, 0
	for gx = row.x - half, row.x + half, Config.EARS.grid do
		for gz = row.z - half, row.z + half, Config.EARS.grid do
			local y = Land:Floor(gx, gz)
			local worth = y - math.sqrt((gx - x) ^ 2 + (gz - z) ^ 2) * 0.06
			if worth > best then
				best, bx, bz, by = worth, gx, gz, y
			end
		end
	end
	return bx, bz, by
end

-- Pushed instead of caught: it giggles and drifts on. The third time it waits.
local function push(player: Any, which: string, args: Any, now: number): Any
	local row = rows()[which]
	local x, _, z = Sky.at(row, now)
	row.ears = math.min(row.ears + 1, Config.EARS.pushes)
	local waits = row.ears == Config.EARS.pushes
	local ex, ez
	if waits then
		local y
		ex, ez, y = top(row.land, x, z)
		send(which, x, z, now, { { ex, ez } }, 0, y + Config.EARS.high)
	else
		local path = Sky.push(row.land, x, z, args.x, args.z, Config.EARS.push)
		ex, ez = path[#path][1], path[#path][2]
		send(which, x, z, now, path, 0)
	end
	ctx.Bus:Publish(
		"Pushed",
		player,
		{ land = row.land, id = which, n = row.ears, waits = waits, x = ex, z = ez }
	)
	return { taps = 0, other = false, ears = row.ears }
end

local function bat(player: Any, args: Any): Any
	local which, now = id(player, args), ctx:Exact()
	local row = rows()[which]
	if row.by then
		ctx:Fail("Somebody holds it.")
	elseif now - (touched[which] or 0) < Config.BAT then
		ctx:Fail("Not now.")
	end
	touched[which] = now
	for index = #meets, 1, -1 do -- it goes somewhere else now
		if meets[index].id == which or meets[index].other == which then
			table.remove(meets, index)
		end
	end
	if row.ears then
		return push(player, which, args, now)
	end
	local others = {}
	for other, one in rows() do
		if other ~= which and one.land == row.land and not one.by and Sky.rests(one, now) then
			local x, _, z = Sky.at(one, now)
			others[other] = { x, z }
		end
	end
	local x, _, z = Sky.at(row, now)
	local taps = if Sky.rests(row, now - Config.GRACE) then 1 else (row.hop or 0) + 1
	local path, other, after = Sky.bat(row, now, args.x, args.z, others)
	send(which, x, z, now, path, taps)
	if other then
		table.insert(meets, { at = now + after, id = which, other = other, dx = args.x, dz = args.z })
	end
	if taps >= Config.TAPS and row.full <= 0 then
		for _, sky in Skies.List do
			if sky.how == "taps" and Sky.hours(sky, Land:Hour()) then
				row.coat, row.full = sky.coat, 1
				dirty(which)
				break
			end
		end
	end
	return { taps = taps, other = other or false }
end

local function meet(now: number)
	for index = #meets, 1, -1 do
		local one = meets[index]
		if now >= one.at then
			table.remove(meets, index)
			local a, b = rows()[one.id], rows()[one.other]
			if a and b and not a.by and not b.by then
				local ax, _, az = Sky.at(a, now)
				local bx, _, bz = Sky.at(b, now)
				if (ax - bx) ^ 2 + (az - bz) ^ 2 < (Config.TOUCH * 1.8) ^ 2 then
					local coat = Sky.clash(a, b)
					if coat then
						if b.full >= 1 then -- both weathers go into the one
							b.coat, b.full = false, 0
						end
						a.coat, a.full = coat, 1
						dirty(one.id)
					end
					if not b.low then
						local far = if b.ears then Config.EARS.push else Config.PUSH
						local path = Sky.push(b.land, bx, bz, bx - ax + one.dx, bz - az + one.dz, far)
						send(one.other, bx, bz, now, path, 0)
					end
				end
			end
		end
	end
end

-- What is around her, for Sky.source.
local function facts(player: Any, now: number): Any
	local x, z, at = head(player)
	local was = stood[player]
	stood[player] = at and { x = at.x, z = at.z } or nil
	if not x then
		return { hour = Land:Hour() }
	end
	local still = was ~= nil and (was.x - at.x) ^ 2 + (was.z - at.z) ^ 2 <= Config.STILL ^ 2
	local land = Lands.at(at.x, at.z)
	local middle, field = Lands.ById[land], Skies.BLOOMS[land]
	local Hills, Folk = ctx:GetSystem("Hills"), ctx:GetSystem("Folk")
	local camp = Folk and Folk.Camp and Folk:Camp(land)
	return {
		hour = Land:Hour(),
		still = still,
		water = Land:Water(at.x, at.z) - Land:Floor(at.x, at.z) >= Config.DEEP,
		hill = Hills ~= nil and Lie.top(Hills:Awake(), now, at.x, at.z) ~= nil,
		smoke = camp ~= nil and camp ~= false and (camp.x - x) ^ 2 + (camp.z - z) ^ 2 < 60 ^ 2,
		bloom = field ~= nil
			and (middle.x + field.x - at.x) ^ 2 + (middle.z + field.z - at.z) ^ 2 < field.r * field.r,
	}
end

local function drink(which: string, now: number)
	local row = rows()[which]
	local player = ctx:PlayerByUserId(row.by[1])
	if not player then
		return
	end
	local around = facts(player, now)
	if row.full >= 1 then
		return
	end
	local sky = Sky.source(around)
	local coat = sky and sky.coat or nil
	if row.since and (coat ~= row.coat or Sky.full(row, now) >= 1) then
		settle(row, now)
		dirty(which)
	end
	if coat and not row.since and row.full < 1 then
		if row.coat ~= coat then
			row.coat, row.full = coat, 0
		end
		row.since = now
		dirty(which)
	end
end

-- ─── What others may ask ─────────────────────────────────────────────────────────────

function Clouds:Busy(land: string): number?
	local till = rests[land]
	return if till and ctx:Exact() < till then till else nil
end

function Clouds:Rain(land: string, coat: string, by: { Any }?, seconds: number?, at: Any?): (boolean, string?)
	if not Lands.open(land) or not Skies.ByCoat[coat] then
		return false, "Not here."
	elseif Clouds:Busy(land) then
		return false, "The last weather still hangs in the air here."
	end
	local now, long = ctx:Exact(), seconds or Config.RAIN
	local users = {}
	for _, player in by or {} do
		table.insert(users, player.UserId)
	end
	local x, z = nil, 0
	if at then
		x, z = at.x, at.z
	elseif by and by[1] then
		x, z = head(by[1])
	end
	local middle = Lands.ById[land]
	local row = {
		coat = coat,
		at = now,
		till = now + long,
		x = x or middle.x,
		z = if x then z else middle.z,
		by = users,
	}
	rests[land] = row.till + Config.REST
	makers[land] = if by and by[1] then { players = table.clone(by), till = row.till, thanks = 0 } else nil
	ctx:Global().rain[land] = row
	ctx:DirtyGlobal("rain", land)
	Land:SetWeather(land, coat, long, row)
	ctx.Bus:Publish(
		"Rain",
		nil,
		{ land = land, coat = coat, by = users, till = row.till, x = row.x, z = row.z }
	)
	return true
end

function Clouds:Made(player: Any): { [string]: number }
	local save = ctx:Section(player)
	return if save then table.clone(save.made) else {}
end

function Clouds:Maker(land: string): Any
	local one = makers[land]
	return if one and ctx:Exact() < one.till then one.players[1] else nil
end

function Clouds:Held(player: Any): string?
	return held[player]
end

function Clouds:Use(player: Any, coat: string)
	local save = ctx:Section(player)
	if not save or save.used[coat] or not Skies.ByCoat[coat] then
		return
	end
	save.used[coat] = true
	ctx:Dirty(player, "used")
	local at = Mount:Where(player)
	local rain = at and ctx:Global().rain[Lands.at(at.x, at.z)]
	local by = if rain and rain.coat == coat and rain.till > ctx:Exact() then table.clone(rain.by) else {}
	ctx.Bus:Publish("Used", player, { coat = coat, by = by })
end

function Clouds:Thank(maker: Any, player: Any): boolean
	if maker == player or not ctx:Section(maker) then
		return false
	end
	for land, one in makers do
		if ctx:Exact() < one.till and table.find(one.players, maker) and one.thanks < Config.THANKS.most then
			one.thanks += 1
			local save = ctx:Section(maker)
			save.thanks += 1
			ctx:Dirty(maker, "thanks")
			for _, who in { maker, player } do
				Bag:Add(who, "star", "all", Config.THANKS.stars, "thanks")
				ctx.Net:Fire(
					who,
					"Heart",
					{ from = player.UserId, to = maker.UserId, coat = ctx:Global().rain[land].coat }
				)
			end
			ctx.Bus:Publish("Thanked", maker, { n = save.thanks })
			return true
		end
	end
	return false
end

function Clouds:Glass(x: number, z: number, reach: number): { Any }
	return laws:Near(x, z, reach)
end

-- ─── Somebody is asleep in one ───────────────────────────────────────────────────────

local function eared(land: string): string?
	for which, row in rows() do
		if row.land == land and row.ears then
			return which
		end
	end
	return nil
end

function Clouds:Ear(land: string, on: boolean?): string?
	local which = eared(land)
	if on == false then
		if which then
			local row = rows()[which]
			row.ears = false
			if row.low then -- up it goes, from where it lay
				send(which, row.path[#row.path][1], row.path[#row.path][2], ctx:Exact(), false, 0)
			end
			dirty(which)
		end
		return nil
	elseif which then
		return which
	end
	-- a white one before one that has drunk; the one farthest from any rider, so that nobody sees ears grow on it
	local best, now = -1, ctx:Exact()
	for other, row in rows() do
		if row.land == land and not row.by then
			local x, _, z = Sky.at(row, now)
			local near = 1e6
			for _, player in ctx:Players() do
				local at = Mount:Where(player)
				near = if at then math.min(near, (at.x - x) ^ 2 + (at.z - z) ^ 2) else near
			end
			local worth = near + if row.full <= 0 then 2e6 else 0
			if worth > best then
				best, which = worth, other
			end
		end
	end
	if which then
		rows()[which].ears = 0
		dirty(which)
	end
	return which
end

function Clouds:Eared(land: string): Any
	local which = eared(land)
	if not which then
		return nil
	end
	local row, now = rows()[which], ctx:Exact()
	local x, z = spot(which, now)
	local _, y = Sky.at(row, now)
	return {
		id = which,
		x = x,
		y = y,
		z = z,
		coat = row.coat,
		full = Sky.full(row, now),
		pushed = row.ears,
		waits = row.ears == Config.EARS.pushes,
		by = if row.by then ctx:PlayerByUserId(row.by[1]) else nil,
	}
end

-- Wrung out: whoever was in it sits below. Under a weather is the whole land, under a shower who stands there.
local function soak(player: Any, which: string, land: string, x: number, z: number, coat: Any, whole: boolean)
	local row = rows()[which]
	if not row.ears then
		return
	end
	local by, under = table.clone(row.by), {}
	for _, other in ctx:Players() do
		local at = Mount:Where(other)
		local far = at and (at.x - x) ^ 2 + (at.z - z) ^ 2 or math.huge
		if
			table.find(by, other.UserId)
			or at and Lands.at(at.x, at.z) == land and (whole or far <= Config.EARS.shower ^ 2)
		then
			table.insert(under, other.UserId)
		end
	end
	row.ears = false
	dirty(which)
	ctx.Bus:Publish(
		"Soaked",
		player,
		{ land = land, id = which, coat = coat, x = x, z = z, by = by, under = under }
	)
end

-- Whoever is in a land of the comet has two lights more, as long as both last.
local function shine()
	if not Big.Shine then
		return
	end
	for _, player in ctx:Players() do
		local at = Mount:Where(player)
		local now = at ~= nil and Land:Weather(Lands.at(at.x, at.z)) == "comet"
		if now ~= (lit[player] or false) then
			lit[player] = now or nil
			Big:Shine(player, if now then Config.COMET else 0, "comet")
		end
	end
end

-- ─── The four actions ────────────────────────────────────────────────────────────────

local function take(player: Any, args: Any): Any
	local which, now = id(player, args), ctx:Exact()
	if held[player] then
		ctx:Fail("One in her paws is enough.")
	end
	local row = rows()[which]
	if row.by then
		if #row.by >= 2 then
			ctx:Fail("Somebody holds it.")
		end
		table.insert(row.by, player.UserId) -- two hills on one cloud
	else
		settle(row, now)
		local x, z = spot(which, now)
		row.x, row.z, row.at = x, z, now
		row.by, row.hop, row.path, row.low = { player.UserId }, 0, false, false
	end
	held[player] = which
	dirty(which)
	return { both = #row.by == 2 }
end

local function wring(player: Any): Any
	local which, now = held[player], ctx:Exact()
	local row = which and rows()[which]
	if not row or not giant(player) then
		ctx:Fail("Not now.")
	end
	local x, z, at = head(player)
	local land = Lands.at(at.x, at.z)
	local stars = 0
	if Sky.full(row, now) >= 1 and Clouds:Busy(land) then
		-- The land takes no other weather yet: a few drops, and the cloud keeps what is in it.
		ctx.Net:FireAll("Wrung", { id = which, land = land, coat = false, x = x or at.x, z = z })
		ctx.Bus:Publish("Shower", player, { land = land, x = x or at.x, z = z })
		soak(player, which, land, x or at.x, z, row.coat, false)
		return { stars = 0, later = true }
	elseif Sky.full(row, now) >= 1 then
		local coat, by = row.coat, {}
		for _, user in row.by do
			table.insert(by, ctx:PlayerByUserId(user))
		end
		local ok, why = Clouds:Rain(
			land,
			coat,
			by,
			Config.RAIN * (if #by >= 2 then Config.BOTH else 1),
			{ x = x or at.x, z = z }
		)
		if not ok then
			ctx:Fail(why or "Not now.")
		end
		row.coat, row.full, row.since = false, 0, false
		dirty(which)
		local day = math.floor(now / Lands.DAY)
		for _, who in by do
			local save = ctx:Section(who)
			local first = save.made[coat] == nil
			save.made[coat] = (save.made[coat] or 0) + 1
			ctx:Dirty(who, "made")
			if save.paid[land] ~= day then
				save.paid[land] = day
				ctx:Dirty(who, "paid")
				Bag:Add(who, "star", "all", Config.STARS, "weather")
				if who == player then
					stars = Config.STARS
				end
			end
			ctx.Bus:Publish("Made", who, { coat = coat, first = first })
		end
		ctx.Net:FireAll("Wrung", { id = which, land = land, coat = coat, x = x or at.x, z = z })
		soak(player, which, land, x or at.x, z, coat, true)
	else
		row.coat, row.full, row.since = false, 0, false
		dirty(which)
		ctx.Net:FireAll("Wrung", { id = which, land = land, coat = false, x = x or at.x, z = z })
		ctx.Bus:Publish("Shower", player, { land = land, x = x or at.x, z = z })
		soak(player, which, land, x or at.x, z, false, false)
	end
	return { stars = stars }
end

function Clouds.Init(context)
	ctx = context
	Big, Mount = ctx:GetSystem("Big"), ctx:GetSystem("Mount")
	Land, Bag = ctx:GetSystem("Land"), ctx:GetSystem("Bag")
	table.clear(held)
	table.clear(stood)
	table.clear(meets)
	table.clear(touched)
	table.clear(rests)
	table.clear(makers)
	table.clear(lit)
	local state = ctx:Global()
	state.clouds, state.rain = {}, {}
	laws = Laws.new({ ctx = ctx, Big = Big, Mount = Mount, Land = Land, Clouds = Clouds })
	for _, land in Lands.List do
		if Lands.open(land.id) then
			for n, at in Sky.homes(land.id) do
				state.clouds[land.id .. "_" .. n] = {
					land = land.id,
					x = at[1],
					z = at[2],
					at = ctx:Exact(),
					path = false,
					hop = 0,
					coat = false,
					full = 0,
					since = false,
					by = false,
					ears = false,
					low = false,
				}
			end
		end
	end
	-- for specs and scenes
	Clouds._row = function(which: string, change: Any?): Any
		local row = rows()[which]
		for key, value in change or {} do
			row[key] = value
		end
		if change then
			dirty(which)
		end
		return row
	end
	Clouds._now = function(): number
		return ctx:Exact()
	end
	ctx.Net:Handle("Bat", bat)
	ctx.Net:Handle("Take", take)
	ctx.Net:Handle("Wring", wring)
	ctx.Net:Handle("Drop", function(player)
		let(player, ctx:Exact())
		return {}
	end)
	ctx.Bus:Subscribe("Big.Sized", function(player, what)
		laws:Sized(player, what)
		if player and held[player] and not giant(player) then
			let(player, ctx:Exact())
		end
		if player and lit[player] and Big:Free(player) < Config.COMET then -- some of it stands in what she has made large
			Clouds:Use(player, "comet")
		end
	end)
	ctx:Every(Config.TICK, function()
		local now = ctx:Exact()
		meet(now)
		shine()
		laws:Look(now)
		local gone = {}
		for player, which in held do
			local row = rows()[which]
			if not giant(player) then
				table.insert(gone, player)
			elseif row.by[1] ~= player.UserId then -- the second pair of paws has to stay at it
				local first = ctx:PlayerByUserId(row.by[1])
				local ax, az = nil, 0
				if first then
					ax, az = head(first)
				end
				local bx, bz = head(player)
				local far = Config.REACH * 2.4
				if not ax or not bx or (ax - bx) ^ 2 + (az - bz) ^ 2 > far * far then
					table.insert(gone, player)
				end
			end
		end
		for _, player in gone do
			let(player, now)
		end
		for which, row in rows() do
			if row.by then
				drink(which, now)
			end
		end
	end)
end

function Clouds.PlayerRemoving(player)
	if held[player] then
		let(player, ctx:Exact())
	end
	stood[player], lit[player] = nil, nil
end

return Clouds
