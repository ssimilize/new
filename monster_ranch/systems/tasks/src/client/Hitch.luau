--[[
	Hitch, client: somebody small hops up and down by my way and waves; I ride past, up he hops onto my head. When he would like it higher he
	stretches and peeks; when it is too high for him he shivers, and the white hand shows which way. Then he hops off and runs ahead to
	the next thing there is to do. Two or three of them stand on each other, and sway.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Plan = require(ReplicatedStorage.Systems.Tasks.Hitch)
local Ghost = require(script.Parent.Ghost)
local Thing = require(script.Parent.Thing)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local STUDS = { 1.6, 2.6, 4, 7 } -- how high he is on a head, by her size: always to be seen
local WAITS = 3.4
local HINT = 3 -- seconds until the hand comes

local Client = {}

local ctx: any
local shelf: any
local now: any = nil -- { seed, things, act, since, from }
local ghost: any = nil
local time = 0

local function drop()
	if now then
		for _, one in now.things do
			one:Destroy()
		end
		now = nil
	end
	if ghost then
		ghost:Hide()
	end
end

local function say(voice: string, at: Vector3)
	ctx.Stage.Sound:Voice(now.plan.line, voice, { at = at, body = 0 })
end

local function show(hitch: any)
	if not hitch then
		drop()
		return
	end
	if not now or now.seed ~= hitch.seed then
		drop()
		now = { seed = hitch.seed, plan = Plan.make(hitch.seed, hitch.land), things = {}, beat = 0 }
		for n = 1, now.plan.n do
			now.things[n] =
				Thing.new(shelf, { line = now.plan.line, form = 1, size = 3, own = false, still = true }, 1)
		end
	end
	if now.act ~= hitch.act then
		now.act, now.since, now.from, now.beat = hitch.act, time, now.at, 0
		if hitch.act ~= "waits" and now.at then
			ctx.Stage.Sound:Play("bounce", { at = now.at.Position, pitch = 1.5 })
			ctx.Stage.Buzz("light")
		end
	end
	if hitch.glad and not now.glad then
		now.glad = true
		if now.at then
			say("happy", now.at.Position)
			ctx.Stage.Fx:Burst("hearts", now.at.Position + V(0, 2, 0), { size = 0.8 })
		end
	end
	now.hitch = hitch
end

-- The top of her head, or of herself.
local function head(): CFrame
	local place, body = shelf.Mount:Place(), shelf.Mount:Body()
	local at = body and body.Anchor and body:Anchor("head")
	local seen = shelf.Mount:Seen(shelf.Me)
	local up = if at then at.WorldCFrame.Position else place.Position + V(0, seen and seen.tall or 2, 0)
	return CF(up) * place.Rotation
end

local function where(t: number): (CFrame, number)
	local hitch, size = now.hitch, shelf.Size()
	if now.act == "waits" then
		local at = V(hitch.x, shelf.Ground(hitch.x, hitch.z), hitch.z)
		local me = shelf.Mount:Place().Position
		local hop = math.abs(math.sin(time * 5)) * 1.6
		return CF(at + V(0, hop, 0)) * TURN(0, math.atan2(at.X - me.X, at.Z - me.Z), 0), WAITS
	elseif now.act == "rides" then
		return head(), STUDS[size + 1]
	end
	-- off: down, and away to where something is waiting
	local from = V(hitch.x, 0, hitch.z)
	local way = if hitch.to then V(hitch.to.x, 0, hitch.to.z) - from else V(1, 0, 0)
	local far = math.max(1, way.Magnitude)
	local at = from + way / far * math.min(far, 4 + math.max(0, t - Plan.HOP) * 22)
	return CF(at.X, shelf.Ground(at.X, at.Z), at.Z) * TURN(0, math.atan2(-way.X, -way.Z), 0), WAITS
end

local function beat(at: CFrame)
	if time < now.beat then
		return
	end
	now.beat = time + 1.5
	local hitch, size = now.hitch, shelf.Size()
	for _, one in now.things do
		if not one.model then
			continue
		elseif now.act == "waits" then
			one.model:Do("wave", { seconds = 1.2 })
		elseif now.act == "rides" then
			one.model:Do(
				if hitch.glad then "cheer" elseif hitch.wish < size then "shy" else "peek",
				{ seconds = 1.2 }
			)
		end
	end
	if now.act == "waits" and (shelf.Mount:Place().Position - at.Position).Magnitude < 90 then
		say("happy", at.Position)
	elseif now.act == "rides" and not hitch.glad and hitch.wish ~= size then
		say(if hitch.wish < size then "surprised" else "asks", at.Position)
	end
end

local function hand(real: number, t: number)
	local hitch = now.hitch
	local wants = now.act == "rides" and hitch.wish ~= shelf.Size() and t > HINT
	if wants then
		ghost = ghost or Ghost.new(ctx)
		now.things[1]:Show(ghost, if hitch.wish > shelf.Size() then 1 else -1)
	elseif ghost then
		ghost:Hide()
	end
	if ghost then
		ghost:Step(real)
	end
end

local function step(real: number)
	time += real
	if not now or not now.hitch then
		return
	end
	local t = time - now.since
	local goal, studs = where(t)
	local at = goal
	if now.act ~= "waits" and now.from and t < Plan.HOP then
		local u = t / Plan.HOP
		local spot = now.from.Position:Lerp(goal.Position, u) + V(0, math.sin(u * math.pi) * (4 + studs), 0)
		at = CF(spot) * goal.Rotation * TURN(-u * math.pi * 2, 0, 0)
	end
	now.at = goal
	-- the upper ones come a little later than the lowest: they sway
	local seen = shelf.Mount:Seen(shelf.Me)
	local lean = if now.act == "rides" and seen then math.min(0.16, seen.speed * 0.003) else 0
	for n, one in now.things do
		local bend = (n - 1) * (lean + math.sin(time * 3 + n) * 0.05)
		local stand = if now.act == "off"
			then at * CF(0, 0, (n - 1) * studs * 1.1)
			else at * CF(0, 0, bend * studs) * CF(0, (n - 1) * studs * 0.86, 0)
		if now.act == "off" and t >= Plan.HOP then
			stand = CF(stand.X, shelf.Ground(stand.X, stand.Z), stand.Z) * stand.Rotation
		end
		one:Place(stand, studs)
		one.model:Drive(if now.act == "off" and t >= Plan.HOP then 22 else nil, 0)
	end
	beat(at)
	hand(real, t)
end

function Client.Init(context: any, itsShelf: any)
	ctx, shelf = context, itsShelf
	ctx.Store:Watch("session.Tasks.hitch", show)
	ctx:OnStep(step, { name = "Hitch" })
	ctx.Bin:Add(drop)
end

return Client
