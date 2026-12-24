--[[
	Powers, server: the trick of your monster, out in the world (README: three rules). It says what was hit; whoever owns that reacts.

	Session   ready = unix, when it may again
	Global    airs = { ["a<n>"] = { power, size, stuff, shape, x, z, tx, tz, reach, land, user, till, behind? } }     what hangs in the air

	API
	  Powers:Cast(player, x, z, key?) -> { ready }                what the button does; refuses with ctx:Fail
	  Powers:Airs(x, z, reach) -> { air }
	  Powers:RegisterTargets(name, fn(x, z, reach) -> { { key, x, z, size, nature?, natural? } })
	      more that can be hit; things of the land are there by themselves
	  Powers:RegisterRule(name, fn(player, x, z) -> boolean)      false = not here

	Laziest cheat: a forged place. The cast starts where Mount has her and is cut to her reach; power, size and stuff are never asked for.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local PowerRows = require(ReplicatedStorage.Content.Powers)
local Providers = require(ReplicatedStorage.Packages.Providers)
local Config = require(ReplicatedStorage.Systems.Powers.Config)
local Meetings = require(ReplicatedStorage.Systems.Powers.Meetings)
local Natures = require(ReplicatedStorage.Systems.Powers.Natures)
local Rules = require(ReplicatedStorage.Systems.Powers.Rules)
local Warm = require(ReplicatedStorage.Systems.Powers.Warm)

local Powers = {
	Name = "Powers",
	Dependencies = { "Big", "Mount", "Friends", "Land" },
	OptionalDependencies = { "Clouds" },
}

local ctx, Big, Mount, Friends, Land
local targets, rules = Providers.new("Powers.Targets"), Providers.new("Powers.Rule")
local count = 0

function Powers:RegisterTargets(name: string, fn: (number, number, number) -> { any })
	return targets:Register(name, fn)
end

function Powers:RegisterRule(name: string, fn: (any, number, number) -> boolean)
	return rules:Register(name, fn)
end

function Powers:Airs(x: number, z: number, reach: number): { any }
	local spot = { shape = "ring", x = x, z = z, tx = x, tz = z, reach = reach, land = Lands.at(x, z) }
	local list = {}
	for _, air in ctx:Global().airs do
		if air.till > ctx:Exact() and Rules.touch(air, spot) then
			table.insert(list, air)
		end
	end
	return list
end

local function rowsFor(place: any): { any }
	local x, z, reach = place.x, place.z, place.reach
	if place.shape == "land" then
		x, z = Lands.ById[place.land].x, Lands.ById[place.land].z
		reach = Lands.SIDE * 0.71 -- to its corners
	end
	reach += 64 -- where jelly bounces to
	local rows = {}
	for _, thing in Land:Things(x, z, reach) do
		if Big:Look(thing.key) then
			table.insert(rows, {
				key = thing.key,
				x = thing.x,
				z = thing.z,
				natural = thing.natural,
				size = Big:Size(thing.key),
				nature = Natures.of(thing.recipe),
				land = place.land,
			})
		end
	end
	for _, more in targets:List(x, z, reach) do
		for _, row in more do
			local size = row.size or Big:Size(row.key)
			table.insert(rows, {
				key = row.key,
				x = row.x,
				z = row.z,
				natural = row.natural or size,
				size = size,
				nature = row.nature or "thing",
				land = Lands.at(row.x, row.z),
			})
		end
	end
	return rows
end

local function hangUp(id: string, air: any)
	local airs = ctx:Global().airs
	local number, oldest, first = 0, nil, math.huge
	for other, row in airs do
		number += 1
		if row.till < first then
			oldest, first = other, row.till
		end
	end
	if number >= Config.AIRS and oldest then
		airs[oldest] = nil
		ctx:DirtyGlobal("airs", oldest)
	end
	airs[id] = air
	ctx:DirtyGlobal("airs", id)
end

local cast: (any, any) -> ()

-- Two powers in one place: the first air that has a wonder with this one, and only once for each.
local function meet(player: any, one: any, id: string)
	local airs = ctx:Global().airs
	local heart, heartId
	local order = {}
	for other in airs do
		table.insert(order, other)
	end
	table.sort(order, function(a, b) -- the newest first
		return (tonumber(string.sub(a, 2)) :: number) > (tonumber(string.sub(b, 2)) :: number)
	end)
	for _, other in order do
		local air = airs[other]
		if
			other ~= id
			and not air.spent
			and air.chain ~= one.chain
			and air.power ~= one.power
			and air.till > ctx:Exact()
		then
			if Rules.touch(air, one.place) then
				local row = Meetings.of(air.power, one.power)
				if row then
					air.spent, airs[id].spent = true, true
					ctx:DirtyGlobal("airs", other)
					ctx:DirtyGlobal("airs", id)
					local size = math.min(3, math.max(air.size, one.size) + 1)
					local users = { air.user }
					if one.user ~= air.user then
						table.insert(users, one.user)
					end
					-- Where they touch: with a line or one thing, there; else between them.
					local x, z = one.place.x, one.place.z
					if one.place.shape == "one" then
						x, z = one.place.tx, one.place.tz
					end
					ctx.Bus:Publish(
						"Met",
						player,
						{ meet = row.id, users = users, x = x, z = z, size = size }
					)
					cast(player, {
						power = row.gives,
						size = size,
						stuff = one.stuff,
						line = one.line,
						key = one.key,
						user = one.user,
						x = x,
						z = z,
						aimX = one.place.tx,
						aimZ = one.place.tz,
						meet = row.id,
						step = one.step + 1,
						chain = one.chain,
						woken = one.woken,
					})
					return
				end
				if not heart then
					heart, heartId = air, other
				end
			end
		end
	end
	if heart then
		heart.spent = true
		heart.till += (heart.till - ctx:Exact()) * (Meetings.LONGER - 1)
		airs[id].till += (airs[id].till - ctx:Exact()) * (Meetings.LONGER - 1)
		ctx:DirtyGlobal("airs", heartId)
		ctx:DirtyGlobal("airs", id)
	end
end

-- one = { power, size, stuff, line, key, user, x, z, aimX, aimZ, only?, step, chain, woken, from?, meet?, again? }
function cast(player: any, one: any)
	if not ctx:IsReady(player) then
		return -- gone in the middle of a chain
	end
	count += 1
	local id = "a" .. count
	local stuff = Config.STUFF[one.stuff] or {}
	local land = Lands.at(one.x, one.z)
	local options = {
		power = one.power,
		stuff = one.stuff,
		land = land,
		key = one.only,
	}
	local place = Rules.place(one.x, one.z, one.aimX, one.aimZ, one.size, options)
	local rows = rowsFor(place)
	-- Whoever reaches for one thing reaches for it, not for a spot in the grass; a lamp looks for the next dark one.
	local target = place.shape == "one" and Rules.nearest(place, rows, one.woken, one.only)
	if one.from and one.nature == "lamp" then
		target = Rules.nearest(place, rows, one.woken, nil, "lamp") or target
	end
	if target then
		place = Rules.place(one.x, one.z, target.x, target.z, one.size, options)
	end
	one.place = place
	local keys, hit = {}, {}
	for _, row in Rules.hits(place, rows, options) do
		if not one.woken[row.key] or one.again then
			table.insert(keys, row.key)
			table.insert(hit, row)
			one.woken[row.key] = true
		end
	end
	local told = {
		id = count,
		key = one.key,
		line = one.line,
		power = one.power,
		stuff = one.stuff,
		size = one.size,
		shape = place.shape,
		x = place.x,
		z = place.z,
		tx = place.tx,
		tz = place.tz,
		reach = place.reach,
		land = land,
		keys = keys,
		user = one.user,
		step = one.step,
		from = one.from or false,
		meet = one.meet or false,
		awake = stuff.awake or 1,
		quiet = stuff.quiet == true,
	}
	hangUp(id, {
		power = one.power,
		size = one.size,
		stuff = one.stuff,
		shape = place.shape,
		x = place.x,
		z = place.z,
		tx = place.tx,
		tz = place.tz,
		reach = place.reach,
		land = land,
		behind = place.behind or false,
		user = one.user,
		meet = one.meet or false,
		chain = one.chain,
		spent = one.meet ~= nil,
		till = ctx:Exact() + Rules.hang(one.size, one.stuff),
	})
	local far = Config.SEEN[one.size + 1]
	for _, other in ctx:Players() do
		local at = Mount:Where(other)
		if other == player or (at and (at.x - place.x) ^ 2 + (at.z - place.z) ^ 2 <= far * far) then
			ctx.Net:Fire(other, "Cast", told)
		end
	end
	ctx.Bus:Publish("Cast", player, told)
	-- A weather somebody has made with a cloud hangs until it is over (Clouds:Rain is its one door).
	local Clouds = ctx:GetSystem("Clouds")
	if one.size == 3 and Config.SKY[one.power] and Land.SetWeather and not (Clouds and Clouds:Busy(land)) then
		Land:SetWeather(land, Config.SKY[one.power], Rules.hang(3, one.stuff))
	end
	if one.step >= Config.STEPS then
		return
	end
	if not one.meet then
		meet(player, one, id)
	end
	for _, row in hit do
		local gives = Rules.gives(row, one.power)
		if gives then
			ctx:After(Config.WAIT, function()
				cast(player, {
					power = gives,
					size = Rules.body(Big:Size(row.key), Land:Weather(land)),
					stuff = one.stuff,
					line = one.line,
					key = one.key,
					user = one.user,
					x = row.x,
					z = row.z,
					aimX = row.x + place.tx - place.x, -- on in the same direction
					aimZ = row.z + place.tz - place.z,
					from = row.key,
					nature = row.nature,
					step = one.step + 1,
					chain = one.chain,
					woken = one.woken,
				})
			end)
		end
	end
	if stuff.again and one.step == 1 and not one.again then
		ctx:After(stuff.again, function()
			local more = table.clone(one)
			more.again, more.step = true, 2
			cast(player, more)
		end)
	end
end

function Powers:Cast(player: any, x: number, z: number, key: string?): any
	local state = ctx:Session(player)
	local at, lead = Mount:Where(player), Mount:Lead(player)
	if not at or not lead or Mount:Busy(player) then
		ctx:Fail("Not now.")
	elseif state.ready > ctx:Exact() then
		ctx:Fail("It has to catch its breath.")
	end
	if table.find(rules:List(player, at.x, at.z), false) then
		ctx:Fail("Not here.")
	end
	local _, id = Friends:Of(lead)
	local monster = id and Friends:Get(player, id)
	local line = monster and Lines.ById[monster.line]
	if not line then
		ctx:Fail("Not now.")
	end
	state.ready = ctx:Exact() + PowerRows.REST
	ctx:DirtySession(player, "ready")
	local own, weather = Big:Size(lead), Land:Weather(Lands.at(at.x, at.z))
	local size = Rules.body(own, weather)
	cast(player, {
		power = line.trick,
		size = size,
		stuff = Mount:Stuff(player),
		line = line.id,
		key = lead,
		user = player.UserId,
		x = at.x,
		z = at.z,
		aimX = x,
		aimZ = z,
		only = key,
		step = 1,
		chain = count + 1,
		woken = {},
	})
	Friends:Remember(player, "power", id)
	local Clouds = ctx:GetSystem("Clouds")
	if size > own and Clouds and Clouds.Use then
		Clouds:Use(player, weather)
	end
	return { ready = state.ready }
end

-- An ember sky: who hangs in the warm air over a lamp or a chimney? The lift itself is on the client (Powers:Air); this only says that it was
-- good for something.
local function warmed()
	local Clouds = ctx:GetSystem("Clouds")
	if not Clouds or not Clouds.Use then
		return
	end
	for _, player in ctx:Players() do
		local at, lead = Mount:Where(player), Mount:Lead(player)
		if at and lead and not Mount:Busy(player) and Land:Weather(Lands.at(at.x, at.z)) == "ember" then
			local size, columns = Big:Size(lead), {}
			if size < 2 and at.y - Land:Floor(at.x, at.z) > 12 / (size + 1) then -- higher than she jumps
				for _, thing in Land:Things(at.x, at.z, Warm.REACH) do
					if Warm.is(thing.recipe) then
						table.insert(
							columns,
							Warm.column(thing, Big:Size(thing.key), Land:Floor(thing.x, thing.z))
						)
					end
				end
				if Warm.lift(columns, at.x, at.y, at.z, size) > 0 then
					Clouds:Use(player, "ember")
				end
			end
		end
	end
end

function Powers.Init(context)
	ctx = context
	Big, Mount, Friends, Land =
		ctx:GetSystem("Big"), ctx:GetSystem("Mount"), ctx:GetSystem("Friends"), ctx:GetSystem("Land")
	ctx:Global().airs = {}
	ctx.Net:Handle("Cast", function(player, args)
		return Powers:Cast(player, args.x, args.z, args.key)
	end)
	ctx:Every(0.5, warmed)
	ctx:Every(1, function()
		local airs = ctx:Global().airs
		for id, air in airs do
			if air.till <= ctx:Exact() then
				airs[id] = nil
				ctx:DirtyGlobal("airs", id)
			end
		end
	end)
end

function Powers.PlayerAdded(player)
	ctx:Session(player).ready = 0
end

return Powers
