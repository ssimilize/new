--!native
--[[
	Little: she herself, as large as a thumb and drawn from a dozen flat shapes, doing over and over what a button would let her do. A
	picture of a feeling that needs no word: the scene is the one that will be played (Packages/Wear, Poses.ACTS).

		local little = Little.new(act, { Size, Bust?, Limbs, Main, Skin?, Hair? })
		little.Gui                 a Frame of that size, transparent; its middle is hers
		little:Step(dt)            moves her on
		Little.PARTS               so many shapes at most
	Bust: from the chest up, for what the face says.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Wear = require(ReplicatedStorage.Packages.Wear)
local Figure, Poses = Wear.Figure, Wear.Poses

local Little = {}
Little.__index = Little

local J = Figure.INDEX
local TURN = CFrame.Angles(0, math.rad(200), 0) -- she looks at whoever holds the phone, a little past them
local HEAD = Figure.M.head.Y - Figure.M.neckY
local WHOLE = { tall = 6.1, middle = 2.75 } -- studs in the picture, and the height of its middle: she jumps in there
local BUST = { tall = 3.7, middle = 3.75 }
local REST = 0.45 -- seconds she stands before it begins again
local SKIN, HAIR, INK = Color3.fromHex("FFD9BE"), Color3.fromHex("5A3FA0"), Color3.fromHex("2A1E3F")

-- What her eyes and her mouth do in a face as small as that. No row: two eyes and no mouth.
local EYES = {
	laugh = "shut",
	joy = "shut",
	happy = "shut",
	love = "shut",
	kiss = "shut",
	squeeze = "shut",
	calm = "shut",
	blink = "shut",
	sleepy = "shut",
	yawn = "shut",
}
local MOUTH = {
	laugh = "open",
	joy = "open",
	shout = "open",
	surprised = "round",
	startled = "round",
	o = "round",
	yawn = "round",
	happy = "smile",
	smile = "smile",
	love = "smile",
	wink = "smile",
	smug = "smile",
	tease = "smile",
	sparkle = "open",
}
-- Limbs: from one joint to the next, or to the end of a hand or a foot.
local LIMBS = {}
local function limb(from: string, to: string, thick: number, leg: boolean, tip: Vector3?)
	table.insert(LIMBS, { from = J[from], to = J[to], thick = thick, leg = leg, tip = tip or Vector3.zero })
end
for _, side in { "left", "right" } do
	limb(side .. "shoulder", side .. "elbow", 0.42, false)
	limb(side .. "elbow", side .. "wrist", 0.36, false, Vector3.new(0, -0.1, 0))
	limb(side .. "hip", side .. "knee", 0.52, true)
	limb(side .. "knee", side .. "ankle", 0.46, true)
	limb(side .. "ankle", side .. "ankle", 0.36, true, Vector3.new(0, -0.2, -0.42))
end
Little.PARTS = #LIMBS + 6

local function shape(parent: Frame, colour: Color3): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = colour
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = frame
	frame.Parent = parent
	return frame
end

function Little.new(act: string, options: any): any
	local view = if options.Bust then BUST else WHOLE
	local gui = Instance.new("Frame")
	gui.Name = "Little"
	gui.BackgroundTransparency = 1
	gui.AnchorPoint = Vector2.new(0.5, 0.5)
	gui.Position = UDim2.fromScale(0.5, 0.5)
	gui.Size = UDim2.fromOffset(options.Size, options.Size)
	gui.ClipsDescendants = options.Bust == true
	gui.ZIndex = 2
	local self = setmetatable({
		Gui = gui,
		act = act,
		seconds = Poses.seconds(act) or 2,
		time = 0,
		mover = Poses.new("stand"),
		out = Figure.rest(),
		scale = options.Size / view.tall,
		middle = view.middle,
		half = options.Size / 2,
		limbs = {},
		order = {},
	}, Little) :: any
	for _, row in LIMBS do
		if not (row.leg and options.Bust) then
			table.insert(self.limbs, { row, shape(gui, options.Limbs) })
		end
	end
	self.body = shape(gui, options.Main)
	self.hair = shape(gui, options.Hair or HAIR)
	self.head = shape(gui, options.Skin or SKIN)
	self.eyes = { shape(gui, INK), shape(gui, INK) }
	self.mouth = shape(gui, INK)
	self:Step(0)
	return self
end

-- A line with round ends between two places, or a dot.
function Little:_line(frame: Frame, a: Vector3, b: Vector3, thick: number, depth: number)
	local s, half = self.scale, self.half
	local ax, ay, bx, by = a.X * s, (self.middle - a.Y) * s, b.X * s, (self.middle - b.Y) * s
	local dx, dy = bx - ax, by - ay
	frame.Position = UDim2.fromOffset(half + (ax + bx) / 2, half + (ay + by) / 2)
	frame.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + thick * s, thick * s)
	frame.Rotation = math.deg(math.atan2(dy, dx))
	table.insert(self.order, { frame, depth })
end

function Little:Step(dt: number)
	if self.dead then
		return
	end
	self.time += dt
	if self.time > self.seconds + REST then
		self.time = 0
	end
	local mover = self.mover
	mover:Set(if self.time < self.seconds then self.act else "stand")
	-- In steps no spring minds, however seldom she is asked.
	local steps = math.ceil(dt * 40)
	for _ = 1, steps do
		mover:Step(dt / steps)
	end
	local out = self.out
	Figure.solve(TURN * mover:Root(CFrame.new()), mover.angles, out)
	table.clear(self.order)
	for _, both in self.limbs do
		local row = both[1]
		local a, b = out[row.from].Position, out[row.to] * row.tip
		self:_line(both[2], a, b, row.thick, (a.Z + b.Z) / 2)
	end
	local neck, waist = out[J.neck], out[J.waist]
	local low, high = waist * Vector3.new(0, -0.15, 0), neck * Vector3.new(0, -0.4, 0)
	self:_line(self.body, low, high, 1.02, (low.Z + high.Z) / 2)
	local head = neck * Vector3.new(0, HEAD, 0)
	local crown = neck * Vector3.new(0, HEAD + 0.2, 0.24)
	self:_line(self.head, head, head, 1.86, head.Z + 0.2)
	self:_line(self.hair, crown, crown, 2.04, head.Z + 0.2 + (crown.Z - head.Z) * 0.9)
	local face = mover.face or "neutral"
	local shut, mouth = EYES[face] == "shut", MOUTH[face]
	for i, eye in self.eyes do
		local aside = if i == 1 then -0.38 else 0.38
		local wide = if shut then 0.13 else 0
		local a = neck * Vector3.new(aside - wide, HEAD - 0.02, -0.84)
		local b = neck * Vector3.new(aside + wide, HEAD - 0.02, -0.84)
		eye.Visible = a.Z > head.Z + 0.15
		self:_line(eye, a, b, if shut then 0.13 else 0.27, a.Z + 2)
	end
	local lips = self.mouth
	local at = neck * Vector3.new(0, HEAD - 0.45, -0.8)
	lips.Visible = mouth ~= nil and at.Z > head.Z + 0.15
	if lips.Visible then
		local wide = if mouth == "open" then 0.13 elseif mouth == "smile" then 0.12 else 0
		local thick = if mouth == "open" then 0.36 elseif mouth == "smile" then 0.11 else 0.26
		self:_line(
			lips,
			neck * Vector3.new(-wide, HEAD - 0.45, -0.8),
			neck * Vector3.new(wide, HEAD - 0.45, -0.8),
			thick,
			at.Z + 2
		)
	end
	table.sort(self.order, function(a, b)
		return a[2] < b[2]
	end)
	for i, row in self.order do
		row[1].ZIndex = i
	end
end

function Little:Destroy()
	self.dead = true
	self.Gui:Destroy()
end

return Little
