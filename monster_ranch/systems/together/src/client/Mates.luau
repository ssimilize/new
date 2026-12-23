--[[
	Mates: who flies beside the player. In a Great Launch the others of the server, in the course of the week the ghosts of
	friends. They live in the window of the own flight, wherever their own phone shows them.

		local mates = Mates.new(world)
		mates:Add({ key, flyer?, character?, name, at? })            beside the window, x and y from mates:Tell
		mates:Add({ key, way, name })                                a ghost: on the way it once flew
		mates:Tell({ [key] = { t, x, y } })     mates:Step(dt)     mates:Clear()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Systems.Together.Rules)

local Near = require(script.Parent.Near)
local Tag = require(script.Parent.Tag)

local LYING = CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.Angles(math.rad(26), 0, 0)
local LIGHT = Color3.fromRGB(190, 236, 255)
local JOIN = 1.3 -- seconds from the plank to the place beside me
local LEAVE = 1.5

-- Beside the window the player steers in, never before it: across, up, ahead.
local PLACES = {
	Vector3.new(18, 1, -7),
	Vector3.new(-18, 2, -9),
	Vector3.new(23, -5, -14),
	Vector3.new(-23, -4, -16),
	Vector3.new(20, 8, -22),
	Vector3.new(-20, 9, -24),
	Vector3.new(27, 3, -32),
}

local Mates = {}
Mates.__index = Mates

function Mates.new(world: any)
	return setmetatable({ world = world, all = {}, count = 0, time = 0 }, Mates)
end

function Mates:Add(row: any)
	self:Remove(row.key)
	local world = self.world
	local flyer = row.flyer
		or Near.flyer({ character = row.character, parent = world.folder, reduced = true, critters = nil })
	if not flyer then
		return
	end
	local ghost = row.way ~= nil
	self.count += 1
	flyer:Pose("fly")
	if ghost then
		for _, one in flyer.Folder:GetDescendants() do
			if one:IsA("BasePart") then
				one.Color, one.Material = LIGHT, Enum.Material.SmoothPlastic
				one.Transparency = math.max(one.Transparency, 0.5)
			end
		end
		flyer.Rim.OutlineTransparency = 0.45
	end
	self.all[row.key] = {
		flyer = flyer,
		way = row.way,
		from = row.at,
		place = PLACES[(self.count - 1) % #PLACES + 1],
		x = 0,
		y = 0,
		vx = 0,
		goalX = 0,
		goalY = 0,
		age = 0,
		phase = self.count * 1.7,
		tag = Tag.new(world, row.name, { up = 3.4, size = if ghost then 0.8 else 1 }),
	}
end

function Mates:Remove(key: string)
	local mate = self.all[key]
	if mate then
		self.all[key] = nil
		mate.tag:Destroy()
		mate.flyer:Destroy()
	end
end

function Mates:Clear()
	for key in table.clone(self.all) do
		self:Remove(key)
	end
	self.count = 0
end

function Mates:Tell(sides: { [string]: any })
	for key, side in sides do
		local mate = self.all[key]
		if mate then
			mate.goalX, mate.goalY = side.x / 10, side.y / 10
		end
	end
end

-- They wave, and everybody goes on to their own top.
function Mates:Part()
	for _, mate in self.all do
		if not mate.gone then
			mate.gone = 0
			mate.flyer:Pose("cheer")
		end
	end
end

function Mates:Step(dt: number)
	if next(self.all) == nil then
		return
	end
	local now = Near.now(self.world.ctx)
	if not now or not now.frame then
		self.waited = (self.waited or 0) + dt
		if self.waited > 0.5 then
			self:Clear()
		end
		return
	end
	self.waited = 0
	self.time += dt
	local climbing = now.phase == "climb"
	if not climbing then
		self:Part()
	end
	local t = now.leg.Now
	for key, mate in self.all do
		mate.age += dt
		local frame, x, y = nil, nil, nil
		if mate.gone then
			mate.gone += dt
			if mate.gone > LEAVE then
				self:Remove(key)
				continue
			end
		end
		if mate.way then
			local gx, gy = Rules.at(mate.way, t)
			mate.vx += ((gx - mate.x) / math.max(dt, 1e-3) - mate.vx) * math.min(1, dt * 8)
			mate.x, mate.y = gx, gy
			frame = if climbing then now.way:Ahead(t * now.pace, 3) else now.frame
			x, y = gx, gy
		else
			local vx = (mate.goalX - mate.x) * 3
			mate.vx += (vx - mate.vx) * math.min(1, dt * 6)
			mate.x += mate.vx * dt
			mate.y += (mate.goalY - mate.y) * math.min(1, dt * 3)
			local place = mate.place
			frame = if climbing
				then now.way:Ahead(t * now.pace, -place.Z)
				else now.frame * CFrame.new(0, 0, place.Z)
			x = place.X + 0.4 * mate.x + 0.7 * math.sin(self.time * 1.3 + mate.phase)
			y = place.Y + 0.5 * mate.y + 0.8 * math.sin(self.time * 0.9 + 2 * mate.phase)
		end
		local spot = frame * CFrame.new(x, y, 0)
		if mate.gone then
			-- Off to the side and up, each its own way.
			local u = mate.gone / LEAVE
			spot *= CFrame.new((if x >= 0 then 1 else -1) * 60 * u * u, 30 * u, -40 * u * u)
		end
		if mate.from and mate.age < JOIN then
			local u = mate.age / JOIN
			local s = u * u * (3 - 2 * u)
			spot = spot.Rotation + (mate.from + Vector3.yAxis * 60 * mate.age):Lerp(spot.Position, s)
		end
		local flyer = mate.flyer
		flyer:Pass(dt)
		flyer:Wind(-frame.LookVector, math.clamp(mate.vx, -30, 30), 0, frame.XVector, frame.YVector)
		flyer:Place(spot * LYING * CFrame.new(0, -flyer.Doll.Height * 0.55, 0))
		mate.tag:Place(spot.Position)
	end
end

return Mates
