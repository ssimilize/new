--[[
	Something in the wrong size: which one it is and how it looks is in client/Problems, one module for each row of PROBLEMS.

	A problem is `new(shelf, place, frame) -> it` with, all optional but Step and Destroy:
	  Step(dt, shares, till)      shares = what the server sees, 0..1 for each point; till = it is right and everybody is glad
	  Feast(stars)   Destroy()
]]
local Problems = script.Parent.Parent.Problems

local Problem = {}
Problem.__index = Problem

function Problem.new(shelf: any, place: any, state: any)
	local frame = CFrame.new(place.x, shelf.Ground(place.x, place.z), place.z)
		* CFrame.Angles(0, place.turn or 0, 0)
	local module = Problems:FindFirstChild(string.gsub(place.problem, "^%l", string.upper))
	local self = setmetatable({ it = require(module).new(shelf, place, frame) }, Problem) :: any
	self:Show(state)
	return self
end

function Problem:Show(state: any)
	self.shares, self.till = state.now.shares, state.till
end

function Problem:Step(dt: number)
	self.it:Step(dt, self.shares, self.till ~= false)
end

function Problem:Feast(stars: number)
	if self.it.Feast then
		self.it:Feast(stars)
	end
end

function Problem:Destroy()
	self.it:Destroy()
end

return Problem
