--[[
	Stowaway, client: the leaf with legs on the back of my giant, the pin at the nearest water, and the bath.

	Hears     Slip, Found       Store   session.Stowaway.row
	Asks      Mount (Body, Size), Land (Floor, Height), Hud (Mark, Finger), Folk (Thing)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Stowaway.Config)
local Rules = require(ReplicatedStorage.Systems.Stowaway.Rules)

type Any = any

local Stowaway = { Name = "Stowaway", Dependencies = { "Mount", "Folk" } }

local ctx: Any
local row: Any = false
local leaf: Any = nil -- a thing of the Kit
local time, itch, idle = 0, 2, 0
local was = 1 -- where it was a frame ago, to know which way it runs
local high = false -- it sat on her head a moment ago
local pin: Any = nil
local finger: Any = nil
local pinned: { x: number, z: number }? = nil

local SCRATCH = 13 -- seconds between two times she scratches
local WAITS = 9 -- seconds in the water without doing anything: then a finger shows it
local V3 = Vector3.new

local function rest(name: string)
	if name == "pin" and pin then
		pin()
		pin, pinned = nil, nil
	elseif name == "finger" and finger then
		finger()
		finger = nil
	end
end

local function away()
	if leaf then
		leaf:Destroy()
		leaf = nil
	end
	rest("pin")
	rest("finger")
end

-- Over her from between the ears (0) to the tail (1), a little to and fro.
local function spot(critter: Any, share: number): CFrame
	local head, back = critter:Local("head"), critter:Local("back")
	local long = back.Position - head.Position
	local tail = back.Position + V3(long.X, -0.22 * critter.height, long.Z) * 0.75
	local a, b, c = head.Position, back.Position + V3(0, 0.05 * critter.height, 0), tail
	local at = a:Lerp(b, share):Lerp(b:Lerp(c, share), share)
	local side = 0.07 * critter.height * math.sin(share * 11)
	return critter.place * CFrame.new(at + V3(side, 0, 0))
end

-- How large it is on her: seen from afar on a hill, and almost its real self at the end.
local function large(critter: Any): number
	return math.clamp(critter.height * 0.045, 0.45, 3.4)
end

local function water(feet: Vector3)
	local Hud, Land = ctx:Get("Hud"), ctx:Get("Land")
	if pin or not Hud or not Land then
		return
	end
	local x, z = Rules.water(feet.X, feet.Z, function(px, pz)
		return Land:Floor(px, pz)
	end)
	if x and z then
		pinned = { x = x, z = z }
		pin = Hud:Mark("stowaway", { icon = "drop", x = x, z = z, y = 0, up = 10, order = 6 })
	end
end

local function point(size: number)
	local Hud = ctx:Get("Hud")
	if Hud and Hud.Finger and not finger then
		finger = Hud:Finger("tap", size, 0)
	end
end

local function sits(critter: Any, dt: number)
	local now = ctx:Now()
	local share = Rules.at(row, now)
	local place = spot(critter, share)
	local on = Rules.dry(share)
	local way = share - was
	was = share
	local yaw = if math.abs(way) < 1e-5 then 0 elseif way > 0 then math.pi else 0
	local scale = large(critter)
	local hop = math.abs(math.sin(time * 17)) * 0.25 * math.min(1, math.abs(way) / math.max(dt, 1e-3) * 3)
	if on and row.wet then
		hop = math.abs(math.sin(time * 8)) * 0.7 -- here I am, now!
	end
	-- Its face looks where it runs; critters look along -Z, things along +Z.
	leaf:At(
		place
			* CFrame.Angles(0, math.pi + yaw, 0)
			* CFrame.new(0, hop * scale, 0)
			* CFrame.Angles(0, 0, 0.16 * math.sin(time * 17)),
		scale
	)
	if on ~= high then
		high = on
		if on then
			ctx.Stage.Sound:Play("asks", {
				at = place.Position,
				pitch = 1.7,
				volume = if row.wet then 0.9 else 0.35,
			})
			if row.wet then
				ctx.Stage.Fx:Burst("sparkle", place.Position, { size = scale })
			end
		end
	end
	if row.wet then
		idle += dt
		if idle > WAITS and on then
			point(row.level - 1)
		elseif finger and not on then
			rest("finger")
		end
	end
end

-- It has fallen in: it sits on the water beside her and waves until she is large again.
local function floats(critter: Any)
	local me = critter.place
	local far = math.clamp(critter.height * 0.9, 5, 40)
	local at = me * CFrame.new(far, 0, -far * 0.6)
	local Land = ctx:Get("Land")
	local floor = if Land then Land:Floor(at.X, at.Z) else 0
	local scale = large(critter) * 1.5
	leaf:At(
		CFrame.new(at.X, math.max(0, floor) + 0.12 * math.sin(time * 2.3) * scale, at.Z)
			* CFrame.Angles(0, time * 0.5, 0)
			* CFrame.Angles(0.14 * math.sin(time * 2.9), 0, 0.2 * math.sin(time * 2.1)),
		scale
	)
	if idle > 4 then
		point(row.level)
	end
end

local function peeps(critter: Any)
	local scale = large(critter)
	local beat = time % 2.4
	local twitch = if beat < 0.5 then math.sin(beat * 38) * (0.5 - beat) * 0.9 else 0
	leaf:At(
		spot(critter, 0.62)
			* CFrame.new(0, (-0.45 + 0.35 * math.max(0, math.sin(time * 0.8))) * scale, 0)
			* CFrame.Angles(0, math.pi, twitch),
		scale
	)
end

local function step(dt: number)
	if not row then
		return
	end
	local Mount = ctx:Get("Mount")
	local critter = Mount:Body()
	if not critter or not critter.place then
		return
	end
	time += dt
	if not leaf then
		leaf = ctx:Get("Folk"):Thing("folk/stow_leaf", workspace, { shadow = true })
	end
	local size = Mount:Size()
	if size == row.level then
		leaf:Show(true)
		sits(critter, dt)
	elseif size < row.level and row.wet then
		idle += dt
		leaf:Show(true)
		floats(critter)
	else
		-- On dry land it sits deep in the fur, and still its tip looks out and twitches: one finds it by looking, never by luck.
		leaf:Show(true)
		peeps(critter)
	end
	if row.wet then
		rest("pin")
		return
	end
	rest("finger")
	itch -= dt
	if itch <= 0 and size == row.level then
		itch = SCRATCH
		critter:Do("shake", { seconds = 1.2 })
		ctx.Stage.Sound:Play("giggle", { at = critter.place.Position, pitch = 1.5, volume = 0.6 })
		if pinned and (V3(pinned.x, 0, pinned.z) - critter.place.Position).Magnitude > Config.LOOK * 1.3 then
			rest("pin") -- she has walked on: there is water nearer than that
		end
		water(critter.place.Position)
	end
end

local function changed(now: Any)
	local before = row
	row = now or false
	if not row then
		away()
		return
	end
	if not before or before.level ~= row.level or before.slips ~= row.slips then
		idle = 0
		rest("finger")
	end
	if before and before.level > row.level then
		-- It worked: a wave runs off her, and the leaf shakes itself.
		local critter = ctx:Get("Mount"):Body()
		if critter then
			ctx.Stage.Fx:Burst("splash", critter.place.Position, { size = 1 + critter.height * 0.04 })
			ctx.Stage.Sound:Play("splash", { at = critter.place.Position })
			ctx.Stage.Sound:Play("sneeze", { at = critter.place.Position, pitch = 1.6 })
		end
	end
end

function Stowaway.Init(context)
	ctx = context
	ctx.Net:On("Slip", function()
		local critter = ctx:Get("Mount"):Body()
		if critter then
			ctx.Stage.Fx:Burst("splash", critter.place.Position, { size = 1 })
			ctx.Stage.Sound:Play("splash", { at = critter.place.Position, pitch = 1.4 })
			ctx.Stage.Sound:Play("giggle", { at = critter.place.Position, pitch = 1.6 })
		end
	end)
	ctx.Net:On("Found", function(told)
		local critter = ctx:Get("Mount"):Body()
		if critter then
			local at = critter.place.Position + V3(0, critter.height, 0)
			ctx.Stage.Fx:Burst("hearts", at, { size = 1.6 })
			ctx.Stage.Sound:Play(if told.egg then "unwrap" else "duet", { at = at })
		end
	end)
end

function Stowaway.Start()
	ctx.Store:WhenReady(function()
		ctx.Store:Watch("session.Stowaway.row", changed)
		ctx:OnStep(step, { name = "Stowaway" })
	end)
end

return Stowaway
