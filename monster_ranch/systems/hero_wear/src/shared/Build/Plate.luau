--!native
--[[
	Plate: armour as the set sheets draw it. A plate is a smooth form; its scales, golden rims and the lines between them are
	paint. Only what stands out of the outline is a form of its own: a cap on the shoulder, a thick ring around a limb.

		local mail = Plate.new(w, { cloth, gold, line })
			mail.scale(shape, field, rim?)     one scale over what is there already, so from below to above: ink, a golden rim, ink,
			                                   cloth. rim = its width in studs, or fn(x, y, z) -> studs; none = only a line
			mail.gold(shape, field)            a golden band or patch with its line
			mail.shade(more?) -> drawn         for `tones`: what each of them throws on those below it, and the shade at its own lower
			                                   edge. more = the shade of the rest
		Outlines are fields of two numbers, above 0 inside, studs: u across, v up. `a` half as wide, `b` so far down from its middle
			Plate.shield(u0, v0, a, b, point?) round below (0), or drawn to a point (0.5); above its middle the sides go straight up
			Plate.oval(u0, v0, a, b)
			Plate.around(x, z, wide, deep)     studs around a trunk or a leg from its front, + to her right: the u of a scale, so that it
			                                   is as broad from the side as from the front
		Plate.cap(w, { at, size = { x, y, z }, way = { x, y }, cut, bulge }) -> Field, edge
			a shoulder plate: a whole egg, so that its outline stays round; where it ends is paint. way: where its top looks, cut: so
			far below its middle lies the rim, bulge: so much lower it hangs in front and behind.
			edge(x, y, z) -> studs above the rim (below 0: the underside), u to the front (-) or back, v over it from its outer side
		Plate.roll(w, { y, wide, front, back, x, z, high, thick, lift, sides, colour }) -> Shape
			a thick round ring; lift(degrees) = how much higher it lies there: 0 = front, 90 = her right
		Plate.on(waist, limb, share) -> bind   a shoulder plate goes with the arm by that share only
]]
local Lay = require(script.Parent.Lay)

type Any = any
type Rule = (number, number, number, number?, number?, number?) -> number

local sqrt, abs, max, min, clamp = math.sqrt, math.abs, math.max, math.min, math.clamp

local Plate = {}

function Plate.new(w: Any, o: Any): Any
	local cloth, gold, line = o.cloth, o.gold, o.line or 0.034
	local fields: { Rule } = {}
	local mail = {}
	function mail.scale(shape: Any, field: Rule, rim: any?)
		table.insert(fields, field)
		if rim then
			local width = if type(rim) == "function" then rim else nil
			Lay.on(w, shape, field, gold, line)
			local function inner(x, y, z, a, b, c): number
				return field(x, y, z, a, b, c) - (if width then width(x, y, z) else rim)
			end
			Lay.on(w, shape, inner, cloth, line)
		else
			Lay.on(w, shape, field, cloth, line)
		end
	end
	function mail.gold(shape: Any, field: Rule)
		table.insert(fields, field)
		Lay.on(w, shape, field, gold, line)
	end
	function mail.shade(more: Rule?): Rule
		return function(x, y, z, a, b, c)
			local thrown = -0.4
			for i = #fields, 1, -1 do
				local field = fields[i]
				if field(x, y, z, a, b, c) > 0 then
					return max(thrown, -field(x - 0.03, y - 0.04, z, a, b, c))
				end
				thrown = max(thrown, field(x + 0.012, y + 0.045, z, a, b, c))
			end
			return if more then max(thrown, more(x, y, z, a, b, c)) else thrown
		end
	end
	return mail
end

function Plate.shield(
	u0: number,
	v0: number,
	a: number,
	b: number,
	point: number?
): (number, number) -> number
	local c = point or 0
	local k, small = sqrt(1 + 2 * c), min(a, b)
	return function(u, v)
		local p, q = abs(u - u0) / a, max(v0 - v, 0) / b * k
		return (1 + c - sqrt((p + c) ^ 2 + q * q)) * small
	end
end

function Plate.oval(u0: number, v0: number, a: number, b: number): (number, number) -> number
	local small = min(a, b)
	return function(u, v)
		return (1 - sqrt(((u - u0) / a) ^ 2 + ((v - v0) / b) ^ 2)) * small
	end
end

function Plate.around(x: number, z: number, wide: number, deep: number): number
	return math.atan2(x / wide, -z / deep) * (wide + deep) / 2
end

function Plate.cap(w: Any, o: Any): (Any, any)
	local at, size, way = o.at, o.size, o.way
	local long = sqrt(way[1] ^ 2 + way[2] ^ 2)
	local nx, ny = way[1] / long, way[2] / long
	local cut, bulge = o.cut or 0, o.bulge or 0
	local round = (size[1] + size[2]) / 2
	-- u: studs to the front or the back, v: studs over the plate from the rim's outer end, both along its skin.
	local function edge(x: number, y: number, z: number): (number, number, number)
		x, y, z = x - at[1], y - at[2], z - at[3]
		local side = clamp(abs(z) / size[3], 0, 1.2)
		local up, out = nx * x + ny * y, ny * x - nx * y
		return up + cut + bulge * side * side,
			math.asin(clamp(z / size[3], -1, 1)) * size[3],
			math.atan2(up, out) * round
	end
	return w.Field.egg(at[1], at[2], at[3], size[1], size[2], size[3]), edge
end

function Plate.roll(w: Any, o: Any): Any
	local h, t = o.high / 2, o.thick
	local lift = o.lift
	local function row(up: number, out: number): Any
		return {
			o.y + up * h,
			o.wide + out * t,
			(o.front or o.wide) + out * t,
			(o.back or o.wide) + out * t,
			o.x,
			o.z,
		}
	end
	return w.Loft.make({ row(-1, 0), row(-0.72, 0.72), row(0, 1), row(0.72, 0.72), row(1, 0) }, {
		sides = if w.far then 8 else o.sides or 18,
		bottom = false,
		top = false,
		crisp = 100,
		colour = o.colour,
		lift = lift and function(degrees)
			return lift(degrees)
		end,
	})
end

function Plate.on(waist: number, right: number, left: number, share: number): Any
	return function(x: number, _: number, _: number, out: { number }): number
		out[1], out[2], out[3], out[4] = waist, 1 - share, if x > 0 then right else left, share
		return 2
	end
end

return Plate
