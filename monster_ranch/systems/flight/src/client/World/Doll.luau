--[[
	Doll: a body out of parts and joints, whatever it is made of: the player's own avatar (R15 or R6, Motor6D or
	AnimationConstraint, hats and all) or, where there is none, a little aviator. Everything is anchored; code poses it.

		local doll = Doll.new(character?, parent)
		doll.Parts, doll.Joints       a joint: { name, part, from = index of the parent joint's part, c0, c1, turn }
		doll.Height                   studs from the feet to the top of the head
		doll.Foot                     studs from the feet up to the middle of the root
		doll:Solve(root, angles)      writes doll.CFrames for doll.Parts; angles[name] = Vector3 in degrees
		doll:Destroy()
]]

local Doll = {}
Doll.__index = Doll

local rad = math.rad

-- ─── The aviator ─────────────────────────────────────────────────────────────────────

local SUIT, SKIN = Color3.fromRGB(58, 122, 246), Color3.fromRGB(255, 205, 160)
local BOOT, CAP = Color3.fromRGB(122, 70, 42), Color3.fromRGB(150, 88, 50)
local WHITE, GLASS = Color3.fromRGB(255, 250, 238), Color3.fromRGB(120, 226, 255)

-- name, parent, size, where the joint is in the parent, the same place in the part, colour, shape
local AVIATOR = {
	{ "root", nil, { 0.4, 0.4, 0.4 }, nil, nil, SUIT },
	{ "hips", "root", { 1.7, 0.7, 0.95 }, { 0, 0, 0 }, { 0, 0, 0 }, SUIT },
	{ "waist", "hips", { 1.8, 1.45, 1 }, { 0, 0.3, 0 }, { 0, -0.7, 0 }, SUIT },
	{ "neck", "waist", { 1.5, 1.5, 1.5 }, { 0, 0.75, 0 }, { 0, -0.62, 0 }, SKIN, "Ball" },
	{ "leftshoulder", "waist", { 0.62, 1, 0.62 }, { -1.02, 0.5, 0 }, { 0.12, 0.4, 0 }, SUIT },
	{ "rightshoulder", "waist", { 0.62, 1, 0.62 }, { 1.02, 0.5, 0 }, { -0.12, 0.4, 0 }, SUIT },
	{ "leftelbow", "leftshoulder", { 0.58, 0.95, 0.58 }, { 0, -0.45, 0 }, { 0, 0.42, 0 }, SUIT },
	{ "rightelbow", "rightshoulder", { 0.58, 0.95, 0.58 }, { 0, -0.45, 0 }, { 0, 0.42, 0 }, SUIT },
	{ "leftwrist", "leftelbow", { 0.66, 0.5, 0.66 }, { 0, -0.45, 0 }, { 0, 0.18, 0 }, WHITE },
	{ "rightwrist", "rightelbow", { 0.66, 0.5, 0.66 }, { 0, -0.45, 0 }, { 0, 0.18, 0 }, WHITE },
	{ "lefthip", "hips", { 0.74, 1, 0.78 }, { -0.44, -0.2, 0 }, { 0, 0.45, 0 }, SUIT },
	{ "righthip", "hips", { 0.74, 1, 0.78 }, { 0.44, -0.2, 0 }, { 0, 0.45, 0 }, SUIT },
	{ "leftknee", "lefthip", { 0.76, 1, 0.8 }, { 0, -0.45, 0 }, { 0, 0.45, 0 }, BOOT },
	{ "rightknee", "righthip", { 0.76, 1, 0.8 }, { 0, -0.45, 0 }, { 0, 0.45, 0 }, BOOT },
	{ "leftankle", "leftknee", { 0.78, 0.42, 1.15 }, { 0, -0.5, -0.14 }, { 0, 0.12, 0 }, BOOT },
	{ "rightankle", "rightknee", { 0.78, 0.42, 1.15 }, { 0, -0.5, -0.14 }, { 0, 0.12, 0 }, BOOT },
	-- What is only worn.
	{ "cap", "neck", { 1.72, 1.6, 1.72 }, { 0, 0.14, 0.14 }, { 0, 0, 0 }, CAP, "Ball" },
	{ "band", "neck", { 1.78, 0.34, 1.6 }, { 0, 0.34, -0.02 }, { 0, 0, 0 }, WHITE },
	{ "lefteye", "neck", { 0.62, 0.58, 0.3 }, { -0.36, 0.34, -0.78 }, { 0, 0, 0 }, GLASS },
	{ "righteye", "neck", { 0.62, 0.58, 0.3 }, { 0.36, 0.34, -0.78 }, { 0, 0, 0 }, GLASS },
	{ "pack", "waist", { 1.1, 0.95, 0.4 }, { 0, 0.05, 0.62 }, { 0, 0, 0 }, CAP },
}

local function vector(list: any): Vector3
	return if list then Vector3.new(list[1], list[2], list[3]) else Vector3.zero
end

local function quiet(part: any)
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.Massless = true
end

local function aviator(parent: Instance): any
	local model = Instance.new("Model")
	model.Name = "Flyer"
	local joints, at = {}, {}
	for index, row in AVIATOR :: { any } do
		local part = Instance.new("Part")
		part.Name = row[1]
		part.Size = vector(row[3])
		part.Color = row[6]
		part.Material = Enum.Material.SmoothPlastic
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if row[7] then
			part.Shape = Enum.PartType[row[7]]
		end
		part.Transparency = if index == 1 then 1 else 0
		part.CastShadow = false
		quiet(part)
		part.Parent = model
		at[row[1]] = index
		joints[index] = {
			name = row[1],
			part = part,
			from = if row[2] then at[row[2]] else nil,
			c0 = CFrame.new(vector(row[4])),
			c1 = CFrame.new(-vector(row[5])),
		}
	end
	model.Parent = parent
	return { model = model, joints = joints }
end

-- ─── The player's own body ───────────────────────────────────────────────────────────

local function plain(name: string): string
	return (string.gsub(string.lower((string.gsub(name, "RigAttachment$", ""))), "[%s_]", ""))
end

local LIMBS = { "neck", "leftshoulder", "rightshoulder", "lefthip", "righthip" }

-- Hats and hair carry an attachment with the name of its place on the body.
local function hung(handle: any, joints: { any }): any
	for _, mine in handle:GetChildren() do
		if mine:IsA("Attachment") then
			for index, joint in joints do
				local place = joint.part:FindFirstChild(mine.Name)
				if place and place:IsA("Attachment") then
					return {
						name = "",
						part = handle,
						from = index,
						c0 = place.CFrame,
						c1 = mine.CFrame:Inverse(),
					}
				end
			end
		end
	end
	return nil
end

local function resting(handle: any, joints: { any }): any
	for index, joint in joints do
		if joint.part.Name == "Head" then
			local c0 = joint.part.CFrame:ToObjectSpace(handle.CFrame)
			return { name = "", part = handle, from = index, c0 = c0, c1 = CFrame.identity }
		end
	end
	return nil
end

local function avatar(character: Model, parent: Instance): any
	local was = character.Archivable
	character.Archivable = true
	local model: any = character:Clone()
	character.Archivable = was
	if not model then
		return nil
	end
	model.Name = "Flyer"
	local root = model:FindFirstChild("HumanoidRootPart")
	-- Every joint, from its parent's side.
	local open: { [any]: { any } } = {}
	local names = {}
	local gone = {}
	for _, one in model:GetDescendants() do
		local a, b, c0, c1, name
		if one:IsA("JointInstance") then
			a, b, c0, c1, name = one.Part0, one.Part1, one.C0, one.C1, one.Name
		elseif one:IsA("WeldConstraint") then
			a, b, name = one.Part0, one.Part1, ""
			if a and b then
				c0, c1 = a.CFrame:ToObjectSpace(b.CFrame), CFrame.identity
			end
		elseif one:IsA("AnimationConstraint") or one:IsA("RigidConstraint") then -- hair hangs on the second kind
			local from, to = one.Attachment0, one.Attachment1
			if from and to then
				a, b, c0, c1, name = from.Parent, to.Parent, from.CFrame, to.CFrame, one.Name
			end
		elseif
			one:IsA("LuaSourceContainer")
			or one:IsA("Sound")
			or one:IsA("ForceField")
			or one:IsA("Constraint")
		then
			table.insert(gone, one)
		end
		if a and b and a ~= b then
			names[plain(name)] = true
			open[a] = open[a] or {}
			open[b] = open[b] or {}
			table.insert(open[a], { to = b, c0 = c0, c1 = c1:Inverse(), name = plain(name) })
			table.insert(open[b], { to = a, c0 = c1, c1 = c0:Inverse(), name = plain(name), back = true })
			table.insert(gone, one)
		end
	end
	for _, limb in LIMBS do
		if not names[limb] then
			root = nil
		end
	end
	if not root then
		model:Destroy()
		return nil
	end
	local joints, seen =
		{ { name = "root", part = root, c0 = CFrame.identity, c1 = CFrame.identity } }, { [root] = 1 }
	local index = 1
	while joints[index] do
		for _, link in open[joints[index].part] or {} do
			if not seen[link.to] then
				table.insert(joints, {
					-- The root joint is not a place to bend at; a joint found from its far side is stiff.
					name = if link.back
							or link.name == "root"
							or link.name == "rootjoint"
						then ""
						else link.name,
					part = link.to,
					from = index,
					c0 = link.c0,
					c1 = link.c1,
				})
				seen[link.to] = #joints
			end
		end
		index += 1
	end
	for _, worn in model:GetDescendants() do
		local handle = worn:IsA("Accoutrement") and worn:FindFirstChildWhichIsA("BasePart")
		if handle and not seen[handle] then -- held by nothing we know: where its attachment says, or where it is now
			local link = hung(handle, joints) or resting(handle, joints)
			if link then
				table.insert(joints, link)
				seen[handle] = #joints
			end
		end
	end
	for _, one in gone do
		one:Destroy()
	end
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			quiet(part)
			if not seen[part] then
				part:Destroy()
			else
				part.LocalTransparencyModifier = 0
			end
		end
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then -- stays: shirts and trousers are drawn by it
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.BreakJointsOnDeath = false
		humanoid.RequiresNeck = false
		humanoid.PlatformStand = true
	end
	model.Parent = parent
	return { model = model, joints = joints }
end

-- ────────────────────────────────────────────────────────────────────────────────────

function Doll.new(character: any, parent: Instance)
	local made = (if character then avatar(character, parent) else nil) or aviator(parent)
	local self = setmetatable({
		Model = made.model,
		Joints = made.joints,
		Own = made.model:FindFirstChildOfClass("Humanoid") ~= nil,
		Parts = {},
		CFrames = {},
		Index = {}, -- [joint name] = number
		Foot = 3,
		Height = 5,
	}, Doll)
	for index, joint in self.Joints do
		self.Parts[index] = joint.part
		self.CFrames[index] = CFrame.identity
		if joint.name ~= "" and not self.Index[joint.name] then
			self.Index[joint.name] = index
		end
		-- Bends around the axes of the body, not around those of the joint (R6 joints lie on their side).
		local rest = joint.c0.Rotation
		joint.before, joint.after = joint.c0 * rest:Inverse(), rest * joint.c1
		joint.fixed = joint.c0 * joint.c1
	end
	self:Solve(CFrame.identity, {})
	local low, high = 0, 0
	for index, joint in self.Joints do
		if joint.name ~= "" and joint.part.Transparency < 1 then
			local half = joint.part.Size.Y / 2
			low = math.min(low, self.CFrames[index].Position.Y - half)
			high = math.max(high, self.CFrames[index].Position.Y + half)
		end
	end
	if low < 0 then
		self.Foot, self.Height = -low, high - low
	end
	return self
end

function Doll:Solve(root: CFrame, angles: { [string]: Vector3 })
	local out = self.CFrames
	out[1] = root
	for index = 2, #self.Joints do
		local joint = self.Joints[index]
		local turn = angles[joint.name]
		if turn then
			out[index] = out[joint.from]
				* joint.before
				* CFrame.Angles(rad(turn.X), rad(turn.Y), rad(turn.Z))
				* joint.after
		else
			out[index] = out[joint.from] * joint.fixed
		end
	end
end

function Doll:Destroy()
	self.Model:Destroy()
end

return Doll
