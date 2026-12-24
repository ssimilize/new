--!native
--[[
	Square: big square buttons and buckles of metal with round corners: low, flat on top, a line drawn a little inside of the edge.

		Square.make(w, { { at = Vector3 (on the cloth), out = Vector3 (where it looks), half = 0.085, high = 0.05, turn = degrees? }, ... },
		            { colour, line = colour of the drawn square?, light = colour of the glint? }) -> one Shape with all of them, painted
		            where it stands. Put it with thin = false.
		Square.ring(list, more) -> rule    above 0 below the buttons and `more` studs around them: their ink on the cloth, because a
		                                   button that lies flush shows no hull from the front
]]
local Square = {}

local function place(one: any): CFrame
	local up = one.out.Unit
	local across = (if math.abs(up.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis):Cross(up).Unit
	-- Local: X across, Y out of the cloth, Z down.
	return CFrame.fromMatrix(one.at, across, up, across:Cross(up))
		* CFrame.Angles(0, math.rad(one.turn or 0), 0)
end

-- Studs to the edge of a square with round corners, above 0 inside.
local function inside(x: number, z: number, half: number): number
	local r = half * 0.3
	local a, b = math.abs(x) - half + r, math.abs(z) - half + r
	return r - math.sqrt(math.max(a, 0) ^ 2 + math.max(b, 0) ^ 2) - math.min(math.max(a, b), 0)
end

function Square.make(w: any, list: { any }, o: any): any
	local whole = w.Shape.new()
	local backs = {}
	for n, one in list do
		local half, high = one.half, one.high or 0.05
		local at = place(one)
		backs[n] = { at:Inverse(), half, high }
		whole:Add(
			w.Loft.make({
				{ -0.03, half * 0.98, nil, nil, 0, 0, 5 },
				{ high * 0.62, half, nil, nil, 0, 0, 5 },
				{ high, half * 0.86, nil, nil, 0, 0, 5 },
			}, { sides = if w.far then 8 else 12, bottom = false, crisp = 100, colour = o.colour }),
			at
		)
	end
	whole:Touch()
	if not w.far then
		local function each(rule: (Vector3, number) -> number): any
			return function(x, y, z)
				local p, best = Vector3.new(x, y, z), -0.3
				for _, one in backs do
					local q = one[1] * p
					if
						math.abs(q.X) < one[2] * 1.5
						and math.abs(q.Z) < one[2] * 1.5
						and math.abs(q.Y) < 0.2
					then
						best = math.max(best, rule(q, one[2]))
					end
				end
				return best
			end
		end
		if o.line then
			w.Cut.split(
				whole,
				each(function(q, half)
					return 0.0075 - math.abs(inside(q.X, q.Z, half) - half * 0.34)
				end),
				o.line
			)
		end
		if o.light then
			-- A slanted glint at its upper corner.
			w.Cut.split(
				whole,
				each(function(q, half)
					return half * 0.1
						- math.abs(q.X + q.Z + half * 0.62) * 0.7
						- math.max(0, math.abs(q.X - q.Z) - half * 0.5)
				end),
				o.light
			)
		end
	end
	return whole
end

function Square.ring(list: { any }, more: number): any
	local backs = {}
	for n, one in list do
		backs[n] = { place(one):Inverse(), one.half }
	end
	return function(x, y, z)
		local p, best = Vector3.new(x, y, z), -0.3
		for _, one in backs do
			local q = one[1] * p
			if math.abs(q.Y) < 0.12 then
				best = math.max(best, inside(q.X, q.Z, one[2]) + more)
			end
		end
		return best
	end
end

return Square
