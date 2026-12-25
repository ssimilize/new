--[[
	Stand: lays the space of the picture (shared/Places: the lens over 0, 0, 0, looking along -z) into the land, where it is
	flat and empty, and speaks for the stage in that space. What stands in the way steps aside on its own feet and comes back after the fight.

		Stand.pick(land, x, z, near?) -> x, z, yaw             the best direction for a picture whose middle row is at x, z; pure
		Stand.new(ctx, { x, z, yaw }) -> stand
		stand:World(point) -> Vector3                          y counts from the ground there
		stand:Local(world) -> Vector3                          and back
		stand:Frame(cframe) -> CFrame                          the same for a body
		stand:Eye(y, z, pitch) -> CFrame                       for the lens; never below the grass
		stand.stage                                            Fx, Sound, Camera, Freeze, Buzz with places in this space
		stand:Clear(far)                                       room as far as `far` studs from the lens and half as far again: things step aside
						stand:Dress()                                          with a ring in the grass and its guests (stand.field) and what flies
		                                                       when it crashes (stand.clods)
		stand:Step(dt) -> busy        stand:Back()             they come home again        stand:Destroy()    at once
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Clods = require(script.Parent.Clods)
local Field = require(script.Parent.Field)
local Lands = require(ReplicatedStorage.Content.Lands)
local Places = require(ReplicatedStorage.Systems.Ring.Places)
local Room = require(ReplicatedStorage.Systems.Ring.Room)

local rad, sin, cos, max, abs = math.rad, math.sin, math.cos, math.max, math.abs
local FLAT = 0.045 -- size of a burst (1 = a player) for each stud from the lens, at most: its dust is then a tenth of the picture high
local COVERS = 0.28 -- of the picture's height: no flash and no star of a hit is taller, however large the two are who meet
local BEHIND = 1.5

local Stand = {}
Stand.__index = Stand

local function turned(yaw: number, x: number, z: number): (number, number)
	local s, c = sin(yaw), cos(yaw)
	return x * c + z * s, z * c - x * s
end

-- Where it is flat: the rows of the picture are looked at in sixteen directions. Water counts as a hole.
function Stand.pick(land: any, x: number, z: number, size: number?): (number, number, number)
	local best, bx, bz, byaw = math.huge, x, z, 0
	local deep = Places.deep(size or 2)
	local foe = Places.home("it", 0, size or 2)
	local around = if land.Things then land:Things(x, z, Room.HORIZON) else {}

	for n = 0, 15 do
		local yaw = n * math.pi / 8
		-- The foe's place in the picture is where it stands now.
		local hx, hz = turned(yaw, foe.X, foe.Z)

		local ox, oz = x - hx, z - hz
		local base = Room.floor(land, ox, oz)
		local worst, sum = 0, 0
		for row = 0, 3 do
			local away = Places.deep(row)
			for _, across in { -0.6, 0, 0.4 } do
				local px, pz = turned(yaw, across * away, -away)
				local h = Room.floor(land, ox + px, oz + pz)
				local wet = land:Height(ox + px, oz + pz) < 0
				-- A step counts by how much of the picture it is.
				local off = abs(h - base) / away + (if wet then 1 else 0)
				worst, sum = max(worst, off), sum + off
			end
		end
		local score = worst * 2 + sum / 12
		-- Rather where little has to make room, and where the sky is behind the two.
		for _, thing in around do
			local px, pz = turned(-yaw, thing.x - ox, thing.z - oz)
			if -pz > 0 and abs(px) < -pz * 0.95 then
				if -pz < deep then
					score += 0.02 * (thing.natural or 0)
				elseif -pz < Room.HORIZON and (thing.tall or 0) > -pz * Room.TOWERS then
					score += 0.03
				end
			end
		end

		if score < best - 1e-6 then
			best, bx, bz, byaw = score, ox, oz, yaw
		end
	end
	return bx, bz, byaw
end

function Stand.new(ctx, options)
	local land = ctx:Get("Land")
	local self = setmetatable({
		ctx = ctx,
		land = land,
		x = options.x,
		z = options.z,
		yaw = options.yaw or 0,
	}, Stand) :: any
	self.y = self:_height(options.x, options.z)
	self.base = CFrame.new(options.x, 0, options.z) * CFrame.Angles(0, self.yaw, 0)
	self.room = Room.new(land, self.base * CFrame.new(0, 0, Places.BACK)) -- the lens may step back so far

	local stage = ctx.Stage

	local function moved(options_: any): any
		if options_ and options_.at then
			options_ = table.clone(options_)
			options_.at = self:World(options_.at)
		end
		return options_
	end
	self.stage = {
		Fx = {
			Burst = function(_, name, at, more)
				return stage.Fx:Burst(name, self:World(at), more)
			end,
			Wave = function(_, at, more)
				return stage.Fx:Wave(self:World(at), more)
			end,
			Trail = function(_, ...)
				return stage.Fx:Trail(...)
			end,
			Confetti = function()
				return stage.Fx:Confetti()
			end,
			Sprite = function(_, instance, name)
				stage.Fx:Sprite(instance, name)
			end,
		},
		Sound = {
			Play = function(_, name, more)
				return stage.Sound:Play(name, moved(more))
			end,
			Voice = function(_, line, act, more)
				return stage.Sound:Voice(line, act, moved(more))
			end,
		},
		Camera = {
			Kick = function(_, more)
				stage.Camera:Kick(more)
			end,
			Shake = function(_, much, at)
				stage.Camera:Shake(much, at and self:World(at))
			end,
		},
		Freeze = stage.Freeze,
		Buzz = stage.Buzz,
		Time = stage.Time,
	}
	return self
end

function Stand:_height(x: number, z: number): number
	return Room.floor(self.land, x, z)
end

function Stand:World(point: Vector3): Vector3
	local flat = self.base * Vector3.new(point.X, 0, point.Z)
	return Vector3.new(flat.X, self:_height(flat.X, flat.Z) + point.Y, flat.Z)
end

-- Back again: a place of the world in the picture's space.
function Stand:Local(world: Vector3): Vector3
	local flat = self.base:PointToObjectSpace(Vector3.new(world.X, 0, world.Z))
	return Vector3.new(flat.X, world.Y - self:_height(world.X, world.Z), flat.Z)
end

function Stand:Frame(frame: CFrame): CFrame
	local at = self:World(frame.Position)
	return CFrame.new(at) * self.base.Rotation * frame.Rotation
end

function Stand:Aspect(): number
	local camera = workspace.CurrentCamera
	local view = camera and camera.ViewportSize
	return if view and view.Y > 0 then view.X / view.Y else Places.PHONE
end

function Stand:Eye(y: number, z: number, pitch: number): CFrame
	local at = self:World(Vector3.new(0, y, z))
	return CFrame.new(at) * self.base.Rotation * CFrame.Angles(rad(pitch), 0, 0)
end

-- Room for the picture (shared/Room), half as far again as its last row: what is behind it looks as if it stood between the two.
-- Only ever more: nothing comes back in the middle of a fight.
function Stand:Clear(far: number)
	local camera = workspace.CurrentCamera
	local view = if camera then camera.ViewportSize else nil
	local aspect = if view and view.Y > 0 then view.X / view.Y else 0
	self.room:Clear(far * BEHIND + Places.BACK, Places.WEDGE * max(Places.PHONE, aspect))
end

-- The largest an element of an effect gets, in studs at size 1.
local function widest(size: any): number
	if type(size) == "number" then
		return size
	end
	local most = 0.01
	for _, key in size do
		most = max(most, key[2])
	end
	return most
end

-- What a burst does in this picture. The lens stands a stud over the ground: a flat thing as wide as a house hangs before it like a
-- ceiling where the ground falls, and dust that rolls towards it hides both. So both stay small for their distance, and nothing
-- cracks: the ring in the grass is there for that. The star of a hit between house and hill was three quarters of the picture high and hid
-- both faces in the very moment one wants to see them.
function Stand:_burst(place: any, element: any): (boolean, any?)
	if element.chunk then
		return element.colour == "base" and self.clods:Throw(place, element)
	elseif element.sprite == "crack" then
		return true
	elseif element.lie or element.colour == "dust" then
		local most = FLAT * max(1, -self:Local(place.cframe.Position).Z)
		if place.size > most then
			local small = table.clone(place)
			small.size = most
			return false, small
		end
	elseif element.sprite and not element.behind then
		local camera = workspace.CurrentCamera
		if camera then
			local away = max(1, (camera.CFrame.Position - place.cframe.Position).Magnitude)
			local most = COVERS * 2 * away * math.tan(rad(camera.FieldOfView) / 2) / widest(element.size or 1)
			if place.size > most then
				local small = table.clone(place)
				small.size = most
				return false, small
			end
		end
	end
	return false
end

-- What will lie, stand and fly in a fight at this place: asked for as soon as somebody has bowed. -> is all of it here?
function Stand.Expect(ctx, x: number, z: number): boolean
	local where = Lands.at(x, z)
	local names = Field.names(where)
	table.insert(names, "toon/ring_star")
	for _, name in Clods.names(where) do
		table.insert(names, name)
	end
	return ctx.World.Kit:Expect(names, 60)
end

-- The ring in the ground and what flies out of it.
function Stand:Dress()
	Stand.Expect(self.ctx, self.x, self.z)
	local folder = Instance.new("Folder")
	folder.Name = "RingField"
	folder.Parent = workspace
	self.folder = folder
	local where = Lands.at(self.x, self.z)
	self.field = Field.new(self.ctx, self, where, folder)
	self.clods = Clods.new(self.ctx, where, folder, function(x, z)
		return self:_height(x, z)
	end)
	self.throw = function(place, element)
		return self:_burst(place, element)
	end
	self.ctx.Stage.Fx.Throw = self.throw
end

function Stand:Step(dt: number): boolean
	local busy = self.room:Step(dt)
	if self.folder then
		local lies, flies = self.field:Step(dt), self.clods:Step(dt)
		busy = busy or lies or flies
	end
	return busy
end

function Stand:Back()
	self.room:Back()
	if self.folder then
		self.field:Back()
		self:_still()
	end
end

function Stand:_still()
	local Fx = self.ctx.Stage.Fx
	if Fx.Throw == self.throw then
		Fx.Throw = nil
	end
end

function Stand:Destroy()
	self.room:Destroy()
	if self.folder then
		self:_still()
		self.field:Destroy()
		self.clods:Destroy()
		self.folder:Destroy()
		self.folder = nil
	end
end

return Stand
