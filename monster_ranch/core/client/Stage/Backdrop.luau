--[[
	Backdrop: the painted sky. Roblox paints its sky with pictures nobody here may upload, so ours is one huge
	billboard ten thousand studs away in the middle of the picture: a gradient from the ground haze to overhead that
	slides with the tilt of the camera, a sun disc where the light comes from, and a few dozen stars. One panel, no light,
	no texture memory. Everything in the world stands in front of it.

		local backdrop = Backdrop.new(steps)
		backdrop:Paint(look)        colours of a look (Looks.luau), numbers may be in between two
		backdrop:Stars(count)       how many stars at most
		backdrop:Destroy()
]]

local Lighting = game:GetService("Lighting")

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local FAR = 10000
local HIGH = FAR * math.pi -- the gradient: from straight down to straight up, one stud an arc
local WIDE = FAR * 5
local GLOW = "rbxasset://textures/particles/explosion01_implosion_main.dds"
local DISC = "rbxasset://textures/whiteCircle.png"

local Backdrop = {}
Backdrop.__index = Backdrop

local function make(class: string, props: { [string]: any }, parent: Instance): any
	local instance = Instance.new(class :: any) :: any
	for key, value in props do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end

function Backdrop.new(steps: any)
	local anchor = make("Part", {
		Name = "StageSky",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Transparency = 1,
		Size = Vector3.one,
	}, workspace)
	local gui = make("BillboardGui", {
		Name = "Sky",
		Adornee = anchor,
		LightInfluence = 0,
		MaxDistance = math.huge,
		ClipsDescendants = false,
		Enabled = false, -- until it is painted
		Size = UDim2.fromScale(WIDE, WIDE),
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, anchor)
	local air = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.5, 1.5),
	}, gui)
	local function disc(name: string, image: string, order: number): any
		return make("ImageLabel", {
			Name = name,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = image,
			Visible = false,
			ZIndex = order,
		}, gui)
	end
	local self = setmetatable({
		_anchor = anchor,
		_gui = gui,
		_air = air,
		_gradient = make("UIGradient", { Rotation = 90 }, air),
		_glow = disc("Glow", GLOW, 3),
		_sun = disc("Sun", DISC, 4),
		_starList = {},
		_night = 0,
		_most = 48,
		_look = nil :: any,
	}, Backdrop)
	self._job = steps:Add(function()
		self:_follow()
	end, { name = "Stage.Sky" })
	return self
end

function Backdrop:Paint(look: any)
	self._look = look
	self._gui.Enabled = true
	-- Along the panel, from straight up (0) over the horizon (0.5) to straight down (1), in its middle two thirds.
	local function at(degrees: number): number
		return 0.5 - degrees / 180 / (1.5 * WIDE / HIGH)
	end
	self._gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, look.top),
		ColorSequenceKeypoint.new(at(68), look.top),
		ColorSequenceKeypoint.new(at(26), look.high),
		ColorSequenceKeypoint.new(at(3), look.low),
		ColorSequenceKeypoint.new(at(-10), look.ground),
		ColorSequenceKeypoint.new(1, look.ground),
	})
	self._sun.ImageColor3 = look.sun:Lerp(Color3.new(1, 1, 1), 0.5)
	self._sun.Visible = look.sunSize > 0.01
	self._sun.Size = UDim2.fromScale(look.sunSize * FAR / WIDE, look.sunSize * FAR / WIDE)
	self._glow.ImageColor3 = look.sun
	self._glow.ImageTransparency = 1 - 0.6 * look.sunGlow
	self._glow.Visible = look.sunGlow > 0.02
	self._glow.Size = UDim2.fromScale(0.9 * FAR / WIDE, 0.9 * FAR / WIDE)
	self._night = look.stars
	self:Stars(self._most)
	self._seen = nil
end

function Backdrop:Stars(most: number)
	self._most = most
	local wanted = if self._night > 0.02 then most else 0
	local list = self._starList
	while #list > wanted do
		table.remove(list).label:Destroy()
	end
	while #list < wanted do
		local rng = Rng.new(#list * 97 + 11)
		-- Even over the sphere, none near the ground.
		local height = rng:Float(0.02, 1)
		local flat, turn = math.sqrt(1 - height * height), rng:Float(0, 2 * math.pi)
		local big = if rng:Chance(0.15) then 4 else rng:Float(0.6, 1.3)
		local label = make("ImageLabel", {
			Name = "Star",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = if big > 2 then "rbxasset://textures/particles/sparkles_main.dds" else DISC,
			Size = UDim2.fromScale(big * 0.0075 * FAR / WIDE, big * 0.0075 * FAR / WIDE),
			ZIndex = 2,
		}, self._gui)
		table.insert(list, {
			label = label,
			way = Vector3.new(math.cos(turn) * flat, height, math.sin(turn) * flat),
			dim = rng:Float(0, 0.5),
		})
	end
	for _, star in list do
		star.label.ImageTransparency = 1 - self._night * (1 - star.dim)
	end
	self._seen = nil
end

-- Puts a direction of the world on the panel.
local function place(label: any, cframe: CFrame, way: Vector3)
	local v = cframe:VectorToObjectSpace(way)
	local ahead = -v.Z
	label.Visible = ahead > 0.15
	if ahead > 0.15 then
		label.Position = UDim2.fromScale(0.5 + v.X / ahead * FAR / WIDE, 0.5 - v.Y / ahead * FAR / WIDE)
	end
end

function Backdrop:_follow()
	local cframe = workspace.CurrentCamera.CFrame
	if self._seen == cframe or not self._look then
		return
	end
	self._seen = cframe
	self._anchor.CFrame = CFrame.new(cframe.Position + cframe.LookVector * FAR)
	local pitch, _, roll = cframe:ToOrientation()
	-- The panel stands upright on the screen; lean and tilt move the paint on it.
	local shift = pitch * FAR / WIDE
	self._air.Rotation = math.deg(roll)
	self._air.Position = UDim2.fromScale(0.5 + shift * math.sin(-roll), 0.5 + shift * math.cos(roll))
	local sun = Lighting:GetSunDirection()
	if self._look.sunSize > 0.01 then
		place(self._sun, cframe, sun)
	end
	if self._look.sunGlow > 0.02 then
		place(self._glow, cframe, sun)
	end
	for _, star in self._starList do
		place(star.label, cframe, star.way)
	end
end

function Backdrop:Destroy()
	self._job:Disconnect()
	self._anchor:Destroy()
end

return Backdrop
