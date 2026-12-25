--!strict
--[[
	Upside: somebody has hung this wagon the wrong way round, and everybody walks on its ceiling. Tables hang down so low that only a kitten gets
	through under the cloth; where the skylights are, a horse strides from bar to bar and a kitten is blown back by the wind.
	The rule is that of Strips: { from, to, size }.
]]

local Strips = require(script.Parent.Strips)

local Upside = { FIRST = 8, LONG = 8, GAP = 2.4 }

function Upside.new(rng: any): any
	local rows, size = {}, rng:Int(0, 1)
	for n = 1, 3 do
		local from = Upside.FIRST + (n - 1) * (Upside.LONG + Upside.GAP)
		rows[n] = { from = from, to = from + Upside.LONG, size = size }
		size = 1 - size
	end
	return Strips.new(rows)
end

function Upside.step(state: any, bodies: { any }, now: number, _world: any): { any }
	return Strips.step(state, bodies, now)
end

Upside.hint = Strips.hint

return Upside
