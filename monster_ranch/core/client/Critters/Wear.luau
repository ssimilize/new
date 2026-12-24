--[[
	Wear: what a pet has on: the feather scarf, hats and back pieces, the crown of a mega, the stars of her rank, and
	the curled-up ball she is while her body still loads. Everything is a few small parts on the anchors of any body.

		outfit = { scarf = true or a Color3, hat = "party", back = "wings" }
		Wear.HATS, Wear.BACKS      name -> pieces { shape, size, cframe, colour, material? }, see below

	A coat brings a companion (COATS, by the `look` of content/Coats.luau): something alive beside the colours, the light and
	the dust of Looks.luau. It says from across the ranch which coat that is, and close up it is a small joke.

	Sizes of hats are in widths of her head (measured from the eyes), so one hat fits a kitten and a golem.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Glow = require(ReplicatedStorage.Packages.Craft.Glow)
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

-- What shines looks paler than it is: the same colour, fuller and a little darker. (That it does not burn out: piece.)
local function rich(colour: Color3, value: number?): Color3
	local h, s = colour:ToHSV()
	return Color3.fromHSV(h, min(1, s * 1.5 + 0.12), value or 0.86)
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
	part.Color = if material == NEON then Glow.colour(colour, true) else colour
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
	-- The knitted cap its egg wore (nests): three fat rows, a rolled hem and a bobble, a little too large for whoever hatched.
	eggcap = {
		{ "ball", v3(0.84, 0.24, 0.84), cf3(0, 0.02, 0), rgb(0xFFF4DC) },
		{ "ball", v3(0.77, 0.27, 0.77), cf3(0, 0.12, 0), rgb(0xFF8FA3) },
		{ "ball", v3(0.67, 0.27, 0.67), cf3(0.01, 0.22, 0.01), rgb(0xFFC2B4) },
		{ "ball", v3(0.52, 0.25, 0.52), cf3(0.02, 0.32, 0.03), rgb(0xFF8FA3) },
		{ "ball", v3(0.33, 0.2, 0.33), cf3(0.04, 0.4, 0.05), rgb(0xFFC2B4) },
		{ "ball", v3(0.25, 0.25, 0.25), cf3(0.06, 0.54, 0.07), WHITE },
		{ "ball", v3(0.16, 0.16, 0.16), cf3(0.14, 0.5, 0.0), rgb(0xFFF4DC) },
		{ "ball", v3(0.16, 0.16, 0.16), cf3(-0.02, 0.5, 0.13), rgb(0xFFF4DC) },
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

-- ─── While her body is still on its way ──────────────────────────────────────────────

-- She sleeps curled up into a ball of her family's colour: ears, closed eyes, the tail round her, breathing slowly. When the
-- body is there she uncurls with a small pop (Critter:_fetch). Eight cheap parts, for any family and any size.
function Wear.egg(critter)
	local row = critter.row
	local folder = Instance.new("Folder")
	folder.Name = "Egg"
	folder.Parent = critter.model
	local coat, pale, dark = row.colour, row.colour:Lerp(WHITE, 0.55), rgb(0x2A2036)
	local shell = piece("ball", Vector3.one, coat, SMOOTH, folder)
	local face = piece("ball", Vector3.one, coat:Lerp(WHITE, 0.12), SMOOTH, folder)
	local cheek = piece("ball", Vector3.one, pale, SMOOTH, folder)
	local tail = piece("ball", Vector3.one, coat:Lerp(WHITE, 0.3), SMOOTH, folder)
	local ears, eyes = {}, {}
	for i = 1, 2 do
		ears[i] = piece("ball", Vector3.one, coat, SMOOTH, folder)
		eyes[i] = piece("ball", Vector3.one, dark, SMOOTH, folder)
	end
	local seed = (critter.id or 0) % 7
	local egg = {}
	function egg:Step(at: CFrame, k: number)
		-- Hops and is squashed as the body would be; only the breath is her own, slow and never two alike.
		local s = critter.body.scale
		local breath = math.sin(critter.world.now * 1.7 + seed)
		local size = v3(0.86 * s.X, (0.62 + 0.022 * breath) * s.Y, 0.8 * s.Z) * k
		shell.Size = size
		face.Size = v3(0.5, 0.4, 0.42) * k
		cheek.Size = v3(0.24, 0.15, 0.16) * k
		tail.Size = v3(0.52, 0.17, 0.2) * k
		local middle = at.Rotation
			+ v3(at.X, 0, at.Z)
			+ v3(0, critter.rig.hover * k + size.Y / 2 + critter.body.ro.Y * k, 0)
		critter:_put(shell, middle)
		-- The head lies on the paws, a little to one side.
		local head = middle
			* cf3(-0.12 * k, -size.Y / 2 + 0.21 * k, -size.Z * 0.42)
			* CFrame.Angles(0, 0.18, 0.06)
		critter:_put(face, head)
		critter:_put(cheek, head * cf3(0, -0.07 * k, -0.15 * k))
		critter:_put(
			tail,
			middle * cf3(0.2 * k, -size.Y / 2 + 0.09 * k, -size.Z * 0.46) * CFrame.Angles(0, -0.35, 0)
		)
		for i = 1, 2 do
			local side = i * 2 - 3
			ears[i].Size = v3(0.13, 0.24, 0.07) * k
			eyes[i].Size = v3(0.1, 0.02, 0.03) * k
			critter:_put(
				ears[i],
				head
					* cf3(side * 0.15 * k, 0.19 * k, 0.02 * k)
					* CFrame.Angles(0.15, 0, -side * (0.35 + 0.03 * breath))
			)
			critter:_put(
				eyes[i],
				head
					* cf3(side * 0.115 * k, 0.03 * k, -0.186 * k)
					* CFrame.Angles(0, -side * 0.45, -side * 0.2)
			)
		end
	end
	function egg:Destroy()
		folder:Destroy()
	end
	return egg
end

-- ─── On a critter ────────────────────────────────────────────────────────────────────

function Wear.new(critter)
	return setmetatable({ critter = critter, coat = critter.coat, items = {}, level = "full" }, Wear)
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
	self.coat = critter.coat
	local companion = self.coat and critter.glow > 1 and Wear.COATS[self.coat.look]
	if companion then
		local folder = Instance.new("Folder")
		folder.Name = "companion"
		folder.Parent = critter.model
		local item = companion(critter, folder, self.coat, level == "full")
		item.folder = folder
		table.insert(self.items, item)
	end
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
	if self.critter.coat ~= self.coat then
		self:Level(self.level)
	end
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
	glow = rich(glow)
	local bright = glow:Lerp(WHITE, 0.12)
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
	for i = 1, if critter.portrait or critter.coat then 0 elseif level == "full" then 6 else 3 do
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

-- ─── The companions of the coats ─────────────────────────────────────────────────────

-- Every builder: (critter, folder, coat, full) -> { step(dt) }. Sizes are in her heights, places from where she stands.
Wear.COATS = {}
local COATS = Wear.COATS

local function wave(t: number, i: number?): number
	return sin(t + (i or 0) * 1.7)
end

-- Turned to whoever looks, upright: for things that have a front.
local function facing(critter, at: Vector3): CFrame
	local picture = critter.portrait
	local eye = critter.place:PointToObjectSpace(
		if picture then picture.camera.CFrame.Position else critter.world.eye
	)
	local flat = v3(eye.X - at.X, 0, eye.Z - at.Z)
	return CFrame.lookAt(at, at + (if flat.Magnitude > 0.1 then flat.Unit else -Vector3.zAxis))
end

-- Something that hangs in the air near her and comes a little late.
local function follower(speed: number)
	local at = nil
	return function(goal: Vector3, dt: number): Vector3
		at = if at then at + (goal - at) * (1 - math.exp(-dt * speed)) else goal
		return at
	end
end

local function cloud(folder, h: number, size: number, colour: Color3, material: Enum.Material?)
	local puffs = {}
	for i, row in
		{
			{ 0, 0, 0.52 },
			{ -0.36, -0.06, 0.38 },
			{ 0.37, -0.05, 0.4 },
			{ 0.12, 0.17, 0.4 },
			{ -0.16, 0.14, 0.36 },
		}
	do
		puffs[i] = {
			part = piece(
				"ball",
				v3(row[3], row[3] * 0.82, row[3] * 0.8) * size * h,
				colour,
				material,
				folder
			),
			at = v3(row[1], row[2], 0) * size * h,
		}
	end
	return puffs
end

-- Thunder: a small cloud in a bad mood follows her and lets her have it now and then.
COATS.sparks = function(critter, folder, coat, full: boolean)
	local h = critter.height
	local grey = rgb(0x6E78A8)
	local puffs = cloud(folder, h, 0.62, grey)
	local eyes = {}
	for i = 1, if full then 2 else 0 do
		eyes[i] = piece("ball", v3(0.05, 0.075, 0.03) * h, rgb(0x241F3D), SMOOTH, folder)
		eyes[i + 2] = piece("block", v3(0.1, 0.024, 0.03) * h, rgb(0x241F3D), SMOOTH, folder)
	end
	local bolt = {}
	for i = 1, 3 do
		bolt[i] = piece("block", Vector3.one * 0.05, rich(coat.colour, 1), NEON, folder)
	end
	local follow = follower(4)
	local rng = critter.world.rng
	local wait, zap, turn = 0.6 + rng:Next() * 1.5, 0, 1
	return {
		step = function(dt)
			local t = critter.body.t
			local head = critter:Local("head").Position
			local at = follow(head + v3(0, 0.44 * h, 0), dt) + v3(0, 0.03 * h * wave(t * 1.6), 0)
			wait -= dt
			if wait <= 0 then
				wait, zap, turn = 1.2 + rng:Next() * 2.6, 0.22, -turn
				if full and not critter.portrait then
					critter:Squash(0.1)
				end
			end
			zap -= dt
			local rage = if zap > 0 then 1 else math.max(0, 1 - wait / 0.45) * 0.4
			local base = facing(critter, at + v3(0.035 * h * rage * sin(t * 70), 0, 0))
			for i, puff in puffs do
				local swell = 1 + 0.05 * wave(t * 2.3, i) + 0.12 * rage
				critter:_put(puff.part, base * cf3(puff.at * swell))
				local colour = if zap > 0.08 then WHITE else grey
				if puff.colour ~= colour then
					puff.colour = colour
					puff.part.Color = colour
				end
			end
			for i = 1, #eyes / 2 do
				local s = i * 2 - 3
				critter:_put(eyes[i], base * cf3(s * 0.085 * h, 0, -0.215 * h))
				critter:_put(
					eyes[i + 2],
					base * cf3(s * 0.085 * h, 0.062 * h, -0.225 * h) * CFrame.Angles(0, 0, -s * 0.45)
				)
			end
			local from = at - v3(0, 0.18 * h, 0)
			local to = head - v3(0, 0.02 * h, 0)
			for i, part in bolt do
				if zap > 0 and (zap > 0.13 or zap < 0.07) then
					local side = (if i % 2 == 0 then 1 else -1) * turn * 0.07 * h
					local a = from:Lerp(to, (i - 1) / 3) + v3(if i == 1 then 0 else -side, 0, 0)
					local b = from:Lerp(to, i / 3) + v3(if i == 3 then 0 else side, 0, 0)
					part.Size = v3(0.045 * h, 0.045 * h, (b - a).Magnitude * 1.1)
					critter:_put(part, CFrame.lookAt((a + b) / 2, b, Vector3.xAxis))
				else
					critter:_put(part, cf3(at))
					part.Size = Vector3.one * 0.05
				end
			end
		end,
	}
end

-- Frost: somebody has built a snowman on her head. He holds on.
COATS.snow = function(critter, folder, _, full: boolean)
	local h = critter.height
	local snow, coal = rgb(0xF6FBFF), rgb(0x2B2440)
	local list = {
		{ piece("ball", v3(0.25, 0.22, 0.25) * h, snow, SMOOTH, folder), cf3(0, 0.08, 0), 0 },
		{ piece("ball", v3(0.18, 0.17, 0.18) * h, snow, SMOOTH, folder), cf3(0, 0.24, 0), 0.6 },
		{ piece("ball", v3(0.135, 0.13, 0.135) * h, snow, SMOOTH, folder), cf3(0, 0.37, 0), 1 },
		{ piece("tube", v3(0.02, 0.17, 0.17) * h, coal, SMOOTH, folder), cf3(0, 0.43, 0) * UPRIGHT, 1.1 },
		{ piece("tube", v3(0.09, 0.105, 0.105) * h, coal, SMOOTH, folder), cf3(0, 0.48, 0) * UPRIGHT, 1.25 },
		{ piece("ball", v3(0.028, 0.028, 0.11) * h, rgb(0xFF8A2E), SMOOTH, folder), cf3(0, 0.365, -0.1), 1 },
	}
	if full then
		for _, s in { -1, 1 } do
			table.insert(list, {
				piece("ball", Vector3.one * 0.022 * h, coal, SMOOTH, folder),
				cf3(s * 0.03, 0.395, -0.06),
				1,
			})
			table.insert(list, {
				piece("block", v3(0.17, 0.014, 0.014) * h, rgb(0x7A5236), SMOOTH, folder),
				cf3(s * 0.15, 0.28, 0) * CFrame.Angles(0, 0, s * 0.5),
				0.7,
				s,
			})
		end
	end
	local lean, leanV = Vector3.zero, Vector3.zero
	return {
		step = function(dt)
			local b = critter.body
			if dt > 0 then
				local goal = v3(b.force.Z, 0, -b.force.X) * 0.4 + v3(0, 0, 0.09 * sin(b.t * 2.1))
				local x1, v1 = Spring.solve(1, 0, 0, 2 * b.pace, 0.22, dt)
				local x2, v2 = Spring.solve(0, 1, 0, 2 * b.pace, 0.22, dt)
				local off = lean - goal
				lean, leanV = goal + off * x1 + leanV * x2, off * v1 + leanV * v2
			end
			local base = facing(critter, critter:Local("head").Position - v3(0, 0.03 * h, 0))
			for _, one in list do
				local at = one[2]
				local tilt = CFrame.Angles(lean.X * one[3], 0, lean.Z * one[3])
				-- Bent like a reed: the higher, the more; his arms wave when she is quick.
				local cf = base * tilt * (at.Rotation + at.Position * h)
				if one[4] then
					cf *= CFrame.Angles(0, 0, one[4] * (0.3 * sin(b.t * 5) + 0.6 * min(1, b.force.Magnitude)))
				end
				critter:_put(one[1], cf)
			end
		end,
	}
end

-- Rainbow: a cloud at each end of her bow (the bow is in Looks); they hop in turn.
COATS.hue = function(critter, folder)
	local h = critter.height
	local wide = critter.rig.size.X * critter.body.k
	local deep = critter.rig.size.Z * critter.body.k * 0.2
	local r = h * 0.67 + wide * 0.14
	local ends = {
		{ side = -1, puffs = cloud(folder, h, 0.46, WHITE) },
		{ side = 1, puffs = cloud(folder, h, 0.46, WHITE) },
	}
	return {
		step = function()
			local t = critter.body.t
			for _, one in ends do
				local hop = math.abs(sin(t * 2 + one.side * 0.8))
				local base = facing(critter, v3(one.side * r, h * (0.09 + 0.05 * hop), deep))
				for i, puff in one.puffs do
					critter:_put(puff.part, base * cf3(puff.at * (1 + 0.04 * wave(t * 2, i))))
				end
			end
		end,
	}
end

-- Golden: the sun of a winner's card, a soft disc with slow rays. Only when there is a reason: she shows off, wakes up or wins.
local SHOWS =
	{ proud = true, cheer = true, dance = true, own = true, trick = true, yawn = true, stretch = true }
local SUN = 0.72 -- how clear it is where it is strongest: she is what shines, not it

COATS.metal = function(critter, folder, coat)
	local h = critter.height
	local wide = max(critter.rig.size.X * critter.body.k, h) * 1.15
	local behind = critter.rig.size.Z * critter.body.k * 0.45
	local part = nil
	local lights = {}
	-- Made when it is needed for the first time.
	local function make()
		part = Instance.new("Part")
		part.Name = "sun"
		part.Anchored, part.Transparency, part.Size = true, 1, Vector3.one * 0.05
		part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
		part.Parent = folder
		local stage = critter.world:Stage()
		for i, row in { { "glow", 1.35, coat.glow, 0 }, { "rays", 1.9, coat.colour, 9 } } do
			local one = Instance.new("ParticleEmitter")
			one.Enabled = false
			one.Rate, one.Lifetime, one.Speed = 0.9, NumberRange.new(2.4), NumberRange.new(0)
			one.Size = NumberSequence.new(row[2] * wide)
			one.Color = ColorSequence.new(row[3])
			one.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.35, SUN),
				NumberSequenceKeypoint.new(0.65, SUN),
				NumberSequenceKeypoint.new(1, 1),
			})
			one.RotSpeed = NumberRange.new(row[4])
			one.LightEmission, one.LightInfluence, one.LockedToPart = 0.6, 0, true
			one.ZOffset = -behind
			one.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			if stage and stage.Fx then
				stage.Fx:Sprite(one, row[1])
			end
			one.Parent = part
			lights[i] = one
		end
	end
	local on = false
	return {
		step = function()
			local doing = critter:Doing()
			local shows = doing ~= nil and SHOWS[doing] == true
			if shows and not part then
				make()
			end
			if not part then
				return
			end
			if shows ~= on then
				on = shows
				for _, one in lights do
					one.Enabled = on
					if on then
						one:Emit(1) -- at once, not when its turn comes
					end
				end
			end
			local b = critter.body
			critter:_put(part, cf3(b.ro.X * b.k, h * 0.56 + b.ro.Y * b.k, 0))
		end,
	}
end

-- Shadow: her shadow has eyes of its own, and it does not always look where she looks.
COATS.smoke = function(critter, folder, _, full: boolean)
	local h = critter.height
	local dark = rgb(0x1B1230)
	local body = piece("ball", v3(0.95, 1.15, 0.5) * h, dark, SMOOTH, folder)
	body.Transparency = 0.35
	local ears = {}
	for i = 1, 2 do
		ears[i] = piece("ball", v3(0.16, 0.5, 0.12) * h, dark, SMOOTH, folder)
		ears[i].Transparency = 0.35
	end
	local eyes = {}
	for i = 1, 2 do
		eyes[i] = piece("ball", v3(0.12, 0.15, 0.04) * h, rgb(0x8A3DFF), NEON, folder)
	end
	local grin = {}
	for i = 1, if full then 5 else 0 do
		grin[i] = piece("ball", v3(0.05, 0.05, 0.03) * h, rgb(0x8A3DFF), NEON, folder)
	end
	local follow = follower(3.2)
	return {
		step = function(dt)
			local b = critter.body
			local t = b.t
			local at = follow(b.ro * b.k + v3(0, h * 0.78, 0), dt) -- late, as if it had to think about it
			local base = facing(critter, at) * cf3(0.05 * h * sin(t * 0.9), 0.04 * h * sin(t * 1.3), h * 0.5)
			critter:_put(body, base * CFrame.Angles(0, 0, 0.05 * sin(t * 1.1)))
			for i, ear in ears do
				local s = i * 2 - 3
				critter:_put(
					ear,
					base
						* cf3(s * 0.25 * h, 0.6 * h, 0)
						* CFrame.Angles(0, 0, -s * 0.3 + 0.1 * sin(t * 1.7 + i))
				)
			end
			local blink = (t * 0.31) % 1 > 0.96
			local wander = 0.06 * h * math.clamp(sin(t * 0.7) * 3, -1, 1)
			for i, eye in eyes do
				local s = i * 2 - 3
				critter:_put(
					eye,
					base
						* cf3(s * 0.17 * h + wander, 0.33 * h, -0.24 * h)
						* CFrame.Angles(if blink then pi / 2 else 0, 0, s * 0.3)
				)
			end
			for i, tooth in grin do
				local x = (i - 3) / 2
				critter:_put(tooth, base * cf3(x * 0.16 * h + wander, (0.13 + 0.05 * x * x) * h, -0.26 * h))
			end
		end,
	}
end

-- Candy: a lolly sticks in her fur, and the icing on her head never quite stays.
COATS.sugar = function(critter, folder, coat, full: boolean)
	local h = critter.height
	local stick = piece("tube", v3(0.42, 0.03, 0.03) * h, WHITE, SMOOTH, folder)
	local disc = {}
	local tones = { rgb(0xFF5C9E), WHITE, rgb(0x59E0C0), WHITE, rgb(0xFF5C9E) }
	for i = 1, if full then 5 else 3 do
		local size = 0.44 - (i - 1) * 0.085
		disc[i] = piece("tube", v3(0.05 + i * 0.008, size, size) * h, tones[i], SMOOTH, folder)
	end
	local drops = {}
	for i = 1, if full then 4 else 2 do
		drops[i] = piece(
			"ball",
			v3(0.08, 0.1, 0.08) * h,
			if i % 2 == 0 then coat.glow else rgb(0xFF7FBE),
			SMOOTH,
			folder
		)
	end
	local wide = Wear.headWidth(critter.rig) * h
	return {
		step = function()
			local b = critter.body
			local t = b.t
			local back = critter:Local("back")
			local lean =
				CFrame.Angles(0.25 - b.force.Z * 0.15, 0, 0.32 + 0.1 * sin(t * 2.4) + b.force.X * 0.2)
			local base = cf3(back.Position) * lean
			critter:_put(stick, base * cf3(0, 0.17 * h, 0) * UPRIGHT)
			local top = base * cf3(0, 0.52 * h, 0)
			local front = facing(critter, top.Position) * CFrame.Angles(0, pi / 2, 0)
			for i, ring in disc do
				-- Off the middle, more and more: turning, it winds itself up like a real one.
				local a = t * 2.2 + i
				local off = (i - 1) * 0.012 * h
				critter:_put(ring, front * cf3(0, cos(a) * off, sin(a) * off))
			end
			local head = critter:Local("head").Position
			for i, drop in drops do
				local u = (t * 0.32 + i / #drops) % 1
				local a = i * 2.1 + 0.5
				local fall = max(0, u - 0.55) / 0.45
				local swell = min(1, u / 0.35) * (1 - max(0, fall - 0.8) * 5)
				drop.Size = v3(0.085, 0.09 + 0.09 * min(1, fall * 4), 0.085) * h * max(0.05, swell)
				critter:_put(
					drop,
					cf3(
						head
							+ v3(
								cos(a) * wide * 0.42,
								-0.04 * h - fall * fall * 0.75 * h,
								sin(a) * wide * 0.42
							)
					)
				)
			end
		end,
	}
end

-- Comet: a small one has fallen in love with her and goes round and round.
COATS.trail = function(critter, folder, coat, full: boolean)
	local h = critter.height
	local count = if full then 9 else 6
	local tail = {}
	for i = 1, count do
		local u = (i - 1) / count
		local size = if i == 1 then 0.17 else 0.13 * (1 - u) + 0.02
		tail[i] = piece(
			"ball",
			Vector3.one * size * h,
			if i == 1 then rgb(0xFFC24A) else rich(coat.glow:Lerp(coat.colour, min(1, u * 1.2)), 0.95),
			NEON,
			folder
		)
	end
	local reach = max(critter.rig.size.X, critter.rig.size.Z * 0.85, 0.7) * critter.body.k * 0.62 + 0.16 * h
	return {
		step = function()
			local b = critter.body
			local t = b.t
			local middle = cf3(b.ro * b.k + v3(0, h * 0.55, 0))
				* CFrame.Angles(-0.5 + 0.1 * sin(t * 0.4), 0, 0.16)
			for i, part in tail do
				local a = t * 2.6 - (i - 1) * 0.13
				critter:_put(part, middle * cf3(cos(a) * reach, 0.04 * h * sin(a * 3), sin(a) * reach))
			end
		end,
	}
end

-- Aurora: the northern lights hang over her like curtains in the wind.
COATS.ribbons = function(critter, folder, coat, full: boolean)
	local h = critter.height
	local count = if full then 15 else 9
	local slats = {}
	for i = 1, count do
		local part = piece("ball", v3(0.17, 0.95, 0.03) * h, coat.colour, NEON, folder)
		part.Transparency = 0.35
		slats[i] = part
	end
	local low, high = rich(coat.colour, 0.7), rich(coat.glow, 0.8)
	local shade = 0
	return {
		step = function(dt)
			local b = critter.body
			local t = b.t
			local base = facing(critter, b.ro * b.k + v3(0, h * 1.02, 0)) * cf3(0, 0, h * 0.5)
			shade -= dt
			for i, slat in slats do
				local u = (i - 0.5) / count * 2 - 1
				local x = u * 0.95 + 0.06 * sin(t * 0.8 + i * 0.7)
				local z = 0.22 * sin(u * 4 + t * 1.1)
				local lift = 0.12 * sin(u * 5 - t * 1.7) + 0.16 * (1 - u * u)
				critter:_put(
					slat,
					base * cf3(x * h, lift * h, z * h) * CFrame.Angles(0, 0, 0.12 * sin(t + i * 0.5))
				)
				if shade <= 0 then
					local mix = 0.5 + 0.5 * sin(u * 3 + t * 1.3)
					slat.Color = Glow.colour(low:Lerp(high, mix), true)
					slat.Transparency = 0.42 + 0.3 * (0.5 + 0.5 * sin(u * 7 - t * 2.1))
				end
			end
			shade = if shade <= 0 then 0.1 else shade
		end,
	}
end

-- Ember: her hair is on fire, and somebody roasts a marshmallow on it. It is always forgotten.
COATS.embers = function(critter, folder, _, full: boolean)
	local h = critter.height
	local flames = {}
	for i = 1, if full then 7 else 4 do
		flames[i] = {
			outer = piece("ball", v3(0.18, 0.42, 0.18) * h, rgb(0xF2541B), NEON, folder),
			inner = piece("ball", v3(0.09, 0.22, 0.09) * h, rgb(0xFFB92E), NEON, folder),
		}
	end
	local stick = piece("tube", v3(0.62, 0.022, 0.022) * h, rgb(0x8A5A36), SMOOTH, folder)
	local sweet = piece("tube", v3(0.13, 0.12, 0.12) * h, WHITE, SMOOTH, folder)
	local wide = Wear.headWidth(critter.rig) * h
	local toast = -1
	return {
		step = function()
			local b = critter.body
			local t = b.t
			local top = critter:Local("head").Position
			local hair = facing(critter, top)
			local count = #flames
			for i, flame in flames do
				local u = (i - 0.5) / count * 2 - 1
				local lick = 0.75 + 0.25 * sin(t * 11 + i * 2.3) + 0.12 * sin(t * 17 + i)
				local high = (0.42 - 0.2 * u * u) * lick * h
				local lean = CFrame.Angles(
					0.1 * sin(t * 7 + i),
					0,
					-u * 0.35 + 0.14 * sin(t * 6 + i * 1.9) + b.force.X * 0.2
				)
				local at = hair
					* cf3(u * wide * 0.42, -0.06 * h - 0.05 * u * u * h, 0.05 * h * (i % 2))
					* lean
				flame.outer.Size = v3(0.18 * h, high, 0.18 * h)
				flame.inner.Size = v3(0.1 * h, high * 0.55, 0.1 * h)
				critter:_put(flame.outer, at * cf3(0, high * 0.42, 0))
				critter:_put(flame.inner, at * cf3(0, high * 0.26, -0.05 * h))
			end
			local u = (t * 0.12) % 1
			local base = facing(critter, top + v3(0, 0.36 * h, 0)) * cf3(0, 0, -0.06 * h)
			local bob = 0.03 * h * sin(t * 2.2)
			critter:_put(stick, base * cf3(0.3 * h, 0.09 * h + bob, 0) * CFrame.Angles(0, 0, 0.32))
			sweet.Size = v3(0.13, 0.12, 0.12) * h * (if u < 0.06 then u / 0.06 + 0.02 else 1)
			critter:_put(
				sweet,
				base * cf3(0.02 * h, bob, 0) * CFrame.Angles(0, 0, 0.32) * CFrame.Angles(t * 2, 0, 0)
			)
			local step = math.floor(u * 12) -- white, golden, brown, coal
			if step ~= toast then
				toast = step
				local v = step / 11
				sweet.Color = if v < 0.55
					then rgb(0xFFFBF0):Lerp(rgb(0xE0A050), v / 0.55)
					else rgb(0xE0A050):Lerp(rgb(0x2A1C18), (v - 0.55) / 0.45)
			end
		end,
	}
end

-- Prism: a crystal over her head throws the colours round like a lighthouse.
COATS.glass = function(critter, folder, _, full: boolean)
	local h = critter.height
	local gem = piece("ball", v3(0.17, 0.32, 0.17) * h, rgb(0xD9C8FF), SMOOTH, folder)
	gem.Transparency = 0.1
	local fans = {}
	for i = 1, if full then 12 else 6 do
		local part = piece(
			"ball",
			v3(0.07, 0.03, 0.5) * h,
			Color3.fromHSV((i - 1) / (if full then 12 else 6), 0.92, 0.9),
			NEON,
			folder
		)
		part.Transparency = 0.25
		fans[i] = part
	end
	return {
		step = function()
			local t = critter.body.t
			local at = critter:Local("head").Position + v3(0, (0.42 + 0.03 * sin(t * 1.8)) * h, 0)
			critter:_put(gem, cf3(at) * CFrame.Angles(0, t * 1.5, 0))
			-- A wheel of colours, tipped towards whoever looks: seen from the side it would be a line.
			local wheel = facing(critter, at)
				* CFrame.Angles(0.75 + 0.15 * sin(t * 1.1), 0, 0.12 * sin(t * 0.7))
			for i, part in fans do
				local a = t * 0.9 + i / #fans * TAU
				local far = 0.4 + 0.05 * sin(t * 3 + i * 2)
				critter:_put(part, wheel * CFrame.Angles(0, a, 0) * cf3(0, 0, -far * h))
			end
		end,
	}
end

return Wear
