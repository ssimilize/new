--!native
--!optimize 2
--[[
	Litter: what lies around the feet of a kitten: pebbles, petals, dew, the house of a snail, a button, a gum bear. For her the meadow is
	as empty as a football field without it; for everybody larger there is none of it. A square of cells goes with her; what lies in a
	cell, and where, is a pure function of the place. At its rim it comes up out of the ground, so that nobody sees it appear.

	What is light flies up when she comes by, turns over and stays where it falls. And here and there somebody walks in a row.

		Litter.new(ctx) -> litter      litter:Step(her | nil, size, dt)      litter:Count() -> parts      litter:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rng = require(ReplicatedStorage.Packages.Rng)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Palette = require(ReplicatedStorage.Systems.Land.Palette)
local Roof = require(script.Parent.Roof)

local floor, sqrt, min, max, clamp = math.floor, math.sqrt, math.min, math.max, math.clamp

local CELL = 3.9
local REACH = { 9.5, 13, 15 } -- studs around her, by Prefs.Quality
local RIM = 2.5 -- studs in which it comes up out of the ground
local SHARE = 0.86 -- of the cells
local ROW, WALKS = 30, 6 -- studs of a cell for a row of walkers, and how many walk in it
local LONG = 11 -- studs from where they come out of the ground to where they go in again
local NEAR = 1.5 -- studs from her at which something flies up
local FAST = 5 -- studs a second she has to be for it
local FLIES = 0.55 -- seconds
local OVER = 0.14 -- the drawn ground (shared/Drawn) lies so high over the real one

-- { recipe, share, how high it flies, how far }
local KINDS: { [string]: { any } } = {
	toon = {
		{ "toon/bit_clover", 0.24 },
		{ "toon/bit_petal", 0.15, 1.5, 1.6 },
		{ "toon/bit_pebble", 0.13, 0.25, 0.7 },
		{ "toon/bit_daisy", 0.13 },
		{ "toon/bit_stone", 0.11, 0.3, 0.8 },
		{ "toon/bit_dew", 0.09 },
		{ "toon/bit_gold", 0.07, 1.4, 1.5 },
		{ "toon/bit_shell", 0.05, 0.2, 0.4 },
		{ "toon/bit_acorn", 0.03, 0.5, 1.1 },
	},
	plush = {
		{ "plush/bit_button", 0.24, 0.5, 0.8 },
		{ "plush/bit_bead", 0.24, 0.6, 1.5 },
		{ "plush/bit_wool", 0.2, 0.9, 0.8 },
		{ "plush/bit_heart", 0.17, 1.3, 1.3 },
		{ "plush/bit_coin", 0.15, 1, 1.1 },
	},
	jelly = {
		{ "jelly/bit_sprinkle", 0.34, 0.8, 1 },
		{ "jelly/bit_drop", 0.22 },
		{ "jelly/bit_ring", 0.18, 0.5, 1 },
		{ "jelly/bit_sugar", 0.16, 0.5, 0.9 },
		{ "jelly/star", 0.1, 0.9, 1, 0.22 },
	},
}
-- On a road nothing grows.
local WAY: { [string]: { any } } = {
	toon = {
		{ "toon/bit_stone", 0.4, 0.3, 0.8 },
		{ "toon/bit_pebble", 0.3, 0.25, 0.7 },
		{ "toon/bit_petal", 0.2, 1.5, 1.6 },
		{ "toon/bit_acorn", 0.1, 0.5, 1.1 },
	},
}
local WALKER = { toon = "toon/bit_ant", plush = "plush/bit_walker", jelly = "jelly/bit_bear" }

local Litter = {}
Litter.__index = Litter

function Litter.new(ctx: any)
	return setmetatable(
		{ _ctx = ctx, _kit = ctx.World.Kit, _slots = {}, _rows = {}, _count = 0, _clock = 0 },
		Litter
	)
end

-- May something lie here? Its height, or nil.
local function free(x: number, z: number): (number?, number?)
	local h, road = Ground.Fine(x, z)
	if h < 0.9 or Ground.Top(x, z) or Roof.floor(x, z) then
		return nil
	end
	return h, road
end

-- What lies in this cell, pure: recipe, x, y, z, turn, scale, how high and how far it flies.
function Litter.lies(gx: number, gz: number): any
	local n = Rng.seed("litter", gx, gz)
	local a, b, c, d = n % 997 / 997, n // 997 % 991 / 991, n // 13 % 983 / 983, n // 89 % 977 / 977
	if c > SHARE then
		return nil
	end
	local x, z = (gx + 0.1 + 0.8 * a) * CELL, (gz + 0.1 + 0.8 * b) * CELL
	local id = Ground.At(x, z)
	local list = KINDS[id]
	local h, road = free(x, z)
	if not list or not h then
		return nil
	end
	if (road or 0) > 0.5 then
		list = WAY[id] or list
	elseif Ground.Look(x, z, h, Ground.Slope(x, z), road or 0) == Palette.SEAM then
		list = KINDS.plush -- on the cloth of a seam lies what one sews with
	end
	local at = d
	for _, kind in list do
		at -= kind[2]
		if at < 0 then
			return {
				kind = kind[1],
				x = x,
				y = h + OVER,
				z = z,
				turn = a * 6.28,
				scale = (kind[5] or 1) * (0.8 + 0.45 * b),
				up = kind[3],
				out = kind[4],
			}
		end
	end
	return nil
end

-- The row that walks in a large cell: from, to; every second cell has one.
function Litter.row(gx: number, gz: number): any
	local n = Rng.seed("walkers", gx, gz)
	if n % 100 >= 62 then
		return nil
	end
	local a, b, c = n % 997 / 997, n // 997 % 991 / 991, n // 13 % 983 / 983
	local x, z = (gx + 0.25 + 0.5 * a) * ROW, (gz + 0.25 + 0.5 * b) * ROW
	local kind = WALKER[Ground.At(x, z) :: any]
	local way = c * 6.28
	local dx, dz = math.cos(way), math.sin(way)
	for share = -1, 1 do
		local h, road = free(x + dx * share * LONG / 2, z + dz * share * LONG / 2)
		if not kind or not h or (road or 0) > 0.5 then
			return nil
		end
	end
	return { kind = kind, x = x, z = z, dx = dx, dz = dz, wave = 0.5 + 0.5 * a }
end

local function drop(self: any, slot: any)
	if slot.thing then
		self._kit:Drop(slot.thing)
		slot.thing = nil
		self._count -= 1
	end
end

local function put(slot: any, it: any)
	slot.it, slot.flies, slot.x, slot.z, slot.turn, slot.low = it, nil, it.x, it.z, it.turn, nil
	slot.y = it.y
end

-- Where it lies: `low` = 0 on the ground, 1 = under it.
local function lay(slot: any, low: number)
	local it = slot.it
	slot.thing:PivotTo(
		CFrame.new(slot.x, slot.y - low * 1.1 * it.scale, slot.z) * CFrame.Angles(0, slot.turn, 0)
	)
end

function Litter:_clear()
	for _, slot in self._slots do
		drop(self, slot)
	end
	for _, row in self._rows do
		for _, one in row.list do
			self._kit:Drop(one)
			self._count -= 1
		end
	end
	table.clear(self._slots)
	table.clear(self._rows)
	self._at = nil
end

-- Which cells are in reach now?
function Litter:_look(her: Vector3, reach: number)
	local seen = {}
	for gx = floor((her.X - reach) / CELL), floor((her.X + reach) / CELL) do
		for gz = floor((her.Z - reach) / CELL), floor((her.Z + reach) / CELL) do
			local key = gx * 65536 + gz
			local slot = self._slots[key]
			if not slot then
				local it = Litter.lies(gx, gz)
				slot = { it = it }
				self._slots[key] = slot
				if it then
					put(slot, it)
				end
			end
			slot.seen = true
			seen[key] = true
		end
	end
	for key, slot in self._slots do
		if not seen[key] then
			drop(self, slot)
			self._slots[key] = nil
		end
	end
end

function Litter:_fly(slot: any, her: Vector3, dt: number)
	local f = slot.flies
	f.t = min(1, f.t + dt / FLIES)
	local u = f.t
	local it = slot.it
	slot.x, slot.z = f.x + f.dx * u * (2 - u), f.z + f.dz * u * (2 - u)
	slot.y = f.y + (f.to - f.y) * u + it.up * 4 * u * (1 - u)
	slot.turn = it.turn + f.spin * u
	slot.thing:PivotTo(
		CFrame.new(slot.x, slot.y, slot.z)
			* CFrame.fromAxisAngle(
				Vector3.new(f.dz, 0, -f.dx).Unit,
				2 * math.pi * u * (if it.up > 0.4 then 1 else 0)
			)
			* CFrame.Angles(0, slot.turn, 0)
	)
	if u >= 1 then
		slot.flies, slot.rest = nil, true
		lay(slot, 0)
	elseif (slot.x - her.X) ^ 2 + (slot.z - her.Z) ^ 2 > 900 then
		slot.flies = nil
	end
end

-- They come out of the ground at one end and go into it at the other, always at the same distance.
function Litter:_walk(her: Vector3, reach: number)
	local seen = {}
	if self._ctx.Prefs.Quality() > 1 then
		local far = reach + LONG / 2 + 2
		for gx = floor((her.X - far) / ROW), floor((her.X + far) / ROW) do
			for gz = floor((her.Z - far) / ROW), floor((her.Z + far) / ROW) do
				local key = gx * 65536 + gz
				local row = self._rows[key]
				local it = if row then row.it else Litter.row(gx, gz)
				if it and (it.x - her.X) ^ 2 + (it.z - her.Z) ^ 2 < far * far then
					seen[key] = true
					if not row then
						row = { it = it, list = {} }
						self._rows[key] = row
						for n = 1, WALKS do
							row.list[n] = self._kit:Put(
								it.kind,
								CFrame.new(it.x, -50, it.z),
								{ scale = 0.8, shadow = false }
							)
							self._count += 1
						end
					end
				end
			end
		end
	end
	for key, row in self._rows do
		if not seen[key] then
			for _, one in row.list do
				self._kit:Drop(one)
				self._count -= 1
			end
			self._rows[key] = nil
			continue
		end
		local it = row.it
		for n, one in row.list do
			local u = (self._clock * 0.055 + n / WALKS * 0.62) % 1
			local s = (u - 0.5) * LONG
			local side = it.wave * math.sin(u * 9)
			local x, z = it.x + it.dx * s - it.dz * side, it.z + it.dz * s + it.dx * side
			local low = clamp(1 - min(u, 1 - u) * 12, 0, 1)
			local step = math.abs(math.sin((self._clock * 7 + n * 1.3)))
			local lean = it.wave * 9 / LONG * math.cos(u * 9)
			local lx, lz = it.dx - it.dz * lean, it.dz + it.dx * lean
			one:PivotTo(
				CFrame.new(x, (Ground.Fine(x, z)) + OVER + 0.06 * step - 0.8 * low, z)
					* CFrame.Angles(0, math.atan2(lx, lz), 0.07 * math.sin(self._clock * 7 + n * 1.3))
			)
		end
	end
end

function Litter:Step(her: Vector3?, size: number, dt: number)
	self._clock += dt
	if not her or size > 0 then
		if self._at then
			self:_clear()
		end
		return
	end
	local reach = REACH[self._ctx.Prefs.Quality()] or REACH[2]
	local was = self._at
	if not was or (her - was).Magnitude > 1 then
		self:_look(her, reach)
		self._at = her
	end
	local speed = if self._last and dt > 0 then (her - self._last).Magnitude / dt else 0
	self._last = her
	local way = if speed > FAST and speed < 90 then speed else nil
	for _, slot in self._slots do
		local it = slot.it
		if not it then
			continue
		elseif slot.flies then
			self:_fly(slot, her, dt)
			continue
		end
		local dx, dz = slot.x - her.X, slot.z - her.Z
		local far = sqrt(dx * dx + dz * dz)
		local low = clamp((far - reach + RIM) / RIM, 0, 1)
		if low >= 1 then
			drop(self, slot)
			slot.low = nil
			continue
		end
		if not slot.thing then
			slot.thing = self._kit:Put(
				it.kind,
				CFrame.new(slot.x, slot.y - 2, slot.z),
				{ scale = it.scale, shadow = false }
			)
			self._count += 1
		end
		if slot.low ~= low then
			slot.low = low
			lay(slot, low)
		end
		if far > NEAR * 1.6 then
			slot.rest = nil
		elseif way and it.up and far < NEAR and not slot.rest and math.abs(her.Y - slot.y) < 2.5 then
			local k = max(far, 0.2)
			local out = it.out * min(1.6, 0.6 + way / 30)
			local x, z = slot.x + dx / k * out, slot.z + dz / k * out
			slot.flies = {
				t = 0,
				x = slot.x,
				y = slot.y,
				z = slot.z,
				dx = dx / k * out + 0.001,
				dz = dz / k * out,
				to = (Ground.Fine(x, z)) + OVER,
				spin = if (slot.turn * 10) % 2 > 1 then 4 else -4,
			}
		end
	end
	self:_walk(her, reach)
end

function Litter:Count(): number
	return self._count
end

function Litter:Destroy()
	self:_clear()
end

return Litter
