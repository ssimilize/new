--!native
--[[
	Crystal: a cut stone with flat faces, each in its own tone, so that it reads as glass without any glass.

		Crystal.make({ from, to = its two points, wide = 0.2 half width where it is widest, sides 6, high = 0.68 share of the
		               way of its shoulder, low = 0.2 of its foot, flat = 1 depth to width, out = Vector3 where it is deep,
		               light, colour, dark = three colours, turn = 0 }) -> shape
]]
local Shape = require(game:GetService("ReplicatedStorage").Packages.Shape)

type Any = any

local Crystal = {}

function Crystal.make(o: Any): Any
	Shape.Rest()
	local from: Vector3, to: Vector3 = o.from, o.to
	local way = (to - from).Unit
	local out: Vector3 = o.out or Vector3.zAxis
	out = (out - way * out:Dot(way)).Unit
	local aside = way:Cross(out)
	local sides, wide, flat = o.sides or 6, o.wide or 0.2, o.flat or 1
	local shape = Shape.new()
	local owner = shape:Part("ball")
	local tones = { o.light, o.colour, o.dark, o.colour }
	local function ring(share: number, half: number): { number }
		local list = {}
		for n = 1, sides do
			local a = (n - 0.5 + (o.turn or 0)) / sides * 2 * math.pi
			local p = from:Lerp(to, share) + aside * math.cos(a) * half + out * math.sin(a) * half * flat
			list[n] = shape:Vertex(p.X, p.Y, p.Z)
		end
		return list
	end
	local low, high = ring(o.low or 0.2, wide * 0.74), ring(o.high or 0.68, wide)
	local foot, tip = shape:Vertex(from.X, from.Y, from.Z), shape:Vertex(to.X, to.Y, to.Z)
	for n = 1, sides do
		local k = n % sides + 1
		local tone = tones[(n - 1) % 4 + 1]
		local over = tones[n % 4 + 1]
		shape:Triangle(low[k], low[n], high[k], tone, 0.99, owner)
		shape:Triangle(high[k], low[n], high[n], tone, 0.99, owner)
		shape:Triangle(high[k], high[n], tip, over, 0.99, owner)
		shape:Triangle(low[n], low[k], foot, over, 0.99, owner)
	end
	shape:Touch()
	return shape
end

return Crystal
