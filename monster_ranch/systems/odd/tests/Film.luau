--[[
	Film: the ways in the real lands, for the pictures: Phone with ground, sea, sky and all things of the kit.
		local r = Film.new(s, { hour?, land?, more? })       everything of Phone
		r:Ground(x, z, reach?)                          tiles around a place
		r:Look(from, at, fov?) in the world             r:Eyes()     as she sees it
		r:Baked(names)                                  waits until these things have their shape
]]
local Phone = require("./Phone")

local Film = setmetatable({}, { __index = Phone })
Film.__index = Film

local TILE = 128

-- Seconds of an hour of the game.
local function hour(s: any): number
	return require(s.game:GetService("ReplicatedStorage").Content.Lands).DAY / 24
end

-- One start of the game for several scenes: it costs more than all their pictures.
--		return Film.tour({ the scenes, required })      the first one has to ask for all systems (more)
local running: { [any]: any } = {}

function Film.tour(scenes: { (any) -> () }, more: { string }?): (any) -> ()
	return function(s)
		Film.new(s, { more = more })
		for n, scene in scenes do
			local ok, why = pcall(scene, s)
			if not ok then
				print("film: scene " .. n .. " of the tour stopped: " .. tostring(why))
			end
		end
	end
end

-- The next scene of a tour: the hour it wants, a horse again, and her own eyes.
function Film:_again(o: any): any
	self:Eyes()
	self.h:Advance(((o.hour or 11) - self.Land:Hour()) % 24 * hour(self.s))
	self.c.world:Run(function()
		self.c.kernel:Get("Land"):Ask(o.hour or 11, "clear")
	end)
	self:Tap(1)
	self.s:Step(1)
	return self
end

function Film.new(s: any, options: any?): any
	local o = options or {}
	if running[s] then
		return running[s]:_again(o)
	end
	local server, client = table.clone(Phone.SERVER), table.clone(Phone.CLIENT)
	for _, id in o.more or {} do
		table.insert(server, #server, id)
		table.insert(client, #client, id)
	end
	local c, h, p = s:Play({ systems = server, clients = client, save = Phone.ready })
	local r = setmetatable(Phone.new(h, c, p), Film) :: any
	r.s, r.tiles = s, {}
	r:Lights(12)
	h:Advance(((o.hour or 11) - r.Land:Hour()) % 24 * hour(s))
	s:PaintedSky()
	c.world:Run(function()
		c.kernel:Get("Land"):Ask(o.hour or 11, "clear")
	end)
	local sea = Instance.new("Part")
	sea.Name, sea.Anchored, sea.Size = "Sea", true, Vector3.new(1600, 0.4, 1600)
	sea.Color, sea.Transparency, sea.CastShadow = Color3.fromRGB(38, 176, 224), 0.25, false
	sea.Parent = s.workspace
	r.sea = sea
	running[s] = r
	return r
end

function Film:Ground(x: number, z: number, reach: number?)
	local Far = require(self.s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	local far = reach or 260
	self.sea.Position = Vector3.new(x, -0.2, z)
	for tx = math.floor((x - far) / TILE) * TILE, x + far, TILE do
		for tz = math.floor((z - far) / TILE) * TILE, z + far, TILE do
			if not self.tiles[tx .. " " .. tz] then
				local tile = Far.tile(tx, tz, TILE, 48)
				tile.CastShadow, tile.Parent = true, self.s.workspace
				self.tiles[tx .. " " .. tz] = tile
			end
		end
	end
end

function Film:Baked(names: { string })
	local Kit = self.s.Core.World.Kit
	for _ = 1, 80 do
		if Kit:Expect(names, 900) then
			return
		end
		self.s:Step(0.5)
	end
	print("film: not all baked")
end

function Film:Look(from: Vector3, at: Vector3, fov: number?)
	self:Eyes()
	local eye = CFrame.lookAt(from, at)
	self.take = self.s.Core.Stage.Camera:Take({
		name = "Film",
		priority = 99,
		blend = 0,
		step = function()
			return eye, fov or 50
		end,
	})
	self.s:Step(0.1)
end

function Film:Eyes()
	if self.take then
		self.take:Release(0)
		self.take = nil
		self.s:Step(0.1)
	end
end

return Film
