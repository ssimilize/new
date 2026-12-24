--[[
	Mill: what Baron Most did in Toon Meadows, as this player sees it: the mill on its hill and the washing over the street. Only
	the story draws them, because their size is each player's own.

		local mill = Mill.new(ctx, parent)
		mill:Set(1 | 0)            at once: 1 = as large as a hill, 0 = as small as a flower
		mill:Go(0..1, seconds?)    there, with a jump at the end
		mill:Pants(0..1, seconds?) the underpants: 0 = a pair of pants, 1 = a roof over the street
		mill:Pose(leg 0..1, fly 0..1)     one leg lifts and gold shines out; full of wind all of it stands on its line, legs up
		mill:Nudge(power)          the cloth starts and settles
		mill:Hub() -> Vector3      mill:Scale() -> number       mill:Cloth() -> Vector3      its line
		mill:Middle() -> Vector3   mill:Wide() -> 0..1.35       mill:Corner(id) -> Vector3   where the rope of mole, snail .. holds
		mill:Step(dt)              mill:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Thing = require(script.Parent.Thing)

local Mill = {}
Mill.__index = Mill

local HUB = 95 -- of the recipe: the hub over the ground
local rad, sin, max, min = math.rad, math.sin, math.max, math.min
local MIDDLE = Vector3.new(0, -36, 0) -- of the underpants' recipe
local CORNERS = { -- in the same measure: the outer ends of both hems, front and back, and where the legs part
	mole = Vector3.new(62, -66, 5),
	snail = Vector3.new(-62, -66, -5),
	rope = Vector3.new(60, -66, -6),
	wind = Vector3.new(0, -44, 0),
}

local function eased(row: any, dt: number): number
	if row.goes then
		row.goes = min(1, row.goes + dt / row.long)
		-- Down in one swallow and a little too far, then back.
		local k = row.goes
		local e = 1 - (1 - k) ^ 3
		row.x = row.from + (row.to - row.from) * (e + sin(k * math.pi) * 0.12 * (1 - k))
		if k >= 1 then
			row.x, row.goes = row.to, nil
		end
	end
	return row.x
end

local function go(row: any, to: number, seconds: number?)
	row.from, row.to, row.goes, row.long = row.x, to, 0, seconds or 0.35
end

function Mill.new(ctx: any, parent: Instance): any
	local Land, Kit = ctx:Get("Land"), ctx.World.Kit
	local M, W = Config.MILL, Config.WASHING
	local self = setmetatable({
		time = 0,
		size = { x = 1 },
		pants = { x = 0 },
		wheel = 0,
		leg = 0,
		legTo = 0,
		fly = 0,
		flyTo = 0,
		nudge = 0,
	}, Mill) :: any
	self.foot = CFrame.new(M.x, Land:Height(M.x, M.z), M.z) * CFrame.Angles(0, rad(M.turn), 0)
	self.line = CFrame.new(W.x, Land:Height(W.x, W.z) + W.up, W.z)
	self.house = Thing.new(Kit, "toon/mill", parent, { shadow = true })
	self.sails = Thing.new(Kit, "toon/mill_sails", parent, { shadow = true })
	self.rope = Thing.new(Kit, "toon/laundry", parent)
	self.cloth = Thing.new(Kit, "toon/undies", parent, { shadow = true })
	self.gold = Thing.new(Kit, "toon/glow", parent)
	self.hang = self.line
	return self
end

function Mill:Set(size: number)
	self.size.x, self.size.goes = size, nil
end

function Mill:Go(size: number, seconds: number?)
	go(self.size, size, seconds)
end

function Mill:Pants(size: number, seconds: number?)
	go(self.pants, size, seconds)
end

function Mill:Scale(): number
	local M = Config.MILL
	return M.small + (M.scale - M.small) * max(0, self.size.x)
end

function Mill:Hub(): Vector3
	return (self.foot * CFrame.new(0, HUB * self:Scale(), 0)).Position
end

function Mill:Cloth(): Vector3
	return self.line.Position
end

function Mill:Wide(): number
	local W = Config.WASHING
	return W.small + (W.scale - W.small) * max(0, self.pants.x)
end

function Mill:Middle(): Vector3
	return self.hang * (MIDDLE * self:Wide())
end

function Mill:Corner(id: string): Vector3
	return self.hang * (CORNERS[id] * self:Wide())
end

function Mill:Pose(leg: number, fly: number)
	self.legTo, self.flyTo = leg, fly
end

function Mill:Nudge(power: number)
	self.nudge = power
end

function Mill:Step(dt: number)
	self.time += dt
	eased(self.size, dt)
	eased(self.pants, dt)
	local s = self:Scale()
	-- A large mill turns slowly, a tiny one buzzes like a fly.
	self.wheel += dt * (0.5 + 5 * (1 - min(1, self.size.x)) ^ 2)
	local hub = self.foot * CFrame.new(0, HUB * s, 0)
	self.house:At(hub, s)
	self.sails:At(hub * CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, self.wheel), s)
	local p, time = self:Wide(), self.time
	self.leg += (self.legTo - self.leg) * min(1, dt * 2.5)
	self.fly += (self.flyTo - self.fly) * min(1, dt * 1.4)
	self.nudge = max(0, self.nudge - dt * 0.8)
	local fly, leg = self.fly, self.leg + 0.5 * self.nudge * sin(time * 17)
	local swing = rad(6 * sin(time * 1.1) * (1 - 0.7 * fly))
	self.rope:At(self.line, Config.WASHING.posts / 85)
	-- It hangs on its pegs and swings; one leg lifts, and full of wind the whole goes round over the line and stands there.
	self.hang = self.line
		* CFrame.Angles(
			swing + rad(26) * leg + rad(158 + 5 * sin(time * 0.8)) * fly,
			0,
			rad(4) * leg + rad(4) * fly * sin(time * 0.6)
		)
	self.cloth:At(self.hang, p)
	local shines = min(1, max(leg, fly) * 1.4)
	local lit = shines > 0.05 and p > 0.5
	self.gold:Show(lit)
	if lit then
		self.gold:At(
			self.hang * CFrame.new(36 * p, -70 * p, 0) * CFrame.Angles(0, time * 0.7, 0),
			2.2 * shines
		)
	end
end

function Mill:Destroy()
	for _, thing in { self.house, self.sails, self.rope, self.cloth, self.gold } do
		thing:Destroy()
	end
end

return Mill
