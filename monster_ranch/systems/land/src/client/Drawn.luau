--!native
--!optimize 2
--[[
	Drawn: lays the drawn ground (shared/Drawn) around whoever looks, one tile of 128 studs after the other, the nearest first.

	A tile lies only where the real ground has arrived: over an empty place it is a plate in the air, and one sees the sea under it.
	While she runs they come slowly (Config.PACE), on a weak phone only the one under her feet, and they stay for a while: the engine makes
	each one in one piece.

	By night the threads of the cloth shine, as if somebody had a lamp under the blanket: they are a part of their own in each tile, and
	only its material and colour change, so nothing is made at dusk.

		Drawn.new(ctx) -> drawn      drawn:Step(eye)  now and then      drawn:Count() -> tiles, still wanted      drawn:Destroy()
		drawn:Night(dark)            a few times a second; dark = 0..1 as the lamps know it: the seams light up one square after the other
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Land.Config)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Plan = require(ReplicatedStorage.Systems.Land.Drawn)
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
local floor, max, min, sqrt = math.floor, math.max, math.min, math.sqrt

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
		_tiles = {}, -- [key] = { x, z, part or false, asked: when, bare: no ground under it just now }
		_bare = {}, -- [key] = until when nobody asks
		_ground = ground, -- nil in pictures without an engine: there the ground is a mesh and always there
		_ray = ray,
		_wanted = 0,
		_busy = false,
		_since = os.clock(),
	}, Drawn)
end

function Drawn:_far(eye: Vector3, x: number, z: number): number
	local dx, dz = max(x - eye.X, eye.X - x - SIZE, 0), max(z - eye.Z, eye.Z - z - SIZE, 0)
	return sqrt(dx * dx + dz * dz)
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

function Drawn:_lay(cx: number, cz: number, close: boolean)
	self._busy = true
	task.spawn(function()
		local slice = if close then 0.003 else 0.001
		local more = Cover.Work(slice, 0.006)
		local ok, part, sewn = pcall(function()
			local function rest()
				if not more() then
					task.wait()
					more = Cover.Work(slice, 0.006)
				end
			end
			local tile = Plan.tile(cx, cz, rest)
			if not tile then
				return nil, nil
			end
			local ground = Mesh.make(tile, rest)
			if not tile.sewn then
				return ground, nil
			end
			rest()
			local good, threads = pcall(Mesh.make, tile.sewn, rest)
			if not good then
				ground:Destroy()
				error(threads, 0)
			end
			return ground, threads
		end)
		self._busy = false
		if not ok then
			warn("[land] a tile of the drawn ground did not come: " .. tostring(part))
			self._rest = os.clock() + (if close then 0.3 else 2) -- no room for a live mesh just now: again a little later
			return
		end
		if part then
			if self._over then
				part:Destroy()
				if sewn then
					sewn:Destroy()
				end
				return
			end
			part.Name = "Drawn"
			part.CFrame += Vector3.new(cx * SIZE + 2 + SIZE / 2, 0, cz * SIZE + 2 + SIZE / 2)
			if sewn then
				sewn.Name = "Threads"
				sewn.CFrame += Vector3.new(cx * SIZE + 2 + SIZE / 2, 0, cz * SIZE + 2 + SIZE / 2)
				sewn.Parent = part -- it comes and goes with it
			end
			part.Parent = self._folder
		end
		self._tiles[cx * 4096 + cz] = {
			sewn = sewn,
			when = 0.3 + Rng.seed("seam", cx, cz) % 100 / 100 * 0.35, -- so dark it is when its threads begin to shine
			lit = 0,
			x = cx * SIZE + 2,
			z = cz * SIZE + 2,
			part = part or false,
			asked = os.clock(),
			bare = false,
		}
	end)
end

function Drawn:Step(eye: Vector3)
	local quality = self._ctx.Prefs.Quality()
	local reach = Config.DRAWN[quality] or Config.DRAWN[2]
	reach += min(max(eye.Y - Ground.Height(eye.X, eye.Z), 0), Config.RISE[quality] or 80) -- from high up one sees farther
	local now = os.clock()
	local flat = Vector3.new(eye.X, 0, eye.Z)
	if self._eye and (flat - self._eye).Magnitude > Config.HASTE * (now - self._seen) then
		self._runs = now + 0.7
	end
	self._eye, self._seen = flat, now
	local oldest = nil
	for key, tile in self._tiles do
		if self:_far(eye, tile.x, tile.z) > reach * Config.KEEP then
			if tile.part then
				tile.part:Destroy()
			end
			self._tiles[key] = nil
		elseif not oldest or tile.asked < oldest.asked then
			oldest = tile
		end
	end
	-- The ground goes again when memory is short: then what lies on it goes too, and comes back with it.
	if oldest and self._ground then
		oldest.asked = now
		local bare = not self:_there(oldest.x, oldest.z)
		if oldest.part and bare ~= oldest.bare then
			oldest.bare = bare
			oldest.part.Parent = if bare then nil else self._folder
		end
	end
	local list = {}
	for cx = floor((eye.X - reach) / SIZE), floor((eye.X + reach) / SIZE) do
		for cz = floor((eye.Z - reach) / SIZE), floor((eye.Z + reach) / SIZE) do
			local key = cx * 4096 + cz
			if not self._tiles[key] and now >= (self._bare[key] or 0) then
				local d = self:_far(eye, cx * SIZE + 2, cz * SIZE + 2)
				if d < reach then
					table.insert(list, { d, cx, cz })
				end
			end
		end
	end
	self._wanted = #list
	if #list == 0 or self._busy or now < (self._rest or 0) then
		return
	end
	table.sort(list, function(a, b)
		return a[1] < b[1]
	end)
	if now < (self._runs or 0) and now - self._since > 6 then
		local pace = Config.PACE[quality] or list[1][1] < CLOSE and Config.UNDER
		if not pace or now - (self._laid or 0) < pace then
			return
		end
	end
	for n = 1, min(ASKS, #list) do
		local cx, cz = list[n][2], list[n][3]
		if self:_there(cx * SIZE + 2, cz * SIZE + 2) then
			self._bare[cx * 4096 + cz] = nil
			self._laid = now
			self:_lay(cx, cz, list[n][1] < CLOSE)
			return
		end
		self._bare[cx * 4096 + cz] = now + LATER
		self._wanted -= 1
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

function Drawn:Count(): (number, number)
	local many = 0
	for _ in self._tiles do
		many += 1
	end
	return many, self._wanted
end

function Drawn:Destroy()
	self._over = true
	self._folder:Destroy()
	table.clear(self._tiles)
end

return Drawn
