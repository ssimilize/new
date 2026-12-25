--!native
--!optimize 2
--[[
	Snow: what lies on a land while it snows there (shared/Snow says how much and where). Two things: a thin sheet over the whole land that comes
	up through the ground and turns it white, a square at a time; and around whoever looks heaps of it, as high as a horse's knee and higher
	than a kitten. Whoever walks through them treads a path that stays, and what stands between the eye and her goes down, too.

		Snow.new(ctx) -> snow
		snow:Step(eye, feet, fallen, dt)      every frame; feet = { { x, z, r } }: who treads it down, hers first; fallen 0..1: how much has come
		                                      down by now (0: it goes away again, within WANES seconds)
		snow:Deep() -> 0..1                   how much lies there now
		snow:Count() -> squares, heaps        snow:Destroy()
		Snow.fallen(since, now) -> 0..1       after so long a snowfall
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rng = require(ReplicatedStorage.Packages.Rng)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Rule = require(ReplicatedStorage.Systems.Land.Snow)
local Mesh = require(script.Parent.Mesh)
local Roof = require(script.Parent.Roof)
local Cover = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Cover)

local floor, max, min, abs, sqrt, clamp = math.floor, math.max, math.min, math.abs, math.sqrt, math.clamp

local SIZE = Rule.SIZE
local FILLS, WANES = 40, 14 -- seconds
local REACH = { 190, 420, 620 } -- studs of the sheet, by Prefs.Quality
local FINE = { 0, 130, 190 } -- up to there with a point every 4 studs, beyond every 8
local PAUSE = 0.3 -- seconds from one square to the next: each is a jerk of some milliseconds
-- up to this height of the eye over the ground: studs of a cell, cells from side to side by quality, how large a heap is
local STEPS = {
	{ up = 9, cell = 5, many = { 8, 14, 20 }, low = 0.7, high = 1.1 },
	{ up = 36, cell = 8, many = { 8, 16, 24 }, low = 1.05, high = 1.75 },
}
local KINDS =
	{ "stuffing_1", "stuffing_2", "stuffing_2", "stuffing_3", "stuffing_2", "stuffing_3", "stuffing_3" }
local HALF, TALL = 4, 3.2 -- studs of a heap at scale 1: from its middle to its side, and up
local THIN = 0.2 -- studs of the sheet that have to lie there for a heap on it
local LEFT = 0.16 -- of its height, when it has been trodden down
local TREADS, RISES = 0.14, 0.7 -- seconds
local TROD, PATHS = 2.5, 1600 -- studs of a cell that remembers feet, and so many of them
local TURNS = 6 -- a heap is looked at in every so many frames; those on their way in each
local PUT = 0.0007 -- seconds a frame
local PUFFS = 0.16 -- seconds between two clouds of it around her feet

local Snow = {}
Snow.__index = Snow

function Snow.new(ctx: any): any
	local folder = Instance.new("Folder")
	folder.Name = "Snow"
	folder.Parent = workspace
	return setmetatable({
		_ctx = ctx,
		_kit = ctx.World.Kit,
		_folder = folder,
		_deep = 0,
		_tiles = {}, -- [key] = { x, z, grain, part | false, at }
		_slots = {},
		_todo = {},
		_moving = {}, -- [slot] = true
		_trod = {}, -- [cell] = true
		_path = {}, -- the cells in the order in which they were trodden
		_next = 1,
		_step = 0,
		_frame = 0,
		_count = 0,
		_rest = 0,
		_puffs = 0,
	}, Snow)
end

function Snow.fallen(since: number, now: number): number
	return clamp((now - since) / FILLS, 0, 1)
end

function Snow:Deep(): number
	return self._deep
end

function Snow:Count(): (number, number)
	local squares = 0
	for _, tile in self._tiles do
		squares += if tile.part then 1 else 0
	end
	return squares, self._count
end

-- ─── The sheet ───

local function under(tile: any, deep: number): CFrame
	return tile.at - Vector3.new(0, (1 - deep) * Rule.RISE, 0)
end

function Snow:_lay(cx: number, cz: number, grain: number)
	self._busy = true
	task.spawn(function()
		local more = Cover.Work(0.001, 0.006)
		local function rest()
			if not more() then
				task.wait()
				more = Cover.Work(0.001, 0.006)
			end
		end
		local ok, part = pcall(function()
			local tile = Rule.tile(cx, cz, grain, rest)
			return if tile then Mesh.make(tile, rest, { "Plaster", 1 }) else nil
		end)
		self._busy = false
		self._rest = os.clock() + PAUSE
		if not ok then
			warn("[land] a piece of the snow did not come: " .. tostring(part))
			self._rest = os.clock() + 3
			return
		end
		local key = cx * 4096 + cz
		if self._over or self._deep == 0 then
			if part then
				part:Destroy()
			end
			return
		end
		local was = self._tiles[key]
		local x, z = (cx + 0.5) * SIZE, (cz + 0.5) * SIZE
		local tile = { x = x, z = z, grain = grain, part = part or false, at = nil, y = nil }
		if part then
			part.Name = "Snow"
			tile.at = part.CFrame + Vector3.new(x, 0, z)
			part.CFrame = under(tile, self._deep)
			part.Parent = self._folder
		end
		self._tiles[key] = tile
		if was and was.part then
			was.part:Destroy()
		end
	end)
end

function Snow:_sheet(eye: Vector3, moved: boolean)
	local quality = self._ctx.Prefs.Quality()
	local reach, fine = REACH[quality] or REACH[2], FINE[quality] or FINE[2]
	for key, tile in self._tiles do
		if max(abs(tile.x - eye.X), abs(tile.z - eye.Z)) > reach + 1.5 * SIZE then
			if tile.part then
				tile.part:Destroy()
			end
			self._tiles[key] = nil
		elseif tile.part and moved then
			tile.part.CFrame = under(tile, self._deep)
		end
	end
	if self._busy or os.clock() < self._rest then
		return
	end
	local best, near = nil, math.huge
	for cx = floor((eye.X - reach) / SIZE), floor((eye.X + reach) / SIZE) do
		for cz = floor((eye.Z - reach) / SIZE), floor((eye.Z + reach) / SIZE) do
			local dx, dz = (cx + 0.5) * SIZE - eye.X, (cz + 0.5) * SIZE - eye.Z
			local far = max(abs(dx), abs(dz)) - SIZE / 2
			local grain = if far < fine then 4 else 8
			local tile = self._tiles[cx * 4096 + cz]
			-- first all of it, then the near ones better; a fine one stays fine
			local rank = dx * dx + dz * dz + (if tile then 1e7 else 0)
			if (not tile or tile.part and tile.grain > grain) and rank < near then
				best, near = { cx, cz, grain }, rank
			end
		end
	end
	if best then
		self:_lay(best[1], best[2], best[3])
	end
end

-- ─── The heaps ───

local function cell(x: number, z: number): number
	return floor(x / TROD) * 65536 + floor(z / TROD)
end

function Snow:_tread(x: number, z: number, r: number)
	for dx = -r, r, TROD do
		for dz = -r, r, TROD do
			local key = cell(x + dx, z + dz)
			if dx * dx + dz * dz <= r * r + 1 and not self._trod[key] then
				local old = self._path[self._next]
				if old then
					self._trod[old] = nil
				end
				self._trod[key], self._path[self._next] = true, key
				self._next = self._next % PATHS + 1
			end
		end
	end
end

function Snow:_walked(x: number, z: number, r: number): boolean
	for dx = -r, r, TROD do
		for dz = -r, r, TROD do
			if self._trod[cell(x + dx, z + dz)] then
				return true
			end
		end
	end
	return false
end

-- Which heap lies in a cell: recipe, its place, scale; or nil.
function Snow.heap(gx: number, gz: number, step: any): (string?, CFrame?, number?)
	local n = Rng.seed("snow", gx, gz, step.cell)
	local a, b, c, d = n % 997 / 997, n // 997 % 991 / 991, n // 13 % 983 / 983, n // 89 % 977 / 977
	local x, z = (gx + 0.15 + 0.7 * a) * step.cell, (gz + 0.15 + 0.7 * b) * step.cell
	local id = Ground.At(x, z)
	if not Rule.LANDS[id] or Ground.Top(x, z) or Roof.floor(x, z) then
		return nil
	end
	local deep = Rule.deep(x, z)
	if deep < THIN then
		return nil
	end
	-- in drifts, not as if somebody had put them down
	if c > 0.72 + 1.3 * math.noise(x / 37, z / 37, 5.2) + 0.4 * deep then
		return nil
	end
	local kind = id .. "/" .. KINDS[n // 7 % #KINDS + 1]
	local scale = (step.low + (step.high - step.low) * d) * min(1, 0.6 + 0.6 * deep)
	return kind, CFrame.new(x, Ground.Height(x, z) + 0.7 * deep, z) * CFrame.Angles(0, a * 6.28, 0), scale
end

function Snow:_clear()
	for _, slot in self._slots do
		if slot.thing then
			self._kit:Drop(slot.thing)
		end
	end
	table.clear(self._slots)
	table.clear(self._todo)
	table.clear(self._moving)
	self._count, self._bx = 0, nil
end

function Snow:_place(slot: any, step: any)
	local name, at, scale = Snow.heap(slot.gx, slot.gz, step)
	self._moving[slot] = nil
	if slot.thing then -- its size is that of its cell
		self._kit:Drop(slot.thing)
		slot.thing = nil
		self._count -= 1
	end
	if name then
		slot.at, slot.half, slot.tall = at, HALF * (scale :: number), TALL * (scale :: number)
		slot.x, slot.y, slot.z = (at :: CFrame).X, (at :: CFrame).Y, (at :: CFrame).Z
		slot.trod = self:_walked(slot.x, slot.z, slot.half * 0.6)
		slot.low = if slot.trod then 1 else 0
		slot.under = 1e9
		slot.thing =
			self._kit:Put(name, at :: CFrame - Vector3.new(0, 30, 0), { scale = scale, shadow = false })
		self._count += 1
	end
end

-- Between the eye and her, and higher than the line from one to the other?
local function hides(slot: any, eye: Vector3, her: any, y: number): boolean
	local dx, dz = her.x - eye.X, her.z - eye.Z
	local long = sqrt(dx * dx + dz * dz)
	if long < 0.5 or long > 60 then
		return false
	end
	local fx, fz = slot.x - eye.X, slot.z - eye.Z
	local along = (fx * dx + fz * dz) / long
	if along < -slot.half or along > long + 1 or abs(fz * dx - fx * dz) / long > slot.half * 0.75 + her.r then
		return false
	end
	return slot.y + slot.tall > eye.Y + (y - eye.Y) * clamp(along / long, 0, 1) - 0.4
end

function Snow:_heaps(eye: Vector3, feet: { any }, dt: number)
	local up = eye.Y - Ground.Height(eye.X, eye.Z)
	local index = self._step
	if index == 0 or up > STEPS[index].up * 1.25 or index > 1 and up < STEPS[index - 1].up * 0.8 then
		index = 1
		while index < #STEPS and up > STEPS[index].up do
			index += 1
		end
	end
	local high = up > STEPS[#STEPS].up * 1.25
	local step = STEPS[index]
	local many = if high then 0 else step.many[self._ctx.Prefs.Quality()] or step.many[2]
	if index ~= self._step or many ~= self._many then
		self:_clear()
		self._step, self._many = index, many
	end
	if many == 0 then
		return
	end
	local bx, bz = floor(eye.X / step.cell) - many // 2, floor(eye.Z / step.cell) - many // 2
	if bx ~= self._bx or bz ~= self._bz then
		self._bx, self._bz = bx, bz
		for i = 0, many - 1 do
			for j = 0, many - 1 do
				local slot = self._slots[i * many + j]
				if not slot then
					slot = {}
					self._slots[i * many + j] = slot
				end
				local gx, gz = bx + (i - bx) % many, bz + (j - bz) % many
				if slot.gx ~= gx or slot.gz ~= gz then
					slot.gx, slot.gz = gx, gz
					if not slot.waits then
						slot.waits = true
						table.insert(self._todo, slot)
					end
				end
			end
		end
	end
	local more = Cover.Work(PUT)
	while #self._todo > 0 and more() do
		local slot = table.remove(self._todo) :: any
		slot.waits = nil
		self:_place(slot, step)
	end

	local her = feet[1]
	local fresh = false
	for _, foot in feet do
		self:_tread(foot.x, foot.z, foot.r)
	end
	self._frame += 1
	local edge = many * step.cell / 2
	local hers = if her then Ground.Height(her.x, her.z) + 0.6 else 0
	local function turn(slot: any)
		if not slot.thing or slot.waits then
			return
		end
		if not slot.trod then
			for _, foot in feet do
				if (foot.x - slot.x) ^ 2 + (foot.z - slot.z) ^ 2 < (foot.r + 0.8 * slot.half) ^ 2 then
					slot.trod = true
					fresh = fresh or foot == her
				end
			end
		end
		local wish = if slot.trod or her and hides(slot, eye, her, hers) then 1 else 0
		if slot.low ~= wish then
			slot.low = if wish == 1 then min(1, slot.low + dt / TREADS) else max(0, slot.low - dt / RISES)
			self._moving[slot] = if slot.low ~= wish then true else nil
		end
		-- small at the rim, so that nobody sees where they end
		local rim = clamp((edge - max(abs(slot.x - eye.X), abs(slot.z - eye.Z))) / (0.3 * edge), 0, 1)
		local seen = rim * clamp(self._deep * 2 - 1, 0, 1) -- they come when the sheet is there
		local low = slot.low * slot.low * (3 - 2 * slot.low)
		local down = slot.tall * (1 - seen * (1 - low * (1 - LEFT)))
		if abs(down - slot.under) > 0.03 then
			slot.under = down
			slot.thing:PivotTo(slot.at - Vector3.new(0, down, 0))
		end
	end
	for i = self._frame % TURNS, many * many - 1, TURNS do
		local slot = self._slots[i]
		if slot and not self._moving[slot] then
			turn(slot)
		end
	end
	for slot in self._moving do
		turn(slot)
	end
	if fresh and os.clock() > self._puffs then
		self._puffs = os.clock() + PUFFS
		self._ctx.Stage.Fx:Burst(
			"feathers",
			CFrame.new(her.x, hers + her.r * 0.5, her.z),
			{ size = 0.35 + 0.12 * her.r }
		)
	end
end

function Snow:Step(eye: Vector3, feet: { any }, fallen: number, dt: number)
	local was = self._deep
	self._deep = if fallen >= was then min(fallen, was + dt * 0.5) else max(fallen, was - dt / WANES)
	if self._deep <= 0 then
		if was > 0 or next(self._slots) then
			self:_clear()
			table.clear(self._trod)
			table.clear(self._path)
			self._next = 1
			for key, tile in self._tiles do
				if tile.part then
					tile.part:Destroy()
				end
				self._tiles[key] = nil
			end
		end
		return
	end
	self._shown = self._shown or 0
	local moved = abs(self._deep - self._shown) > 0.004
	if moved then
		self._shown = self._deep
	end
	self:_sheet(eye, moved)
	self:_heaps(eye, feet, dt)
end

function Snow:Destroy()
	self._over = true
	self:_clear()
	self._folder:Destroy()
end

return Snow
