--[[
	Odd, server: five ways to a friend in which one of many is not what it seems (design/wild/WAYS.md 4: 9, 14, 16, 17, 28). Each way is a
	module beside this one; here is what they share: when a way is open for her, who comes, and how it gets into her hands.

	Save      capped = { [way] = true }       its cap has hung for her: the way is open from then on, however few friends she has
	          evenings (Shadow), pictures, photo, lamp           the modules Photo and Lamp say what is in them
	          pointed = false | { day, n, by = { [u<id>] = true } }       whose backs she was thanked for today (Back)
	Session   back, backs (Back), photo (Photo), lamp (Lamp)
	Global    copies (Copy), shades (Shadow)
	Hears     Big.Sized
	Asks      Wild: every five seconds (RegisterWay), rests, gifts        Caps: where the cap of a way hangs (Register)

	API
	  Odd:Begin(player, way) -> boolean       this way begins for her now, where she is, whatever she has (scenes, story, specs)
	  Odd:Now(player, way) -> run | nil       what is going on for her; read only
	Topic     Found { way, line, stuff }

	A way is a module with new(shelf) -> { Look(now, player) every five seconds for each player for whom it is open,  Step(now) four times a second,
	Sized(player, size, was),  Begin(player) -> boolean,  Now(player),  Where(player, land) -> { x, z } | nil for its cap,  Came(player),
	Gone(player) }; what it does not have is not asked.

	The laziest cheat: a phone that says it has pointed, clicked, tapped. Place, size, time and who is there are known here; so it has to be there
	in the right size, and that is the play. Which piece at home is the wrong one, a phone could read; it wins what it would have won anyway.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Odd.Config)

local MODULES: { [string]: ModuleScript } = {
	onYourBack = script.Back,
	extraPlayer = script.Copy,
	shadow = script.Shadow,
	photo = script.Photo,
	extraLamp = script.Lamp,
}

local Odd = {
	Name = "Odd",
	Dependencies = { "Big", "Land", "Mount", "Friends", "Wild" },
	OptionalDependencies = { "Bag", "Caps", "Home", "Hud", "Nests" },
	Profile = {
		Version = 1,
		Default = function()
			return { capped = {}, evenings = 0, pictures = {}, photo = false, lamp = false, pointed = false }
		end,
	},
}

local ctx: any
local shelf: any
local ways: { [string]: any } = {}
local waiting: { any } = {} -- { player, way, who, size, at }: won, and still in the air

-- ─── When ────────────────────────────────────────────────────────────────────────────

-- May this way play with her now?
local function open(player: any, way: string): boolean
	local save, rule = ctx:Section(player), Config.WAYS[way]
	if not save or not shelf.Wild:Ready(player, way) then
		return false
	end
	return save.capped[way] == true
		or #shelf.Friends:List(player) >= rule.friends
		or shelf.Wild:Played(player) >= rule.hours * 3600
end

-- A cap of one of the five hangs for her: from now on it is open.
local function capped(player: any)
	local Caps, save = ctx:GetSystem("Caps"), ctx:Section(player)
	local up = Caps and Caps.Up and Caps:Up(player)
	if up and Config.WAYS[up.id] and save and not save.capped[up.id] then
		save.capped[up.id] = true
		ctx:Dirty(player, "capped", up.id)
	end
end

-- Does the cap of this way hang for her right now?
local function hangs(player: any, way: string): boolean
	local Caps = ctx:GetSystem("Caps")
	local up = Caps and Caps.Up and Caps:Up(player)
	return up ~= nil and up ~= false and up.id == way
end

-- ─── Who ─────────────────────────────────────────────────────────────────────────────

-- The first of its families that she lacks; known = she has them all.
local function who(player: any, way: string, land: string): any
	local lines = Config.WAYS[way].lines
	local wish = shelf.Friends:Wish(player, lines, land)
	return wish or { line = lines[1], stuff = Lands.ById[land].stuff, known = true }
end

local function tell(player: any, one: any, egg: boolean, heart: boolean)
	local news = { way = one.way, line = one.who.line, stuff = one.who.stuff }
	ctx.Bus:Publish("Found", player, news)
	ctx.Net:Fire(
		player,
		"Found",
		{ way = one.way, line = news.line, stuff = news.stuff, egg = egg, heart = heart }
	)
end

local function hand(one: any)
	local player, row = one.player, one.who
	local egg, heart = false, false
	if row.known then
		local Nests, at = ctx:GetSystem("Nests"), shelf.Mount:Where(player)
		local sky = if at then shelf.Land:WeatherAt(at.x, at.z) else "clear"
		local coat = if sky ~= "clear" then sky else nil
		egg = Nests ~= nil and Nests:Give(player, { line = row.line, coat = coat, way = one.way }) ~= nil
		heart = not egg
	end
	if not egg then
		shelf.Wild:Give(player, one.way, row, one.size)
	end
	tell(player, one, egg, heart)
end

-- She has it. The picture of it plays for `wait` seconds, then it is in her hands; if she leaves meanwhile it goes with her.
local function give(player: any, way: string, row: any, size: number, wait: number)
	shelf.Wild:Rest(player, way)
	table.insert(waiting, { player = player, way = way, who = row, size = size, at = ctx:Exact() + wait })
end

local function hands(now: number)
	for n = #waiting, 1, -1 do
		local one = waiting[n]
		if now >= one.at then
			table.remove(waiting, n)
			if ctx:IsReady(one.player) then
				hand(one)
			end
		end
	end
end

local function leaves(player: any)
	for n = #waiting, 1, -1 do
		local one = waiting[n]
		if one.player == player then
			table.remove(waiting, n)
			local row = one.who
			if row.known then
				shelf.Friends:Trust(player, row.line, 1)
			elseif not shelf.Friends:Full(player) then
				shelf.Friends:Trust(player, row.line, 9)
				shelf.Friends:Join(
					player,
					{ line = row.line, stuff = row.stuff, way = one.way, start = one.size }
				)
			end
		end
	end
end

-- ─── Where ───────────────────────────────────────────────────────────────────────────

-- How she stands: place, size, studs she is high; nil while a fight, a film or a friend has her.
local function body(player: any): any
	local at, lead = shelf.Mount:Where(player), shelf.Mount:Lead(player)
	if not at or not lead or shelf.Mount:Busy(player) or shelf.Mount:Behind(player) then
		return nil
	end
	if shelf.Mount.Afoot and shelf.Mount:Afoot(player) then
		return nil
	end
	local size = shelf.Big:Size(lead)
	return { x = at.x, z = at.z, r = at.r or 0, size = size, tall = Big.SIZES[size + 1].studs, key = lead }
end

local function level(x: number, z: number, land: string): boolean
	local home, most = Lands.ById[land], Lands.SIDE / 2 - 60
	if math.abs(x - home.x) > most or math.abs(z - home.z) > most then
		return false
	end
	local y = shelf.Land:Height(x, z)
	return y > 1
		and math.abs(shelf.Land:Height(x + 6, z) - y) < 2.5
		and math.abs(shelf.Land:Height(x - 6, z) - y) < 2.5
		and math.abs(shelf.Land:Height(x, z + 6) - y) < 2.5
end

local function free(x: number, z: number, room: number): boolean
	for _, thing in shelf.Land:Things(x, z, room) do
		if (thing.r or 0) > 0.8 then
			return false
		end
	end
	return true
end

-- A level place with nothing on it, from near to far studs around x, z.
local function spot(x: number, z: number, near: number, far: number, room: number): (number?, number)
	local land = shelf.Land:At(x, z)
	for _ = 1, 24 do
		local a, d = ctx.Rng:Next() * 2 * math.pi, near + (far - near) * ctx.Rng:Next()
		local px, pz = x + math.sin(a) * d, z + math.cos(a) * d
		if level(px, pz, land) and free(px, pz, room) then
			return px, pz
		end
	end
	return nil, 0
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Odd:Begin(player: any, way: string): boolean
	return ways[way] ~= nil and ways[way]:Begin(player)
end

function Odd:Now(player: any, way: string): any
	return ways[way] and ways[way]:Now(player)
end

function Odd.Init(context)
	ctx = context
	table.clear(waiting)
	table.clear(ways)
	shelf = {
		ctx = ctx,
		Big = ctx:GetSystem("Big"),
		Land = ctx:GetSystem("Land"),
		Mount = ctx:GetSystem("Mount"),
		Friends = ctx:GetSystem("Friends"),
		Wild = ctx:GetSystem("Wild"),
		Open = open,
		Capped = hangs,
		Who = who,
		Give = give,
		Body = body,
		Spot = spot,
		Level = level,
	}
	for way, module in MODULES do
		local one = (require :: any)(module).new(shelf)
		ways[way] = one
		shelf.Wild:RegisterWay(way, function(now)
			for _, player in ctx:Players() do
				capped(player)
				if one.Look and open(player, way) then
					one:Look(now, player)
				end
			end
		end)
	end
	ctx.Bus:Subscribe("Big.Sized", function(player, news)
		if not player or not ctx:Session(player) or news.key ~= shelf.Mount:Lead(player) then
			return
		end
		for _, one in ways do
			if one.Sized then
				one:Sized(player, news.size, news.was)
			end
		end
	end)
	ctx:Every(0.25, function()
		local now = ctx:Exact()
		for _, one in ways do
			if one.Step then
				one:Step(now)
			end
		end
		hands(now)
	end)
end

function Odd.Start()
	local Caps = ctx:GetSystem("Caps")
	for way, one in ways do
		if Caps and one.Where then
			Caps:Register(way, function(player, land)
				return one:Where(player, land)
			end)
		end
	end
end

function Odd.PlayerAdded(player: any)
	for _, one in ways do
		if one.Came then
			one:Came(player)
		end
	end
end

function Odd.PlayerRemoving(player: any)
	leaves(player)
	for _, one in ways do
		if one.Gone then
			one:Gone(player)
		end
	end
end

return Odd
