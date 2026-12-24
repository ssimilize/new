--!native
--!optimize 2
--[[
	Sampler: one picture of the hem (shared/Hem) as a mesh: a piece of linen with a coloured border on the roll, the picture printed on it in
	pale crosses, and over it what has been sewn, each stitch a cross of two thick threads.

		Sampler.mesh(land, block, text, fine) -> { places, normals, paints, faces, low, high }, middle
		      for client/Mesh: numbers around middle, a Vector3 of the world. fine: threads one can take hold of; else two flat strokes each
		Sampler.edge(block) -> Color3       its border
]]

local Hem = require(script.Parent.Hem)

local LINEN = Color3.fromRGB(255, 240, 214)
local SHADE = Color3.fromRGB(122, 58, 70) -- what lies in a fold of the thread
local EDGES = { 0xFF7FA8, 0xFFC23C, 0x55C7E8, 0xA98BFF, 0x7BD66A, 0xFF9A5C }
local OUT, SKIRT = 1, 1.8 -- studs the linen lies over the roll, and how far its edge goes down
local LONG, WIDE, THICK = 2.9, 0.95, 0.85 -- half a stroke, half its width, its height
-- along a thread: where, how high, how light (it is twisted)
local STATIONS = {
	{ -1, 0.05, 0.86 },
	{ -0.72, 0.8, 1.04 },
	{ -0.24, 1, 0.94 },
	{ 0.24, 1, 1.04 },
	{ 0.72, 0.8, 0.94 },
	{ 1, 0.05, 0.86 },
}
-- across it: where, how high, how it leans, how light
local ACROSS = { { -1, 0, -1, 0.82 }, { -0.45, 1, -0.4, 1 }, { 0.45, 1, 0.4, 1 }, { 1, 0, 1, 0.82 } }

local Sampler = {}

function Sampler.edge(block: number): Color3
	local hex = EDGES[(block - 1) % #EDGES + 1]
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local function light(c: Color3, much: number): Color3
	return if much < 1 then c:Lerp(SHADE, (1 - much) * 1.6) else c:Lerp(Color3.new(1, 1, 1), (much - 1) * 2)
end

function Sampler.mesh(land: string, block: number, text: string, fine: boolean): (any, Vector3)
	local cols, rows = Hem.COLS, Hem.ROWS
	local middle = Hem.at(land, block, (cols - 1) / 2, (rows - 1) / 2).Position
	local places, normals, paints, faces = {}, {}, {}, {}
	local n = 0
	local low, high = Vector3.one * 1e5, Vector3.one * -1e5
	local function put(p: Vector3, normal: Vector3, paint: Color3): number
		n += 1
		p -= middle
		places[n], normals[n], paints[n] = p, normal.Unit, paint
		low, high = low:Min(p), high:Max(p)
		return n
	end
	local function quad(a: number, b: number, c: number, d: number)
		table.insert(faces, { a, b, c })
		table.insert(faces, { a, c, d })
	end

	-- The linen: a net with the border as its outermost ring, the corners taken in, and a skirt around it that goes into the roll.
	local edge = Sampler.edge(block)
	local us, vs = { -0.95, -0.55 }, { -0.95, -0.55 }
	for u = 1, cols - 1, 2 do
		table.insert(us, u - 0.5)
	end
	for v = 1, rows - 1, 2 do
		table.insert(vs, v - 0.5)
	end
	for _, u in { cols - 0.45, cols - 0.05 } do
		table.insert(us, u)
	end
	for _, v in { rows - 0.45, rows - 0.05 } do
		table.insert(vs, v)
	end
	local function node(i: number, j: number, out: number, paint: Color3): number
		local u, v = us[i], vs[j]
		if (i == 1 or i == #us) and (j == 1 or j == #vs) then
			u += if i == 1 then 0.3 else -0.3
			v += if j == 1 then 0.3 else -0.3
		end
		local at = Hem.at(land, block, u, v)
		local wave = 0.12 * math.sin(u * 1.7 + block) * math.sin(v * 1.3 + block * 2)
		return put(at.Position + at.ZVector * (out + wave), at.ZVector, paint)
	end
	local function ring(i: number, j: number): boolean
		return i == 1 or j == 1 or i == #us - 1 or j == #vs - 1
	end
	for _, border in { false, true } do
		local known = {}
		local paint = if border then edge else LINEN
		local function at(i: number, j: number): number
			local key = i * 100 + j
			known[key] = known[key] or node(i, j, if border then OUT + 0.18 else OUT, paint)
			return known[key]
		end
		for i = 1, #us - 1 do
			for j = 1, #vs - 1 do
				if ring(i, j) == border then
					quad(at(i, j), at(i + 1, j), at(i + 1, j + 1), at(i, j + 1))
				end
			end
		end
	end
	local around = {}
	for i = 1, #us do
		table.insert(around, { i, 1 })
	end
	for j = 2, #vs do
		table.insert(around, { #us, j })
	end
	for i = #us - 1, 1, -1 do
		table.insert(around, { i, #vs })
	end
	for j = #vs - 1, 2, -1 do
		table.insert(around, { 1, j })
	end
	local deep = edge:Lerp(SHADE, 0.35)
	for k, one in around do
		local two = around[k % #around + 1]
		quad(
			node(one[1], one[2], OUT - SKIRT, deep),
			node(two[1], two[2], OUT - SKIRT, deep),
			node(two[1], two[2], OUT + 0.18, deep),
			node(one[1], one[2], OUT + 0.18, deep)
		)
	end

	local pale = LINEN:Lerp(edge, 0.42)
	for cell = 1, Hem.BLOCK do
		local colour = Hem.colour(text, cell)
		if not colour and not Hem.printed(block, cell) then
			continue
		end
		local at = Hem.spot(land, block, cell)
		local out = at.ZVector
		for stroke = 1, 2 do
			local side = if stroke == 1 then 1 else -1
			local along = (at.XVector * side + at.YVector).Unit
			local across = along:Cross(out)
			if not colour or not fine then
				-- a little arched, or its middle lies in the linen
				local wide = if colour then WIDE * 0.95 else 0.34
				local lift = OUT + (if colour then 0.4 else 0.16) + stroke * 0.06
				local paint = if colour then light(colour, if stroke == 1 then 0.9 else 1) else pale
				local long = if colour then LONG else LONG * 0.8
				quad(
					put(at.Position + along * -long + across * -wide + out * lift, out, paint),
					put(at.Position + along * -long + across * wide + out * lift, out, paint),
					put(at.Position + along * long + across * wide + out * lift, out, paint),
					put(at.Position + along * long + across * -wide + out * lift, out, paint)
				)
				continue
			end
			local over = if stroke == 1 then 0 else 0.5
			local last: { number }? = nil
			for _, s in STATIONS do
				local now = {}
				local lean = if s[1] == -1 or s[1] == 1 then s[1] * 1.2 else s[1] * 0.4
				local bridge = over * (1 - s[1] * s[1])
				for c, a in ACROSS do
					local up = OUT - 0.05 + (THICK * s[2] + bridge) * (if a[2] == 0 then 0.1 else 1)
					now[c] = put(
						at.Position + along * (LONG * s[1]) + across * (WIDE * a[1]) + out * up,
						out * 0.9 + across * a[3] + along * lean,
						light(colour :: Color3, s[3] * a[4])
					)
				end
				if last then
					for c = 1, #ACROSS - 1 do
						quad(last[c], last[c + 1], now[c + 1], now[c])
					end
				end
				last = now
			end
		end
	end
	return { places = places, normals = normals, paints = paints, faces = faces, low = low, high = high },
		middle
end

return Sampler
