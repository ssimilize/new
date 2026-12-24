--!native
--!optimize 2
--[[
	Grass: the tufts around whoever looks, only on this machine. A square of cells follows the eye; a tuft that falls out behind
	is set down again in front. Which cell has one, and which, is a pure function of the place, so a meadow looks the same when
	one comes back. How coarse the cells are depends on how high the eye is over the ground: small ones stand in a forest.

		Grass.new(ctx) -> grass      grass:Step(eye)      grass:Count() -> tufts that stand      grass:Destroy()
		grass:Again(x, z, r)         something was built there, or taken away (Roof)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Dog = require(ReplicatedStorage.Systems.Land.Dog)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Palette = require(ReplicatedStorage.Systems.Land.Palette)
local Spots = require(ReplicatedStorage.Systems.Land.Spots)
local Roof = require(script.Parent.Roof)

local floor, noise = math.floor, math.noise

-- up to this height of the eye over the ground: cell in studs, cells from side to side by Prefs.Quality, scale
local STEPS = {
	{ up = 7, cell = 4.6, many = { 12, 20, 26 }, low = 1.1, high = 2.3 },
	{ up = 34, cell = 7.5, many = { 14, 28, 38 }, low = 0.7, high = 1.5 },
	{ up = 1e9, cell = 24, many = { 0, 18, 26 }, low = 1.4, high = 2.6 },
}
local TALL = Vector3.new(335, 0, 330) -- Tall Grass (design/wild/lands/toon.md)
-- What lies between the blades for a kitten: { recipe, share of the cells, scale }.
local TINY: { [string]: { any } } = {
	toon = {
		{ "toon/tiny_clover", 0.09, 1.1 },
		{ "toon/tiny_shroom", 0.045, 1.2 },
		{ "toon/tiny_dew", 0.05, 1 },
		{ "toon/tiny_lady", 0.018, 0.9 },
		{ "toon/tiny_crumb", 0.014, 1 },
		{ "toon/tiny_luck", 0.001, 1.1 },
	},
	jelly = { { "jelly/decor_gum", 0.08, 1.4 }, { "jelly/star", 0.012, 0.5 }, { "jelly/cherry", 0.03, 0.25 } },
	clay = { { "clay/clod", 0.08, 0.4 }, { "clay/star", 0.01, 0.4 } },
	plush = { { "plush/decor_pin", 0.05, 1.2 }, { "plush/yarn", 0.03, 0.35 }, { "plush/star", 0.01, 0.5 } },
	foil = { { "foil/star", 0.04, 0.6 } },
	painted = { { "painted/decor_dab", 0.05, 0.8 }, { "painted/star", 0.012, 0.4 } },
	film = { { "film/flower", 0.04, 0.4 }, { "film/star", 0.01, 0.4 } },
	fluff = {
		{ "fluff/feather", 0.06, 0.6 },
		{ "fluff/decor_mallow", 0.03, 0.9 },
		{ "fluff/star", 0.01, 0.5 },
	},
	moon = { { "moon/rock", 0.05, 0.25 }, { "moon/star", 0.02, 0.5 } },
}
local PUT = 0.0008 -- seconds a frame
local MOWN = 6 -- studs beside a road and around a mouse hole in which nothing is higher than a kitten sees over
local OVER = 4 -- so high it may be there
local HIGH = { tuft_tall = 7.4, blades = 12 } -- how tall a tuft is at scale 1; the others:
local TUFT = 3.6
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

-- At the door of a mouse?
local function beside(id: string, x: number, z: number): boolean
	for _, hole in Spots.of(id, "hole") do
		if (hole.x - x) ^ 2 + (hole.z - z) ^ 2 < (hole.r + MOWN) ^ 2 then
			return true
		end
	end
	return false
end

-- What grows in this cell? Recipe and place, or nil.
local function grown(gx: number, gz: number, step: any): (string?, CFrame?, number?)
	local n = Rng.seed("tuft", gx, gz, step.cell)
	local a, b, c, d = n % 997 / 997, n // 997 % 991 / 991, n // 13 % 983 / 983, n // 89 % 977 / 977
	local x, z = (gx + 0.15 + 0.7 * a) * step.cell, (gz + 0.15 + 0.7 * b) * step.cell
	local bloom = Ground.Bloom(x, z)
	local tiny: any = nil
	if step.cell < 5 then
		local at = (a * 31 + b * 17) % 1
		for _, row in TINY[Ground.At(x, z)] do
			at -= row[2]
			if at < 0 then
				tiny = row
				break
			end
		end
	end
	-- in tufts and glades, not as if somebody had sown them; close together where it blooms
	if
		not tiny
		and c
			> (if bloom then 1.1 else 0.42) + 1.1 * noise(x / 37, z / 37, 3.1) + 0.5 * noise(
				x / 11,
				z / 11,
				7.7
			) + (if step.cell < 5 then 0.25 else 0)
	then
		return nil
	end
	local id = Ground.At(x, z)
	local look = Palette.Of[id]
	local h, road, edge = Ground.Fine(x, z)
	if road > 0 or h < 1.5 or Ground.Top(x, z) or (id == "toon" and Dog.lying(x, z)) or Roof.floor(x, z) then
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
	if tiny then
		return tiny[1], CFrame.new(x, h, z) * CFrame.Angles(0, a * 6.28, 0), tiny[3] * (0.75 + 0.5 * d)
	end
	local name = id .. "/tuft"
	local mown = step.cell < 5 and (edge < MOWN or beside(id, x, z))
	if id == "toon" and step.cell < 5 and not mown and (x - TALL.X) ^ 2 + (z - TALL.Z) ^ 2 < 82 * 82 then -- the jungle, only for a kitten
		return "toon/blades", CFrame.new(x, h, z) * CFrame.Angles(0, a * 6.28, 0), 0.75 + 0.5 * d
	end
	if id == "toon" then
		if Ground.Paw(x, z) then -- pressed flat
			return nil
		end
		local flower = bloom and slot == bloom and Palette.Flower[bloom]
		if flower and d < 0.93 then
			name = "toon/tuft_" .. flower
		elseif slot == look.clover and d < 0.7 then
			name = "toon/tuft_clover"
		elseif d < 0.1 then
			name = "toon/tuft_bud"
		elseif d > (if slot == look.patch then 0.75 else 0.92) then
			name = "toon/tuft_tall"
		end
	end
	local scale = step.low + (step.high - step.low) * d * d
	if mown then
		scale = math.min(scale, OVER / (HIGH[string.match(name, "/(.+)$")] or TUFT))
	end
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

function Grass:Again(x: number, z: number, r: number)
	local step = STEPS[self._step]
	for _, slot in self._slots do
		if
			not slot.waits
			and ((slot.gx + 0.5) * step.cell - x) ^ 2 + ((slot.gz + 0.5) * step.cell - z) ^ 2 < (r + step.cell) ^ 2
		then
			slot.waits = true
			table.insert(self._todo, slot)
		end
	end
end

function Grass:Count(): number
	return self._count
end

function Grass:Destroy()
	clear(self)
end

return Grass
