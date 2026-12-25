--[[
	Sleep, client: a kind of play nobody has woken for me yet (content/Firsts, system caps) lies there under its nightcap. It moves as in a
	dream, breathes its z, and a touch only makes it turn over, while the house on my ladder glows: with that body one stamps, and it wakes.
	It wakes as well when I come to it under the cap of this sunrise, and when I join somebody who plays there.

		Sleep.still(shelf, kind) -> boolean
		local nap = Sleep.new(shelf, place, view, state)
		nap:Step(dt) -> dt for the view, or nil: it is awake now, and the nap over (it has cleaned up)
		nap:May() -> boolean      could I wake it now: am I a house, have I the lights to be one, or does somebody else stand there? Without
		                that there is no prompt: a button that only snores is worse than none
		nap:Ask()       my tap         nap:Snore()     the answer to a body that is too small: three z, each higher and larger, over any grass
		nap:Wake()      nap:Destroy()
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Big = require(ReplicatedStorage.Content.Big)
local Ease = require(ReplicatedStorage.Packages.Ease)
local Firsts = require(ReplicatedStorage.Content.Firsts)
local Config = require(ReplicatedStorage.Systems.Tasks.Config)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local DREAM = 0.25 -- so fast it moves asleep
local OFF = 0.8 -- seconds a cap flies off a head
local BREATH = 3.2 -- seconds from one z to the next
local HEAD = 0.21 -- how large a cap is on a monster, by its height
local NEAR = 120 -- studs in which one hears it snore
local ZS, RISE = 3, 0.35 -- the answer: so many z, seconds between two of them

local KINDS = Firsts.kinds()

-- On a thing: `up` in the studs of its recipe, `wide` = how large the cap is there.
local function on(list: { any }, model: any, scale: number, up: Vector3, wide: number, tilt: number?)
	if model then
		table.insert(
			list,
			{ at = model:GetPivot() * CF(up * scale) * TURN(0, 0, tilt or 0), scale = wide * scale }
		)
	end
end

-- On top of whatever it is, however high.
local function top(list: { any }, model: any, wide: number)
	if model then
		local box, size = model:GetPivot(), nil
		if model:IsA("Model") then
			box, size = model:GetBoundingBox()
		else
			size = model.Size
		end
		table.insert(list, { at = box * CF(0, size.Y * 0.46, 0), scale = wide })
	end
end

local function head(list: { any }, thing: any)
	local critter = thing and thing.model
	if critter then
		local at = critter:Anchor("head").WorldCFrame * TURN(0, math.pi, 0)
		table.insert(list, { at = at, scale = thing.studs * HEAD, critter = critter })
	end
end

-- Whose head it is, for each kind that can sleep.
local HEADS: { [string]: (any, { any }) -> () } = {
	race = function(view, list)
		on(list, view.snail, 0.8, V(0, 8.7, 6.6), 2.3, 0.1) -- pulled down over both eyes
	end,
	herd = function(view, list)
		for n = 1, math.min(3, #view.crowd) do
			top(list, view.crowd[n].model, view.studs * 0.2)
		end
	end,
	trail = function(view, list)
		local first = view.prints[1]
		if first then
			table.insert(list, { at = first.at * CF(0, 0.2, 2 * first.scale), scale = first.scale * 2.2 })
		end
	end,
	sumo = function(view, list)
		head(list, view.thing)
	end,
	picnic = function(view, list)
		on(list, view.food[#view.food].model, 1, V(0, 2.2, 0), 1.7)
	end,
	bedtime = function(view, list)
		head(list, view.thing)
	end,
	dash = function(view, list)
		on(list, view.sack, view.scale or 1, V(0, 6.3, 0), 2)
	end,
	flower = function(view, list)
		table.insert(list, { at = view.base * CF(0, 10.4, 0), scale = 3 })
	end,
	seek = function(view, list)
		for _, row in view.rows do
			head(list, row.thing)
		end
	end,
	rope = function(view, list)
		for _, mole in view.moles do
			on(list, mole.model, mole.big, V(0, 5.9, 0), 3.1)
		end
	end,
	lamps = function(view, list)
		for _, lamp in view.lamps do
			top(list, lamp.model, 2.1)
		end
	end,
	pond = function(view, list)
		on(list, view.old, 0.55, V(0, 0.8, 1), 3)
	end,
	boats = function(view, list)
		top(list, view.stone, 2.6)
	end,
	bubble = function(view, list)
		head(list, view.thing)
	end,
	bell = function(view, list)
		for _, one in view.people do
			head(list, one.thing)
		end
	end,
	zip = function(view, list)
		on(list, view.slider, 1, V(0, 2.6, 0), 2.4, 0.15)
	end,
	mould = function(view, list)
		on(list, view.pudding, 1, V(0, 7.4, 0), 2.4)
	end,
}

local Sleep = {}
Sleep.__index = Sleep

function Sleep.still(shelf: any, kind: string): boolean
	local save = KINDS[kind] and shelf.ctx.Store:Get("profile.Caps")
	return save ~= nil and not (save.been or {})[kind] and not (save.woken or {})[kind]
end

function Sleep.new(shelf: any, place: any, view: any, state: any)
	return setmetatable({
		shelf = shelf,
		place = place,
		view = view,
		x = state.x,
		z = state.z,
		time = 0,
		caps = {},
		breath = 1,
		turned = -9,
	}, Sleep) :: any
end

function Sleep:_middle(): Vector3
	local first = self.heads and self.heads[1]
	return if first then first.at.Position else V(self.x, self.shelf.Ground(self.x, self.z) + 4, self.z)
end

function Sleep:Step(dt: number): number?
	self.time += dt
	local time, stage = self.time, self.shelf.Stage
	local off = self.off and (time - self.off) / OFF
	if off and off >= 1 then
		self:Destroy()
		return nil
	end
	if not off then
		self.heads = {}
		HEADS[self.place.kind](self.view, self.heads)
	end
	local middle = self:_middle()
	local heard = (middle - workspace.CurrentCamera.CFrame.Position).Magnitude < NEAR
	for n, one in self.heads do
		local cap = self.caps[n]
		if not cap then
			cap = self.shelf.ctx:Get("Caps"):Cap(self.place.kind)
			self.caps[n] = cap
		end
		if off then
			-- it hops off the head, once around, and is gone
			local up = Ease.outCubic(off) * 5 * one.scale
			cap:At(one.at * CF(0, up, 0) * TURN(0, off * 9, off * 2), one.scale * (1 - Ease.inCubic(off)))
		else
			local swell = math.sin(time * 2 * math.pi / BREATH + n) * 0.03
			local turned = math.max(0, 1 - (time - self.turned) / 1.2)
			cap:At(one.at * TURN(0, 0, math.sin(time * 16) * 0.5 * turned), one.scale * (1 + swell))
			if one.critter and one.critter:Doing() ~= "sleep" then
				one.critter:Do("sleep")
				one.critter:Mood("sleepy")
			end
		end
	end
	for n = #self.caps, #self.heads + 1, -1 do -- one of them has gone
		self.caps[n]:Destroy()
		self.caps[n] = nil
	end
	self.breath -= dt
	if not off and self.breath <= 0 then
		self.breath = BREATH
		if heard then
			stage.Fx:Burst(
				"zzz",
				middle + V(0, 1.5, 0),
				{ size = math.max(1, self.heads[1] and self.heads[1].scale or 1) }
			)
		end
	end
	if self.zs and not off and time >= self.turned + self.zs * RISE then
		stage.Fx:Burst("zzz", middle + V(0, 3 + self.zs * 5, 0), { size = 2 + self.zs })
		self.zs = if self.zs < ZS - 1 then self.zs + 1 else nil
	end
	return if off then dt else dt * DREAM
end

function Sleep:May(): boolean
	local shelf = self.shelf
	local size, need = shelf.Size(), Big.cost(Config.STAMP)
	if size >= Config.STAMP or shelf.ctx:Get("Big"):Free() + Big.cost(size) >= need then
		return true
	end
	for _, other in Players:GetPlayers() do -- she may be playing there, and whoever joins her is awake as well
		local body = other.UserId ~= shelf.Me and shelf.Mount:Seen(other.UserId)
		local at = body and body.at
		if at and (at.X - self.x) ^ 2 + (at.Z - self.z) ^ 2 < Config.NEAR ^ 2 then
			return true
		end
	end
	return false
end

function Sleep:Ask()
	local body = self.shelf.Mount:Body()
	if self.shelf.Size() >= Config.STAMP and body then
		body:Do("hop", {})
		self.shelf.Stage.Sound:Play("thud", { at = self:_middle() })
	end
	self.shelf.Begin(self.place.id)
end

function Sleep:Snore()
	local stage, at = self.shelf.Stage, self:_middle()
	self.turned = self.time
	self.zs = 0
	stage.Sound:Play("snore", { at = at })
	self.shelf.ctx:Get("Hud"):Lit(Config.STAMP)
end

function Sleep:Wake()
	if self.off then
		return
	end
	self.off = self.time
	local stage, at = self.shelf.Stage, self:_middle()
	stage.Sound:Play("yawn", { at = at })
	stage.Sound:Play("pop", { at = at, pitch = 1.2, delay = 0.25 })
	stage.Fx:Burst("sparkle", at, { size = 2 })
	for _, one in self.heads or {} do
		if one.critter then
			one.critter:Stop()
			one.critter:Do("stretch")
			one.critter:Mood("happy")
		end
	end
end

function Sleep:Destroy()
	for _, cap in self.caps do
		cap:Destroy()
	end
	self.caps, self.heads = {}, {}
end

return Sleep
