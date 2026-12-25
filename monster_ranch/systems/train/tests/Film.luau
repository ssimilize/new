--[[
	Film: the train in the real game for the pictures of this folder.
		local f = Film.new(s, { land, kinds?, lights?, hour?, sight? })      f.d = Drive (she plays)     f.s
		f:From(part, { right, up, ahead }, { right, up, ahead }, fov?)       a camera that rides beside a part of the train
		f:At(cframe, { ... }, { ... }, fov?)       from a fixed place        f:Eyes()    as the player sees it
]]
local Stage, Drive = require("./Stage"), require("./Drive")

local TILE, BAKED = 128, 60

local Film = {}
Film.__index = Film

local CF, V3 = CFrame, Vector3

function Film.new(s: any, options: any): any
	if s.dry then -- no globals of the engine there
		CF, V3 = s.CFrame, s.Vector3
	end
	local c, h, p = s:Play({ systems = Stage.SERVER, clients = Stage.CLIENT, save = Stage.ready })
	local d = Drive.new(h, c, p, function(seconds)
		s:Step(seconds)
	end, options.lights or 3)
	local self = setmetatable({ s = s, c = c, h = h, d = d }, Film) :: any
	local day = c:require(s.game:GetService("ReplicatedStorage").Content.Lands).DAY
	h:Advance(((options.hour or 10) - d.Land:Hour()) % 24 * day / 24)
	local town = d.Config.Villages[options.land]
	local L = c:require(s.game:GetService("ReplicatedStorage").Content.Lands)
	local x0, z0 = town.x, town.z
	for _, row in L.List do
		if row.id == options.land then
			x0 += row.x or 0
			z0 += row.z or 0
		end
	end
	self.town = { x = x0, z = z0 }
	if not s.dry then
		self:_ground(x0, z0, options.sight or 420)
	end
	s:PaintedSky()
	c.world:Run(function()
		c.kernel:Get("Land"):Ask(nil, "clear")
	end)
	s:Step(0.5)
	d:Go(x0 + 60, z0)
	s:Step(3)
	self:Baked("train/")
	return self
end

-- The ground of the pictures: the client of the land draws its own only where the camera has been for a while.
function Film:_ground(x0: number, z0: number, reach: number)
	local s = self.s
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	for x = math.floor((x0 - reach) / TILE) * TILE, x0 + reach, TILE do
		for z = math.floor((z0 - reach) / TILE) * TILE, z0 + reach, TILE do
			local tile = Far.tile(x, z, TILE, 48)
			tile.CastShadow, tile.Parent = true, s.workspace
		end
	end
	local sea = Instance.new("Part")
	sea.Anchored, sea.Size, sea.Position = true, Vector3.new(1600, 0.4, 1600), Vector3.new(x0, -0.2, z0)
	sea.Color, sea.Transparency, sea.CastShadow = Color3.fromRGB(38, 176, 224), 0.25, false
	sea.Parent = s.workspace
end

function Film:Baked(...)
	if self.s.dry then
		return
	end
	local Kit, names = self.s.Core.World.Kit, {}
	local want = { ... }
	for _, name in Kit:Names() do
		for _, one in want do
			if string.find(name, one, 1, true) then
				table.insert(names, name)
			end
		end
	end
	for _ = 1, BAKED * 2 do
		if Kit:Expect(names, 900) and Kit:Plain() == 0 then
			return
		end
		self.s:Step(0.5)
	end
	print("film: still plain", Kit:Plain())
end

local function vec(p: any): Vector3
	return V3.new(p[1], p[2], -p[3])
end

function Film:_take(step: () -> CFrame, fov: number?)
	self:Eyes()
	if self.s.dry then
		self.s.eye = { step, fov or 55 }
		return
	end
	self.c.world:Run(function()
		self.take = self.s.Core.Stage.Camera:Take({
			name = "Film",
			priority = 99,
			blend = 0,
			step = function()
				return step(), fov or 55
			end,
		})
	end)
	self.s:Step(0.1)
end

function Film:From(part: number, from: any, at: any, fov: number?)
	self:_take(function()
		local base = self.d:Place(part)
		return CF.lookAt(base * vec(from), base * vec(at))
	end, fov)
end

function Film:At(base: CFrame, from: any, at: any, fov: number?)
	self:_take(function()
		return CF.lookAt(base * vec(from), base * vec(at))
	end, fov)
end

-- Something that moves: place = fn() -> CFrame, looks to -z.
function Film:On(place: () -> CFrame, from: any, at: any, fov: number?)
	self:_take(function()
		local base = place()
		return CF.lookAt(base * vec(from), base * vec(at))
	end, fov)
end

-- A place on the ground, to look at from a camera that stands still.
function Film:Base(x: number, z: number): CFrame
	return CF.new(x, self.d.Land:Height(x, z), z)
end

function Film:Eyes()
	self.s.eye = nil
	if self.take then
		self.take:Release(0)
		self.take = nil
		self.s:Step(0.1)
	end
end

return Film
