--!native
--[[
	Strap: a flat leather strap that lies on a form as if it were pulled tight: harness, braces, sashes. Each piece of it lies flat
	on the skin there (a rope of Sweep would turn on its way over a shoulder).

		Strap.make(w, form, path, { half = 0.08, thick = 0.035, lift = 0.01, rings = 16, colour }) -> Shape, way
			form: a Field; path: places near it, they are laid onto it. way: the places it really goes through, for
			the ink and the shade on the cloth below (Cut.strokes { way, widths, true })
]]
local Strap = {}

function Strap.make(w: any, form: any, path: { Vector3 }, o: any): (any, { Vector3 })
	local V = Vector3.new
	local half, thick, lift = o.half or 0.08, o.thick or 0.035, o.lift or 0.01
	local rings = o.rings or 16
	local function up(p: Vector3): Vector3
		local here = form(p.X, p.Y, p.Z)
		local way = V(
			form(p.X + 0.012, p.Y, p.Z) - here,
			form(p.X, p.Y + 0.012, p.Z) - here,
			form(p.X, p.Y, p.Z + 0.012) - here
		)
		return if way.Magnitude < 1e-7 then Vector3.yAxis else way.Unit
	end
	local way = w.Lock.along(w.Lock.soft(path, 6), rings)
	for i, p in way do
		for _ = 1, 5 do
			p -= up(p) * form(p.X, p.Y, p.Z)
		end
		way[i] = p
	end
	local shape = w.Shape.new()
	local owner = shape:Part("ball")
	-- Across and up: low edges, bevelled, flat on top.
	local CUT = { { -1, 0 }, { -1, 0.62 }, { -0.82, 1 }, { 0.82, 1 }, { 1, 0.62 }, { 1, 0 } }
	local n = #CUT
	for i, p in way do
		local along = (way[math.min(i + 1, #way)] - way[math.max(i - 1, 1)]).Unit
		local out = up(p)
		local side = along:Cross(out).Unit
		out = side:Cross(along).Unit
		for _, c in CUT do
			local q = p + side * (c[1] * half) + out * (lift + c[2] * thick)
			shape:Vertex(q.X, q.Y, q.Z)
		end
	end
	local crease = math.cos(math.rad(80))
	for i = 1, #way - 1 do
		for j = 1, n - 1 do
			local a, b = (i - 1) * n + j, i * n + j
			shape:Quad(a, a + 1, b + 1, b, o.colour, crease, owner)
		end
	end
	shape:Touch()
	return shape, way
end

return Strap
