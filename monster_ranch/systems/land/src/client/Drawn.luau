--!native
--!optimize 2
--[[
	Drawn: lays the drawn ground (shared/Drawn) around whoever looks, one tile of 128 studs after the other, the nearest first.

		Drawn.new(ctx) -> drawn      drawn:Step(eye)  now and then      drawn:Count() -> tiles, still wanted      drawn:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Land.Config)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Plan = require(ReplicatedStorage.Systems.Land.Drawn)
local Mesh = require(script.Parent.Mesh)

local SIZE = Plan.SIZE
local floor, max, min, sqrt = math.floor, math.max, math.min, math.sqrt

local Drawn = {}
Drawn.__index = Drawn

function Drawn.new(ctx: any)
	local folder = Instance.new("Folder")
	folder.Name = "DrawnLand"
	folder.Parent = workspace
	return setmetatable({
		_ctx = ctx,
		_folder = folder,
		_tiles = {}, -- [key] = { x, z, part or false }
		_wanted = 0,
		_busy = false,
		_since = os.clock(),
	}, Drawn)
end

function Drawn:_far(eye: Vector3, x: number, z: number): number
	local dx, dz = max(x - eye.X, eye.X - x - SIZE, 0), max(z - eye.Z, eye.Z - z - SIZE, 0)
	return sqrt(dx * dx + dz * dz)
end

function Drawn:_lay(cx: number, cz: number)
	self._busy = true
	task.spawn(function()
		local started = os.clock()
		local ok, part = pcall(function()
			local function rest()
				local slice = if os.clock() - self._since < 6 then Config.FIRST else Config.SLICE
				if os.clock() - started > slice then
					task.wait()
					started = os.clock()
				end
			end
			local tile = Plan.tile(cx, cz, rest)
			return if tile then Mesh.make(tile, rest) else nil
		end)
		self._busy = false
		if not ok then
			warn("[land] a tile of the drawn ground did not come: " .. tostring(part))
			part = nil
		end
		if part then
			if self._over then
				part:Destroy()
				return
			end
			part.Name = "Drawn"
			part.CFrame += Vector3.new(cx * SIZE + 2 + SIZE / 2, 0, cz * SIZE + 2 + SIZE / 2)
			part.Parent = self._folder
		end
		self._tiles[cx * 4096 + cz] = { cx * SIZE + 2, cz * SIZE + 2, part or false }
	end)
end

function Drawn:Step(eye: Vector3)
	local reach = Config.DRAWN[self._ctx.Prefs.Quality()] or Config.DRAWN[2]
	reach += min(max(eye.Y - Ground.Height(eye.X, eye.Z), 0), 160) -- from high up one sees farther
	for key, tile in self._tiles do
		if self:_far(eye, tile[1], tile[2]) > reach * 1.2 then
			if tile[3] then
				tile[3]:Destroy()
			end
			self._tiles[key] = nil
		end
	end
	local best, bx, bz, wanted = math.huge, nil, nil, 0
	for cx = floor((eye.X - reach) / SIZE), floor((eye.X + reach) / SIZE) do
		for cz = floor((eye.Z - reach) / SIZE), floor((eye.Z + reach) / SIZE) do
			if not self._tiles[cx * 4096 + cz] then
				local d = self:_far(eye, cx * SIZE + 2, cz * SIZE + 2)
				if d < reach then
					wanted += 1
					if d < best then
						best, bx, bz = d, cx, cz
					end
				end
			end
		end
	end
	self._wanted = wanted
	if bx and not self._busy then
		self:_lay(bx, bz)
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
