--[[
	Den: where a Muchling lives. A cooking pot turned over, and beside it his washing line: an empty sack for each one I have opened,
	up to eight; the ninth is the one with a legend in it, and after that he begins again.

		local den = Den.new(ctx, row)      row = Cast.Muchlings[who]      den:Opened(n)     den:Step(dt)     den:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Folk.Config)

local Me = require(script.Parent.Me)
local Thing = require(script.Parent.Thing)

type Any = any

local Den = {}
Den.__index = Den

function Den.at(row: Any): (number, number)
	local land = Lands.ById[row.land]
	return land.x + row.den.x, land.z + row.den.z
end

function Den.new(ctx: Any, row: Any): Any
	local folder = Instance.new("Folder")
	folder.Name = "Folk_den"
	folder.Parent = workspace
	local Kit = ctx.World.Kit
	local x, z = Den.at(row)
	local place = CFrame.new(x, Me.floor(ctx, x, z), z) * CFrame.Angles(0, math.rad(row.den.turn), 0)
	Kit:Put("folk/den", place, { parent = folder, shadow = true })
	local side = place * CFrame.new(20.5, 0, 3)
	local line = CFrame.new(side.X, Me.floor(ctx, side.X, side.Z), side.Z) * place.Rotation
	Kit:Put("folk/line", line, { parent = folder, shadow = true })
	local self =
		setmetatable({ _ctx = ctx, _folder = folder, _line = line, _pegs = {}, _time = 0 }, Den) :: Any
	for index = 1, Config.LEGEND do
		local n = index - 5
		local at = line * CFrame.new(n * 2.3, 5.35 + (n * 2.3 / 2.75) ^ 2 * 0.066, 0)
		Kit:Put("folk/peg", at, { parent = folder })
		self._pegs[index] = at
	end
	self._sacks = {}
	return self
end

function Den:Opened(n: number)
	local hung = n % Config.LEGEND
	for index = 1, Config.LEGEND do
		local sack = self._sacks[index]
		if index <= hung and not sack then
			self._sacks[index] =
				Thing.new(self._ctx.World.Kit, "folk/sack_flat", self._folder, { shadow = true })
		elseif index > hung and sack then
			sack:Destroy()
			self._sacks[index] = nil
		end
	end
end

function Den:Step(dt: number)
	self._time += dt
	for index, sack in self._sacks do
		local swing = math.sin(self._time * 1.7 + index * 0.8) * 7 + math.sin(self._time * 0.6) * 5
		sack:At(self._pegs[index] * CFrame.Angles(math.rad(swing), 0, 0), 1)
	end
end

function Den:Destroy()
	for _, sack in self._sacks do
		sack:Destroy()
	end
	self._folder:Destroy()
end

return Den
