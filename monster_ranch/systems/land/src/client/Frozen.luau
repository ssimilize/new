--[[
	Frozen: snow at the banks and cracks in the ice (shared/Ice) around whoever looks, while the water of her sky is frozen (client/Sky).

		Frozen.new(ctx) -> frozen      frozen:Step(eye, ice, now)  a few times a second; ice = 0..1      frozen:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ice = require(ReplicatedStorage.Systems.Land.Ice)
local Tide = require(ReplicatedStorage.Systems.Land.Tide)
local Mesh = require(script.Parent.Mesh)
local Cover = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Cover)

local SIZE = Ice.SIZE
local REACH = { 110, 200, 300 } -- studs, by quality
local COMES = 0.55 -- the water is pale already when the first crack is to be seen

local Frozen = {}
Frozen.__index = Frozen

function Frozen.new(ctx: any): any
	local folder = Instance.new("Folder")
	folder.Name = "Ice"
	folder.Parent = workspace
	return setmetatable({
		_ctx = ctx,
		_folder = folder,
		_tiles = {}, -- [key] = { x, z, part | false, at = CFrame }
		_busy = false,
	}, Frozen)
end

function Frozen:_lay(cx: number, cz: number)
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
			local tile = Ice.tile(cx, cz, rest)
			return if tile then Mesh.make(tile, rest) else nil
		end)
		self._busy = false
		if not ok then
			warn("[land] a piece of the ice did not come: " .. tostring(part))
			self._rest = os.clock() + 3
			return
		end
		if self._over then
			if part then
				part:Destroy()
			end
			return
		end
		local x, z = (cx + 0.5) * SIZE, (cz + 0.5) * SIZE
		if part then
			part.Name, part.Material, part.Transparency = "Ice", Enum.Material.Snow, 1
			part.CFrame += Vector3.new(x, 0, z)
			part.Parent = self._folder
		end
		self._tiles[cx * 4096 + cz] = { x = x, z = z, part = part or false, at = part and part.CFrame }
	end)
end

function Frozen:_clear()
	for key, tile in self._tiles do
		if tile.part then
			tile.part:Destroy()
		end
		self._tiles[key] = nil
	end
end

function Frozen:Step(eye: Vector3, ice: number, now: number)
	local seen = math.clamp((ice - COMES) / (1 - COMES), 0, 1)
	if seen == 0 then
		if next(self._tiles) then
			self:_clear()
		end
		return
	end
	local reach = REACH[self._ctx.Prefs.Quality()] or REACH[2]
	for key, tile in self._tiles do
		if math.max(math.abs(tile.x - eye.X), math.abs(tile.z - eye.Z)) > reach + 1.5 * SIZE then
			if tile.part then
				tile.part:Destroy()
			end
			self._tiles[key] = nil
		elseif tile.part then
			tile.seen = math.min(seen, (tile.seen or 0) + 0.12)
			tile.part.Transparency = 1 - tile.seen
			local at = tile.at + Vector3.new(0, Tide.at(tile.x, tile.z, now), 0)
			if tile.part.CFrame ~= at then
				tile.part.CFrame = at
			end
		end
	end
	if self._busy or os.clock() < (self._rest or 0) then
		return
	end
	local best, near = nil, math.huge
	for cx = math.floor((eye.X - reach) / SIZE), math.floor((eye.X + reach) / SIZE) do
		for cz = math.floor((eye.Z - reach) / SIZE), math.floor((eye.Z + reach) / SIZE) do
			if not self._tiles[cx * 4096 + cz] then
				local far = ((cx + 0.5) * SIZE - eye.X) ^ 2 + ((cz + 0.5) * SIZE - eye.Z) ^ 2
				if far < near then
					best, near = { cx, cz }, far
				end
			end
		end
	end
	if best then
		self:_lay(best[1], best[2])
	end
end

function Frozen:Destroy()
	self._over = true
	self:_clear()
	self._folder:Destroy()
end

return Frozen
