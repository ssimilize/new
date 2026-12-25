--[[
	Clouds, client: draws the clouds of the lands near by (Puff), and is the long arm of whoever is as big as a hill (Touch). Where one is
	follows from its row and the time (shared/Sky); one that is held is where its giant is.

	Hears     Net Wrung, Heart; the jump button beside a cloud bats it too (pad and keys)
	Asks      Mount: Place Seen Size Busy Body      Hud: Offer
	API
	  Clouds:Near() -> id | nil          the one she could touch now
	  Clouds:Held() -> id | nil          the one in my paws
	  Clouds:Where(id) -> Vector3 | nil  where one sees it
	  Clouds:Eared(land) -> id | nil     the one with two ears (Ears)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Front = require(ReplicatedStorage.Systems.Land.Front)
local Lands = require(ReplicatedStorage.Content.Lands)
local Skies = require(ReplicatedStorage.Content.Skies)
local Shared = ReplicatedStorage.Systems.Clouds
local Config = require(Shared.Config)
local Sky = require(Shared.Sky)
local Ears = require(script.Ears)
local Glass = require(script.Glass)
local Nose = require(script.Nose)
local Puff = require(script.Puff)
local Touch = require(script.Touch)

local Clouds = { Name = "Clouds", Dependencies = { "Mount" }, OptionalDependencies = { "Hud" } }

local FAR = 1700 -- studs from the camera to where one is still drawn
local DREAMS = 400 -- and from where on one that sleeps is only moved now and then
local TALL = 60 -- studs: below that nobody has a cloud between her paws, whatever the server still says
local R = 34 -- so thick is it for a finger

local ctx: any, Mount: any
local puffs: { [string]: any } = {}
local ears: { [string]: any } = {}
local pushes: { [string]: number } = {} -- [id] = how often it was pushed, as far as I have heard it giggle
local tickled: { [string]: number } = {}
local spots: { [string]: Vector3 } = {}
local touch: any = nil
local glass: any = nil
local near: string? = nil
local offered: { id: string, away: () -> () }? = nil
local laughs: { [string]: number } = {}
local gulps: { [string]: number } = {} -- [id] = the second of its drink one has heard
local wrung: string? = nil -- the one I am twisting
local hearts = 0
local batted: { [string]: number } = {} -- [id] = my last bat
local twisted = 0 -- when I last wrung
local smells: Vector3?, smelt = nil, 0 -- what the one in my paws could drink, and when it last looked
local told, met = 0, 0 -- the front I have heard coming; when two last met

local function rows(): { [string]: any }
	return ctx.Store:Get("global.Clouds.clouds") or {}
end

function Clouds:Near(): string?
	return near
end

function Clouds:Held(): string?
	for id, row in rows() do
		if row.by and table.find(row.by, ctx.Player.UserId) then
			return id
		end
	end
	return nil
end

function Clouds:Where(id: string): Vector3?
	return spots[id]
end

function Clouds:Eared(land: string): string?
	for id, row in rows() do
		if row.land == land and row.ears then
			return id
		end
	end
	return nil
end

-- Does this land take no other weather just now?
local function tired(land: string?, now: number): boolean
	local rain = land and ctx.Store:Get("global.Clouds.rain." .. land)
	return rain ~= nil and rain ~= false and now < rain.till + Config.REST
end

local function giant(): boolean
	return Mount:Size() == 3 and not Mount:Busy()
end

-- Feet and the way she looks, of anybody who rides here.
local function rider(user: number): (Vector3?, Vector3, number)
	local seen = Mount:Seen(user)
	if not seen then
		return nil, Vector3.zAxis, 0
	end
	if user == ctx.Player.UserId then
		return seen.at, Mount:Place().LookVector, seen.tall
	end
	local other = Players:GetPlayerByUserId(user)
	local root = other and other.Character and other.Character:FindFirstChild("HumanoidRootPart")
	return seen.at, if root then root.CFrame.LookVector else Vector3.zAxis, seen.tall
end

-- Between her paws: before her breast, higher while she runs.
local function paws(user: number): (Vector3?, Vector3)
	local at, look, tall = rider(user)
	if not at or tall < TALL then
		return nil, look
	end
	return at + look * tall * 0.52 + Vector3.new(0, tall * 0.34, 0), look
end

local function act(name: string, options: any?)
	local body = Mount:Body()
	if body then
		body:Do(name, options)
	end
end

local function bat(id: string)
	local at, feet, now = spots[id], Mount:Place(), ctx:Now()
	if not at or now - (batted[id] or 0) < Config.BAT then
		return
	end
	batted[id] = now
	local way = (at - feet.Position) * Vector3.new(1, 0, 1)
	way = if way.Magnitude > 20 then way.Unit else feet.LookVector
	local puff = puffs[id]
	if puff then
		puff:Kick("bat")
	end
	act("shove", { seconds = 0.5 })
	local land = Lands.ById[rows()[id].land]
	ctx.Stage.Sound:Play("cloud.pat", { stuff = land.stuff, at = at })
	ctx.Stage.Fx:Burst("feathers", at - way * 20, { size = 12 })
	ctx.Stage.Buzz("light")
	task.spawn(function()
		ctx.Net:Request("Bat", { id = id, x = way.X, z = way.Z })
	end)
end

local function wring(id: string)
	if ctx:Now() - twisted < Config.WRING then
		return
	end
	twisted = ctx:Now()
	local puff = puffs[id]
	if puff then
		puff:Kick("wring")
	end
	act("shake", { seconds = Config.WRING })
	ctx.Stage.Sound:Play("cloud.wring", { at = spots[id] })
	wrung = id
	task.spawn(function()
		local ok, why = ctx.Net:Request("Wring")
		if ok and why.later then
			why = "The last weather still hangs in the air here."
		elseif ok then
			return
		end
		if wrung == id then
			wrung = nil -- nothing came of it: when somebody else wrings this one, it is to be heard
		end
		if why and spots[id] then
			ctx.Stage.Fx:Pop(ctx.UI.Say(why), spots[id] + Vector3.new(0, 34, 0), { size = 0.7, life = 2 })
		end
	end)
end

local function take(id: string)
	local puff = puffs[id]
	if puff then
		puff:Kick("take")
	end
	ctx.Stage.Sound:Play("cloud.take", { at = spots[id] })
	ctx.Stage.Buzz("light")
	task.spawn(function()
		ctx.Net:Request("Take", { id = id })
	end)
end

local function drop(id: string)
	local puff = puffs[id]
	if puff then
		puff:Kick("drop")
	end
	ctx.Stage.Sound:Play("cloud.drop", { at = spots[id] })
	task.spawn(function()
		ctx.Net:Request("Drop")
	end)
end

local function tap(id: string)
	if not giant() then
		return
	elseif Clouds:Held() == id then
		wring(id)
	else
		bat(id)
	end
end

local function hold(id: string)
	if not giant() then
		return
	elseif Clouds:Held() == id then
		drop(id)
	else
		take(id)
	end
end

local function reach(id: string): number
	local at, feet = spots[id], Mount:Place()
	local head = feet.Position + feet.LookVector * Config.HEAD
	return ((at - head) * Vector3.new(1, 0, 1)).Magnitude
end

local function under(origin: Vector3, direction: Vector3): string?
	if not giant() then
		return nil
	end
	local held, best, far = Clouds:Held(), nil, math.huge
	for id, at in spots do
		if id == held or not held and reach(id) <= Config.REACH then
			local along = (at - origin):Dot(direction)
			if along > 0 and (origin + direction * along - at).Magnitude < R and along < far then
				best, far = id, along
			end
		end
	end
	return best
end

-- With a button, for whoever has no finger to rest on it: take, let go, and when it is full: wring. Where the land takes no weather
-- there is no drop to press; she can let it go, or carry it on.
local function offer(id: string?, row: any, now: number, land: string?)
	local Hud = ctx:Get("Hud")
	if not Hud then
		return
	end
	local does = if not id or Clouds:Held() ~= id
		then "take"
		elseif Sky.full(row, now) >= 1 and not tired(land, now) then "wring"
		else "drop"
	local key = if id then id .. does else ""
	if offered and offered.id == key then
		return
	elseif offered then
		offered.away()
		offered = nil
	end
	if not id then
		return
	end
	offered = {
		id = key,
		away = Hud:Offer("clouds", {
			icon = if does == "wring" then "drop" elseif does == "drop" then "hand" else "cloud",
			at = function()
				return spots[id]
			end,
			reach = 400,
			order = 2,
			fn = function()
				if does == "wring" then
					wring(id)
				elseif does == "drop" then
					drop(id)
				else
					take(id)
				end
			end,
		}),
	}
end

-- While it drinks: a gulp a second, and the monsters of this land begin to get their other coat ready.
local function drink(id: string, row: any, full: number, here: boolean)
	if row.since == false or not row.coat then
		gulps[id] = nil
		return
	end
	local gulp = math.min(8, math.floor(full * 8) + 1)
	if gulps[id] == gulp or full >= 1 and gulps[id] == nil then
		return
	end
	gulps[id] = gulp
	ctx.Stage.Sound:Play("cloud.drink", { count = gulp, at = spots[id] })
	if here and ctx.Critters and ctx.Critters.Ahead then
		ctx.Critters.Ahead(row.coat, 20)
	end
end

-- The wall of colour, a breath before it is here.
local function listen(now: number, me: Vector3, land: string?)
	local Land = ctx:Get("Land")
	local front = land and Land and Land.Front and Land:Front(land)
	if front and front.at ~= told and now >= Front.reaches(land :: string, front, me.X, me.Z) - 1.1 then
		told = front.at
		if now < Front.reaches(land :: string, front, me.X, me.Z) + 0.5 then
			ctx.Stage.Sound:Play("cloud.front", { at = me })
		end
	end
end

local function lost(id: string)
	if ears[id] then
		ears[id]:Destroy()
		ears[id] = nil
	end
end

-- Two ears and a shadow with four feet; it giggles when it is pushed.
local function prick(id: string, row: any, now: number, dt: number, eye: Vector3, speed: number, puff: any)
	if not row.ears then
		pushes[id] = nil
		return lost(id)
	end
	if row.ears > (pushes[id] or row.ears) then
		tickled[id] = now
		ctx.Stage.Sound:Play("giggle", { at = spots[id], pitch = 0.75 })
	end
	pushes[id] = row.ears
	local Land = ctx:Get("Land")
	if not Land then
		return
	elseif not ears[id] then
		ears[id] = Ears.new(ctx, puff, row.land)
	end
	-- where it drifts to, however slowly
	local ax, _, az = Sky.at(row, now)
	local bx, _, bz = Sky.at(row, now - 0.5)
	local way = Vector3.new(ax - bx, 0, az - bz)
	ears[id]:Step(dt, {
		eye = eye,
		speed = speed,
		way = if way.Magnitude > 0.05 then way.Unit else Vector3.zero,
		held = row.by ~= false,
		waits = row.low ~= false and speed <= 1,
		tickled = math.clamp(1 - (now - (tickled[id] or 0)) / 2.2, 0, 1),
		ground = function(x: number, z: number): number
			return math.max(Land:Floor(x, z), Land:Water(x, z))
		end,
	})
end

local function meet(now: number, all: { [string]: any })
	if now - met < 1.5 then
		return
	end
	for a, one in all do
		for b, other in all do
			if a < b and one.land == other.land and spots[a] and spots[b] and not one.by and not other.by then
				local gap = ((spots[a] - spots[b]) * Vector3.new(1, 0, 1)).Magnitude
				local moves = not Sky.rests(one, now) or not Sky.rests(other, now)
				if moves and gap < Config.TOUCH + 4 then
					met = now
					ctx.Stage.Sound:Play("cloud.meet", { at = (spots[a] + spots[b]) / 2 })
					return
				end
			end
		end
	end
end

local function step(dt: number)
	local now, all = ctx:Now(), rows()
	local camera = Workspace.CurrentCamera
	local eye = camera and camera.CFrame.Position or Vector3.zero
	local mine, best, close = giant(), nil, Config.REACH
	local me = Mount:Place().Position
	local here = Lands.at(me.X, me.Z)
	local own = Clouds:Held()
	if not own then
		smells, smelt = nil, 0
	elseif now - smelt > 0.5 then
		smells, smelt = Nose.find(ctx, me, now), now
	end
	for id, row in all do
		local x, y, z, speed = Sky.at(row, now)
		local at, front = Vector3.new(x, y, z), (eye - Vector3.new(x, y, z)) * Vector3.new(1, 0, 1)
		if row.by then
			local spot, look = paws(row.by[1])
			if spot then
				at, front, speed = spot, look, 0
				local to = if id == own and smells
					then (smells - spot) * Vector3.new(1, 0, 1)
					else Vector3.zero
				front = if to.Magnitude > 60 then to else front
			elseif spots[id] then -- she is small again: up it goes, where it was
				at = Vector3.new(spots[id].X, y, spots[id].Z)
			end
		end
		spots[id] = at
		local puff = puffs[id]
		if (at - eye).Magnitude > FAR then
			lost(id)
			if puff then
				puff:Destroy()
				puffs[id] = nil
			end
			continue
		elseif not puff then
			puff = Puff.new(ctx, row.land)
			puffs[id] = puff
		end
		local full = Sky.full(row, now)
		local drinks = row.since ~= false and full < 1
		local way = Vector3.zAxis
		if speed > 1 then
			local bx, _, bz = Sky.at(row, now - 0.05)
			local moved = Vector3.new(x - bx, 0, z - bz)
			way = if moved.Magnitude > 0.01 then moved.Unit else way
		end
		if row.full >= 1 and row.by == false and speed > 1 then
			laughs[id] = now
		end
		local sky = row.coat and Skies.ByCoat[row.coat]
		local mood = "sleep"
		if drinks or full >= 1 and not row.by then
			mood = "laugh"
		elseif row.by and full >= 1 then
			mood = if id == own and tired(here, now) then "oh" else "laugh"
		elseif row.by then
			mood = if id ~= own or smells then "oh" else "sleep"
		elseif speed > 1 then
			mood = if row.ears then "laugh" else "oh"
		end
		local see = {
			at = at,
			front = front,
			size = if row.by and #row.by >= 2 then 1.6 else 1,
			speed = speed,
			way = way,
			full = full,
			dye = sky and sky.dye,
			mood = mood,
			drinks = drinks,
		}
		if
			mood ~= "sleep"
			or row.by
			or row.ears
			or (at - eye).Magnitude < DREAMS
			or not puff:Rest(dt, see)
		then
			puff:Step(dt, see)
		end
		spots[id] = puff.at
		prick(id, row, now, dt, eye, speed, puff)
		drink(id, row, full, row.land == here)
		if mine then
			local far = if row.by and table.find(row.by, ctx.Player.UserId) then -1 else reach(id)
			if far < close and (far < 0 or not row.by or #row.by < 2) then
				best, close = id, far
			end
		end
	end
	listen(now, me, here)
	meet(now, all)
	near = best
	offer(best, best and all[best], now, here)
	if touch then
		touch:Step(dt)
	end
	if glass then
		glass:Step(now)
	end
end

function Clouds.Init(context)
	ctx = context
	Mount = ctx:Get("Mount")
end

function Clouds.Start()
	glass = Glass.new(ctx, Mount)
	touch = Touch.new({ at = under, tap = tap, hold = hold })
	ctx.Bin:Add(UserInputService.JumpRequest:Connect(function()
		local id, own = near, Clouds:Held()
		if not id or not giant() then
			return
		elseif own then
			-- A white one makes a shower; one that has drunk is not spilt by a jump.
			if Sky.full(rows()[own], ctx:Now()) <= 0 then
				wring(own)
			end
			return
		end
		local feet = Mount:Place()
		local to = (spots[id] - feet.Position) * Vector3.new(1, 0, 1)
		if to.Magnitude < 20 or to.Unit:Dot(feet.LookVector) > 0.3 then
			bat(id)
		end
	end))
	ctx.Net:On("Wrung", function(what)
		local at = spots[what.id] or Vector3.new(what.x, 60, what.z)
		local sky = what.coat and Skies.ByCoat[what.coat]
		local Stage = ctx.Stage
		local puff = puffs[what.id]
		if puff then
			puff:Kick("wring")
		end
		Stage.Fx:Burst("splash", at - Vector3.new(0, 26, 0), { size = 30, colour = sky and sky.dye[1] })
		if not sky then
			Stage.Sound:Play("splash", { at = at, pitch = 0.5 })
		elseif what.id ~= wrung then -- my own twisting is to be heard already
			Stage.Sound:Play("cloud.wring", { at = at })
		end
		wrung = nil
		if sky then
			-- a skyburst is made for a hill already: three rings over each other, the sky between them stays blue
			for n, colour in sky.dye do
				Stage.Fx:Burst(
					"skyburst",
					at + Vector3.new(0, n * 14 - 20, 0),
					{ size = 0.35 + n * 0.12, colour = colour }
				)
			end
			Stage.Camera:Shake(0.5, at)
		end
	end)
	ctx.Net:On("Heart", function(what)
		local at = rider(what.to)
		if at then
			ctx.Stage.Fx:Burst("hearts", at + Vector3.new(0, 100, 0), { size = 12 })
		end
		hearts += 1
		ctx.Stage.Sound:Play("cloud.thanks", { count = math.min(hearts, 12) })
	end)
	ctx:OnStep(step, { name = "Clouds" })
	ctx.Bin:Add(function()
		if offered then
			offered.away()
			offered = nil
		end
		touch:Destroy()
		glass:Destroy()
		for id in ears do
			lost(id)
		end
		for id, puff in puffs do
			puff:Destroy()
			puffs[id] = nil
		end
		table.clear(spots)
	end)
end

return Clouds
