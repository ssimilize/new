-- The grass of a plot, painted (see Lawn.luau), and what grows flat in it.
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)
local Lawn = require(script.Parent.Parent.Lawn)

local TOP = 0.04 -- as near to what heroes and pets stand on (0) as it can lie without flickering: thicker, it swallows paws and puddles

-- `around` points on every ring, `mown` lines the mower drew, from the fence to the middle.
local function lawn(around: number, mown: number): any
	return function(make)
		local Shape = make.Shape
		local grass = Shape.new()
		local owner = grass:Part("box")
		local function row(share: number, y: number): any
			local out = {}
			for i, at in Lawn.ring(share, around) do
				-- By hand: no line is quite straight, but it still ends at the fence.
				local wag = 1
				if share < 0.97 then
					wag += 0.9 / math.max(14, share * 60) * math.noise(at[1] / 9, at[2] / 9, share * 7)
				end
				out[i] = grass:Vertex(at[1] * wag, y, at[2] * wag)
			end
			return out
		end
		local function band(outer: any, inner: any, dark: boolean)
			for i = 1, around do
				local n = i % around + 1
				local from = #grass.f
				grass:Quad(outer[i], inner[i], inner[n], outer[n], 0xFFFFFF, 0.9, owner)
				for k = from + 1, #grass.f do
					local v = grass.f[k]
					grass.c[k] = Lawn.tone(grass.x[v], grass.z[v], dark)
				end
			end
		end
		local last = row(0.998, TOP)
		band(row(1, -0.1), last, false)
		for line = 1, mown do
			local outer, inner = 1 - (line - 1) / mown, 1 - line / mown
			local half = row((outer + inner) / 2, TOP)
			band(last, half, line % 2 == 0)
			last = row(math.max(0.012, inner), TOP)
			band(half, last, line % 2 == 0)
		end
		return { make.Craft.piece(grass:Calm(0.4), "SmoothPlastic") }
	end
end

return {
	-- Mown round and round, from the fence inwards. 119 across.
	["toon/lawn"] = { landmark = true, make = lawn(76, 9) },
	-- The same for those who see it from the other side of the plaza.
	["toon/lawn_far"] = lawn(28, 5),

	-- What one draws into grass: little ticks, clover, tiny flowers in families. All flat, in the frame of the plot.
	["toon/turf"] = {
		landmark = true,
		make = function(make)
			local Shape, random = make.Shape, make.Shape.stream(41)
			local turf = Shape.new()
			local owner = turf:Part("box")
			local y = TOP + 0.02 -- all of it ends below 0.1: a puddle or a ring of a pet lies on it (Critters/Sparks, OVER)
			local function flat(points: any, colour: number, up: number?)
				local first = turf:Vertex(points[1][1], y + (up or 0), points[1][2])
				for i = 2, #points do
					turf:Vertex(points[i][1], y + (up or 0), points[i][2])
				end
				for i = 2, #points - 1 do
					turf:Triangle(first, first + i, first + i - 1, colour, -1, owner)
				end
			end
			-- A round leaf: `colour` in its middle, `rim` at its edge.
			local function disc(
				x: number,
				z: number,
				r: number,
				colour: number,
				rim: number,
				sides: number,
				up: number
			)
				local middle = turf:Vertex(x, y + up, z)
				for i = 1, sides do
					local a = i / sides * 2 * math.pi + x
					turf:Vertex(x + math.cos(a) * r, y + up, z + math.sin(a) * r)
				end
				for i = 1, sides do
					turf:Triangle(middle, middle + i % sides + 1, middle + i, rim, -1, owner)
					turf.c[#turf.c - 2] = colour
				end
			end
			-- Ticks: three strokes beside each other, long, middling and short, a little darker or lighter than what they
			-- lie on. Never a fan from one foot: lying flat before the camera that is an arrow somebody dropped.
			for index = 1, 190 do
				local x, z = (random() - 0.5) * 114, (random() - 0.5) * 114
				if Lawn.free(x, z, -0.6) then
					local size = 0.5 + 0.45 * random()
					local colour = if index % 3 == 0
						then Shape.Colour.light(Lawn.tone(x, z), 0.28)
						else Shape.Colour.mix(Lawn.tone(x, z, true), 0x3BA85C, 0.36)
					local lean = (random() - 0.5) * 0.8 + index * 2.4 -- each its own way
					for k = -1, 1 do
						local a = lean + k * 0.1
						local long = size * (0.85 - 0.25 * k)
						local w = 0.13 * size
						local ax, az = math.sin(a), math.cos(a)
						local fx, fz =
							x + math.cos(lean) * k * 0.42 * size, z - math.sin(lean) * k * 0.42 * size
						flat({
							{ fx + az * w, fz - ax * w },
							{ fx + ax * long, fz + az * long },
							{ fx - az * w, fz + ax * w },
						}, colour)
					end
				end
			end
			-- Families: a middle, and the others around it, further apart the further out.
			for family = 1, 19 do
				local mx, mz = (random() - 0.5) * 104, (random() - 0.5) * 104
				local kind = family % 3
				local tint = ({ 0xFFFDF5, 0xFFD966, 0xF6A6C9, 0xB9A2F0 })[family % 4 + 1]
				for k = 0, if kind == 0 then 8 else 6 do
					local a, r = k * 2.4 + family, 1.45 * math.sqrt(k) * (1 + 0.4 * random())
					local x, z = mx + math.cos(a) * r * 1.3, mz + math.sin(a) * r
					if not Lawn.free(x, z, 0.4) then
						continue
					end
					local size = 0.34 + 0.16 * random()
					if kind == 0 then
						-- Clover, and once in a while one with four leaves.
						local leaves = if k == 3 and family % 2 == 0 then 4 else 3
						for leaf = 1, leaves do
							local b = leaf / leaves * 2 * math.pi + a
							disc(
								x + math.cos(b) * size,
								z + math.sin(b) * size,
								size * 0.88,
								0x8FDC82,
								0x3FA65A,
								6,
								0.004 * leaf
							)
						end
					else
						for petal = 1, 5 do
							local b = petal / 5 * 2 * math.pi + a
							disc(
								x + math.cos(b) * size,
								z + math.sin(b) * size,
								size * 0.62,
								tint,
								Shape.Colour.dark(tint, 0.1),
								5,
								0.004 * petal
							)
						end
						disc(
							x,
							z,
							size * 0.5,
							0xFFE58A,
							if tint == 0xFFD966 then 0xF08A3C else Ink.GOLD,
							6,
							0.024
						)
					end
				end
			end
			return { make.Craft.piece(turf:Calm(0.5), "SmoothPlastic") }
		end,
	},
}
