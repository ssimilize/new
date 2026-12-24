--[[
	Sun: the character that stands where the light comes from. It wears one of the Suns, one picture a layer on a billboard
	far away; it blinks, looks at what is in the middle of the screen, swings with the beat, laughs when the player has
	done something great, and puts on sunglasses in a Fever.

		local sun = Sun.new(beat)
		sun:Wear(what)                                   what Sky.Sun made, or nil
		sun:Step(dt, cframe, size, now, quality)         every frame; size 0 to 1, cframe of the camera, now = the look
		sun:Cheer(seconds)
]]

local Lighting = game:GetService("Lighting")

local Ease = require(game:GetService("ReplicatedStorage").Packages.Ease)

local FAR = 1100 -- studs: everything nearer than that passes in front of it
local GLOW = "rbxasset://textures/particles/explosion01_implosion_main.dds"

local Sun = {}
Sun.__index = Sun

local function make(class: string, props: { [string]: any }, parent: Instance): any
	local instance = Instance.new(class :: any) :: any
	for key, value in props do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end

function Sun.new(beat: any)
	local anchor = make("Part", {
		Name = "StageSun",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Transparency = 1,
		Size = Vector3.one,
	}, workspace)
	local gui = make("BillboardGui", {
		Name = "Sun",
		Adornee = anchor,
		LightInfluence = 0,
		MaxDistance = math.huge,
		ClipsDescendants = false,
		Enabled = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, anchor)
	return setmetatable({
		_beat = beat,
		_anchor = anchor,
		_gui = gui,
		_glow = make("ImageLabel", {
			Name = "Glow",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = GLOW,
			Position = UDim2.fromScale(0.5, 0.5),
			ZIndex = 1,
		}, gui),
		_layers = {},
		_time = 0,
		_blink = 3,
		_cheer = 0,
		_shades = 0,
	}, Sun)
end

function Sun:Destroy()
	self._anchor:Destroy()
end

function Sun:Wear(what: any)
	for _, layer in self._layers do
		layer.label:Destroy()
	end
	table.clear(self._layers)
	self._what = what
	if not what then
		return
	end
	local most = 2.6 -- in bodies: room for the glow
	for _, layer in what.Layers do
		most = math.max(most, layer.Size)
	end
	self._most = most
	self._studs = 2 * FAR * math.tan(math.rad(what.Size / 2)) * most
	self._glow.Size = UDim2.fromScale(2.6 / most * 1.6, 2.6 / most * 1.6)
	for index, layer in what.Layers do
		local at = layer.At or { 0, 0 }
		local entry = {
			plan = layer,
			x = 0.5 + at[1] * 0.5 / most,
			y = 0.5 - at[2] * 0.5 / most,
			size = layer.Size / most,
			label = make("ImageLabel", {
				Name = layer.Name,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ImageTransparency = layer.Clear or 0,
				Rotation = layer.Tilt or 0,
				ZIndex = index + 1,
				Visible = layer.Content ~= nil and not layer.Fever,
			}, self._gui),
			-- How much a layer turns to the middle of the screen: the face more than the body, what is behind not at all.
			face = layer.Name == "Eyes"
				or layer.Name == "Mouth"
				or layer.Name == "Glasses"
				or layer.Name == "Shades",
		}
		if layer.Content then
			entry.label.ImageContent = layer.Content
		end
		entry.label.Position = UDim2.fromScale(entry.x, entry.y)
		entry.label.Size = UDim2.fromScale(entry.size, entry.size)
		self._layers[index] = entry
	end
	self._laughing = false
end

function Sun:Cheer(seconds: number)
	self._cheer = math.max(self._cheer, seconds)
end

function Sun:Step(dt: number, cframe: CFrame, size: number, now: any, quality: number)
	local on = size > 0.02 and self._what ~= nil
	if on ~= self._on then
		self._on = on
		self._gui.Enabled = on
	end
	if not on then
		return
	end
	local way = Lighting:GetSunDirection()
	if way.Y < 0 then
		way = Lighting:GetMoonDirection() -- by night it is she who stands there
	end
	self._anchor.CFrame = CFrame.new(cframe.Position + way * FAR)
	self._time += dt
	self._cheer = math.max(0, self._cheer - dt)
	self._shades += math.clamp((now.shades or 0) - self._shades, -dt * 3, dt * 3)
	local seen = cframe:VectorToObjectSpace(way)
	if seen.Z > -0.3 then
		return -- behind the player
	end

	local beat = self._beat:Now()
	local into = beat % 1
	local hit = (1 - into) ^ 2 -- 1 on the beat, then falling
	local cheer = Ease.outQuad(math.min(1, self._cheer * 2))
	local hop = 1 + cheer * 0.14 * math.abs(math.sin(self._time * 11))
	local studs = self._studs * size * hop
	if studs ~= self._sized then
		self._sized = studs
		self._gui.Size = UDim2.fromScale(studs, studs)
	end
	local glow = 1 - 0.5 * now.sunGlow
	if glow ~= self._glowing or now.sun ~= self._tint then
		self._glowing, self._tint = glow, now.sun
		self._glow.ImageTransparency, self._glow.ImageColor3 = glow, now.sun
	end

	self._blink -= dt
	local shut = self._blink < 0
	if self._blink < -0.13 then
		self._blink = 1.6 + (self._time * 7.31) % 3.4
	end
	-- What is in the middle of the screen is what the player looks at: so does the sun.
	local lookX = math.clamp(seen.X / seen.Z, -1, 1) * 0.07 / self._most
	local lookY = math.clamp(seen.Y / seen.Z, -1, 1) * -0.06 / self._most
	local wag = cheer * math.sin(self._time * 13) * 7
	local lively = quality > 1
	local laughing = cheer > 0.05

	for _, layer in self._layers do
		local plan, label = layer.plan, layer.label
		if plan.Spin or plan.Sway or layer.face then
			if lively then
				label.Rotation = (plan.Tilt or 0)
					+ (if plan.Spin then self._time * plan.Spin % 360 else 0)
					+ (if plan.Sway then math.sin(self._time * 1.3) * plan.Sway else 0)
					+ (if layer.face then wag else 0)
			end
		end
		local wide, tall = layer.size, layer.size
		if plan.Pulse and lively then
			local more = 1 + plan.Pulse * hit + cheer * 0.06
			wide, tall = wide * more, tall * more
		end
		if plan.Blink and (shut or (laughing and not plan.Awake)) then
			tall *= if shut then 0.1 else 0.45
		end
		local x, y = layer.x, layer.y
		if layer.face then
			x, y = x + lookX, y + lookY + (if lively then hit * 0.006 else 0)
		end
		if plan.Fever then
			-- The sunglasses drop onto the nose.
			local down = Ease.outBounce(self._shades)
			label.Visible = plan.Content ~= nil and self._shades > 0.02
			label.ImageTransparency = 1 - math.min(1, self._shades * 3)
			y -= (1 - down) * 0.9 / self._most
		end
		if x ~= layer.atX or y ~= layer.atY then
			layer.atX, layer.atY = x, y
			label.Position = UDim2.fromScale(x, y)
		end
		if wide ~= layer.wide or tall ~= layer.tall then
			layer.wide, layer.tall = wide, tall
			label.Size = UDim2.fromScale(wide, tall)
		end
		if plan.Laugh and laughing ~= self._laughing then
			label.ImageContent = if laughing then plan.Laugh else plan.Content
		end
	end
	self._laughing = laughing
end

return Sun
