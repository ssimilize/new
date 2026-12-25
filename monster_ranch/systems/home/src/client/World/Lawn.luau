--[[
	Lawn: what grows on a ranch by itself (shared/Lawn), drawn around whoever is near. It ducks into the ground where she puts something
	down and comes up again when that is gone. While the ranch walks nothing of it is drawn.

		local lawn = Lawn.new(ctx, yard)      an Extra of every yard
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Home.Config)
local Plants = require(ReplicatedStorage.Systems.Home.Lawn)

local Lawn = {}
Lawn.__index = Lawn

local MOST = { 45, 90, 150 } -- plants, by Prefs.Quality
local THEIRS = 0.5 -- the share of them on somebody else's
local FROM, TILL = 85, 100 -- studs from the eye to the middle
local LOOK = 0.2
local PUT = 6 -- so many are set down in one frame
local DUCK = 0.22 -- seconds down or up
local DEEP = 3.2 -- studs into the ground

function Lawn.new(ctx: any, yard: any): any
	return setmetatable({
		ctx = ctx,
		yard = yard,
		plants = {}, -- { row, up = 0..1, wants, thing, at }
		look = 0,
		on = false,
	}, Lawn)
end

local function seat(one: any)
	local low = 1 - one.up
	one.thing:PivotTo(one.at * CFrame.new(0, -DEEP * one.row.scale * low * low, 0))
end

function Lawn:_clear()
	for _, one in self.plants do
		if one.thing then
			self.ctx.World.Kit:Drop(one.thing)
		end
	end
	table.clear(self.plants)
	self.on = false
end

function Lawn:_plan(mark: string, edge: number)
	self:_clear()
	self.mark, self.on = mark, true
	local yard = self.yard
	local most = MOST[self.ctx.Prefs.Quality()] or MOST[2]
	most = if yard.own then most else math.floor(most * THEIRS)
	local list = Plants.list(yard.user or 0, edge)
	for index = 1, math.min(most, #list) do
		table.insert(self.plants, { row = list[index], up = 0 })
	end
end

function Lawn:_look()
	local yard = self.yard
	local camera = workspace.CurrentCamera
	local far = if camera then yard:Far(camera.CFrame.Position) else math.huge
	local place = yard.extras.place
	if
		not yard.settled
		or yard.walks
		or not place
		or not place.step
		or far > (if self.on then TILL else FROM)
	then
		if self.on then
			self:_clear()
		end
		return
	end
	local edge = Config.STEPS[place.step].edge
	local mark = `{yard.user}|{edge}|{self.ctx.Prefs.Quality()}`
	if not self.on or mark ~= self.mark then
		self:_plan(mark, edge)
	end
	for _, one in self.plants do
		one.wants = if Plants.free(one.row, yard.want) then 1 else 0
	end
end

function Lawn:_set(one: any)
	local yard, row = self.yard, one.row
	local at = yard.plot * CFrame.new(row.x, 0, row.z)
	local Land = self.ctx:Get("Land")
	local y = if Land then Land:Height(at.X, at.Z) else at.Y
	one.at = CFrame.new(at.X, y, at.Z) * CFrame.Angles(0, math.rad(row.turn), 0)
	one.thing =
		self.ctx.World.Kit:Put(row.id, one.at, { parent = yard.folder, scale = row.scale, shadow = false })
end

function Lawn:Step(dt: number)
	self.look -= dt
	if self.look <= 0 then
		self.look = LOOK
		self:_look()
	end
	local left = PUT
	for _, one in self.plants do
		if one.wants == nil or one.up == one.wants then
			continue
		end
		if not one.thing then
			if left <= 0 then
				continue
			end
			left -= 1
			self:_set(one)
		end
		local way = dt / DUCK
		one.up = if one.wants > one.up then math.min(1, one.up + way) else math.max(0, one.up - way)
		seat(one)
		if one.up == 0 then
			self.ctx.World.Kit:Drop(one.thing)
			one.thing = nil
		end
	end
end

function Lawn:Moved(begins: boolean)
	if begins and self.on then
		self:_clear()
	end
end

function Lawn:Destroy()
	self:_clear()
end

return Lawn
