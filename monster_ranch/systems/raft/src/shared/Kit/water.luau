-- What the water does round Uncle Bob, and the bubble at his nose. Foam lies flat on y = 0 in his frame.
local Body = require(script.Parent.Parent.Body)

type Any = any

local WHITE, PALE = 0xFFFFFF, 0xCFFFF6

-- A flat strip along points { x, z }, wide(n) studs to the outside, its edge in scallops.
local function strip(
	Shape: Any,
	points: { { number } },
	wide: (number) -> (number, number),
	colour: number,
	closed: boolean?
): Any
	local out = Shape.new()
	local list = {}
	for n, p in points do
		local before = points[n - 1] or (closed and points[#points]) or p
		local after = points[n + 1] or (closed and points[1]) or p
		local dx, dz = after[1] - before[1], after[2] - before[2]
		local long = math.max(1e-3, math.sqrt(dx * dx + dz * dz))
		local nx, nz = dz / long, -dx / long
		local from, to = wide(n)
		list[n] = {
			out:Vertex(p[1] + nx * from, 0, p[2] + nz * from),
			out:Vertex(p[1] + nx * to, 0, p[2] + nz * to),
		}
	end
	for n = 1, #list - (if closed then 0 else 1) do
		local a, b = list[n], list[n % #list + 1]
		for _, t in { { a[1], a[2], b[2] }, { a[1], b[2], b[1] } } do
			-- seen from above whichever way the strip runs
			local ux, uz = out.x[t[2]] - out.x[t[1]], out.z[t[2]] - out.z[t[1]]
			local vx, vz = out.x[t[3]] - out.x[t[1]], out.z[t[3]] - out.z[t[1]]
			if uz * vx - ux * vz > 0 then
				out:Triangle(t[1], t[2], t[3], Shape.Colour.of(colour), -1, 0)
			else
				out:Triangle(t[1], t[3], t[2], Shape.Colour.of(colour), -1, 0)
			end
		end
	end
	return out:Calm(0.95)
end

local function rim(from: number, till: number, steps: number): { { number } }
	local points = {}
	for i = 0, steps do
		local a = math.rad(from + (till - from) * i / steps)
		local x, z = Body.rim(math.sin(a) * 34, -math.cos(a) * 66)
		points[i + 1] = { x, z }
	end
	return points
end

return {
	-- all round him: where he touches the water it is white
	["jelly/raft_foam"] = function(make: Any)
		local Shape = make.Shape
		local points = rim(0, 356, 89)
		local out = strip(Shape, points, function(n)
			return -1.4, 1.3 + 0.9 * math.abs(math.sin(n * 0.62)) + 0.5 * math.sin(n * 0.23)
		end, WHITE, true)
		return { make.Craft.piece(out, "SmoothPlastic", { transparency = 0.12, dusk = 0.6 }) }
	end,
	-- parted at his shoulders: two waves that run off to both sides, along +z, from his head
	["jelly/raft_wave"] = function(make: Any)
		local Shape = make.Shape
		local out = Shape.new()
		for _, side in { -1, 1 } do
			for line = 0, 1 do
				local points = {}
				for i = 0, 22 do
					local t = i / 22
					table.insert(points, {
						side * (20 + line * 5 + t * (32 - line * 6) + 5 * math.sin(t * 3)),
						-58 + line * 12 + t * (112 - line * 34),
					})
				end
				out:Add(strip(Shape, points, function(n)
					local t = (n - 1) / 22
					local thick = math.sin(math.min(1, t * 3.2) * math.pi / 2)
						* (1 - t) ^ 0.8
						* (2.7 - line * 1.1)
					return -thick * 0.35, thick * (1 + 0.25 * math.sin(n * 1.7))
				end, if line == 0 then WHITE else PALE))
			end
		end
		return { make.Craft.piece(out, "SmoothPlastic", { transparency = 0.2, dusk = 0.6 }) }
	end,
	-- one bow of his wake, 2 wide, its hollow to +z; many of them, wider and paler the older they are
	["jelly/raft_bow"] = function(make: Any)
		local Shape = make.Shape
		local points = {}
		for i = 0, 14 do
			local a = math.rad(-62 + 124 * i / 14)
			table.insert(points, { math.sin(a), 1 - math.cos(a) })
		end
		local out = strip(Shape, points, function(n)
			local thick = 0.075 * math.sin((n - 0.5) / 15 * math.pi) + 0.008
			return -thick, thick
		end, WHITE)
		return { make.Craft.piece(out, "SmoothPlastic", { transparency = 0.25, dusk = 0.9 }) }
	end,
	-- where somebody heavy stands his skin rolls up round the feet: 2 wide
	["jelly/raft_roll"] = function(make: Any)
		local Shape = make.Shape
		local ring = {}
		for i = 0, 23 do
			local a = i / 24 * 2 * math.pi
			ring[i + 1] = { math.cos(a), 0, math.sin(a) }
		end
		return {
			make.Craft.piece(
				Shape.tube(
					ring,
					0.17,
					{ closed = true, sides = 8, smooth = 1, colour = 0xFFE4C6, soft = 180 }
				),
				"SmoothPlastic",
				{ dusk = 0.6 }
			),
		}
	end,
	-- the bubble he blows with his nose, 2 wide, its neck at the origin
	["jelly/raft_bubble"] = function(make: Any)
		local Shape = make.Shape
		local out = Shape.ball(2, 4):Paint(0xBFF6FF):Soft(180):Move(0, 1.05, 0)
		local light =
			Shape.ball(Vector3.new(0.5, 0.34, 0.2), 2):Paint(WHITE):Turn(-30, -28, 0):Move(-0.42, 1.62, 0.6)
		light:Add(Shape.ball(0.16, 1):Paint(WHITE), 0.5, 0.62, 0.84)
		return {
			make.Craft.piece(out, "SmoothPlastic", { transparency = 0.5, reflectance = 0.06 }),
			make.Craft.piece(light, "SmoothPlastic", { transparency = 0.1 }),
		}
	end,
}
