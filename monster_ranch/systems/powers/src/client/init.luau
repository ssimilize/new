--[[
	Powers, client: the button, the show at the touch, and what everybody else casts. How it looks: Shows and Answers, driven by Play.

	  Powers:Ready() -> boolean
	  Powers:Cast(x?, z?, key?)            what the button does; without a place towards what she looks at
	  Powers:Aim() -> x, z, key?           where it would go now
	  Powers:Air(x, z) -> lift, light, slow       each 0 to 1: what hangs in the air there does to whoever moves in it (body); under an
	                                              ember sky also the warm air over lamps and chimneys (shared/Warm)
	  Powers:RegisterSpot(name, fn(key) -> x, z, high | nil)      where something is that is no thing of the land (wild, folk)
	  Powers:Lend({ Power = fn() -> id, Fill = fn() -> 0..1, Do = fn() }) -> back()      the button and its keys belong to somebody else
	  Powers:Stage({ kit, stage, parent?, height? }) -> Play       the shows on a stage of one's own: :Show(told, true), :Step(dt), :Clear()
	Cue  Cast (told): the own one at the touch, with id = 0
	Keys: Q, on a pad X.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local BigRows = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local PowerRows = require(ReplicatedStorage.Content.Powers)
local Live = require(ReplicatedStorage.Packages.Live)
local Natures = require(ReplicatedStorage.Systems.Powers.Natures)
local Rules = require(ReplicatedStorage.Systems.Powers.Rules)
local Config = require(ReplicatedStorage.Systems.Powers.Config)
local Warm = require(ReplicatedStorage.Systems.Powers.Warm)
local Play = require(script.Play)

local Powers = { Name = "Powers", Dependencies = { "Big", "Mount", "Friends", "Land", "Hud" } }

local ICONS = {
	bolt = "bolt",
	updraft = "feather",
	copy = "copy",
	comet = "flame",
	bubble = "bubble",
	float = "ring",
	blackhole = "magnet",
	slam = "hammer",
	lasso = "lasso",
	cloud = "cloud",
	bloom = "leaf",
	echo = "twin",
}

local WAIT = 1 -- seconds
local WARMS = 3 -- so many columns of warm air are drawn, the nearest

local ctx: any
local play: any
local mine: any = nil -- the own cast that the server has not answered yet
local spots: { [string]: (string) -> (number?, number?, number?) } = {}
local fill, power = Live.Value(1), Live.Value("bolt")
local rested = 0 -- by this client, until the server says otherwise
local remove: (() -> ())? = nil
local lent: any = nil

function Powers:RegisterSpot(name: string, fn: (string) -> (number?, number?, number?))
	spots[name] = fn
end

local function readyAt(): number
	return math.max(rested, ctx.Store:Get("session.Powers.ready") or 0)
end

-- The trick of the one she rides, and her line; nil without her.
local function hers(): (string?, string?, string?)
	local lead = ctx:Get("Mount"):Lead()
	local id = lead and string.match(lead, "^m_%d+_(%d+)$")
	local monster = id and ctx:Get("Friends"):Get("m" .. id)
	local line = monster and Lines.ById[monster.line]
	if not line then
		return nil, nil, nil
	end
	return line.trick, line.id, monster.stuff
end

function Powers:Lend(what: any): () -> ()
	lent = what
	return function()
		if lent == what then
			lent = nil
		end
	end
end

local function nothing(): any
	return nil
end

function Powers:Stage(options: any): any
	return Play.new({
		kit = options.kit,
		stage = options.stage,
		parent = options.parent,
		say = ctx.UI.Say,
		height = options.height or function()
			return 0
		end,
		thing = nothing,
		root = nothing,
	})
end

local function press()
	if lent then
		lent.Do()
	else
		Powers:Cast()
	end
end

function Powers:Ready(): boolean
	return readyAt() <= ctx:Now() and hers() ~= nil and ctx:Get("Mount"):Busy() == nil
end

local function rowsNear(x: number, z: number, reach: number, land: string): { any }
	local rows = {}
	for _, thing in ctx:Get("Land"):Things(x, z, reach) do
		if thing.key then
			table.insert(rows, {
				key = thing.key,
				x = thing.x,
				z = thing.z,
				natural = thing.natural,
				size = ctx:Get("Big"):Size(thing.key, thing.natural),
				nature = Natures.of(thing.recipe),
				land = land,
			})
		end
	end
	return rows
end

-- As whose trick mine counts just now.
local function body(): number
	local Mount, Land = ctx:Get("Mount"), ctx:Get("Land")
	local at = Mount:Place().Position
	return Rules.body(Mount:Size(), Land:Weather(Lands.at(at.X, at.Z)))
end

-- Towards where the camera looks; a kitten takes what lies nearest to that.
function Powers:Aim(): (number, number, string?)
	local at = ctx:Get("Mount"):Place().Position
	local look = Workspace.CurrentCamera.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	flat = if flat.Magnitude > 0.01 then flat.Unit else -Vector3.zAxis
	local size = body()
	local reach = PowerRows.SHAPES[size + 1].reach
	local x, z = at.X + flat.X * reach * 0.6, at.Z + flat.Z * reach * 0.6
	if size == 0 then
		local land = Lands.at(at.X, at.Z)
		local place = Rules.place(at.X, at.Z, x, z, 0, { land = land, power = power() })
		local row = Rules.nearest(place, rowsNear(at.X, at.Z, reach + 4, land), {})
		if row then
			return row.x, row.z, row.key
		end
	end
	return x, z, nil
end

function Powers:Cast(aimX: number?, aimZ: number?, key: string?)
	if not self:Ready() then
		return
	end
	local x, z, only = aimX, aimZ, key
	if not x or not z then
		x, z, only = self:Aim()
	end
	local trick, line, stuff = hers()
	local Mount = ctx:Get("Mount")
	local at, size = Mount:Place().Position, body()
	local land = Lands.at(at.X, at.Z)
	local options = { power = trick, stuff = stuff, land = land, key = only }
	local place: any = Rules.place(at.X, at.Z, x :: number, z :: number, size, options)
	local keys = {}
	for _, row in Rules.hits(place, rowsNear(at.X, at.Z, math.min(place.reach, 700) + 64, land), options) do
		table.insert(keys, row.key)
	end
	local told = {
		id = 0,
		line = line,
		power = trick,
		stuff = stuff,
		size = size,
		shape = place.shape,
		x = place.x,
		z = place.z,
		tx = place.tx,
		tz = place.tz,
		reach = place.reach,
		land = land,
		behind = place.behind,
		keys = keys,
		user = ctx.Player.UserId,
		step = 1,
		from = false,
		meet = false,
		awake = 1,
		quiet = stuff == "fluff",
		glow = Lines.ById[line :: string].glow,
	}
	rested = ctx:Now() + 1.5 -- until the server has said how long
	mine = play:Show(told, true)
	local body = Mount:Body()
	if body then
		body:Do("trick")
	end
	ctx.Cue:Publish("Cast", told)
	local shown = mine
	task.spawn(function()
		local ok = ctx.Net:Request("Cast", { x = x, z = z, key = only })
		if not ok then
			play:Drop(shown)
			if mine == shown then
				mine = nil
			end
		end
	end)
end

-- The warm air of an ember sky around a place, looked for four times a second.
local warm = { next = 0, columns = {} :: { any } }

local function columns(x: number, z: number): { any }
	local now = ctx:Now()
	if now < warm.next then
		return warm.columns
	end
	warm.next, warm.columns = now + 0.25, {}
	local Land, Big = ctx:Get("Land"), ctx:Get("Big")
	if Land.WeatherAt and Land:WeatherAt(x, z) == "ember" then
		for _, thing in Land:Things(x, z, Warm.REACH) do
			if thing.key and Warm.is(thing.recipe) then
				table.insert(
					warm.columns,
					Warm.column(thing, Big:Size(thing.key, thing.natural), Land:Floor(thing.x, thing.z))
				)
			end
		end
		table.sort(warm.columns, function(a, b)
			return (a.x - x) ^ 2 + (a.z - z) ^ 2 < (b.x - x) ^ 2 + (b.z - z) ^ 2
		end)
	end
	return warm.columns
end

function Powers:Air(x: number, z: number): (number, number, number)
	local lift, light, slow = Rules.air(ctx.Store:Get("global.Powers.airs") or {}, x, z, ctx:Now())
	local list = columns(x, z)
	if #list > 0 then
		local Mount = ctx:Get("Mount")
		local y = Mount:Place().Position.Y
		if y - ctx:Get("Land"):Height(x, z) > Warm.OFF then
			lift = math.max(lift, (Warm.lift(list, x, y, z, Mount:Size())))
		end
	end
	return lift, light, slow
end

-- What one sees of it: sparks that rise, and two ribbons of air that wind up as high as it carries a kitten.
local function glow()
	local at = ctx:Get("Mount"):Place().Position
	local hand, warmth = play.hand, Color3.fromRGB(255, 176, 92)
	local t = hand.time
	for index, one in columns(at.X, at.Z) do
		if index > WARMS then
			break
		end
		local foot = Vector3.new(one.x, one.foot, one.z)
		hand:Loop("warm" .. one.key, "embers", foot + Vector3.new(0, 2, 0), 2.4, warmth, one.r)
		for n = 1, 2 do
			local points = {}
			for j = 0, 7 do
				local u = j / 7
				local a = n * math.pi + u * 5 - t * 1.7
				local r = one.r * (0.62 + 0.1 * math.sin(t + j))
				points[j + 1] = foot + Vector3.new(math.cos(a) * r, one.top * u, math.sin(a) * r)
			end
			hand:Rope("warmth" .. n .. one.key, points, 0.45, warmth, 0.55)
		end
	end
end

local function onCast(told: any)
	local late = play:Find(told.id) -- drawn already from what hangs in the air, as this word was so long on its way
	if late then
		play:Drop(late)
	end
	local line = Lines.ById[told.line]
	told.glow = line and line.glow
	if mine and told.user == ctx.Player.UserId and told.step == 1 then
		local cast = mine
		mine = nil
		play:Adopt(cast, told)
		return
	end
	play:Show(told, told.user == ctx.Player.UserId)
	if not told.from and not told.meet and told.user ~= ctx.Player.UserId then
		local body = ctx:Get("Mount"):Body(told.user)
		if body then
			body:Do("trick")
		end
	end
	ctx.Cue:Publish("Cast", told)
end

-- What hung there before I came, and hearts that make an air hang longer.
-- What was cast out of her sight is drawn when she comes near it (it lifts her), once it has been known for WAIT seconds: until then the
-- word of the cast itself may still be on its way.
local since: { [string]: number } = {}

local function onAirs(airs: any)
	local now, at = ctx:Now(), nil
	for id in since do
		if not (airs and airs[id]) then
			since[id] = nil
		end
	end
	for id, air in airs or {} do
		local number, left = tonumber(string.sub(id, 2)), air.till - now
		since[id] = since[id] or (if Powers._late then 0 else now)
		if left > 0.5 then
			if play:Find(number) then
				play:Till(number, left)
			elseif left > 1 and now - since[id] >= WAIT and play:Room() then
				at = at or ctx:Get("Mount"):Place().Position
				local far = Config.SEEN[air.size + 1]
				if (at.X - air.x) ^ 2 + (at.Z - air.z) ^ 2 > far * far then
					continue
				end
				local hang = Rules.hang(air.size, air.stuff)
				local told = table.clone(air)
				told.id, told.keys, told.ago, told.last =
					number, {}, math.max(0.01, hang - left), math.max(hang, left)
				play:Show(told)
			end
		end
	end
end

-- Grey cloth while she catches her breath; then it breathes again.
local function button()
	return ctx:Get("Hud").Kit.Button({
		Name = "Power",
		Icon = function()
			return ICONS[power()]
		end,
		Size = 54,
		Tone = "main",
		Off = function()
			return fill() < 1
		end,
		Fill = fill,
		Wants = function()
			return fill() >= 1
		end,
		Do = press,
	})
end

function Powers.Init(context)
	ctx = context
	play = Play.new({
		kit = ctx.World.Kit,
		stage = ctx.Stage,
		say = ctx.UI.Say,
		height = function(x, z)
			return ctx:Get("Land"):Height(x, z)
		end,
		thing = function(key)
			local row = ctx:Get("Land"):Thing(key)
			return row
				and {
					recipe = row.recipe,
					x = row.x,
					z = row.z,
					size = ctx:Get("Big"):Size(key, row.natural),
				}
		end,
		root = function(key)
			return ctx:Get("Land"):Root(key)
		end,
		hills = function(land)
			local list = {}
			for _, spot in ctx:Get("Land"):Spots(land, "hill") do
				table.insert(
					list,
					Vector3.new(
						spot.x,
						ctx:Get("Land"):Height(spot.x, spot.z) + BigRows.SIZES[4].studs,
						spot.z
					)
				)
			end
			return list
		end,
		spot = function(key)
			for _, fn in spots do
				local x, z, high = fn(key)
				if x then
					return x, z, high
				end
			end
			return nil
		end,
	})
	Powers._play = play -- for specs and scenes
	ctx.Net:On("Cast", onCast)
end

function Powers.Start()
	ctx.Store:WhenReady(function()
		Powers._late = true
		onAirs(ctx.Store:Get("global.Powers.airs"))
		Powers._late = false
		ctx.Store:Watch("global.Powers.airs", onAirs)
		ctx:OnStep(function()
			onAirs(ctx.Store:Get("global.Powers.airs"))
		end, { name = "Airs", hz = 2 })
		ctx:OnStep(function(dt)
			glow()
			play:Step(dt * ctx.Stage.Time())
		end, { name = "Show" })
		ctx:OnStep(function()
			local trick = if lent then lent.Power() else hers()
			if trick then
				power(trick)
			end
			fill(if lent then lent.Fill() else math.clamp(1 - (readyAt() - ctx:Now()) / PowerRows.REST, 0, 1))
			if trick and not remove then
				remove = ctx:Get("Hud"):Put("power", button)
			elseif not trick and remove then
				remove()
				remove = nil
			end
		end, { name = "Button", hz = 10 })
		-- While a power is ready X casts it and touches nothing beside her.
		local Touch = require(ctx.Player.PlayerScripts.Core.UI.Touch) :: any
		ctx.Bin:Add(Touch.Keep("ButtonX", function(): boolean
			return (lent ~= nil or hers() ~= nil) and fill() >= 1
		end))
		ctx.Bin:Add(UserInputService.InputBegan:Connect(function(input, taken)
			if not taken and (input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonX) then
				press()
			end
		end))
	end)
end

return Powers
