--[[
	Land, client: the things of the lands around the camera, in the size they have now, far view, seams and water's edge.

	API       everything of shared/Api: At, Height, Thing, Things, Spots, All ..; Land:Hour() (her first evening has its own), Land:Weather(land); and
	  Land:RootOf(row) -> instance | nil    the same for a row, also one without a key
	  Land:Root(key) -> instance | nil      Land:Near() -> { land id }
	  Land:Lay(row, move | nil)             the thing and all that is fastened to it stand at move * their place for now (a plant that
	                                        steps out of a ring on its own feet); nil: back at their place. In every frame, if you like
	  Land:Touch(key) -> boolean            I touch a thing with a golden rim: it does its act (shared/Golden), for everybody near it. A toy
	                                        without one plays as on a ranch (client/Toys), only for me. false: it is scenery
	  Land:Express(index) -> Model | nil    0 the engine, 1 to 4 a wagon of the train on the dog (shared/Express has the way)
	  Land:Settled(far?) -> boolean         all that is to be seen from here stands (pictures, the cover); far: the coarse ground of the
	                                        distance too
	  Land:WeatherAt(x, z) -> coat | "clear"      what it is there now: that of a place with its own (Over), else clear until the front
	                                        has passed (shared/Front), then that of the land
	  Land:Over(name, fn(x, z) -> coat | "clear" | nil | false)      a place with a weather of its own (shared/Over): whoever looks from
	                                        there has its sky and its rain. fn = nil: it is gone
	  Land:Dark() -> 0..1                   do lamps and windows burn on this screen: by night, in the rain, under the shadow at noon too
	  Land:Front(land) -> { x, z, at } | nil      how its weather came in
	  Land:Sees(land) -> coat | "clear"      what her sky shows: the sky's own weather only at its hours, none on her first evening
	  Land:Ask(hour?, coat?)                only this hour and weather on this screen (pictures, films); nothing: by the clock
	  Land:Roof(id, { x, z, r, low, high } | nil)    a room stands there (low, high: floor and ceiling): no tuft in it, and nothing
	                                        falls on whoever looks from inside, the rain is only heard. nil: it is gone
	  Land:Round(id, { x, z, r } | nil)     the grass in there bows outward and lies flat: a ring for a fight; nil: it rises again
	Cues      Built (land), Dropped (land): one is near its border, or not any more      Cloud: I was thrown back by the cloud over a folded land
	The ground itself is terrain, made by the server; near the eye it is drawn once more with clean edges (Drawn).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Land.Config)
local Dog = require(ReplicatedStorage.Systems.Land.Dog)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Air = require(ReplicatedStorage.Systems.Land.Air)
local Drawn = require(script.Drawn)
local Express = require(script.Express)
local Far = require(script.Far)
local Fold = require(ReplicatedStorage.Systems.Land.Fold)
local Front = require(ReplicatedStorage.Systems.Land.Front)
local Over = require(ReplicatedStorage.Systems.Land.Over)
local Frozen = require(script.Frozen)
local Snow = require(script.Snow)
local Golden = require(script.Golden)
local Glitter = require(script.Glitter)
local Ripples = require(script.Ripples)
local Grass = require(script.Grass)
local Hem = require(script.Hem)
local Hound = require(script.Hound)
local Litter = require(script.Litter)
local Lamps = require(script.Lamps)
local Roof = require(script.Roof)
local Sky = require(script.Sky)
local Stream = require(script.Stream)
local Toys = require(script.Toys)
local Tide = require(ReplicatedStorage.Systems.Land.Tide)
local SnowRule = require(ReplicatedStorage.Systems.Land.Snow)
local Cover = require(Players.LocalPlayer.PlayerScripts.Core.Cover)

local Land = { Name = "Land", Dependencies = { "Big" } }

local ctx: any
local stream: any
local hound: any
local rounds: { [string]: any } = {} -- grass that lies
local own = Over.new() -- places with a weather of their own
local express: any
local grass: any
local litter: any
local drawn: any
local sky: any
local lamps: any
local toys: any
local glitter: any
local ripples: any
local golden: any
local frozen: any
local snow: any
local near: { [string]: boolean } = {}

require(ReplicatedStorage.Systems.Land.Api)(Land)

-- The hour on this screen. Her first evening has a clock of its own (story, Story:Hour), until it meets the world's; the server's is the
-- world's always. What pictures and films ask for (Land:Ask) stands above both.
function Land:Hour(): number
	local Story = ctx:Get("Story")
	local own = if Story and Story.Hour then Story:Hour() else nil
	return own or Ground.Hour(ctx:Now())
end

function Land:Dark(): number
	return if sky then sky:Dark() else Air.dark(Land:Hour())
end

function Land:Water(x: number, z: number): number
	return Tide.at(x, z, ctx:Now())
end

function Land:Weather(land: string): string
	return ctx.Store:Get("global.Land.weather." .. land) or "clear"
end

function Land:Near(): { string }
	local list = {}
	for _, land in Lands.List do
		if near[land.id] then
			table.insert(list, land.id)
		end
	end
	return list
end

function Land:Root(key: string): any
	local row = Land:Thing(key)
	return row and stream:Root(row)
end

function Land:RootOf(row: any): any
	return stream:Root(row)
end

function Land:Lay(row: any, move: CFrame?)
	stream:Lay(row, move)
end

function Land:Touch(key: string): boolean
	return golden ~= nil and (golden:Touch(key) or toys:Touch(key))
end

function Land:Express(index: number): any
	return express and express:Car(index)
end

function Land:Settled(far: boolean?): boolean
	local all, shown = stream:Count()
	local _, wanted, coarse = 0, 1, 1
	if drawn then
		_, wanted, coarse = drawn:Count()
	end
	return all > 0 and shown > 0 and stream:Waiting() == 0 and wanted == 0 and (coarse == 0 or not far)
end

-- How the weather of a land came in: { x, z, at } | nil; shared/Front says how far it is.
function Land:Front(land: string): any
	return ctx.Store:Get("global.Land.fronts." .. land)
end

function Land:Over(name: string, ask: Over.Ask?)
	own:Set(name, ask)
end

-- What the weather is in this place now: clear until its front has passed.
function Land:WeatherAt(x: number, z: number): string
	local coat = own:At(x, z)
	if coat then
		return coat
	end
	local land = Lands.at(x, z)
	local front = Land:Front(land)
	if front and not Front.over(land, front, x, z, ctx:Now()) then
		return "clear"
	end
	return Land:Weather(land)
end

-- What her sky shows. What somebody has made is there for everybody; the sky's own weather belongs to an hour, and on her first evening she
-- has an hour of her own: golden light over a morning made the whole world cream (film of 24 Dec 2026), and the first time it rains for
-- her somebody has wrung out a cloud.
function Land:Sees(land: string): string
	local coat = Land:Weather(land)
	local front = Land:Front(land)
	if coat == "clear" or front and not front.own then
		return coat
	end
	local Story = ctx:Get("Story")
	if Story and Story.Hour and Story:Hour() or not Air.fits(land, coat, Land:Hour()) then
		return "clear"
	end
	return coat
end

function Land:Ask(hour: number?, coat: string?)
	sky:Ask(hour, coat)
end

function Land:Roof(id: string, room: any)
	local was = Roof.set(id, room)
	if grass and was then
		grass:Again(was.x, was.z, was.r)
	end
	if grass and room then
		grass:Again(room.x, room.z, room.r)
	end
end

function Land:Round(id: string, round: any)
	rounds[id] = round
	if grass then
		grass:Round(id, round)
	end
end

local function look()
	local camera = workspace.CurrentCamera
	local at = camera and camera.CFrame.Position or Vector3.zero
	for _, land in Lands.List do
		local away = math.max(math.abs(land.x - at.X), math.abs(land.z - at.Z)) - Lands.SIDE / 2
		if away < Config.NEAR and not near[land.id] and Lands.open(land.id) then
			near[land.id] = true
			ctx.Cue:Publish("Built", land.id)
		elseif away > Config.NEAR * 1.3 and near[land.id] then
			near[land.id] = nil
			ctx.Cue:Publish("Dropped", land.id)
		end
	end
end

function Land.Init(context)
	ctx = context
	lamps = Lamps.new(ctx)
	stream = Stream.new(ctx, {
		factor = function(row)
			if not row.key then
				return 1
			end
			local size = ctx:Get("Big"):Size(row.key, row.natural)
			return Rules.SIZES[size + 1].studs / Rules.SIZES[row.natural + 1].studs
		end,
		gone = function(key)
			return ctx.Store:Get("global.Land.gone." .. key) ~= nil
		end,
		taken = function(site)
			return (ctx.Store:Get("global.Home.sites") or {})[site] and true or false
		end,
		shown = function(one)
			lamps:Shown(one)
			if toys then
				toys:Shown(one)
			end
		end,
		hidden = function(one)
			lamps:Hidden(one)
			if toys then
				toys:Hidden(one)
			end
		end,
		moved = function(one, move)
			lamps:Moved(one, move)
		end,
		changed = function(one)
			if toys then
				toys:Changed(one)
			end
		end,
	})
	ctx.Cue:Subscribe("Big.Sized", function(key)
		if string.sub(key, 1, 2) == "t_" then
			stream:Again(key)
		end
	end)
	local homes: { [string]: boolean } = {}
	ctx.Store:Watch("global.Home.sites", function(now)
		for id, row in now or {} do
			local lives = row and true or false
			if lives ~= (homes[id] or false) then
				homes[id] = lives
				stream:Site(id)
			end
		end
	end)
	local gone = {}
	ctx.Store:Watch("global.Land.gone", function(now)
		local was = gone
		gone = table.clone(now or {})
		for key in was do
			if gone[key] == nil then
				stream:Again(key)
			end
		end
		for key in gone do
			if was[key] == nil then
				stream:Again(key)
			end
		end
	end)
end

-- A cloud is no floor: whoever comes down on one is thrown back towards the open lands, as often as it takes.
local thrown = 0
local function cloud()
	local Mount = ctx:Get("Mount")
	if not Mount or Mount:Busy() or os.clock() < thrown then
		return
	end
	local at = Mount:Place().Position
	-- Beyond the outer edge the water falls into the clouds: whoever swims out there is thrown back as well.
	local out = math.max(math.abs(at.X), math.abs(at.Z)) - Lands.HALF
	if out > Config.EDGE and out < 420 and at.Y > -60 and at.Y < 8 then
		local far = at.Magnitude
		thrown = os.clock() + 0.6
		Mount:Fling(Config.CLOUD[1], -at.X / far * Config.CLOUD[2], -at.Z / far * Config.CLOUD[2])
		ctx.Stage.Fx:Burst("splash", at, { size = 1 + 1.5 * Mount:Size() })
		ctx.Cue:Publish("Cloud")
		return
	end
	local wx, wz = Fold.back(at.X, at.Z)
	if wx and wz and at.Y < Ground.Floor(at.X, at.Z) + 3 then
		thrown = os.clock() + 0.6
		Mount:Fling(Config.CLOUD[1], wx * Config.CLOUD[2], wz * Config.CLOUD[2])
		ctx.Stage.Fx:Burst("feathers", at, { size = 1 + 1.5 * Mount:Size() })
		ctx.Cue:Publish("Cloud")
	end
end

-- What the camera looks at, when it looks at her: her back.
local BACK = { 1.5, 5, 16, 60 } -- studs over her feet, by size
local function seen(): Vector3?
	local Mount = ctx:Get("Mount")
	local at = Mount and Mount.Place and Mount:Place()
	return at and at.Position + Vector3.new(0, BACK[Mount:Size() + 1] or 5, 0)
end

-- How much snow lies by now on the land that has any: all see the same, for it began when the front came in. 0: none, or it goes.
local function fallen(): number
	if sky:Asked() then
		return if sky:Asked() == "frost" then 1 else 0
	end
	local most = 0
	for land in SnowRule.LANDS do
		if Lands.open(land) and Land:Sees(land) == "frost" then
			local front = Land:Front(land)
			most = math.max(most, Snow.fallen(if front then front.at + Front.SECONDS / 2 else 0, ctx:Now()))
		end
	end
	return most
end

-- Who treads it down: she first, then the others near by. { x, z, r }
local TREAD, BESIDE = 0.34, 130 -- a foot's share of her height; studs
local function feet(eye: Vector3): { any }
	local Mount = ctx:Get("Mount")
	local list = {}
	if not (Mount and Mount.Seen) then
		return list
	end
	local function add(user: number)
		local one = Mount:Seen(user)
		if
			one
			and (one.at - eye).Magnitude < BESIDE
			and one.at.Y - Ground.Height(one.at.X, one.at.Z) < 1.5
		then
			table.insert(list, { x = one.at.X, z = one.at.Z, r = math.max(1, one.tall * TREAD) })
		end
	end
	add(ctx.Player.UserId)
	for _, player in Players:GetPlayers() do
		if player ~= ctx.Player then
			add(player.UserId)
		end
	end
	return list
end

-- The shape of the whole map under the real ground, a little every frame: four tiles, because only the one that the eye is over is
-- surely drawn on a weak machine (labs/openland).
local function shell()
	local folder = Instance.new("Folder")
	folder.Name = "FarLand"
	folder.Parent = workspace
	local more = Cover.Work(0.001, 0.006)
	for _, x in { -2048, 0 } do
		for _, z in { -2048, 0 } do
			local tile = {
				sink = 8,
				rest = function()
					if not more() then
						task.wait()
						more = Cover.Work(0.001, 0.006)
					end
				end,
			}
			-- When all live meshes of this client are taken just now, it asks again: without these there is nothing behind the terrain.
			for try = 1, 6 do
				local ok, part = pcall(Far.tile, x, z, 2048, 64, tile)
				if ok then
					part.Parent = folder
					break
				end
				warn("[land] the far shape of the map has to wait: " .. tostring(part))
				task.wait(2 ^ try)
			end
		end
	end
end

function Land.Start()
	if ctx.Critters.Floor then -- everybody who walks stays on it and leans into the slope
		ctx.Critters.Floor(function(x, z)
			return Land:Height(x, z)
		end)
	end
	ctx.Store:WhenReady(function()
		task.delay(Config.SHELL, shell)
		ctx:OnStep(look, { name = "Near", hz = 2 })
		ctx:OnStep(cloud, { name = "Cloud", hz = 15 })
		hound = Hound.new(ctx)
		express = Express.new(ctx)
		grass = Grass.new(ctx)
		litter = Litter.new(ctx)
		Land._grass, Land._litter = grass, litter -- for specs
		Land._stream = stream
		for id, round in rounds do
			grass:Round(id, round)
		end
		toys = Toys.new(ctx, stream)
		Land._toys = toys -- for specs
		ctx:OnStep(function(dt)
			toys:Step(dt, ctx.Stage.Beat())
		end, { name = "Toys" })
		golden = Golden.new(ctx, stream)
		Land._golden = golden -- for specs
		ctx.Net:On("Touched", function(fact)
			golden:Play(fact)
		end)
		ctx:OnStep(function()
			golden:Look()
		end, { name = "Golden", hz = 6 })
		drawn = Drawn.new(ctx)
		glitter = Glitter.new(ctx)
		ripples = Ripples.new()
		frozen = Frozen.new(ctx)
		snow = Snow.new(ctx)
		Land._snow = snow -- for specs
		local hem = Hem.new(ctx)
		Land._hem = hem -- for specs
		ctx:OnStep(function(dt)
			local camera = workspace.CurrentCamera
			if camera then
				hem:Step(camera.CFrame.Position, dt)
			end
		end, { name = "Hem", hz = 10 })
		sky = Sky.new(ctx, function()
			return Land:Hour()
		end, function(land)
			return Land:Sees(land)
		end, function(land)
			return Land:Front(land)
		end, function(x, z)
			return own:At(x, z)
		end)
		ctx:OnStep(function()
			local camera = workspace.CurrentCamera
			if camera then
				local hour, eye = sky:Hour(), camera.CFrame.Position
				lamps:Step(sky:Dark(), eye)
				drawn:Night(sky:Dark())
				local ice = sky:Ice()
				-- a matt sheet has no strokes of light on it
				glitter:Step(eye, Air.dark(hour) * (1 - ice), Air.golden(hour), 1 - ice)
				frozen:Step(eye, ice, ctx:Now())
			end
		end, { name = "Lamps", hz = 3 })
		ctx:OnStep(function()
			local camera = workspace.CurrentCamera
			if camera then
				drawn:Step(camera.CFrame.Position)
				drawn:Waves(ctx:Now(), sky:Ice())
				ripples:Step(camera.CFrame.Position, ctx:Now(), sky:Ice())
			end
		end, { name = "Drawn", hz = 15 })
		ctx:OnStep(function(dt)
			Dog.set(ctx:Now())
			stream:Step()
			local camera = workspace.CurrentCamera
			if camera then
				hound:Step(ctx:Now(), ctx.Stage.Beat(), camera.CFrame.Position)
				stream:Float(ctx:Now())
				stream:Aside(camera.CFrame.Position, dt)
				golden:Step(dt)
				grass:Step(camera.CFrame.Position, dt, seen())
				local Mount = ctx:Get("Mount")
				local at = Mount and Mount.Place and Mount:Place()
				litter:Step(at and at.Position, if at then Mount:Size() else 3, dt)
				sky:Step(dt, camera.CFrame)
			end
		end, { name = "Stream" })
		ctx:OnStep(function(dt)
			local camera = workspace.CurrentCamera
			local much = fallen()
			if camera and (much > 0 or snow:Deep() > 0) then
				local eye = camera.CFrame.Position
				snow:Step(eye, feet(eye), much, dt)
			end
		end, { name = "Snow" })
		ctx:OnStep(function()
			local camera = workspace.CurrentCamera
			if camera then
				express:Step(ctx:Now(), ctx.Stage.Beat(), camera.CFrame.Position, hound.Pose)
			end
		end, { name = "Express" })
	end)
end

return Land
