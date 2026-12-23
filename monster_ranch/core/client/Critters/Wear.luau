--[[
	Wear: what a pet has on: the feather scarf, hats and back pieces, the crown of a mega, the stars of her rank, and
	the soft egg she is while her body still loads. Everything is a few small parts on the anchors of any body.

		outfit = { scarf = true or a Color3, hat = "party", back = "wings" }
		Wear.HATS, Wear.BACKS      name -> pieces { shape, size, cframe, colour, material? }, see below

	Sizes of hats are in widths of her head (measured from the eyes), so one hat fits a kitten and a golem.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Spring = require(ReplicatedStorage.Packages.Spring)

local Wear = {}
Wear.__index = Wear

local v3, cf3 = Vector3.new, CFrame.new
local sin, cos, pi, max, min = math.sin, math.cos, math.pi, math.max, math.min
local TAU = 2 * pi
local WHITE = Color3.new(1, 1, 1)
local SMOOTH, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

-- shape: "ball" (any size: an egg), "block", "tube" (stands upright), "wedge"
local function piece(
	shape: string,
	size: Vector3,
	colour: Color3,
	material: Enum.Material?,
	parent: Instance?
): BasePart
	local part: any
	if shape == "wedge" then
		part = Instance.new("WedgePart")
	else
		part = Instance.new("Part")
		if shape == "tube" then
			part.Shape = Enum.PartType.Cylinder
		elseif shape == "ball" then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = part
		end
	end
	part.Name = shape
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.CastShadow = false
	part.Material = material or SMOOTH
	part.Color = colour
	part.Size = size
	part.Parent = parent
	return part
end
Wear.piece = piece

local UPRIGHT = CFrame.Angles(0, 0, pi / 2) -- a cylinder lies on its side by itself

-- { shape, size, cframe, colour, material? }; 1 = the width of her head; y = 0 on the crown, -z to the front.
Wear.HATS = {
	party = {
		{ "tube", v3(0.1, 0.5, 0.5), cf3(0, 0.02, 0), rgb(0xFFD84D) },
		{ "tube", v3(0.16, 0.42, 0.42), cf3(0, 0.14, 0), rgb(0xFF5C9E) },
		{ "tube", v3(0.16, 0.32, 0.32), cf3(0, 0.29, 0), rgb(0x5CC8FF) },
		{ "tube", v3(0.16, 0.21, 0.21), cf3(0, 0.44, 0), rgb(0xFF5C9E) },
		{ "tube", v3(0.14, 0.11, 0.11), cf3(0, 0.58, 0), rgb(0x5CC8FF) },
		{ "ball", v3(0.2, 0.2, 0.2), cf3(0, 0.7, 0), rgb(0xFFF3B0) },
	},
	cap = {
		{ "ball", v3(0.78, 0.6, 0.78), cf3(0, 0.02, 0), rgb(0xE8452C) },
		{ "ball", v3(0.62, 0.08, 0.6), cf3(0, 0.06, -0.42), rgb(0xB42C1C) },
		{ "ball", v3(0.12, 0.1, 0.12), cf3(0, 0.32, 0), rgb(0xFFE14D) },
	},
	flower = {
		{ "ball", v3(0.2, 0.16, 0.2), cf3(0.2, 0.09, -0.06), rgb(0xFFD84D) },
		{ "ball", v3(0.2, 0.09, 0.2), cf3(0.37, 0.07, -0.06), WHITE },
		{ "ball", v3(0.2, 0.09, 0.2), cf3(0.252, 0.07, 0.1), WHITE },
		{ "ball", v3(0.2, 0.09, 0.2), cf3(0.062, 0.07, 0.04), WHITE },
		{ "ball", v3(0.2, 0.09, 0.2), cf3(0.062, 0.07, -0.16), WHITE },
		{ "ball", v3(0.2, 0.09, 0.2), cf3(0.252, 0.07, -0.22), WHITE },
	},
	crown = {
		{ "tube", v3(0.16, 0.62, 0.62), cf3(0, 0.07, 0), rgb(0xFFC93C), Enum.Material.Metal },
		{ "ball", v3(0.12, 0.34, 0.12), cf3(0, 0.22, -0.26), rgb(0xFFC93C), Enum.Material.Metal },
		{ "ball", v3(0.12, 0.3, 0.12), cf3(0.25, 0.2, -0.08), rgb(0xFFC93C), Enum.Material.Metal },
		{ "ball", v3(0.12, 0.3, 0.12), cf3(-0.25, 0.2, -0.08), rgb(0xFFC93C), Enum.Material.Metal },
		{ "ball", v3(0.12, 0.3, 0.12), cf3(0.16, 0.2, 0.21), rgb(0xFFC93C), Enum.Material.Metal },
		{ "ball", v3(0.12, 0.3, 0.12), cf3(-0.16, 0.2, 0.21), rgb(0xFFC93C), Enum.Material.Metal },
		{ "ball", v3(0.13, 0.13, 0.08), cf3(0, 0.08, -0.31), rgb(0xFF4D6D), NEON },
	},
	sailor = {
		{ "tube", v3(0.14, 0.8, 0.8), cf3(0, 0.04, 0), WHITE },
		{ "ball", v3(0.62, 0.34, 0.62), cf3(0, 0.1, 0), WHITE },
		{ "tube", v3(0.05, 0.82, 0.82), cf3(0, 0.03, 0), rgb(0x3D5BFF) },
	},
	propeller = {
		{ "ball", v3(0.72, 0.5, 0.72), cf3(0, 0, 0), rgb(0x59D98C) },
		{ "tube", v3(0.2, 0.05, 0.05), cf3(0, 0.3, 0), rgb(0xFFE14D) },
		{ "ball", v3(0.72, 0.03, 0.13), cf3(0, 0.41, 0), rgb(0xFF5C9E), nil, 6 },
	},
	nightcap = {
		{ "tube", v3(0.14, 0.66, 0.66), cf3(0, 0.05, 0), WHITE },
		{ "ball", v3(0.58, 0.46, 0.58), cf3(0, 0.18, 0.03), rgb(0x7B7BFF) },
		{ "ball", v3(0.36, 0.3, 0.42), cf3(0.12, 0.32, 0.18), rgb(0x7B7BFF) },
		{ "ball", v3(0.22, 0.2, 0.32), cf3(0.24, 0.26, 0.38), rgb(0x7B7BFF) },
		{ "ball", v3(0.2, 0.2, 0.2), cf3(0.32, 0.14, 0.5), WHITE },
	},
	goggles = {
		{ "tube", v3(0.12, 0.88, 0.88), cf3(0, -0.12, 0.04), rgb(0x7A4A2E) },
		{ "ball", v3(0.32, 0.3, 0.14), cf3(0.19, -0.02, -0.4), rgb(0xFFC93C) },
		{ "ball", v3(0.32, 0.3, 0.14), cf3(-0.19, -0.02, -0.4), rgb(0xFFC93C) },
		{ "ball", v3(0.23, 0.21, 0.16), cf3(0.19, -0.02, -0.42), rgb(0x9BE8FF) },
		{ "ball", v3(0.23, 0.21, 0.16), cf3(-0.19, -0.02, -0.42), rgb(0x9BE8FF) },
	},
}

-- On the back: y = 0 on the fur, y out of it, -z to the front. The sixth number of a piece: turns a second.
Wear.BACKS = {
	wings = {
		{ "ball", v3(0.62, 0.09, 0.32), cf3(0.36, 0.2, 0) * CFrame.Angles(0, 0, 0.5), WHITE },
		{ "ball", v3(0.62, 0.09, 0.32), cf3(-0.36, 0.2, 0) * CFrame.Angles(0, 0, -0.5), WHITE },
		{ "ball", v3(0.42, 0.08, 0.26), cf3(0.3, 0.1, 0.16) * CFrame.Angles(0, 0, 0.15), rgb(0xE4F1FF) },
		{ "ball", v3(0.42, 0.08, 0.26), cf3(-0.3, 0.1, 0.16) * CFrame.Angles(0, 0, -0.15), rgb(0xE4F1FF) },
	},
	satchel = {
		{ "ball", v3(0.6, 0.4, 0.46), cf3(0, 0.16, 0.05), rgb(0xC97B4A) },
		{ "ball", v3(0.62, 0.22, 0.42), cf3(0, 0.27, 0.03), rgb(0xA85F34) },
		{ "ball", v3(0.12, 0.12, 0.08), cf3(0, 0.2, -0.18), rgb(0xFFE14D) },
		{ "tube", v3(0.62, 0.2, 0.2), cf3(0, 0.42, 0.05) * CFrame.Angles(0, 0, pi / 2), rgb(0x5CC8FF) },
	},
	balloon = {
		{ "tube", v3(0.9, 0.03, 0.03), cf3(0, 0.5, 0), WHITE },
		{ "ball", v3(0.56, 0.68, 0.56), cf3(0, 1.22, 0), rgb(0xFF5C5C) },
		{ "ball", v3(0.12, 0.2, 0.05), cf3(-0.12, 1.36, -0.24) * CFrame.Angles(0, 0, 0.4), WHITE },
	},
	shell = {
		{ "ball", v3(0.9, 0.62, 0.9), cf3(0, 0.12, 0.05), rgb(0x59C98C) },
		{ "ball", v3(0.6, 0.5, 0.6), cf3(0, 0.24, 0.05), rgb(0x86E3AE) },
		{ "tube", v3(0.1, 0.98, 0.98), cf3(0, 0.05, 0.05), rgb(0xFFF3D0) },
	},
}

-- ─── The egg of a body that is still on its way ──────────────────────────────────────

function Wear.egg(critter)
	local row = critter.row
	local folder = Instance.new("Folder")
	folder.Name = "Egg"
	folder.Parent = critter.model
	local shell = piece("ball", Vector3.one, row.colour:Lerp(WHITE, 0.25), SMOOTH, folder)
	local belly = piece("ball", Vector3.one, row.colour:Lerp(WHITE, 0.6), SMOOTH, folder)
	local left = piece("ball", Vector3.one, rgb(0x2A2036), SMOOTH, folder)
	local right = piece("ball", Vector3.one, rgb(0x2A2036), SMOOTH, folder)
	local egg = {}
	function egg:Step(at: CFrame, k: number)
		-- Follows the same pose as the body would, so she breathes, hops and looks from the first moment.
		local s = critter.body.scale
		local size = v3(0.62 * s.X, 0.9 * s.Y, 0.62 * s.X) * k
		shell.Size, belly.Size = size, size * v3(0.72, 0.6, 0.5)
		left.Size = v3(0.075, 0.13, 0.06) * k
		right.Size = left.Size
		local middle = at.Rotation
			+ v3(at.X, 0, at.Z)
			+ v3(0, critter.rig.hover * k + size.Y / 2 + critter.body.ro.Y * k, 0)
		critter:_put(shell, middle)
		critter:_put(belly, middle * cf3(0, -0.1 * k, -size.Z * 0.29))
		critter:_put(left, middle * cf3(-0.13 * k, 0.1 * k, -size.Z * 0.45))
		critter:_put(right, middle * cf3(0.13 * k, 0.1 * k, -size.Z * 0.45))
	end
	function egg:Destroy()
		folder:Destroy()
	end
	return egg
end

-- ─── On a critter ────────────────────────────────────────────────────────────────────

function Wear.new(critter)
	return setmetatable({ critter = critter, items = {}, level = "full" }, Wear)
end

-- Works out what she has on; the pieces are made when she is near (Level).
function Wear:Dress()
	local critter = self.critter
	local outfit = critter.outfit
	self.want = {
		scarf = if outfit.scarf == true then critter.row.glow else outfit.scarf,
		hat = outfit.hat and Wear.HATS[outfit.hat],
		back = outfit.back and Wear.BACKS[outfit.back],
		mega = critter.form == 4 and not critter.puppet, -- the workshop's megas bring their own signs
		rank = math.clamp(critter.rank or 0, 0, 9),
	}
end

function Wear:_clear()
	for _, item in self.items do
		item.folder:Destroy()
	end
	table.clear(self.items)
end

local BUILD = {}

function Wear:Level(level: string)
	self.level = level
	self:_clear()
	local critter = self.critter
	if level == "off" or critter.gone or critter.hidden then
		return
	end
	self.height = critter.height
	local want = self.want
	for _, name in { "scarf", "hat", "back", "mega", "rank" } do
		-- Far away only what is seen from there.
		if want[name] and want[name] ~= 0 and (level == "full" or name == "mega" or name == "scarf") then
			local folder = Instance.new("Folder")
			folder.Name = name
			folder.Parent = critter.model
			local item = BUILD[name](critter, folder, want[name], level)
			item.folder = folder
			table.insert(self.items, item)
		end
	end
end

function Wear:Step(dt: number)
	if #self.items == 0 then
		return
	end
	if math.abs(self.critter.height / self.height - 1) > 0.12 then
		self:Level(self.level)
	end
	for _, item in self.items do
		item.step(dt)
	end
end

function Wear:Destroy()
	self:_clear()
end

-- ─── Scarf ───────────────────────────────────────────────────────────────────────────

-- A thick collar of feather tufts and two ends of long feathers. Each feather follows the one before it a little
-- later, which is all that streaming in the wind is.
BUILD.scarf = function(critter, folder, colour: Color3, level: string)
	local rig, k = critter.rig, critter.body.k
	local half = rig.neckHalf
	local thick = math.clamp((half.X + half.Y) * 0.3, 0.05, 0.11)
	local rx, rz = half.X + thick * 0.18, half.Y + thick * 0.18
	-- Low at the throat: a baby has no neck, and her smile must stay free.
	local low = if rig.kind == "golem" or rig.kind == "bunny" then 0.3 else 0.75
	local tilt = CFrame.Angles(-0.22, 0, 0)
	local count = if level == "full" then 10 else 6
	local tones = { colour, colour:Lerp(WHITE, 0.38), colour:Lerp(Color3.new(), 0.14) }
	local ring = {}
	for i = 1, count do
		local a = i / count * TAU
		local long = TAU * math.sqrt((rx * rx + rz * rz) / 2) / count * 1.75
		ring[i] = {
			part = piece(
				"ball",
				v3(long, thick * (if i % 2 == 0 then 1.35 else 1.1), thick * 1.05) * k,
				tones[i % 2 + 1],
				SMOOTH,
				folder
			),
			at = cf3(cos(a) * rx, 0, sin(a) * rz)
				* CFrame.Angles(0, pi / 2 - a, 0)
				* CFrame.Angles(0, 0, 0.22),
		}
	end
	local ends = {}
	local SEGMENTS = if level == "full" then 4 else 2
	for side = 1, 2 do
		local list = {}
		for s = 1, SEGMENTS do
			local wide = thick * (1.25 - 0.13 * s)
			list[s] = {
				part = piece(
					"ball",
					v3(wide, thick * 0.42, thick * 2.5 * (1 - 0.08 * s)) * k,
					tones[(s + side) % 3 + 1],
					SMOOTH,
					folder
				),
				dir = v3(0, -1, 0),
				v = Vector3.zero,
			}
		end
		ends[side] = list
	end
	local step = thick * (if level == "full" then 1.55 else 2.4)
	-- On a long back they lie along it, on an upright one they hang down.
	local lying = rig.kind == "fox" or rig.kind == "slug" or rig.kind == "bug"
	local hang = if lying then v3(0, -0.4, 0.8) else v3(0, -0.95, 0.4)
	return {
		step = function(dt)
			local b = critter.body
			local base = critter:Local("neck")
			local mark = rig.marks.neck
			-- The collar lies across the neck: its up is the way the neck goes.
			local turn = CFrame.lookAt(Vector3.zero, -Vector3.zAxis, mark.dir)
			local collar = base * turn * cf3(0, -thick * low * b.k, 0) * tilt
			local kk = b.k
			for _, tuft in ring do
				critter:_put(tuft.part, collar * (tuft.at.Rotation + tuft.at.Position * kk))
			end
			local force = b.force + b.wind * 0.9
			local blow = force.Magnitude
			local t = b.t
			for side, list in ends do
				local s = side * 2 - 3
				-- Tied at her nape, a little to the side: from the front you see the collar, from behind the ends.
				local from = (collar * cf3(s * rx * 0.5 * kk, 0, rz * 0.9 * kk)).Position
				for i, one in list do
					local flutter = sin(t * (5 + min(4, blow * 3)) - i * 1.15 + side * 1.9)
						* (0.1 + 0.2 * min(1, blow))
					local goal = v3(s * 0.3 + flutter, hang.Y + 0.2 * i / #list, hang.Z)
						+ force * 1.5
						+ v3(0, flutter * 0.7, 0)
					local x, v = one.dir, one.v
					if dt > 0 then
						local pace = b.pace * (3.4 - 0.45 * i)
						local x1, v1 = Spring.solve(1, 0, 0, pace, 0.42, dt)
						local x2, v2 = Spring.solve(0, 1, 0, pace, 0.42, dt)
						local off = x - goal
						x, v = goal + off * x1 + v * x2, off * v1 + v * v2
						one.dir, one.v = x, v
					end
					local way = if x.Magnitude > 0.05 then x.Unit else -Vector3.yAxis
					local to = from + way * (step * kk)
					critter:_put(
						one.part,
						CFrame.lookAt((from + to) / 2, to + way, Vector3.yAxis)
							* CFrame.Angles(0, 0, s * 0.35 + flutter * 1.5)
					)
					from = to
				end
			end
		end,
	}
end

-- ─── Hats and back pieces ────────────────────────────────────────────────────────────

local function worn(critter, folder, pieces, mark: string, unit: number)
	local list = {}
	for i, row in pieces do
		local at = row[3]
		list[i] = {
			part = piece(row[1], row[2] * unit * critter.body.k, row[4], row[5], folder),
			at = (at.Rotation + at.Position * unit) * (if row[1] == "tube" then UPRIGHT else CFrame.identity),
			spin = row[6],
		}
	end
	local tilt, tiltV = Vector3.zero, Vector3.zero
	return {
		step = function(dt)
			local b = critter.body
			-- Sits loosely: it leans a moment after she did.
			if dt > 0 then
				local goal = v3(b.force.Z, 0, -b.force.X) * 0.16
				local x1, v1 = Spring.solve(1, 0, 0, 2.6 * b.pace, 0.3, dt)
				local x2, v2 = Spring.solve(0, 1, 0, 2.6 * b.pace, 0.3, dt)
				local off = tilt - goal
				tilt, tiltV = goal + off * x1 + tiltV * x2, off * v1 + tiltV * v2
			end
			local base = critter:Local(mark) * CFrame.Angles(tilt.X, 0, tilt.Z)
			if mark == "back" then
				base *= CFrame.lookAt(Vector3.zero, -Vector3.zAxis, critter.rig.marks.back.dir)
			end
			local kk = b.k
			for _, one in list do
				local at = one.at
				local cf = base * (at.Rotation + at.Position * kk)
				if one.spin then
					cf *= CFrame.Angles(0, b.t * one.spin * TAU, 0)
				end
				critter:_put(one.part, cf)
			end
		end,
	}
end

function Wear.headWidth(rig): number
	local eyes = rig.eyes
	local apart = if eyes then (eyes[1].at - eyes[2].at).Magnitude else 0.3
	return math.clamp(apart * 1.75, 0.3, 0.75)
end

BUILD.hat = function(critter, folder, pieces)
	return worn(critter, folder, pieces, "head", Wear.headWidth(critter.rig))
end
BUILD.back = function(critter, folder, pieces)
	return worn(critter, folder, pieces, "back", math.clamp(critter.rig.size.X * 0.7, 0.3, 0.8))
end

-- ─── Mega ────────────────────────────────────────────────────────────────────────────

-- A crown of light above the head, a halo behind it, and shards of the same light that float around her.
BUILD.mega = function(critter, folder, _, level: string)
	local rig, h = critter.rig, critter.height
	local glow = critter.row.glow
	local wide = math.min(0.42, Wear.headWidth(rig))
	local bright = glow:Lerp(WHITE, 0.2)
	local spikes = {}
	local count = if level == "full" then 9 else 5
	for i = 1, count do
		local long = if i % 2 == 1 then 0.24 else 0.15
		spikes[i] = {
			part = piece(
				"ball",
				v3(0.045, long, 0.045) * h,
				if i % 2 == 1 then bright else glow,
				NEON,
				folder
			),
			long = long,
		}
	end
	local shards = {}
	local reach = max(rig.size.X, rig.size.Z * 0.75) * 0.62 + 0.1
	-- In a picture they would only make her small.
	for i = 1, if critter.portrait then 0 elseif level == "full" then 6 else 3 do
		local size = 0.035 + 0.012 * (i % 3)
		shards[i] =
			piece("ball", v3(size, size * 4.2, size) * h, if i % 2 == 1 then glow else bright, NEON, folder)
	end
	local light = Instance.new("PointLight")
	light.Color = glow
	light.Brightness = 1.6
	light.Range = math.clamp(h * 2, 8, 60)
	light.Parent = spikes[1].part
	local dust = Instance.new("ParticleEmitter")
	dust.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	dust.Rate = 10 * critter.world:Thin()
	dust.Lifetime = NumberRange.new(1.4, 2.4)
	dust.Speed = NumberRange.new(0.05 * h, 0.2 * h)
	dust.Acceleration = v3(0, 0.12 * h, 0)
	dust.Shape = Enum.ParticleEmitterShape.Sphere
	dust.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, 0.07 * h),
		NumberSequenceKeypoint.new(1, 0),
	})
	dust.Color = ColorSequence.new(WHITE, glow)
	dust.LightEmission = 1
	dust.LightInfluence = 0
	local cloud = piece("block", rig.size * critter.body.k, glow, SMOOTH, folder)
	cloud.Transparency = 1
	dust.Parent = cloud
	return {
		step = function()
			local b = critter.body
			local t = b.t
			local crown = critter:Local("head")
			local r = wide * 0.55 * h
			local base = crown
				* cf3(0, (0.1 + 0.018 * sin(t * 1.6)) * h, 0.02 * h)
				* CFrame.Angles(0.12, t * 0.35, 0)
			for i, spike in spikes do
				local a = i / count * TAU
				local lift = spike.long * 0.4 + 0.02 * sin(t * 2.4 + i * 1.3)
				critter:_put(
					spike.part,
					base * CFrame.Angles(0, a, 0) * cf3(0, lift * h, -r) * CFrame.Angles(-0.28, 0, 0)
				)
			end
			local middle = cf3(b.ro * b.k)
			for i, shard in shards do
				local a = t * 0.32 + i / #shards * TAU
				local at = cf3(
					cos(a) * reach * h,
					(0.42 + 0.3 * sin(i * 2.4) + 0.05 * sin(t * 1.3 + i)) * h,
					sin(a) * reach * h
				)
				critter:_put(
					shard,
					middle * at * CFrame.Angles(0.25 * sin(t + i), 0, 0.25 * cos(t * 0.8 + i))
				)
			end
			critter:_put(cloud, middle * cf3(rig.centre * b.k))
		end,
	}
end

-- ─── Rank ────────────────────────────────────────────────────────────────────────────

-- Nine stars that make a crown when all are there; with fewer, the first ones, moved to the middle.
local SKY = {
	{ -1, 0.1 },
	{ -0.72, 0.62 },
	{ -0.42, 0.2 },
	{ -0.2, 0.86 },
	{ 0, 0.34 },
	{ 0.2, 0.86 },
	{ 0.42, 0.2 },
	{ 0.72, 0.62 },
	{ 1, 0.1 },
}
local ORDER = { 5, 4, 6, 3, 7, 2, 8, 1, 9 } -- grows from the middle to both sides

BUILD.rank = function(critter, folder, rank: number)
	local h = critter.height
	local colour = critter.row.glow:Lerp(WHITE, 0.55)
	local on = {}
	for i = 1, rank do
		on[ORDER[i]] = true
	end
	local stars, lines = {}, {}
	local before
	for i, at in SKY do
		if on[i] then
			local size = (if at[2] > 0.5 then 0.1 else 0.075) * h
			local star = {
				at = v3(at[1] * 0.62, at[2] * 0.34, 0),
				-- Four rays and a heart: reads as a star from any distance.
				up = piece("ball", v3(size * 0.3, size * 1.9, size * 0.3), colour, NEON, folder),
				across = piece("ball", v3(size * 1.9, size * 0.3, size * 0.3), colour, NEON, folder),
				heart = piece("ball", v3(size * 0.72, size * 0.72, size * 0.5), WHITE, NEON, folder),
				i = i,
			}
			table.insert(stars, star)
			if before then
				local line = piece("block", Vector3.one * 0.05, colour, NEON, folder)
				line.Transparency = 0.45
				table.insert(lines, { part = line, a = before, b = star })
			end
			before = star
		end
	end
	return {
		step = function()
			local b = critter.body
			local t = b.t
			local top = critter:Local("head").Position
			-- Faces the player, over and a little behind the head.
			local picture = critter.portrait
			local eye = critter.place:PointToObjectSpace(
				if picture then picture.camera.CFrame.Position else critter.world.eye
			)
			local flat = v3(eye.X - top.X, 0, eye.Z - top.Z)
			local look = if flat.Magnitude > 0.1 then flat.Unit else -Vector3.zAxis
			local lift = if critter.form == 4 then 0.52 else if critter.outfit.hat then 0.4 else 0.2
			local base =
				CFrame.lookAt(top + v3(0, lift * h, 0) - look * (0.18 * h), top + v3(0, lift * h, 0) + look)
			for _, star in stars do
				local bob = 0.012 * sin(t * 1.4 + star.i * 1.1)
				star.now = (base * cf3((star.at + v3(0, bob, 0)) * h)).Position
				local cf = base.Rotation * CFrame.Angles(0, 0, 0.2 * sin(t * 0.8 + star.i)) + star.now
				critter:_put(star.up, cf)
				critter:_put(star.across, cf)
				critter:_put(star.heart, cf)
			end
			for _, line in lines do
				local a, c = line.a.now, line.b.now
				local long = (c - a).Magnitude
				line.part.Size = v3(0.012 * h, 0.012 * h, max(0.05, long - 0.13 * h))
				critter:_put(line.part, CFrame.lookAt((a + c) / 2, c))
			end
		end,
	}
end

return Wear
