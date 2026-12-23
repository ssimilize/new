--!native
--!optimize 2
--[[
	Bind: which bones move a point of the skin. A binding is a function (x, y, z, out) that writes up to eight pairs into
	`out` (bone, share, bone, share ...) and returns how many; `pack` keeps the four strongest and makes their sum 1.
	Points are given in the space of the bind pose. Bones are numbers: the joints of Figure, then those of chains.

		Bind.bone(id)                       stiff
		Bind.body(figure of fields)         the whole body and what lies on it: torso, arms and legs by which of them is
		                                    nearer, soft over about 0.12 studs around every joint
		Bind.limb("arm" | "leg", side, up?) along one limb only: sleeves, boots, gloves. up = the share of the joint above the
		                                    shoulder or hip that its first studs take (default 0)
		Bind.chain(chain, up)               along a row of own bones (Chain in init): hair, cape, tail, ribbon, feather
		Bind.mix(a, b, fn)                  fn(x, y, z) -> 0..1 how much of b
		Bind.pack(out, count) -> ids, shares
]]

local Figure = require(script.Parent.Figure)

type Any = any
export type Binding = (number, number, number, { number }) -> number

local Bind = {}

local M, INDEX = Figure.M, Figure.INDEX
local clamp, sqrt = math.clamp, math.sqrt

local function soft(from: number, to: number, value: number): number
	local t = clamp((value - from) / (to - from), 0, 1)
	return t * t * (3 - 2 * t)
end
Bind.soft = soft

local SOFT = 0.13 -- studs on each side of a joint

function Bind.bone(id: number): Binding
	return function(_, _, _, out)
		out[1], out[2] = id, 1
		return 1
	end
end

-- Down a limb: t studs below its first joint -> shares of its three bones.
local function three(
	out: { number },
	at: number,
	share: number,
	a: number,
	b: number,
	c: number,
	long: number,
	whole: number,
	t: number
)
	local second = soft(long - SOFT, long + SOFT, t)
	local third = soft(whole - SOFT * 0.7, whole + SOFT * 0.7, t)
	out[at * 2 + 1], out[at * 2 + 2] = a, share * (1 - second)
	out[at * 2 + 3], out[at * 2 + 4] = b, share * second * (1 - third)
	out[at * 2 + 5], out[at * 2 + 6] = c, share * third
	return at + 3
end

local function names(kind: string, side: number): (number, number, number)
	local word = if side > 0 then "right" else "left"
	if kind == "arm" then
		return INDEX[word .. "shoulder"], INDEX[word .. "elbow"], INDEX[word .. "wrist"]
	end
	return INDEX[word .. "hip"], INDEX[word .. "knee"], INDEX[word .. "ankle"]
end

local LONG = { arm = { M.upper, M.upper + M.fore }, leg = { M.thigh, M.thigh + M.shin } }
local ROOT, WAIST, NECK = INDEX.root, INDEX.waist, INDEX.neck

-- How far down the limb a point of the bind pose is.
local function down(kind: string, side: number): (number, number, number) -> number
	local first = names(kind, side)
	local bind = Figure.JOINTS[first]
	local at, way = bind.at, -bind.turn.YVector
	local ax, ay, az, wx, wy, wz = at.X, at.Y, at.Z, way.X, way.Y, way.Z
	return function(x, y, z)
		return (x - ax) * wx + (y - ay) * wy + (z - az) * wz
	end
end

function Bind.limb(kind: string, side: number, up: number?): Binding
	local a, b, c = names(kind, side)
	local along = down(kind, side)
	local long, whole = LONG[kind][1], LONG[kind][2]
	local above = if kind == "arm" then WAIST else ROOT
	local most = up or 0
	return function(x, y, z, out)
		local t = along(x, y, z)
		if most > 0 then
			local share = most * (1 - soft(-0.2, 0.25, t))
			if share > 0 then
				out[1], out[2] = above, share
				return three(out, 1, 1 - share, a, b, c, long, whole, t)
			end
		end
		return three(out, 0, 1, a, b, c, long, whole, t)
	end
end

-- side: a piece that belongs to one half of the body only (a trouser leg): the other leg does not pull at it.
-- parted: what lies close around both legs (skin, tights) parts below the crotch; a skirt does not.
local CROTCH = 1.57
function Bind.body(fields: Any, own: number?, parted: boolean?): Binding
	local torso = fields.torso
	local arms, legs =
		{ [1] = down("arm", 1), [-1] = down("arm", -1) }, { [1] = down("leg", 1), [-1] = down("leg", -1) }
	local arm = { [1] = fields.arm(1), [-1] = fields.arm(-1) }
	local leg = { [1] = fields.leg(1), [-1] = fields.leg(-1) }
	return function(x, y, z, out)
		local side = own or (if x >= 0 then 1 else -1)
		local body = torso(x, y, z)
		local count = 0
		local left = 1
		if y > 1.25 then
			local share = soft(-0.12, 0.14, body - arm[side](x, y, z))
			if share > 0.001 then
				local a, b, c = names("arm", side)
				count = three(out, count, share, a, b, c, LONG.arm[1], LONG.arm[2], arms[side](x, y, z))
				left -= share
			end
		end
		if y < 2.2 and left > 0.001 then
			local share = left * soft(-0.1, 0.12, body - leg[side](x, y, z)) * (1 - soft(1.72, 1.98, y))
			if y < 1.55 then
				share = left
			end
			if share > 0.001 then
				-- Between the legs both of them pull.
				local other = 0.5 * (1 - soft(0, 0.1, math.abs(x)))
				if own then
					other *= soft(1.5, 1.72, y)
				elseif parted then
					other *= soft(CROTCH - 0.16, CROTCH, y)
				end
				local a, b, c = names("leg", side)
				local t = legs[side](x, y, z)
				count = three(out, count, share * (1 - other), a, b, c, LONG.leg[1], LONG.leg[2], t)
				if other > 0.001 then
					local first = names("leg", -side)
					out[count * 2 + 1], out[count * 2 + 2] = first, share * other
					count += 1
				end
				left -= share
			end
		end
		if left > 0.001 then
			local chest = soft(1.88, 2.36, y)
			local head = soft(3.02, 3.24, y)
			out[count * 2 + 1], out[count * 2 + 2] = ROOT, left * (1 - chest)
			out[count * 2 + 3], out[count * 2 + 4] = WAIST, left * chest * (1 - head)
			out[count * 2 + 5], out[count * 2 + 6] = NECK, left * head
			count += 3
		end
		return count
	end
end

-- chain = { bones = { ids }, points = { Vector3 }, above = id }: bone i turns the piece from point i to point i + 1.
function Bind.chain(chain: Any, up: number?): Binding
	local points, bones, above = chain.points, chain.bones, chain.root or chain.above -- root: a bone it grows out of
	local count = #points
	local px, py, pz, long, sum = {}, {}, {}, {}, { 0 }
	for i, point in points do
		px[i], py[i], pz[i] = point.X, point.Y, point.Z
		if i > 1 then
			long[i - 1] = math.max((point - points[i - 1]).Magnitude, 1e-6)
			sum[i] = sum[i - 1] + long[i - 1]
		end
	end
	return function(x, y, z, out)
		-- The nearest place on the line, as studs along it.
		local best, at = math.huge, 0
		for i = 1, count - 1 do
			local dx, dy, dz = px[i + 1] - px[i], py[i + 1] - py[i], pz[i + 1] - pz[i]
			local vx, vy, vz = x - px[i], y - py[i], z - pz[i]
			local t = (vx * dx + vy * dy + vz * dz) / (long[i] * long[i])
			local held = clamp(t, 0, 1)
			local ex, ey, ez = vx - dx * held, vy - dy * held, vz - dz * held
			local far = ex * ex + ey * ey + ez * ez
			if far < best then
				best = far
				at = sum[i] + long[i] * (if i == 1 then math.min(t, 1) else held)
			end
		end
		-- Half a piece on each side of a joint is shared by both.
		local first = -(up or long[1] * 0.35)
		if at <= first then
			out[1], out[2] = above, 1
			return 1
		end
		if at < long[1] * 0.35 then
			local share = soft(first, long[1] * 0.35, at)
			out[1], out[2], out[3], out[4] = above, 1 - share, bones[1], share
			return 2
		end
		for i = 1, count - 2 do
			local edge = sum[i + 1]
			local reach = 0.45 * math.min(long[i], long[i + 1])
			if at < edge + reach then
				local share = soft(edge - reach, edge + reach, at)
				out[1], out[2], out[3], out[4] = bones[i], 1 - share, bones[i + 1], share
				return 2
			end
		end
		out[1], out[2] = bones[#bones], 1
		return 1
	end
end

function Bind.mix(a: Binding, b: Binding, fn: (number, number, number) -> number): Binding
	local more = {}
	return function(x, y, z, out)
		local share = clamp(fn(x, y, z), 0, 1)
		if share <= 0.001 then
			return a(x, y, z, out)
		elseif share >= 0.999 then
			return b(x, y, z, out)
		end
		local count = a(x, y, z, out)
		for i = 1, count do
			out[i * 2] *= 1 - share
		end
		local second = b(x, y, z, more)
		for i = 1, second do
			out[(count + i) * 2 - 1], out[(count + i) * 2] = more[i * 2 - 1], more[i * 2] * share
		end
		return count + second
	end
end

-- At most four bones a vertex: more is an error in the engine.
function Bind.pack(out: { number }, count: number): ({ number }, { number })
	local ids, shares = {}, {}
	for i = 1, count do
		local id, share = out[i * 2 - 1], out[i * 2]
		if share > 0.002 then
			local at = table.find(ids, id)
			if at then
				shares[at] += share
			else
				table.insert(ids, id)
				table.insert(shares, share)
			end
		end
	end
	while #ids > 4 do
		local least = 1
		for i = 2, #ids do
			if shares[i] < shares[least] then
				least = i
			end
		end
		table.remove(ids, least)
		table.remove(shares, least)
	end
	local sum = 0
	for _, share in shares do
		sum += share
	end
	if sum <= 0 then
		return { ROOT }, { 1 }
	end
	for i = 1, #shares do
		shares[i] /= sum
	end
	return ids, shares
end

-- The straight distance between two bindings: for specs.
function Bind.sum(shares: { number }): number
	local sum = 0
	for _, share in shares do
		sum += share
	end
	return sqrt(sum * sum)
end

return Bind
