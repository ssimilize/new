--!native
-- A laurel wreath of gold: two twigs that run from behind her ears to her brow and stay open there, their leaves in pairs.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Ride = require(Build.Ride)
local Small = require(Build.Small)
local Tube = require(Build.Tube)

-- { degrees around, degrees up }: from behind to the brow, for her right side.
local WAY = { { 122, 21 }, { 105, 31 }, { 85, 38 }, { 63, 44 }, { 42, 50 }, { 31, 52 } }
local FAR = 1.72 -- hair that stands out more than this makes room

-- The twigs open and close a little, as if they breathed; the awakening makes them spread like wings.
local function twig(side: number): (any, any) -> CFrame
	return function(s, own)
		local fast = math.clamp((s.speed - 14) / 20, 0, 1)
		local out = 1.4 * math.sin(s.time * 1.1) + 13 * s.lift + fast * 2.2 * math.sin(s.time * 23 + side)
		out += Act.spring(own, side, math.clamp(math.abs(s.jolt.Y) * 0.02, 0, 7), 15, 0.18, s.dt)
		return CFrame.Angles(0, 0, math.rad(-side * out))
	end
end
local ACTS = {
	{ "right", V(0.9, 0.2, 0.7), twig(1) },
	{ "left", V(-0.9, 0.2, 0.7), twig(-1) },
}

return {
	id = "laurelcrown",
	slot = "hat",
	name = "Golden Laurel",
	set = "laurel",
	tier = 3,
	channels = { "metal" },
	live = require(Live.Dust)({
		spot = "laurel",
		sprite = "petal",
		colour = { 0xFFF3B0, 0xF2B233 },
		rate = 0.35,
		fast = 5,
		size = 0.34,
		gravity = 1.6,
		turn = 140,
		life = { 1.4, 2.4 },
		felt = { "proud", "cheer", "star" },
	}),
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		local c, head = w.colours, w.M.head
		local mix = w.Colour.mix
		local function way(turn: number, up: number): Vector3
			local a, e = math.rad(turn), math.rad(up)
			return V(math.sin(a) * math.cos(e), math.sin(e), -math.cos(a) * math.cos(e))
		end
		local path = {}
		for i, one in WAY do
			path[i] = way(one[1], one[2]) * FAR
		end
		local curve = w.Lock.along(w.Lock.soft(path, 8), 21)
		Press(w, function(a, b, z)
			-- The hair makes a little room where the twig lies.
			local near = 9
			for i = 1, 21, 4 do
				local p = curve[i]
				near = math.min(near, (V(math.abs(a), b, z) - p).Magnitude)
			end
			return if near > 0.62
				then -1
				else math.sqrt(a * a + b * b + z * z) - FAR + 0.05 - 0.14 * (near / 0.62) ^ 2
		end, true)
		local gold, shade, light = c.metal, mix(c.metal, 0xB8640C, 0.5), mix(c.metal, 0xFFF0A0, 0.6)
		local outline = if w.far
			then { { 0, -0.28 }, { 0.12, 0 }, { 0, 0.3 }, { -0.12, 0 } }
			else Small.smooth({
				{ 0, -0.28, true },
				{ 0.1, -0.15 },
				{ 0.15, 0.03 },
				{ 0.08, 0.2 },
				{ 0, 0.34, true },
				{ -0.08, 0.2 },
				{ -0.15, 0.03 },
				{ -0.1, -0.15 },
			}, 1)
		local leaf = Small.plate(w, outline, {
			rings = 2,
			middle = { 0, 0 },
			colour = gold,
			front = function(s)
				return -0.075 * (1 - s) - 0.01
			end,
			back = function(s)
				return 0.05 * (1 - s) + 0.01
			end,
		})
		w.Cut.split(leaf, function(x, y)
			return -x - 0.006 + 0 * y
		end, shade)
		w.Cut.split(leaf, function(x, y)
			return 0.02 - math.abs(x - 0.06) - math.max(math.abs(y) - 0.13, 0) * 0.3
		end, light)
		Ride(w, function(top)
			for s = -1, 1, 2 do
				local function flip(p: Vector3): Vector3
					return V(p.X * s, p.Y, p.Z)
				end
				-- The twig follows the hair, but not into every hollow.
				local high, line = {}, {}
				for i = 1, 21, 2 do
					table.insert(high, top(flip(curve[i]), 1.12, FAR))
				end
				for i, r in high do
					local a, b = high[math.max(i - 1, 1)], high[math.min(i + 1, #high)]
					line[i] = flip(curve[i * 2 - 1]).Unit
						* (math.max(r, (a + b + r) / 3, (a + b) / 2 - 0.04) + 0.03)
				end
				local own = {}
				for i, p in line do
					own[i] = head + p
				end
				w:Put((Tube.make(w, {
					path = own,
					wide = { 0.05, 0.045, 0.03 },
					sides = 5,
					rings = 12,
					colour = shade,
				})), {
					name = "twig",
					bind = if s > 0 then act.right else act.left,
					home = "neck",
					finish = "matt",
					tones = false,
					line = 0.02,
					far = false,
				})
				local along = w.Lock.along(line, 21)
				local bone = if s > 0 then act.right else act.left
				for _, k in { 5, 12, 20 } do
					w:Spot("laurel", "neck", head + along[k])
				end
				local function put(k: number, tilt: number, size: number, more: number)
					-- Its tip along the twig, turned by `tilt` to one side; its face outwards, root and tip on the hair.
					local p = along[k]
					local out = p.Unit
					local ahead = along[math.min(k + 1, 21)] - along[math.max(k - 1, 1)]
					ahead = (ahead - out * ahead:Dot(out)).Unit
					local side = ahead:Cross(-out).Unit
					local a = math.rad(tilt)
					local up = ahead * math.cos(a) - side * math.sin(a)
					local tip = (p + up * 0.56 * size).Unit
					local middle = (p + up * 0.28 * size).Unit
					local end_ = tip
						* (math.max(top(tip, 1.12, FAR), top(middle, 1.12, FAR) - 0.05) + 0.05 + more)
					local root = p + out * more
					up = (end_ - root).Unit
					out = (out - up * out:Dot(up)).Unit
					local frame = CFrame.fromMatrix(root, up:Cross(-out).Unit, up, -out)
						* CFrame.new(0, 0.27 * size, 0)
					local place = Small.at(w, V(0, 0, 0), frame)
					place.name, place.finish, place.tones, place.line, place.far =
						"leaf", "matt", false, 0.024, true
					place.bind = bone
					w:Put(w.Shape.new():Place(leaf, size, w.Shape.components(CFrame.identity)), place)
				end
				local many = if w.far then 4 else 7
				for i = 0, many - 1 do
					local k = 1 + math.floor(i * 17 / (many - 1) + 0.5)
					local size = (if w.far then 1.4 elseif i == 0 then 1.34 else 1.12) - 0.03 * i
					put(k, 42 + 4 * math.sin(i * 2), size, 0.02)
					put(k, -42 + 4 * math.cos(i * 3), size, 0.05)
				end
				put(21, 0, 0.95, 0.06)
			end
		end)
	end,
}
