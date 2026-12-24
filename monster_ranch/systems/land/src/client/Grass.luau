--!native
--!optimize 2
--[[
	Grass: the tufts around whoever looks, only on this machine. A square of cells follows the eye; a tuft that falls out behind
	is set down again in front. Which cell has one, and which, is a pure function of the place, so a meadow looks the same when
	one comes back. How coarse the cells are depends on how high the eye is over the ground: small ones stand in a forest.

		Grass.new(ctx) -> grass      grass:Step(eye)      grass:Count() -> tufts that stand      grass:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Palette = require(ReplicatedStorage.Systems.Land.Palette)

local floor, noise = math.floor, math.noise

-- up to this height of the eye over the ground: cell in studs, cells from side to side by Prefs.Quality, scale
local STEPS = {
	{ up = 7, cell = 4.6, many = { 12, 20, 26 }, low = 1.1, high = 2.3 },
	{ up = 34, cell = 9.5, many = { 12, 22, 30 }, low = 0.7, high = 1.6 },
	{ up = 1e9, cell = 24, many = { 0, 18, 26 }, low = 1.4, high = 2.6 },
}
local PUT = 0.0008 -- seconds a frame
local HOME = 54 -- studs around a site where nothing of this grows

local Grass = {}
Grass.__index = Grass

function Grass.new(ctx: any)
	return setmetatable(
		{ _ctx = ctx, _kit = ctx.World.Kit, _slots = {}, _step = 0, _todo = {}, _count = 0 },
		Grass
	)
end

local function clear(self: any)
	for _, slot in self._slots do
		if slot.thing then
			self._kit:Drop(slot.thing)
		end
	end
	table.clear(self._slots)
	table.clear(self._todo)
	self._count = 0
end

-- What grows in this cell? Recipe and place, or nil.
local function grown(gx: number, gz: number, step: any): (string?, CFrame?, number?)
	local n = Rng.seed("tuft", gx, gz, step.cell)
	local a, b, c, d = n % 997 / 997, n // 997 % 991 / 991, n // 13 % 983 / 983, n // 89 % 977 / 977
	local x, z = (gx + 0.15 + 0.7 * a) * step.cell, (gz + 0.15 + 0.7 * b) * step.cell
	-- in tufts and glades, not as if somebody had sown them
	if
		c
		> 0.3
			+ 1.1 * noise(x / 37, z / 37, 3.1)
			+ 0.5 * noise(x / 11, z / 11, 7.7)
			+ (if step.cell < 5 then 0.25 else 0)
	then
		return nil
	end
	local id = Ground.At(x, z)
	local look = Palette.Of[id]
	local h, road = Ground.Fine(x, z)
	if road > 0 or h < 1.5 or Ground.Top(x, z) then
		return nil
	end
	local slot = Ground.Look(x, z, h, Ground.Slope(x, z), road)
	if slot == look.road or slot == look.cliff or slot == Palette.SEAM or slot == Palette.BED then
		return nil
	end
	if id == "toon" then
		for _, site in Lands.SITES do
			if (site.x - x) ^ 2 + (site.z - z) ^ 2 < HOME * HOME then
				return nil
			end
		end
	end
	local name = if id == "toon" and d < 0.13 then "toon/tuft_bud" else id .. "/tuft"
	local scale = step.low + (step.high - step.low) * d * d
	return name, CFrame.new(x, Ground.Height(x, z), z) * CFrame.Angles(0, a * 6.28, 0), scale
end

local function place(self: any, slot: any, step: any)
	local name, at, scale = grown(slot.gx, slot.gz, step)
	if slot.thing and (not name or slot.name ~= name) then
		self._kit:Drop(slot.thing)
		slot.thing = nil
		self._count -= 1
	end
	if name then
		if slot.thing then
			slot.thing:PivotTo(at)
		else
			slot.thing = self._kit:Put(name, at, { scale = scale, shadow = false })
			slot.name = name
			self._count += 1
		end
	end
end

function Grass:Step(eye: Vector3)
	local up = eye.Y - Ground.Height(eye.X, eye.Z)
	local index = self._step
	-- a little slack, or a camera at the border would change it all the time
	if index == 0 or up > STEPS[index].up * 1.25 or (index > 1 and up < STEPS[index - 1].up * 0.8) then
		index = 1
		while up > STEPS[index].up do
			index += 1
		end
	end
	local step = STEPS[index]
	local many = step.many[self._ctx.Prefs.Quality()] or step.many[2]
	if index ~= self._step or many ~= self._many then
		clear(self)
		self._step, self._many = index, many
		self._bx = nil
	end
	local bx, bz = floor(eye.X / step.cell) - many // 2, floor(eye.Z / step.cell) - many // 2
	local todo = self._todo
	if bx ~= self._bx or bz ~= self._bz then
		self._bx, self._bz = bx, bz
		for i = 0, many - 1 do
			for j = 0, many - 1 do
				local key = i * many + j
				local gx, gz = bx + (i - bx) % many, bz + (j - bz) % many
				local slot = self._slots[key]
				if not slot then
					slot = {}
					self._slots[key] = slot
				end
				if slot.gx ~= gx or slot.gz ~= gz then
					slot.gx, slot.gz = gx, gz
					if not slot.waits then
						slot.waits = true
						table.insert(todo, slot)
					end
				end
			end
		end
	end
	local began = os.clock()
	while #todo > 0 and os.clock() - began < PUT do
		local slot = table.remove(todo) :: any
		slot.waits = nil
		place(self, slot, step)
	end
end

function Grass:Count(): number
	return self._count
end

function Grass:Destroy()
	clear(self)
end

return Grass
