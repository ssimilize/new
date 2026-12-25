--[[
	Places: where the rows of content/Firsts are whose systems have not said so themselves. Read from what everybody may read: their shared Config,
	the Spots of the land, the API of home. A system that knows better calls Caps:Register(id, fn) in its Start; then this one is not asked any more.

	  Places.new(ctx) -> { [id] = fn(player, land) -> { x, z } | nil }      in this land; nil = not there, or its system is not in this release

	Places.now(ctx) -> { [id] = fn(player) -> boolean }      rows whose moment has to be there, also when their system has named the place: no cap
	                                                         sends her to somebody who is not there

	What never moves gives the same place for every land: caps looks itself in which one it lies.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Wonders = require(ReplicatedStorage.Content.Wonders)

local Places = {}

function Places.new(ctx: any): { [string]: (any, string?) -> any }
	-- The shared half of a system, if it runs.
	local function of(system: string, module: string): any
		local folder = ctx:GetSystem(system) and ReplicatedStorage.Systems:FindFirstChild(system)
		return folder and require(folder:FindFirstChild(module))
	end

	-- A place that is always the same. pick(module) -> { x, z }
	local function fixed(system: string, module: string, pick: (any) -> any): () -> any
		return function()
			local shared = of(system, module)
			return shared and pick(shared)
		end
	end

	-- In Plush everything is written from the middle of the land.
	local function plush(pick: (any) -> any): () -> any
		return fixed("Plush", "Config", function(Config)
			local at = pick(Config)
			local x, z = Config.at(at.x, at.z)
			return { x = x, z = z }
		end)
	end

	local function cord(id: string): () -> any
		return plush(function(Config)
			for _, one in Config.Cords do
				if one.id == id then
					return one
				end
			end
			error("Plush has no cord " .. id)
		end)
	end

	-- One of the places of this kind: always the same one for the same player, else her cap would jump about.
	local function spot(kind: string, name: string?): (any, string?) -> any
		return function(player, land)
			local Land = land and ctx:GetSystem("Land")
			local list = if Land then Land:Spots(land, kind) else {}
			for _, one in list do
				if one.id == name then
					return one
				end
			end
			return list[player.UserId % math.max(#list, 1) + 1]
		end
	end

	-- On her ranch, from its middle; it may walk.
	local function home(x: number, z: number): (any) -> any
		return function(player)
			local Home = ctx:GetSystem("Home")
			local ax, az
			if Home then
				ax, az = Home:Spot(player, x, z)
			end
			return if ax then { x = ax, z = az } else nil
		end
	end

	local function cloud(_: any, land: string?): any
		local Sky = land and of("Clouds", "Sky")
		local at = Sky and Sky.homes(land)[1]
		return at and { x = at[1], z = at[2] }
	end

	local function camp(_: any, land: string?): any
		local Folk = land and ctx:GetSystem("Folk")
		return Folk and Folk:Camp(land)
	end

	return {
		-- Toon
		stalk = fixed("Toon", "Config", function(Config)
			return Config.STALK
		end),
		float = fixed("Toon", "Config", function(Config)
			return Config.POST
		end),
		shot = fixed("Toon", "Config", function(Config)
			return Config.CANNON
		end),
		dents = fixed("Toon", "Config", function(Config)
			return Config.DENTS[3]
		end),
		-- Plush
		cord = cord("mobile"),
		hide = cord("whisker"),
		lining = cord("zip"),
		tug = plush(function(Config)
			return Config.TUG
		end),
		carried = plush(function(Config)
			return Config.HUG
		end),
		wash = plush(function(Config)
			return Config.WASH.mouth
		end),
		toe = plush(function(Config)
			return Config.TOE
		end),
		-- Jelly
		pearls = fixed("Jelly", "Place", function(Place)
			return Place.BUBBLE
		end),
		hiccups = function(_, land) -- only where one has them now
			local Wild, world = land and ctx:GetSystem("Wild"), Lands.ById[land]
			for _, one in if Wild then Wild:Near(world.x, world.z, 925) else {} do
				if one.way == "hiccups" and Lands.at(one.x, one.z) == land then
					return { x = one.x, z = one.z }
				end
			end
			return nil
		end,
		-- In every land
		seesaw = function(player, land)
			local Leap = land and ctx:GetSystem("Leap")
			local list = if Leap then Leap:Boards(land) else {}
			return list[player.UserId % math.max(#list, 1) + 1]
		end,
		bath = spot("bath"),
		stowaway = function(player, land) -- whoever sits in her fur gets off in the water; first there has to be somebody
			local Stowaway = ctx:GetSystem("Stowaway")
			return if Stowaway and Stowaway:Now(player) then spot("bath")(player, land) else nil
		end,
		duet = spot("clear"),
		swap = spot("square", "cups"),
		cup = spot("square", "cups"),
		great_cup = spot("square", "cups"),
		cloud = cloud,
		law = cloud,
		camp = camp,
		fires = camp, -- the row from fire to fire begins at the one of this land
		rival = function(_, land)
			local Cast = land and of("Folk", "Cast")
			for _, one in if Cast then Cast.Muchlings else {} do
				if one.land == land and one.den then
					return { x = Lands.ById[land].x + one.den.x, z = Lands.ById[land].z + one.den.z }
				end
			end
			return nil
		end,
		hollow = function(_, land)
			local Config, Hollow = of("Hills", "Config"), of("Hills", "Hollow")
			for _, row in if Config then Config.Rows else {} do
				if row.land == land and row.friend then
					local x, z = Hollow.outside(row)
					return { x = x, z = z }
				end
			end
			return nil
		end,
		wonder = function(_, land)
			if land and ctx:GetSystem("Hills") and table.find(Wonders.of(Calendar.day(ctx:Now())), land) then
				return {
					x = Lands.ById[land].x + Wonders.ById[land].x,
					z = Lands.ById[land].z + Wonders.ById[land].z,
				}
			end
			return nil
		end,
		care = function(_, land) -- the giant that wants something this morning, until it is looked after
			local Care, Config = land and ctx:GetSystem("Care"), of("Hills", "Config")
			local now = Care and Config and Care:Now(land)
			local row = now and now.stage ~= "shines" and Config.ByKey[now.key]
			return if row then { x = row.x, z = row.z } else nil
		end,
		dusk = function(_, land) -- while he is there, or is seen coming
			local Dusk, Config = land and ctx:GetSystem("Dusk"), of("Dusk", "Config")
			local now = Dusk and Config and Dusk:Now()
			return if now and now.land == land then Config.Stands[land] else nil
		end,
		-- At home
		pair = function(player)
			local Config = of("Nests", "Config")
			return Config and home(Config.PLACE.x, Config.PLACE.z)(player)
		end,
		wish = home(0, 0),
		row = function(player) -- the one below only laughs when a hill falls on it: over the first one of hers that can fall
			local Home, Row = ctx:GetSystem("Home"), of("Chain", "Chain")
			local best
			for slot, piece in if Home and Row then Home:Pieces(player) else {} do
				if piece.size == 3 and (not best or slot < best) and Row.falls(piece.recipe) then
					best = slot
				end
			end
			if not best then
				return nil
			end
			local piece = Home:Pieces(player)[best]
			return home(piece.x, piece.z)(player)
		end,
		party = home(0, 0),
		dream = home(0, 0),
		night = function(player)
			local Home, Field = ctx:GetSystem("Home"), of("Night", "Field")
			if not Home or not Field then
				return nil
			end
			return home(Field.bell(Home:Pieces(player)))(player)
		end,
		visit = function(player)
			for _, other in ctx:Players() do
				local at = other ~= player and home(0, 0)(other)
				if at then
					return at
				end
			end
			return nil
		end,
	}
end

function Places.now(ctx: any): { [string]: (any) -> boolean }
	local function hour(): number
		local Land = ctx:GetSystem("Land")
		return if Land and Land.Hour then Land:Hour() else 12
	end
	return {
		-- Nobody sees a shadow at night.
		shadow = function()
			local SHADOW = require(ReplicatedStorage.Systems.Odd.Config).SHADOW
			return hour() >= SHADOW.first and hour() < SHADOW.hours[2]
		end,
		-- One that never sleeps is something at night only.
		yawn = function()
			return require(ReplicatedStorage.Systems.Chords.Yawn).night(hour())
		end,
		-- Somebody has to sit there.
		onYourBack = function(player)
			return ctx:GetSystem("Odd"):Now(player, "onYourBack") ~= nil
		end,
	}
end

return Places
