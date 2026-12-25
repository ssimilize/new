--[[
	Film: a task in its real place in the real game, with a player on a real monster, for the pictures of this folder.
		local f = Film.new(s, { task, at = { right, ahead }, turn?, size, lights?, sight? = studs of ground around, wild? = with wild ones, coat? = weather,
		                       with? = { system } more of them on both sides })
		f:Go(right, ahead, turn?)   f:Size(size)   f:Slide(key, size)   f:Ask()   f:Now() -> open[task].now   f:View()
		f:Look({ right, up, ahead }, { right, up, ahead }, fov?)   from outside      f:Eyes()   as the player sees it
		f:At(task, right, ahead, size)     on to another place of the same land
		f:Live(seconds)                    instead of s:Step where wild ones are in the picture
	All places in the frame of the task, up from its ground. Without a turn she looks at the middle of the place; turn 0 looks where its
	front looks. The things of the kit are here before the film starts: on a real server they are baked long before anybody comes.
]]
local Real = require("./Real")

local Film = {}
Film.__index = Film

local TILE = 128
local BAKED = 40 -- seconds of the scene at most until every thing is there

-- A tour: many scenes with one start of the game, for a start costs more than all their pictures.
--		return Film.tour({ the scenes, required })      the first one says which systems there are
local running: { [any]: any } = {}

function Film.tour(scenes: { (any) -> () }): (any) -> ()
	return function(s)
		for n, scene in scenes do
			local ok, why = pcall(scene, s)
			if not ok then
				print("film: scene " .. n .. " of the tour stopped: " .. tostring(why))
			end
		end
	end
end

function Film.new(s: any, options: any): any
	local before = running[s]
	if before then
		return before:_next(options)
	end
	local server, client = table.clone(Real.SERVER), table.clone(Real.CLIENT)
	if options.wild then
		table.insert(server, "wild")
		table.insert(client, "wild")
	end
	for _, name in options.with or {} do
		table.insert(server, name)
		table.insert(client, name)
	end
	local c, h, p = s:Play({ systems = server, clients = client, save = Real.ready })
	local self = setmetatable({ s = s, task = options.task }, Film) :: any
	self.real = Real.new(h, c, p, options.lights or 3)
	local Land = self.real.Land
	local day = require(s.game:GetService("ReplicatedStorage").Content.Lands).DAY
	h:Advance(((options.hour or 10) - Land:Hour()) % 24 * day / 24)
	self.Fit = require(s.game:GetService("ReplicatedStorage").Systems.Tasks.Fit)
	self.sight, self.tiles = options.sight or 256, {}
	self:_at(options.task)
	local sea = Instance.new("Part")
	sea.Anchored, sea.Size = true, Vector3.new(1400, 0.4, 1400)
	sea.Position = Vector3.new(self.place.world.x, -0.2, self.place.world.z)
	sea.Color, sea.Transparency, sea.CastShadow = Color3.fromRGB(38, 176, 224), 0.25, false
	sea.Parent = s.workspace
	self.sea = sea
	s:PaintedSky()
	self.real:Run(function() -- no rain in a picture that does not ask for it
		c.kernel:Get("Land"):Ask(nil, options.coat or "clear")
	end)
	s:Step(0.5)
	self:Go(options.at[1], options.at[2], options.turn)
	self:Size(options.size)
	s:Step(2)
	self:_baked()
	running[s] = self
	return self
end

function Film:_next(options: any): any
	self:Eyes()
	self.sight = math.max(options.sight or 256, self.sight)
	self:Size(0)
	self.real:Lights(options.lights or 3)
	self:_at(options.task)
	self.sea.Position = Vector3.new(self.place.world.x, -0.2, self.place.world.z)
	self:Go(options.at[1], options.at[2], options.turn)
	self:Size(options.size)
	self.s:Step(3)
	self:_baked()
	self.real:Run(function()
		self.real.c.kernel:Get("Mount"):Eye():Behind()
	end)
	self.s:Step(0.5)
	return self
end

function Film:_at(task: string)
	local place = self.real.Tasks:Place(task)
	self.task, self.place = task, place
	self.frame = CFrame.new(place.x, self.real.Land:Height(place.x, place.z), place.z)
		* CFrame.Angles(0, place.turn or 0, 0)
	local Far = require(self.s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	local reach = self.sight
	local x0, z0 = math.floor((place.x - reach) / TILE) * TILE, math.floor((place.z - reach) / TILE) * TILE
	for x = x0, place.x + reach, TILE do
		for z = z0, place.z + reach, TILE do
			if not self.tiles[x .. " " .. z] then
				local tile = Far.tile(x, z, TILE, 48)
				tile.CastShadow, tile.Parent = true, self.s.workspace
				self.tiles[x .. " " .. z] = tile
			end
		end
	end
end

-- The next place of the same land.
function Film:At(task: string, right: number, ahead: number, size: number)
	self:Eyes()
	self:_at(task)
	self:Go(right, ahead)
	self:Size(size)
	self.s:Step(3)
	self:_baked()
	self.real:Run(function()
		self.real.c.kernel:Get("Mount"):Eye():Behind()
	end)
	self.s:Step(1.5)
end

function Film:_baked()
	local Kit, names = self.s.Core.World.Kit, {}
	for _, name in Kit:Names() do
		if string.find(name, "/task_", 1, true) then
			table.insert(names, name)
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

-- At the true beat of the server: wild ones fall silent and vanish when it ticks once a second, as it does in the picture tool.
function Film:Live(seconds: number)
	for _ = 1, math.round(seconds * 30) do
		self.s:Step(1 / 30)
		self.real.h.adapters._step()
	end
end

function Film:Now(): any
	return self.real:Now(self.task)
end

function Film:View(): any
	return self.real:View(self.task)
end

function Film:Go(right: number, ahead: number, turn: number?)
	local x, z = self.Fit.out(self.place, right, ahead)
	local way = turn or math.atan2(-right, if ahead == 0 then -1 else -ahead)
	self.real:Go(x, z, (self.place.turn or 0) + way + math.pi)
end

function Film:Size(size: number)
	self.real:Size(size)
end

function Film:Slide(key: string, size: number)
	self.real:Slide(key, size)
end

function Film:Ask()
	self.real:Ask(self.task)
end

function Film:Look(from: any, at: any, fov: number?)
	local eye = CFrame.lookAt(
		self.frame * Vector3.new(from[1], from[2], from[3]),
		self.frame * Vector3.new(at[1], at[2], at[3])
	)
	self:Eyes()
	self.take = self.s.Core.Stage.Camera:Take({
		name = "Film",
		priority = 99,
		blend = 0,
		step = function()
			return eye, fov or 55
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
