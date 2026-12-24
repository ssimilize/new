--[[
	Clouds, client: draws the clouds of the lands near by (Puff), and is the long arm of whoever is as big as a hill (Touch). Where one is
	follows from its row and the time (shared/Sky); one that is held is where its giant is.

	Hears     Net Wrung, Heart; the jump button beside a cloud bats it too (pad and keys)
	Asks      Mount: Place Seen Size Busy Body      Hud: Offer
	API
	  Clouds:Near() -> id | nil          the one she could touch now
	  Clouds:Held() -> id | nil          the one in my paws
	  Clouds:Where(id) -> Vector3 | nil  where one sees it
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Skies = require(ReplicatedStorage.Content.Skies)
local Shared = ReplicatedStorage.Systems.Clouds
local Config = require(Shared.Config)
local Sky = require(Shared.Sky)
local Puff = require(script.Puff)
local Touch = require(script.Touch)

local Clouds = { Name = "Clouds", Dependencies = { "Mount" }, OptionalDependencies = { "Hud" } }

local FAR = 1700 -- studs from the camera to where one is still drawn
local R = 34 -- so thick is it for a finger

local ctx: any, Mount: any
local puffs: { [string]: any } = {}
local spots: { [string]: Vector3 } = {}
local touch: any = nil
local near: string? = nil
local offered: { id: string, away: () -> () }? = nil
local laughs: { [string]: number } = {}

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
	if not at then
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
	local at, feet = spots[id], Mount:Place()
	if not at then
		return
	end
	local way = (at - feet.Position) * Vector3.new(1, 0, 1)
	way = if way.Magnitude > 20 then way.Unit else feet.LookVector
	local puff = puffs[id]
	if puff then
		puff:Kick("bat")
	end
	act("shove", { seconds = 0.5 })
	ctx.Stage.Sound:Play("bounce", { at = at, pitch = 0.6 })
	ctx.Stage.Fx:Burst("feathers", at - way * 20, { size = 12 })
	ctx.Stage.Buzz("light")
	task.spawn(function()
		ctx.Net:Request("Bat", { id = id, x = way.X, z = way.Z })
	end)
end

local function wring(id: string)
	local puff = puffs[id]
	if puff then
		puff:Kick("wring")
	end
	act("shake", { seconds = Config.WRING })
	ctx.Stage.Sound:Play("squeak", { at = spots[id], pitch = 0.4 })
	task.spawn(function()
		local ok, why = ctx.Net:Request("Wring")
		if not ok and why then
			ctx.UI.Say(why)
		end
	end)
end

local function take(id: string)
	local puff = puffs[id]
	if puff then
		puff:Kick("take")
	end
	ctx.Stage.Sound:Play("squeak", { at = spots[id], pitch = 0.7 })
	ctx.Stage.Buzz("light")
	task.spawn(function()
		ctx.Net:Request("Take", { id = id })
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
		puffs[id]:Kick("drop")
		ctx.Stage.Sound:Play("breath", { at = spots[id] })
		task.spawn(function()
			ctx.Net:Request("Drop")
		end)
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

local function offer(id: string?, row: any, now: number)
	local Hud = ctx:Get("Hud")
	if not Hud then
		return
	end
	local held = id ~= nil and row.by ~= false
	local key = if id then id .. tostring(held) else ""
	if offered and offered.id == key then
		return
	elseif offered then
		offered.away()
		offered = nil
	end
	-- One in her paws asks for something only when it is full.
	if not id or held and Sky.full(row, now) < 1 then
		return
	end
	offered = {
		id = key,
		away = Hud:Offer("clouds", {
			icon = if held then "drop" else "cloud",
			at = function()
				return spots[id]
			end,
			reach = 400,
			order = 2,
			fn = function()
				if held then
					wring(id)
				else
					take(id)
				end
			end,
		}),
	}
end

local function step(dt: number)
	local now, all = ctx:Now(), rows()
	local camera = Workspace.CurrentCamera
	local eye = camera and camera.CFrame.Position or Vector3.zero
	local mine, best, close = giant(), nil, Config.REACH
	for id, row in all do
		local x, y, z, speed = Sky.at(row, now)
		local at, front = Vector3.new(x, y, z), (eye - Vector3.new(x, y, z)) * Vector3.new(1, 0, 1)
		if row.by then
			local spot, look = paws(row.by[1])
			if spot then
				at, front, speed = spot, look, 0
			end
		end
		spots[id] = at
		local puff = puffs[id]
		if (at - eye).Magnitude > FAR then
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
		puff:Step(dt, {
			at = at,
			front = front,
			size = if row.by and #row.by >= 2 then 1.6 else 1,
			speed = speed,
			way = way,
			full = full,
			dye = sky and sky.dye,
			mood = if drinks or full >= 1 then "laugh" elseif row.by or speed > 1 then "oh" else "sleep",
			drinks = drinks,
		})
		spots[id] = puff.at
		if mine then
			local far = if row.by and table.find(row.by, ctx.Player.UserId) then -1 else reach(id)
			if far < close and (far < 0 or not row.by or #row.by < 2) then
				best, close = id, far
			end
		end
	end
	near = best
	offer(best, best and all[best], now)
	if touch then
		touch:Step(dt)
	end
end

function Clouds.Init(context)
	ctx = context
	Mount = ctx:Get("Mount")
end

function Clouds.Start()
	touch = Touch.new({ at = under, tap = tap, hold = hold })
	ctx.Bin:Add(UserInputService.JumpRequest:Connect(function()
		local id = near
		if id and giant() and not Clouds:Held() then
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
		Stage.Sound:Play("splash", { at = at, pitch = 0.5 })
		if sky then
			for n, colour in sky.dye do
				Stage.Fx:Burst(
					"skyburst",
					at + Vector3.new(0, n * 14 - 20, 0),
					{ size = 10 + n * 4, colour = colour }
				)
			end
			Stage.Sound:Play("fanfare", { at = at })
			Stage.Camera:Shake(0.5, at)
		end
	end)
	ctx.Net:On("Heart", function(what)
		local at = rider(what.to)
		if at then
			ctx.Stage.Fx:Burst("hearts", at + Vector3.new(0, 100, 0), { size = 12 })
		end
		ctx.Stage.Sound:Play("heart")
	end)
	ctx:OnStep(step, { name = "Clouds" })
	ctx.Bin:Add(function()
		if offered then
			offered.away()
			offered = nil
		end
		touch:Destroy()
		for id, puff in puffs do
			puff:Destroy()
			puffs[id] = nil
		end
		table.clear(spots)
	end)
end

return Clouds
