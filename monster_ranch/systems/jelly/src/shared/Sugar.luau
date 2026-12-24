--!strict
--[[
	Sugar: five crumbs lie on the beach, each taller than a kitten, and the ants of jelly march past them on the beat, looking. Rolling
	is all a kitten can do: a crumb that comes to their road is lifted by four of them and carried up their hill, a step a beat. Five crumbs
	are a castle, and it stands until one goes away.
	Pure, on one's own phone: places are studs from the middle of the beach, x east, z south.

	  Sugar.new() -> run                    { crumbs = { { x, z, vx, vz, roll, since = beat | nil, from, home = 1..5 | nil } }, count }
	  Sugar.step(run, dt, beat, me) -> { { name, n } }      me = { x, z, vx, vz } of a kitten, or nil: nobody here can push
	                                        "rolls" n (another turn of it), "road" n, "home" n, "castle"
	  Sugar.ant(i, beat) -> x, z, way, hop  where the i-th ant is: way 1 = to the hill, -1 = back, hop 0..1
	  Sugar.carried(crumb, beat) -> x, z, hop
]]

export type Crumb = {
	x: number,
	z: number,
	vx: number,
	vz: number,
	roll: number,
	since: number?,
	from: number,
	home: number?,
}
export type Run = { crumbs: { Crumb }, count: number }
type Me = { x: number, z: number, vx: number, vz: number }

local Sugar = {
	X = 140,
	Z = 362,
	R = 1.9, -- a crumb, half as wide
	BODY = 1, -- a kitten, half as wide
	FIELD = 24, -- they never roll farther from the middle
	A = -15, -- the road runs from here ..
	B = 15, -- .. to here, along x at z = 0: the hill
	WIDE = 2.6, -- so near the road a crumb is theirs
	STEP = 1.5, -- studs a beat
	ANTS = 8,
	STARS = 10, -- the castle of the day
	SLOWS = 1.1,
	START = { { -10, 9 }, { -2, -10 }, { 5, 12 }, { -13, -8 }, { 6, -13 } },
}

local LONG = Sugar.B - Sugar.A

function Sugar.new(): Run
	local crumbs: { Crumb } = {}
	for n, at in Sugar.START do
		crumbs[n] = { x = at[1], z = at[2], vx = 0, vz = 0, roll = 0, since = nil, from = 0, home = nil }
	end
	return { crumbs = crumbs, count = 0 }
end

-- On the beat they step, between two beats they stand: 0 to 1 within a beat.
local function gait(beat: number): (number, number)
	local whole = math.floor(beat)
	local u = math.clamp((beat - whole) / 0.55, 0, 1)
	return whole + u * u * (3 - 2 * u), 4 * u * (1 - u)
end

function Sugar.ant(i: number, beat: number): (number, number, number, number)
	local steps, hop = gait(beat)
	local s = (steps * Sugar.STEP + (i - 1) / Sugar.ANTS * 2 * LONG) % (2 * LONG)
	if s < LONG then
		return Sugar.A + s, -0.7, 1, hop
	end
	return Sugar.B - (s - LONG), 0.7, -1, hop
end

function Sugar.carried(crumb: Crumb, beat: number): (number, number, number)
	local steps, hop = gait(beat - (crumb.since or beat) % 1)
	local began = math.floor(crumb.since or beat)
	return math.min(Sugar.B, crumb.from + math.max(0, steps - began) * Sugar.STEP), 0, hop
end

local function inside(crumb: Crumb)
	local out = math.sqrt(crumb.x * crumb.x + crumb.z * crumb.z)
	if out > Sugar.FIELD then
		crumb.x *= Sugar.FIELD / out
		crumb.z *= Sugar.FIELD / out
	end
end

function Sugar.step(run: Run, dt: number, beat: number, me: Me?): { { any } }
	local did = {}
	for n, crumb in run.crumbs do
		if crumb.home then
			continue
		elseif crumb.since then
			if Sugar.carried(crumb, beat) >= Sugar.B then
				run.count += 1
				crumb.home, crumb.since = run.count, nil
				table.insert(did, { "home", run.count })
				if run.count == #run.crumbs then
					table.insert(did, { "castle", run.count })
				end
			end
			continue
		end
		if me then
			local dx, dz = crumb.x - me.x, crumb.z - me.z
			local far = math.sqrt(dx * dx + dz * dz)
			local least = Sugar.R + Sugar.BODY
			if far < least then
				if far < 1e-3 then
					dx, dz, far = 1, 0, 1
				end
				dx, dz = dx / far, dz / far
				crumb.x, crumb.z = me.x + dx * least, me.z + dz * least
				-- It takes her speed towards it, and a little more, so that it rolls ahead of her.
				local push = math.max(0, me.vx * dx + me.vz * dz) * 1.15
				local has = crumb.vx * dx + crumb.vz * dz
				if push > has then
					crumb.vx += dx * (push - has)
					crumb.vz += dz * (push - has)
				end
			end
		end
		-- Two of them click like marbles.
		for m, other in run.crumbs do
			if m ~= n and not other.home and not other.since then
				local dx, dz = other.x - crumb.x, other.z - crumb.z
				local far = math.sqrt(dx * dx + dz * dz)
				if far < 2 * Sugar.R and far > 1e-3 then
					dx, dz = dx / far, dz / far
					local over = (2 * Sugar.R - far) / 2
					crumb.x -= dx * over
					crumb.z -= dz * over
					other.x += dx * over
					other.z += dz * over
					inside(other)
					local give = (crumb.vx - other.vx) * dx + (crumb.vz - other.vz) * dz
					if give > 0 then
						crumb.vx -= dx * give
						crumb.vz -= dz * give
						other.vx += dx * give
						other.vz += dz * give
					end
				end
			end
		end
		local slower = math.exp(-Sugar.SLOWS * dt)
		crumb.vx *= slower
		crumb.vz *= slower
		local x, z = crumb.x + crumb.vx * dt, crumb.z + crumb.vz * dt
		local out = math.sqrt(x * x + z * z)
		if out > Sugar.FIELD then -- the edge of the dip throws it back
			local nx, nz = x / out, z / out
			local away = math.max(0, crumb.vx * nx + crumb.vz * nz)
			crumb.vx -= nx * away * 1.7
			crumb.vz -= nz * away * 1.7
			x, z = nx * Sugar.FIELD, nz * Sugar.FIELD
		end
		local went = math.sqrt((x - crumb.x) ^ 2 + (z - crumb.z) ^ 2) / Sugar.R
		if (crumb.roll + went) // 1.5 ~= crumb.roll // 1.5 then
			table.insert(did, { "rolls", n })
		end
		crumb.roll += went
		crumb.x, crumb.z = x, z
		if math.abs(z) < Sugar.WIDE and x > Sugar.A - 1 and x < Sugar.B then
			crumb.since, crumb.from = beat, math.clamp(x, Sugar.A, Sugar.B - 0.1)
			table.insert(did, { "road", n })
		end
	end
	return did
end

return Sugar
