--[[
	Cover: what the player sees from the very first frame until the game stands. Mama Mountain's fur over the whole screen, two
	closed eyes, a slow breath. When the game is ready she opens her eyes, and the fur goes away.

	It lies in ReplicatedFirst and runs before anything else is there, so it needs nothing of ours: no package, no picture, no
	text table. It talks through attributes of ReplicatedFirst:

		Ready   the game sets it, once: "awake"    she looks at the player and the picture opens
		                                "asleep"   she blinks at the player and falls asleep again: behind it she sleeps
		Covered the cover sets it: true from the first frame on, false as soon as something can be seen through it

	Nobody can be locked in: LEAVES seconds after everything has arrived it goes by itself, whatever has happened to the
	game; and after LONGEST seconds also when things still have not arrived.
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")

ReplicatedFirst:RemoveDefaultLoadingScreen()
ReplicatedFirst:SetAttribute("Covered", true)

local LEAVES, LONGEST = 20, 60
local PATIENCE = 6 -- seconds without a word
local WAKES, LOOKS, OPENS = 0.24, 0.12, 0.42 -- seconds: her lids go up, she looks, the fur goes away

local FUR = Color3.fromRGB(236, 178, 34)
local LIGHT = Color3.fromRGB(255, 214, 84)
local SHADE = Color3.fromRGB(196, 128, 14)
local HAIR = Color3.fromRGB(216, 154, 22)
local LILAC = Color3.fromRGB(178, 156, 240)
local INK = Color3.fromRGB(28, 24, 40)
local SNOW = Color3.fromRGB(252, 250, 255)
local AMBER, HONEY = Color3.fromRGB(122, 62, 14), Color3.fromRGB(255, 186, 48)
local BLUSH = Color3.fromRGB(222, 84, 92)
local NOSE = Color3.fromRGB(240, 128, 150)

local WORDS = {
	en = "Mama Mountain is waking up...",
	es = "Mamá Montaña se está despertando...",
	pt = "A Mamãe Montanha está acordando...",
}

local player = Players.LocalPlayer

local function make(class: string, props: { [string]: any }, parent: Instance): any
	local it = Instance.new(class) :: any
	if it:IsA("GuiObject") then
		it.BorderSizePixel = 0
		it.AnchorPoint = Vector2.new(0.5, 0.5)
	end
	for key, value in props do
		it[key] = value
	end
	it.Parent = parent
	return it
end

-- A coloured shape in its parent: middle, size as shares of the parent; `round` as a share of its shorter side.
local function shape(
	parent: any,
	name: string,
	x: number,
	y: number,
	w: number,
	h: number,
	color: Color3,
	round: number?,
	turn: number?
)
	local it = make("Frame", {
		Name = name,
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(w, h),
		BackgroundColor3 = color,
		Rotation = turn or 0,
	}, parent)
	if round then
		make("UICorner", { CornerRadius = UDim.new(round, 0) }, it)
	end
	return it
end

local gui = make("ScreenGui", {
	Name = "Cover",
	DisplayOrder = 1000,
	ScreenInsets = Enum.ScreenInsets.None,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, player:WaitForChild("PlayerGui"))

local fur = shape(gui, "Fur", 0.5, 0.5, 1, 1, FUR)

-- Light from above and shade below; between them, where the eyes are, the fur is one flat colour, as on her lids.
local function shine(name: string, y: number, color: Color3, from: number, to: number)
	local it = make("Frame", {
		Name = name,
		Position = UDim2.fromScale(0.5, y),
		Size = UDim2.fromScale(1, 0.24),
		BackgroundColor3 = color,
	}, fur)
	make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(from, to) }, it)
end
shine("Light", 0.1, LIGHT, 0.2, 1)
shine("Shade", 0.88, SHADE, 1, 0.35)

-- Her face: a square as high as the screen, whatever the screen is.
local face = make("Frame", {
	Name = "Face",
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundTransparency = 1,
}, gui)
local grown = make("UIScale", {}, face)

-- Hairs, in rows, a little darker than the rest.
for i, hair in
	{ { -0.72, 0.3 }, { -0.8, 0.52 }, { -0.7, 0.72 }, { -0.98, 0.34 }, { -0.97, 0.7 }, { -0.28, 0.17 } }
do
	for side = -1, 1, 2 do
		for leg = -1, 1, 2 do
			local x = 0.5 - hair[1] * side + leg * 0.011
			shape(face, "Hair" .. i, x, hair[2], 0.009, 0.045, HAIR, 0.5, -leg * 28)
		end
	end
end

-- The bolt on her forehead: two right triangles, each a box of which a hard gradient leaves one half.
local function half(x: number, y: number, w: number, h: number, upper: boolean)
	local it = shape(face, "Bolt", x, y, w, h, LILAC)
	make("UIGradient", {
		Rotation = math.deg(math.atan2(w, h)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, if upper then 0 else 1),
			NumberSequenceKeypoint.new(0.49, if upper then 0 else 1),
			NumberSequenceKeypoint.new(0.51, if upper then 1 else 0),
			NumberSequenceKeypoint.new(1, if upper then 1 else 0),
		}),
	}, it)
end
half(0.487, 0.215, 0.078, 0.13, false)
half(0.513, 0.309, 0.078, 0.13, true)

-- The white of her cheeks comes up from below, and her nose in the middle of it.
shape(face, "Cheek", 0.27, 1.22, 0.86, 0.86, SNOW, 0.5)
shape(face, "Cheek", 0.73, 1.22, 0.86, 0.86, SNOW, 0.5)
shape(face, "Muzzle", 0.5, 1.09, 0.5, 0.62, SNOW, 0.5)
for _, coat in { { INK, 0.014 }, { NOSE, 0 } } do
	local color, more = coat[1], coat[2]
	shape(face, "Nose", 0.5, 0.838, 0.15 + more, 0.062 + more, color, 0.5)
	shape(face, "Nose", 0.5, 0.858, 0.1 + more, 0.07 + more, color, 0.5)
	shape(face, "Nose", 0.5, 0.878, 0.05 + more, 0.062 + more, color, 0.5)
end
shape(face, "NoseLight", 0.468, 0.828, 0.05, 0.018, SNOW, 0.5, -6)
shape(face, "Lip", 0.5, 1, 0.013, 0.18, INK, 0.5)

local eyes = {}
for _, side in { -1, 1 } do
	-- What of the lid is above this window is not drawn: up there the fur is lit.
	local eye = make("Frame", {
		Name = "Eye",
		Position = UDim2.fromScale(0.5 + side * 0.375, 0.5),
		Size = UDim2.fromScale(0.6, 0.5),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, face)
	local room = make("Frame", {
		Name = "Room",
		Position = UDim2.fromScale(0.5 - side * 0.075, 0.5),
		Size = UDim2.fromScale(0.625, 0.625),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		BackgroundTransparency = 1,
	}, eye)
	-- The dark behind the ball looks out above it: the thick edge of an open eye.
	local ball = shape(room, "Ball", 0.5, 0.5, 1, 1, INK, 0.5)
	for i, lash in { { 0.9, 0.2, 48 }, { 0.985, 0.34, 68 } } do
		local x = if side > 0 then lash[1] else 1 - lash[1]
		shape(ball, "Lash" .. i, x, lash[2], 0.05, 0.24, INK, 0.5, lash[3] * side)
	end
	shape(ball, "White", 0.5, 0.532, 0.93, 0.91, SNOW, 0.5)
	local iris = shape(ball, "Iris", 0.5 - side * 0.05, 0.55, 0.74, 0.74, INK, 0.5)
	local colour = shape(iris, "Colour", 0.5, 0.5, 0.92, 0.92, SNOW, 0.5)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(AMBER, HONEY) }, colour)
	shape(iris, "Pupil", 0.5, 0.48, 0.54, 0.54, INK, 0.5)
	shape(iris, "Spark", 0.3, 0.27, 0.28, 0.28, SNOW, 0.5)
	shape(iris, "Spark", 0.7, 0.72, 0.13, 0.13, SNOW, 0.5)
	-- The lid: a wide round piece of fur in front of the eye. The smaller dark one behind it looks out below it as a line
	-- that is thick in the middle and thin at both ends.
	local lid = make("Frame", {
		Name = "Lid",
		Size = UDim2.fromScale(1.5, 1.5),
		BackgroundTransparency = 1,
	}, room)
	local line = shape(lid, "Line", 0.5, 0.5, 1, 1, INK, 0.5)
	for i, lash in { { 0.80, 0.93, -42 }, { 0.875, 0.88, -52 }, { 0.945, 0.81, -62 } } do
		local x = if side > 0 then lash[1] else 1 - lash[1]
		shape(line, "Lash" .. i, x, lash[2], 0.034, 0.15, INK, 0.5, lash[3] * side)
	end
	local front = shape(lid, "Fur", 0.5, 0.26, 1.35, 1.35, FUR, 0.5)
	table.insert(eyes, { side = side, front = front, ball = ball, lid = lid, line = line })
	for i = 1, 4 do
		shape(face, "Blush", 0.5 + side * (0.40 + i * 0.045), 0.86, 0.011, 0.075, BLUSH, 0.5, 16)
	end
end

-- How far her eyes are open, from 0 to 1.
local function look(open: number)
	local heavy = math.clamp(open / 0.2, 0, 1) -- half open they hang down outside, lashes and all: sleepy, not cross
	for _, eye in eyes do
		eye.line.Rotation = eye.side * 26 * heavy
		eye.front.Position = UDim2.fromScale(0.5 + eye.side * 0.07 * heavy, 0.26)
		eye.ball.Visible = open > 0
		eye.lid.Position = UDim2.fromScale(0.5 + eye.side * 0.3 * heavy, 0.2 - 1.25 * open)
		-- Up there the line slips under the fur; the open eye has an edge of its own.
		eye.line.Position = UDim2.fromScale(0.5, 0.5 - 0.3 * math.clamp((open - 0.55) / 0.3, 0, 1))
	end
end

-- Everything as one picture that fades: single pieces would show what lies under them.
local group: any = nil
local function fade(u: number)
	if not group then
		group = make("CanvasGroup", {
			Name = "All",
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		}, gui)
		for _, child in gui:GetChildren() do
			if child ~= group then
				child.Parent = group
			end
		end
	end
	group.GroupTransparency = u
end

local function say()
	local short = string.lower(string.sub(player.LocaleId, 1, 2))
	return make("TextLabel", {
		Name = "Word",
		Position = UDim2.fromScale(0.5, 0.075),
		Size = UDim2.fromScale(0.9, 0.08),
		BackgroundTransparency = 1,
		FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json"),
		Text = WORDS[short] or WORDS.en,
		TextColor3 = INK,
		TextScaled = true,
		TextTransparency = 1,
	}, gui)
end

local still = GuiService.ReducedMotionEnabled
local began = os.clock()
local time, since = 0, 0 -- seconds of the picture: a frame that took long is no jump in it
local arrived: number? = nil
local called, how = false, "awake" -- the game is ready, or we are tired of waiting
local word: any = nil

look(0)

local connection: RBXScriptConnection
connection = RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	local waited = now - began
	time += math.min(dt, 0.05)
	if not arrived and game:IsLoaded() then
		arrived = now
	end
	-- On a tablet her face is a little smaller, so that both eyes keep their lashes.
	local size = gui.AbsoluteSize
	local fits = math.min(1, size.X / math.max(1, size.Y) / 1.5)
	-- Ninety tonnes asleep: in, and out.
	local breath = if still then 0 else math.sin(time * 1.3 - math.pi / 2) * 0.5 + 0.5
	face.Position = UDim2.fromScale(0.5, 0.5 + breath * 0.012)

	if not called then
		grown.Scale = fits * (1 + breath * 0.02)
		local ready = ReplicatedFirst:GetAttribute("Ready")
		if ready or arrived and now - arrived >= LEAVES or waited >= LONGEST then
			called, how = true, ready or "awake"
		elseif waited >= PATIENCE then
			word = word or say()
			word.TextTransparency = math.max(0, 1 - (waited - PATIENCE) / 0.5)
		end
		return
	end

	since += math.min(dt, 0.05)
	local t = since
	local open = math.clamp(t / WAKES, 0, 1)
	open = 1 - (1 - open) ^ 3
	local looks = if how == "asleep" then 0 else LOOKS
	local u = math.clamp((t - WAKES - looks) / OPENS, 0, 1)
	if how == "asleep" then
		open *= 0.4 * (1 - math.clamp((t - WAKES) / 0.16, 0, 1)) -- half an eye, and it falls shut again
	end
	look(open)
	if u > 0 then
		ReplicatedFirst:SetAttribute("Covered", false)
		grown.Scale = fits * (1.02 + (if still then 0 else u * u * 0.5))
		fade(u)
	end
	if u >= 1 then
		connection:Disconnect()
		gui:Destroy()
	end
end)
