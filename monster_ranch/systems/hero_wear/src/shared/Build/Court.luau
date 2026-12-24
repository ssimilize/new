--!native
--[[
	Court: what the pieces of the volleyball set (setpoint) share: the warm-up jacket round the hips as numbers, how it hangs, its
	knitted cuffs, and the star with round points. Measures: design/hero/anime/setpoint.md.

		Court.ROWS                       the jacket's outer wall { y, half wide, front, back } from above to below
		Court.hang(w) -> bind            how it hangs: before her as Skirt.hang, behind it goes with the seat of the shorts
		Court.ride(w, at, bone) -> bind  what dangles from it at `at`: bone(x, y, z) -> the bone that takes the share of her hips
		Court.cuff(w, { wide, deep, long, colour, rib, ribs, inside, small }) -> Shape      a knitted cuff with an open round mouth. It begins at y 0, looks along
		                                 +Y, its broad side is X; put it in its place with Puff.at: that takes the ribs along
		Court.place(at, way, face) -> CFrame     looks along `way`, its Z to `face`
		Court.star(r) -> fn(x, y)        the star as a rule, above 0 inside, studs
]]
local Court = {}

Court.ROWS = {
	{ 1.92, 0.57, 0.485, 0.515 },
	{ 1.86, 0.6, 0.51, 0.55 },
	{ 1.72, 0.64, 0.545, 0.6 },
	{ 1.5, 0.685, 0.57, 0.655 },
	{ 1.3, 0.715, 0.58, 0.69 },
	{ 1.15, 0.73, 0.585, 0.71 },
}

local function soft(a: number, b: number, t: number): number
	t = math.clamp((t - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

function Court.hang(w: any): any
	local index = w.Figure.INDEX
	local root, right, left = index.root, index.righthip, index.lefthip
	local lap = 1.8 + 0.38 -- (half a leg with its wide shorts)
	return function(x: number, y: number, z: number, out: { number }): number
		local d = math.max(-z, 0.05)
		local run, sit = 1.8 + 0.342 * (y - 1.8) + 0.94 * d, 1.8 + d
		local front = 0
		if lap > y then
			front = math.max(
				if run > lap then (lap - y) / (run - y) else 1,
				if sit > lap + 0.06 then (lap + 0.06 - y) / (sit - y) else 1
			)
		end
		-- (Softly: with more the band over a lifted thigh went up and beside it down, as if it were rubber.)
		front = math.min(front, 0.95) * soft(0, 0.26, 1.95 - y)
		local ahead, behind = soft(0.08, 0.36, -z), soft(0.08, 0.36, z)
		local legs = ahead * front
			+ behind * 0.86 * soft(1.84, 1.45, y)
			+ (1 - ahead - behind) * 0.84 * soft(1.9, 1.5, y)
		local side = soft(-0.3, 0.3, x)
		out[1], out[2] = root, 1 - legs
		out[3], out[4] = right, legs * side
		out[5], out[6] = left, legs * (1 - side)
		return 3
	end
end

-- Something that dangles from it at one place, and has a bone of its own: it rides on a lifted thigh as the cloth does there.
function Court.ride(w: any, at: Vector3, bone: (number, number, number) -> number): any
	local hang = Court.hang(w)
	return function(x: number, y: number, z: number, out: { number }): number
		hang(at.X, at.Y, at.Z, out)
		out[1] = bone(x, y, z)
		return 3
	end
end

function Court.cuff(w: any, o: any): any
	local a, b, long = o.wide, o.deep, o.long
	local far = w.far
	local dark = w.Colour.mix(o.inside, w.ink, 0.55)
	local rows, colours
	if far then
		rows = {
			{ -0.03, a * 0.8, b * 0.8 },
			{ 0.03, a, b },
			{ long, a, b },
			{ long - 0.09, a * 0.6, b * 0.6 },
		}
		colours = { o.colour, o.colour, dark }
	elseif o.small then
		rows = {
			{ 0, a * 0.86, b * 0.86 },
			{ 0.02, a * 1.02, b * 1.02 },
			{ long, a, b },
			{ long, a * 0.7, b * 0.66 },
			{ long - 0.06, a * 0.6, b * 0.56 },
		}
		colours = { w.ink, o.colour, o.colour, dark }
	else
		rows = {
			{ -0.04, a * 0.78, b * 0.78 },
			{ 0, a * 0.94, b * 0.94 },
			{ 0.04, a * 1.02, b * 1.02 },
			{ long - 0.045, a * 1.03, b * 1.03 },
			{ long, a * 0.95, b * 0.93 },
			{ long, a * 0.74, b * 0.7 },
			{ long - 0.11, a * 0.62, b * 0.58 },
		}
		colours = { w.ink, o.colour, o.colour, o.colour, o.colour, dark }
	end
	local shape = w.Loft.make(rows, {
		sides = if far then 7 elseif o.small then 10 else 13,
		bottom = false,
		crisp = 70,
		colour = colours,
	})
	if not far then
		local many = o.ribs or 16
		w.Cut.split(shape, function(x, y, z)
			if y < 0.03 or y > long - 0.03 or (x / a) ^ 2 + (z / b) ^ 2 < 0.75 then
				return -0.1
			end
			-- By the angle on the flattened round, so that they stand evenly.
			local t = math.atan2(z / b, x / a) / (2 * math.pi) * many
			return 0.0055 - math.abs(t - math.floor(t) - 0.5) / many * math.pi * (a + b)
		end, o.rib)
	end
	return shape
end

function Court.star(r: number): (number, number) -> number
	-- Five plump points: a pentagram whose corners are rounded.
	local line = {}
	for i = 0, 4 do
		for _, one in { { -13, 0.9 }, { -4.5, 1 }, { 4.5, 1 }, { 13, 0.9 }, { 36, 0.6 } } do
			local t = math.rad(i * 72 + one[1])
			table.insert(line, { math.sin(t) * r * one[2], math.cos(t) * r * one[2] })
		end
	end
	return require(game:GetService("ReplicatedStorage").Packages.Wear).Cut.poly(line)
end

-- A place in space that looks along `way`, its broad side as near to `across` as can be.
function Court.place(at: Vector3, way: Vector3, face: Vector3): CFrame
	local y = way.Unit
	local x = y:Cross(face).Unit
	return CFrame.fromMatrix(at, x, y, x:Cross(y))
end

return Court
