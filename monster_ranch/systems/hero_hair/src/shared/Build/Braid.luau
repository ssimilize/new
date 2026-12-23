--!native
--[[
	Braid: a plait of real strands: leaf-shaped lobes that come from both sides in turn and dive under the next one.

		Braid.make(w, {
			path = { Vector3 },      from the top to its end, in the space of the bind pose
			wide = 0.24 | { ... }    whole width along the way
			links = 7                how often a strand comes from each side
			colour = fn(t) -> colour | colour      along the way
			out = Vector3?           where it looks (default: away from the middle of the head)
			rings = 5
			shade, lit = 0x | fn(before)     a crescent of shade under every lobe, a stroke of light on it (without: flat)
		}) -> Shape, spine (a soft row of places: for the chain, a bell or a ribbon at its end)
]]

local Braid = {}

function Braid.make(w: any, o: any): (any, any)
	local Lock, Shape = w.Lock, w.Shape
	local many = o.links * 2
	if w.far then
		many = math.max(4, many // 2)
	end
	local spine = Lock.along(Lock.soft(o.path, 10), many * 4 + 1)
	local whole = Shape.new()
	local last = #spine
	local long = 0
	for i = 2, last do
		long += (spine[i] - spine[i - 1]).Magnitude
	end
	local step = long / many
	local function at(t: number): Vector3
		local f = math.clamp(t, 0, 1) * (last - 1) + 1
		local i = math.min(math.floor(f), last - 1)
		return spine[i] + (spine[i + 1] - spine[i]) * (f - i)
	end
	for i = 0, many - 1 do
		local side = if i % 2 == 0 then 1 else -1
		local t = i / many
		local a, b = at(t), at(t + 1 / many)
		local way = (b - a).Unit
		local out = o.out or (a - w.M.head) * Vector3.new(1, 0.2, 1)
		out = (out - way * out:Dot(way)).Unit
		local across = way:Cross(out) * side
		local size = Lock.pick(o.wide, t)
		local colour = if type(o.colour) == "function" then o.colour(t) else o.colour
		local start = a - way * step * 0.55
		whole:Add((Lock.make({
			path = {
				start + across * size * 0.3 - out * size * 0.12,
				start + way * step * 0.75 + across * size * 0.37 + out * size * 0.18,
				start + way * step * 1.55 + across * size * 0.1 + out * size * 0.2,
				start + way * step * 2.35 - across * size * 0.2 - out * size * 0.06,
			},
			wide = { size * 0.3, size * 0.62, size * 0.56, size * 0.16 },
			thick = 0.85,
			out = out + across * 0.7,
			flat = true,
			across = { -1, -0.45, 0.45, 1 },
			rings = if w.far then 2 else o.rings or 5,
			colour = colour,
		})), CFrame.identity)
	end
	if o.shade and not w.far then
		-- In the light of the painter: from above, a little from her right.
		w.Cut.split(
			whole,
			function(_, _, _, nx, ny, nz)
				return (0.16 - nx * 0.3 - ny * 0.86 + nz * 0.36) * 0.12
			end,
			if type(o.shade) == "function"
				then function(_, _, _, _, _, _, before)
					return o.shade(before)
				end
				else o.shade
		)
		if o.lit then
			w.Cut.split(whole, function(_, _, _, nx, ny, nz)
				return (nx * 0.3 + ny * 0.66 - nz * 0.68 - 0.86) * 0.3
			end, o.lit)
		end
	end
	return whole, spine
end

return Braid
