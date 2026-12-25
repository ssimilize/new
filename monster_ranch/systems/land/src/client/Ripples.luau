--[[
	Ripples: lays the two sheets of small strokes (shared/Ripple) on the water around the eye and lets them take turns.

		Ripples.new() -> ripples
		ripples:Step(eye, now, still)     as often as you like; still = 0..1: the water is frozen
		ripples:Destroy()

	Made when water is near for the first time: who stays on the meadow has none. Seen only by an eye that is low over the water.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Ripple = require(ReplicatedStorage.Systems.Land.Ripple)
local Tide = require(ReplicatedStorage.Systems.Land.Tide)
local Mesh = require(script.Parent.Mesh)
local Cover = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Cover)

local LONG = 2.6 -- seconds from one turn to the next
local MOST = 0.85 -- of a stroke is seen at the height of its turn
local LOW, HIGH = 12, 26 -- studs over the water: from here on the strokes fade, from there on there are none
local LOOKS = {
	{ 0, 0 },
	{ 24, 0 },
	{ -24, 0 },
	{ 0, 24 },
	{ 0, -24 },
	{ 17, 17 },
	{ -17, 17 },
	{ 17, -17 },
	{ -17, -17 },
}

local Ripples = {}
Ripples.__index = Ripples

function Ripples.new(): any
	return setmetatable({ _seen = { 0, 0 }, _rest = 0 }, Ripples)
end

local function near(eye: Vector3): boolean
	for _, look in LOOKS do
		if Ground.Height(eye.X + look[1], eye.Z + look[2]) < -0.3 then
			return true
		end
	end
	return false
end

function Ripples:_make()
	self._busy = true
	task.spawn(function()
		local more = Cover.Work(0.001, 0.006)
		local function rest()
			if not more() then
				task.wait()
				more = Cover.Work(0.001, 0.006)
			end
		end
		local folder = Instance.new("Folder")
		folder.Name = "Ripples"
		local ok, why = pcall(function()
			local parts = {}
			for which = 1, 2 do
				local part = Mesh.make(Ripple.sheet(which), rest)
				part.Name, part.Transparency = "Ripple", 1
				part.Parent = folder
				parts[which] = { part = part, home = part.CFrame }
				rest()
			end
			self._parts = parts
		end)
		self._busy = false
		if not ok or self._over then
			folder:Destroy()
			self._parts = nil
			self._rest = os.clock() + 4
			if not ok then
				warn("[land] the ripples did not come: " .. tostring(why))
			end
			return
		end
		self._folder = folder
		folder.Parent = workspace
	end)
end

function Ripples:Step(eye: Vector3, now: number, still: number)
	local level = Tide.at(eye.X, eye.Z, now)
	local share = (1 - math.min(still * 2, 1)) * math.clamp((HIGH - (eye.Y - level)) / (HIGH - LOW), 0, 1)
	if share > 0 and (eye.Y < level or not near(eye)) then
		share = 0
	end
	local parts = self._parts
	if not parts then
		if share > 0 and not self._busy and os.clock() >= self._rest then
			self:_make()
		end
		return
	end
	local x, z = Ripple.under(eye.X, eye.Z)
	local moved = share > 0 and (x ~= self._x or z ~= self._z or level ~= self._level)
	if moved then
		self._x, self._z, self._level = x, z, level
	end
	for which, one in parts do
		if moved then
			one.part.CFrame = one.home + Vector3.new(x, level, z)
		end
		local turn = math.max(0, math.sin((now / LONG + which) * math.pi))
		local much = math.floor(share * MOST * turn * 30 + 0.5) / 30
		if much ~= self._seen[which] then
			self._seen[which] = much
			one.part.Transparency = 1 - much
		end
	end
end

function Ripples:Destroy()
	self._over = true
	if self._folder then
		self._folder:Destroy()
	end
end

return Ripples
