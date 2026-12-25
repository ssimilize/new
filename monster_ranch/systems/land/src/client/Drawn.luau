--!native
--!optimize 2
--[[
	Drawn: lays the drawn ground (shared/Drawn) around whoever looks, one tile after the other: squares of 128 studs near the eye, and beyond
	them coarse ones of 256 and 512, up to the horizon. At every place lies one of them and never two: a coarse one stays until all four
	that shall take its place are there, and where a coarse one is not made yet, what is left of the finer ones stands in for it.

	A fine tile lies only where the real ground has arrived: over an empty place it is a plate in the air, and one sees the sea under it.
	While she runs they come slowly (Config.PACE), on a weak phone only the one under her feet, and they stay for a while: the engine makes
	each one in one piece.

	By night the threads of the cloth shine, as if somebody had a lamp under the blanket: they are a part of their own in each tile, and
	only its material and colour change, so nothing is made at dusk.

		Drawn.new(ctx) -> drawn      drawn:Step(eye)  now and then      drawn:Destroy()
		      In pictures and specs without an engine the coarse ones come only where the workspace has the attribute DrawFar.
		drawn:Count() -> tiles that lie, fine ones still wanted, coarse ones still wanted
		drawn:Waves(now, still)      as often as you like: the foam along the shore comes and goes; still = 0..1: the water is frozen
		drawn:Night(dark)            a few times a second; dark = 0..1 as the lamps know it: the seams light up one square after the other
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Land.Config)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Palette = require(ReplicatedStorage.Systems.Land.Palette)
local Plan = require(ReplicatedStorage.Systems.Land.Drawn)
local Tide = require(ReplicatedStorage.Systems.Land.Tide)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Mesh = require(script.Parent.Mesh)
local Cover = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Cover)

local SIZE = Plan.SIZE
local RAYS = { 8, SIZE / 2, SIZE - 8 } -- the ground comes in squares of 64
local ASKS = 3 -- places in one step
local CLOSE = 30 -- studs from her: this one comes first and fast, whatever else is made
local LATER = 0.6 -- seconds until a bare place is asked again
local SHINE, WHITE = Color3.fromRGB(255, 176, 72), Color3.new(1, 1, 1) -- the threads by night, over their own paint, and by day
local FAINT = 0.3 -- share of the light with which they begin
-- The lines of the foam from the bank outwards: how much of each is seen at rest, how much more in its wave, and when in a wave that is.
-- The outermost first: so one runs up to the shore.
local WAVE = { { 0.62, 0.3, 0.78 }, { 0, 0.8, 0.46 }, { 0, 0.62, 0.16 } }
local LONG, HALF = 4.2, 0.24 -- seconds from wave to wave; half of the time a line is seen, as a share of that
local max, min = math.max, math.min

local Drawn = {}
Drawn.__index = Drawn

function Drawn.new(ctx: any)
	local folder = Instance.new("Folder")
	folder.Name = "DrawnLand"
	folder.Parent = workspace
	local ground = workspace:FindFirstChildOfClass("Terrain")
	local ray = nil
	if ground then
		ray = RaycastParams.new()
		ray.FilterType = Enum.RaycastFilterType.Include
		ray.FilterDescendantsInstances = { ground }
		ray.IgnoreWater = true
	end
	return setmetatable({
		_ctx = ctx,
		_folder = folder,
		-- [key] = { grain, cx, cz, x, z, part or false, sewn, lies: seen just now, used: when last, asked: when, bare: no ground under it }
		_tiles = {},
		_bare = {}, -- [key] = until when nobody asks
		_ground = ground, -- nil in pictures without an engine: there the ground is a mesh and always there
		_ray = ray,
		_wanted = 0,
		_coarse = 0,
		_busy = false,
		_since = os.clock(),
	}, Drawn)
end

local function key(grain: number, cx: number, cz: number): number
	return grain * 2 ^ 26 + (cx + 2048) * 4096 + cz + 2048
end

-- Is the real ground there, in every corner of the tile that begins at x, z?
function Drawn:_there(x: number, z: number): boolean
	if not self._ground then
		return true
	end
	for _, dx in RAYS do
		for _, dz in RAYS do
			local y = Ground.Floor(x + dx, z + dz)
			if
				not workspace:Raycast(Vector3.new(x + dx, y + 24, z + dz), Vector3.new(0, -40, 0), self._ray)
			then
				return false
			end
		end
	end
	return true
end

-- part: the ground, with its threads and lines of foam in it.
function Drawn:_keep(grain: number, cx: number, cz: number, part: any, sewn: any, foam: { any }?)
	local size = SIZE * grain
	local basin = nil -- does its water run out now and then?
	for _, one in Tide.List do
		if foam and Plan.off(one.x, one.z, grain, cx, cz) < one.r then
			basin = one.id
		end
	end
	self._tiles[key(grain, cx, cz)] = {
		grain = grain,
		cx = cx,
		cz = cz,
		sewn = sewn,
		when = 0.3 + Rng.seed("seam", cx, cz) % 100 / 100 * 0.35, -- so dark it is when its threads begin to shine
		lit = 0,
		foam = foam,
		basin = basin,
		seen = {}, -- of each line of the foam: how much
		x = cx * size + 2,
		z = cz * size + 2,
		part = part or false,
		lies = false,
		used = os.clock(),
		asked = os.clock(),
		bare = false,
	}
end

function Drawn:_lay(grain: number, cx: number, cz: number, close: boolean)
	self._busy = true
	task.spawn(function()
		local slice = if close then 0.003 else 0.001
		local more = Cover.Work(slice, 0.006)
		local size = SIZE * grain
		local middle = Vector3.new(cx * size + 2 + size / 2, 0, cz * size + 2 + size / 2)
		local part, sewn, foam: { any }? = nil, nil, nil
		local ok, why = pcall(function()
			local function rest()
				if not more() then
					task.wait()
					more = Cover.Work(slice, 0.006)
				end
			end
			local tile = Plan.tile(cx, cz, rest, grain)
			if not tile then
				return
			end
			-- The threads and the foam are parts of their own, but they come and go with the ground.
			local function make(it: any, name: string, skin: any?): any
				rest()
				local mesh = Mesh.make(it, rest, skin)
				mesh.Name = name
				mesh.CFrame += middle
				mesh.Parent = part
				return mesh
			end
			part = if #tile.faces > 0
				then make(tile, "Drawn", Palette.Skin[Ground.At(middle.X, middle.Z)] or Palette.MATT)
				else Instance.new("Folder")
			sewn = tile.sewn and make(tile.sewn, "Threads")
			if tile.foam then
				foam = {}
				for i, it in tile.foam do
					local mesh = make(it, "Foam")
					mesh.Transparency = 1 - WAVE[i][1]
					table.insert(foam :: { any }, mesh)
				end
			end
		end)
		self._busy = false
		if (not ok or self._over) and part then
			part:Destroy()
		end
		if not ok then
			warn("[land] a tile of the drawn ground did not come: " .. tostring(why))
			self._rest = os.clock() + (if close then 0.3 else 2) -- no room for a live mesh just now: again a little later
		elseif not self._over then
			self:_keep(grain, cx, cz, part, sewn, foam)
		end
	end)
end

-- Which of the tiles that are there shall lie now: [key] = true. want, open (studs to it): from Plan.around.
function Drawn:_choose(want: any, open: any, tops: { any }): any
	local tiles, lies = self._tiles, {}
	local function quarters(square: any, fn: (any) -> ())
		local grain = square[1] // 2
		for i = 0, 1 do
			for j = 0, 1 do
				fn({ grain, square[2] * 2 + i, square[3] * 2 + j })
			end
		end
	end
	-- Is there everything that shall lie in this square?
	local function ready(square: any): boolean
		local k = key(square[1], square[2], square[3])
		if not open[k] then
			return tiles[k] ~= nil
		end
		local all = true
		quarters(square, function(one)
			all = all and ready(one)
		end)
		return all
	end
	-- What is left of the finer ones in it.
	local function left(square: any)
		if square[1] > 1 then
			quarters(square, function(one)
				local k = key(one[1], one[2], one[3])
				if tiles[k] then
					lies[k] = true
				else
					left(one)
				end
			end)
		end
	end
	local function lay(square: any)
		local k = key(square[1], square[2], square[3])
		-- Under her own feet no coarse one stands in: it hovers over the grass.
		if open[k] and (open[k] < CLOSE or not tiles[k] or ready(square)) then
			quarters(square, lay)
		elseif tiles[k] then
			lies[k] = true
		elseif want[k] then
			left(square)
		end
	end
	for _, square in tops do
		lay(square)
	end
	return lies
end

-- What is made first: the square under her, then by how many studs are left until one sees bare ground there. Where a coarse one still
-- lies that is not before she comes close to it. Where nothing lies, one sees it now; a coarse one is made as fast as a fine one and covers
-- four or sixteen times as much, so far away they come first.
function Drawn:_haste(open: any, grain: number, cx: number, cz: number, d: number): number
	if d < CLOSE and grain == 1 then
		return d - 1e4
	end
	local up = grain
	while up < 4 do
		up *= 2
		cx, cz = cx // 2, cz // 2
		local k = key(up, cx, cz)
		local over = self._tiles[k]
		if over and over.lies and open[k] then
			return open[k] + d / 1e4
		end
	end
	return d / grain
end

function Drawn:Step(eye: Vector3)
	local quality = self._ctx.Prefs.Quality()
	local high = min(max(eye.Y - Ground.Height(eye.X, eye.Z), 0), Config.RISE[quality] or 80) -- from high up one sees farther
	local near = (Config.DRAWN[quality] or Config.DRAWN[2]) + high
	local coarse = Config.COARSE[quality] or Config.COARSE[2]
	local middle, far =
		coarse[1] + high, if self._ground or workspace:GetAttribute("DrawFar") then coarse[2] else 0
	local now = os.clock()
	local flat = Vector3.new(eye.X, 0, eye.Z)
	if self._eye and (flat - self._eye).Magnitude > Config.HASTE * (now - self._seen) then
		self._runs = now + 0.7
	end
	self._eye, self._seen = flat, now

	local want, open, tops, list = {}, {}, {}, {}
	self._wanted, self._coarse = 0, 0
	Plan.around(eye.X, eye.Z, near, middle, far, function(grain, cx, cz, d, opens)
		local k = key(grain, cx, cz)
		if grain == 4 or far <= near then
			table.insert(tops, { grain, cx, cz })
		end
		if opens then
			open[k] = d
			return
		end
		want[k] = true
		if not self._tiles[k] and now >= (self._bare[k] or 0) then
			table.insert(list, { self:_haste(open, grain, cx, cz, d), grain, cx, cz, d })
			if grain == 1 then
				self._wanted += 1
			else
				self._coarse += 1
			end
		end
	end)

	local lies = self:_choose(want, open, tops)
	local oldest = nil
	for k, tile in self._tiles do
		if lies[k] or want[k] then
			tile.used = now
		end
		if
			now - tile.used > Config.STAYS
			or not lies[k]
				and Plan.off(eye.X, eye.Z, tile.grain, tile.cx, tile.cz) > near * Config.KEEP * tile.grain
		then
			if tile.part then
				tile.part:Destroy()
			end
			self._tiles[k] = nil
			continue
		end
		if tile.grain == 1 and (not oldest or tile.asked < oldest.asked) then
			oldest = tile
		end
		local shows = lies[k] == true and not tile.bare
		if tile.part and tile.lies ~= shows then
			tile.lies = shows
			tile.part.Parent = if shows then self._folder else nil
		end
	end
	-- The ground goes again when memory is short: then what lies on it goes too, and comes back with it.
	if oldest and self._ground then
		oldest.asked = now
		oldest.bare = not self:_there(oldest.x, oldest.z)
	end

	if #list == 0 or self._busy or now < (self._rest or 0) then
		return
	end
	table.sort(list, function(a, b)
		return a[1] < b[1]
	end)
	if now < (self._runs or 0) and now - self._since > 6 then
		local pace = Config.PACE[quality] or list[1][5] < CLOSE and Config.UNDER
		if not pace or now - (self._laid or 0) < pace then
			return
		end
	end
	for n = 1, min(ASKS, #list) do
		local grain, cx, cz = list[n][2], list[n][3], list[n][4]
		local k = key(grain, cx, cz)
		if grain > 1 or self:_there(cx * SIZE + 2, cz * SIZE + 2) then
			self._bare[k] = nil
			self._laid = now
			self:_lay(grain, cx, cz, list[n][5] < CLOSE and grain == 1)
			return
		end
		self._bare[k] = now + LATER
		self._wanted -= 1
	end
end

function Drawn:Waves(now: number, still: number)
	local u = now / LONG % 1
	local see = {}
	for i, row in WAVE do
		local off = math.abs((u - row[3] + 0.5) % 1 - 0.5)
		local wave = if off < HALF then math.cos(off / HALF * math.pi / 2) ^ 2 else 0
		see[i] = math.floor((row[1] + row[2] * wave) * (1 - min(still * 2, 1)) * 40 + 0.5) / 40
	end
	for _, tile in self._tiles do
		if tile.foam and tile.lies then
			local dry = tile.basin and Tide.level(tile.basin, now) < -0.2
			for i, mesh in tile.foam do
				-- far away only the line of the bank, and it does not move
				local much = if dry then 0 elseif tile.grain > 1 then 0.8 * (1 - min(still * 2, 1)) else see[i]
				if much ~= tile.seen[i] then
					tile.seen[i] = much
					mesh.Transparency = 1 - much
				end
			end
		end
	end
end

function Drawn:Night(dark: number)
	for _, tile in self._tiles do
		if tile.sewn then
			local lit = min(max((dark - tile.when) / 0.3, 0), 1)
			if math.abs(lit - tile.lit) > 0.04 or (lit == 0 or lit == 1) and lit ~= tile.lit then
				tile.lit = lit
				tile.sewn.Material = if lit > 0 then Enum.Material.Neon else Enum.Material.SmoothPlastic
				tile.sewn.Color = if lit > 0
					then Color3.new(0, 0, 0):Lerp(SHINE, FAINT + (1 - FAINT) * lit)
					else WHITE
			end
		end
	end
end

function Drawn:Count(): (number, number, number)
	local many = 0
	for _, tile in self._tiles do
		many += if tile.part and tile.lies then 1 else 0
	end
	return many, self._wanted, self._coarse
end

function Drawn:Destroy()
	self._over = true
	self._folder:Destroy()
	for _, tile in self._tiles do
		if tile.part then
			tile.part:Destroy()
		end
	end
	table.clear(self._tiles)
end

return Drawn
