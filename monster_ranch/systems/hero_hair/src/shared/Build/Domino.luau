--!native
--[[
	Domino: a mask of cloth that lies on the face around the eyes: hero masks, cat masks, masks of a ball. One half is drawn, the
	other is its mirror image. Every eye of the game fits its holes; it lies under the fringe.

		Domino.make(w, {
			outline = { { u, v } ... }      her right half, from the middle above, around the outside, to the middle below: studs
			                                from the middle of the head, u to the side, v up; its first and last point have u = 0
			hole = { inner = 0.31, outer = 0.41, high = 0.33, low = 0.33, tip = 0.05 }      how far it reaches from the eye
			lift = 0.055       how far it stands off      thick = its share at the edges, 0.8
			colour, steps = 28
			ink = nil, wide = 0.045      a drawn line along the holes and the outer edge
			mirror = true      false: only her right half; -1: only her left one
		}) -> Shape in the space of the bind pose
		Domino.on(w, u, v, lift) -> Vector3       a place on the face, for what is sewn on a mask
]]

local Band = require(script.Parent.Band)

local Domino = {}

local EYE_U, EYE_V = 0.46, -0.15

function Domino.on(w: any, u: number, v: number, lift: number): Vector3
	-- To the side of the eye the head bends away: go on around it.
	local side = math.abs(u)
	local turn = if side < 0.76 then math.deg(math.atan2(side, 0.86)) else 41.5 + (side - 0.76) * 66
	local r = Band.head(w, turn, v) + lift
	local a = math.rad(turn) * (if u < 0 then -1 else 1)
	return w.M.head + Vector3.new(math.sin(a) * r, v, -math.cos(a) * r)
end

function Domino.make(w: any, o: any): any
	local steps = if w.far then 12 else o.steps or 28
	local lift, thick = o.lift or 0.055, o.thick or 0.8
	local hole = o.hole or {}
	local inner, outer = hole.inner or 0.31, hole.outer or 0.41
	local high, low, tip = hole.high or 0.33, hole.low or 0.33, hole.tip or 0.05
	local outline = o.outline
	local n = #outline
	-- Where a ray from the middle of the eye leaves the half; the way back along the middle of the face has no edge.
	local function leave(cu: number, cv: number): (number, boolean)
		local best, seam = 9, false
		for i = 1, n do
			local a, b = outline[i], outline[i % n + 1]
			local ax, ay = a[1] - EYE_U, a[2] - EYE_V
			local ex, ey = b[1] - a[1], b[2] - a[2]
			local det = cu * -ey + cv * ex
			if math.abs(det) > 1e-6 then
				local t = (ax * -ey + ay * ex) / det
				local s = (cu * ay - cv * ax) / det
				if t > 0 and s >= -1e-4 and s <= 1.0001 and t < best then
					best, seam = t, i == n
				end
			end
		end
		return best, seam
	end
	local shape = w.Shape.new()
	local owner = shape:Part("ball")
	local rows = if w.far then 3 else 5
	local ink, wide = o.ink or o.colour, o.wide or 0.045
	local seams = {}
	for _, side in { 1, -1 } do
		if (o.mirror == false and side < 0) or (o.mirror == -1 and side > 0) then
			continue
		end
		local base = #shape.x
		for i = 0, steps - 1 do
			local a = math.pi * 2 * i / steps
			local cu, cv = math.cos(a), math.sin(a)
			local hu = cu * (if cu > 0 then outer else inner)
			local hv = cv * (if cv > 0 then high else low) + tip * math.max(cu, 0) ^ 2
			local far, seam = leave(cu, cv)
			local long = math.sqrt((cu * far - hu) ^ 2 + (cv * far - hv) ^ 2)
			local e = math.min(wide / math.max(long, 0.01), 0.3)
			local shares = if w.far then { 0, 0.5, 1 } else { 0, e, 0.5, 1 - e, 1 }
			seams[base + i * rows + 1] = seam
			for r, t in shares do
				local u = hu + (cu * far - hu) * t
				local v = hv + (cv * far - hv) * t
				local up = lift
				if t == 0 or (t == 1 and not seam) then
					up = 0.014 -- above the skin, or its outline would lie under it
				elseif r == 2 or (r == rows - 1 and not seam) then
					up = lift * thick
				end
				local p = Domino.on(w, (EYE_U + u) * side, EYE_V + v, up)
				shape:Vertex(p.X, p.Y, p.Z)
				if r == rows and seam then
					shape.x[#shape.x] = w.M.head.X
				end
			end
		end
		for i = 0, steps - 1 do
			local a, b = base + i * rows + 1, base + (i + 1) % steps * rows + 1
			for r = 0, rows - 2 do
				local tone = if rows == 5 and (r == 0 or (r == 3 and not (seams[a] and seams[b])))
					then ink
					else o.colour
				if side > 0 then
					shape:Quad(a + r, b + r, b + r + 1, a + r + 1, tone, -1, owner)
				else
					shape:Quad(a + r, a + r + 1, b + r + 1, b + r, tone, -1, owner)
				end
			end
		end
	end
	shape:Touch()
	return shape
end

return Domino
