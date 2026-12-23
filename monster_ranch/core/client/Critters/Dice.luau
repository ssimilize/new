--[[
	Dice: what the workshop's files ask of Roblox's Random, thrown with Packages.Rng: the same in the game, in specs and
	in places where code runs without Random.

		Dice.new(seed) -> { NextNumber(a?, b?), NextInteger(a, b), NextUnitVector() }
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Dice = {}
Dice.__index = Dice

function Dice.new(seed: number?)
	return setmetatable({ rng = Rng.new(seed or 1) }, Dice)
end

function Dice:NextNumber(a: number?, b: number?): number
	return self.rng:Float(a or 0, b or 1)
end

function Dice:NextInteger(a: number, b: number): number
	return self.rng:Int(a, b)
end

function Dice:NextUnitVector(): Vector3
	local y, turn = self.rng:Float(-1, 1), self.rng:Float(0, 2 * math.pi)
	local r = math.sqrt(1 - y * y)
	return Vector3.new(r * math.cos(turn), y, r * math.sin(turn))
end

return Dice
