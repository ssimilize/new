--!native
--[[
	Gem: a cut stone as the set sheets draw it: flat faces, each in its own fixed light, one white spark, an even line of ink
	around it. Lies in its own plane: x to the right and y up as one looks at it, its faces look to +Z of `at`. Few triangles
	(10 to 30). The light does not turn with her, so it never goes dull.

		local tone = Gem.tones(w, colour?)     { white, pale, mid, deep }: the faces of a clear stone (channel metal), or one of `colour`
		Gem.make(w, {
			wide, up, down      half its width, how far it reaches above and below its widest place
			top = 0             0: a point above; 0..1: cut off there, so many shares of `wide` broad (a drop, a shield)
			square = true       a rectangle with a table instead: half as wide as `wide`, `up` above and `down` below its middle
			deep = 0.07         how far the middle stands out
			at                  CFrame
			tone                of Gem.tones                spark = true    a little white star on it
			both = true         the same faces on its back: it hangs free
		}) -> Shape
		Gem.put(w, options of Gem.make, options of w:Put)     both; the line is `line` or 0.03
		Gem.edge(points, line) -> points       an outline (against the clock) moved outwards, its corners stay sharp
]]
local Shape = require(game:GetService("ReplicatedStorage").Packages.Shape)

type Any = any
local V = Vector3.new

local Gem = {}

function Gem.tones(w: Any, colour: number?): Any
	local mix, own = w.Colour.mix, colour or w.colours.metal
	local dusk = w.Cut.shade(own, 0.9)
	return {
		white = mix(own, 0xFFFFFF, 0.86),
		pale = mix(own, 0xFFFFFF, 0.38),
		mid = mix(own, dusk, 0.3),
		deep = mix(own, dusk, 0.85),
	}
end

function Gem.edge(points: { { number } }, line: number): { { number } }
	local out, n = {}, #points
	for i, p in points do
		local a, b = points[(i - 2) % n + 1], points[i % n + 1]
		local ax, ay, bx, by = p[1] - a[1], p[2] - a[2], b[1] - p[1], b[2] - p[2]
		local la, lb = math.sqrt(ax * ax + ay * ay), math.sqrt(bx * bx + by * by)
		-- The outer normals of both sides; a very sharp corner is cut short.
		local nx, ny = ay / la + by / lb, -ax / la - bx / lb
		local size = math.max((nx * nx + ny * ny) / 2, 0.42)
		out[i] = { p[1] + nx / size * line, p[2] + ny / size * line }
	end
	return out
end

-- One face over the outline: `grow` moves the outline, `more` the height of what stands out.
local function face(o: Any, grow: number, more: number): ({ { number } }, { { any } }, { { any } })
	local wide, up, down, deep = o.wide, o.up, o.down, (o.deep or 0.07) + more
	local tone = o.tone
	if o.square then
		local rim = { { -wide, -down }, { wide, -down }, { wide, up }, { -wide, up } }
		local a, b, c, d = 0.52 * wide, -0.42 * down, 0.4 * up, deep
		local inner = { { -a, b, d }, { a, b, d }, { a, c, d }, { -a, c, d } }
		return if grow > 0 then Gem.edge(rim, grow) else rim,
			inner,
			{
				{ 1, 2, -2, tone.deep },
				{ 1, -2, -1, tone.deep },
				{ 2, 3, -3, tone.pale },
				{ 2, -3, -2, tone.pale },
				{ 3, 4, -4, tone.white },
				{ 3, -4, -3, tone.white },
				{ 4, 1, -1, tone.mid },
				{ 4, -1, -4, tone.mid },
				{ -1, -2, -3, tone.pale },
				{ -1, -3, -4, tone.white },
			}
	end
	local top = (o.top or 0) * wide
	-- Against the clock: below, right, the middle of the upper right side, above, the middle of the upper left side, left.
	local rim = { { 0, -down }, { wide, 0 } }
	if top > 0 then
		table.insert(rim, { top, up })
		table.insert(rim, { -top, up })
	else
		table.insert(rim, { 0.5 * wide, 0.5 * up })
		table.insert(rim, { 0, up })
		table.insert(rim, { -0.5 * wide, 0.5 * up })
	end
	table.insert(rim, { -wide, 0 })
	local inner = { { -0.42 * wide, 0.02 * up, deep }, { 0.4 * wide, 0.02 * up, deep } }
	local faces
	if top > 0 then
		faces = {
			{ 1, 2, -2, tone.pale },
			{ 1, -2, -1, tone.deep },
			{ 5, 1, -1, tone.white },
			{ 2, 3, -2, tone.mid },
			{ 3, 4, -2, tone.white },
			{ 4, -1, -2, tone.pale },
			{ 4, 5, -1, tone.mid },
		}
	else
		faces = {
			{ 1, 2, -2, tone.pale },
			{ 1, -2, -1, tone.deep },
			{ 6, 1, -1, tone.white },
			{ 2, 3, -2, tone.mid },
			{ 3, 4, -2, tone.white },
			{ 4, -1, -2, tone.pale },
			{ 4, 5, -1, tone.white },
			{ 5, 6, -1, tone.mid },
		}
	end
	return if grow > 0 then Gem.edge(rim, grow) else rim, inner, faces
end

local function build(o: Any, grow: number, more: number, back: number, closed: boolean): Any
	local shape = Shape.new()
	local owner = shape:Part("ball")
	local at: CFrame = o.at or CFrame.identity
	local rim, inner, faces = face(o, grow, more)
	local function put(x: number, y: number, z: number): number
		local p = at * V(x, y, z)
		return shape:Vertex(p.X, p.Y, p.Z)
	end
	local ids = {}
	for i, p in rim do
		ids[i] = put(p[1], p[2], -back)
	end
	for i, p in inner do
		ids[-i] = put(p[1], p[2], p[3])
	end
	for _, one in faces do
		shape:Triangle(ids[one[1]], ids[one[2]], ids[one[3]], one[4], 0.9999, owner)
	end
	if o.both then
		for i, p in inner do
			ids[-i] = put(p[1], p[2], -p[3])
		end
		for _, one in faces do
			shape:Triangle(ids[one[2]], ids[one[1]], ids[one[3]], one[4], 0.9999, owner)
		end
	elseif closed then
		for i = 2, #rim - 1 do
			shape:Triangle(ids[1], ids[i + 1], ids[i], 0, 0.9999, owner)
		end
	end
	if o.spark and grow == 0 then
		-- Four points, on the darkest face, where it shows.
		local r = 0.17 * math.min(o.wide, o.up, o.down) * 1.5
		local x, y, z = -0.06 * o.wide, -0.26 * o.down, (o.deep or 0.07) * 0.8 + 0.012
		if o.square then
			x, y, z = -0.3 * o.wide, 0.12 * o.up, (o.deep or 0.07) + 0.008
		end
		local star = {}
		for i = 0, 7 do
			local a = i / 8 * 2 * math.pi
			local far = if i % 4 == 0 then r * 0.75 elseif i % 2 == 0 then r * 1.25 else r * 0.3
			star[i + 1] = put(x + math.cos(a) * far, y + math.sin(a) * far, z)
		end
		for _, t in { { 1, 2, 8 }, { 2, 3, 4 }, { 4, 5, 6 }, { 6, 7, 8 }, { 2, 4, 6 }, { 2, 6, 8 } } do
			shape:Triangle(star[t[1]], star[t[2]], star[t[3]], 0xFFFFFF, 0.9999, owner)
		end
	end
	shape:Touch()
	return shape
end

function Gem.make(w: Any, options: Any): Any
	local o = table.clone(options)
	o.tone = o.tone or Gem.tones(w)
	o.spark = o.spark and not w.far
	local shape = build(o, 0, 0, 0, false)
	shape._hull = function(line: number): Any
		return build(o, line, line * 0.9, if o.both then 0 else line * 0.2, true)
	end
	return shape
end

function Gem.put(w: Any, o: Any, options: Any): Any
	local with = table.clone(options)
	with.finish = "night"
	with.sheet = false
	with.thin = false
	with.line = if options.line == nil then 0.03 else options.line
	with.name = options.name or "gem"
	return w:Put(Gem.make(w, o), with)
end

return Gem
