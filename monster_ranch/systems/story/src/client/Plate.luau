--[[
	Plate: the footprint of the Painted Forest (lands/painted.md 7). After a lake, a pond and a pool it is only as large as a plate, and 24
	plates lie on the hedgehog's table, all white, all round, all the same. A horse with paint on its paws from one end to the other, and 23
	of them have a colour. The one that takes none is no plate: it is a dent in the linen with five toes. A kitten fits in. One breath
	of silence; then a pencil draws somebody enormous before the sky, in one line, and rubs it out from the ears down, until only
	a paw is left. It points at the light on your shoulder.

	A show for client/Treads.
]]

local Workspace = game:GetService("Workspace")
local Bits = require(script.Parent.Bits)

local V = Vector3.new
local GRAPHITE, GOLD = Color3.fromRGB(74, 72, 92), Color3.fromRGB(255, 205, 60)
local TONES = {
	Color3.fromRGB(255, 138, 42),
	Color3.fromRGB(255, 206, 74),
	Color3.fromRGB(240, 92, 118),
	Color3.fromRGB(92, 190, 226),
	Color3.fromRGB(132, 204, 104),
	Color3.fromRGB(176, 128, 232),
}
local ROW, STEP, WHITE = 12, 8, 19 -- plates in a row, studs from one to the next, and which one is none
-- Seconds of the film: the line runs along the ground; the figure is drawn; it looks; it is rubbed out down to the paw; over.
local RUNS, DRAWN, LOOKS, RUBBED, LONG = 1.6, 5.4, 7.4, 10, 13
local FAR, TALL = 190, 1.05 -- studs from the table to the figure, and its size: 1 = 166 high

-- Somebody enormous in one line, studs from its middle and over its feet: up one side, both ears, down the other, its belly, its paw.
local LINE = {
	{ -120, 0 },
	{ -52, 0 },
	{ -50, 12 },
	{ -36, 18 },
	{ -44, 44 },
	{ -42, 72 },
	{ -30, 92 },
	{ -40, 106 },
	{ -42, 124 },
	{ -50, 150 },
	{ -44, 166 },
	{ -30, 156 },
	{ -22, 140 },
	{ 0, 144 },
	{ 22, 140 },
	{ 30, 156 },
	{ 44, 166 },
	{ 50, 150 },
	{ 42, 124 },
	{ 40, 106 },
	{ 30, 92 },
	{ 42, 72 },
	{ 60, 78 }, -- one paw is up
	{ 74, 88 },
	{ 80, 100 },
	{ 90, 98 },
	{ 90, 86 },
	{ 80, 72 },
	{ 62, 60 },
	{ 46, 52 },
	{ 40, 30 },
	{ 36, 18 },
	{ 50, 12 },
	{ 52, 0 },
	{ 120, 0 },
}
local FACE =
	{ { { -16, 122 }, { -16, 112 } }, { { 16, 122 }, { 16, 112 } }, { { -8, 106 }, { 0, 102 }, { 8, 106 } } }
local PAW = { 74, 72 } -- what stays: right of this and over this

local Plate = { STANDS = true }
Plate.__index = Plate

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function Plate.new(shelf: any): any
	local heel = shelf.rule.heel
	local self = setmetatable({
		ctx = shelf.ctx,
		parent = shelf.parent,
		rule = shelf.rule,
		spark = shelf.spark,
		height = shelf.height,
		things = Bits.things(shelf.ctx.World.Kit, shelf.parent),
		heel = V(heel.x, shelf.height(heel.x, heel.z) + 0.2, heel.z),
		coloured = {},
		time = 0,
	}, Plate) :: any
	self.plates = {}
	for i = 1, 2 * ROW do
		local column, back = (i - 1) % ROW, i <= ROW
		-- The one that is none lies exactly at the heel; the others stand around it as somebody lays a table in a hurry.
		local x = heel.x
			+ (column - (WHITE - 1) % ROW) * STEP
			+ (if i == WHITE then 0 else 0.7 * math.sin(i * 5.1))
		local z = heel.z + (if back then -8.5 else 0) + (if i == WHITE then 0 else 0.6 * math.cos(i * 3.7))
		self.plates[i] = V(x, shelf.height(x, z) + 0.2, z)
	end
	return self
end

function Plate:Press(n: number)
	local stand, Stage = self.rule.stands[n], self.ctx.Stage
	local at = V(stand.x, self.heel.Y, stand.z)
	if n == 1 then
		Stage.Sound:Play("splash", { at = at, pitch = 1.1 })
		Stage.Fx:Burst("paint", at + V(0, 2, 0), { colour = TONES[1], size = 2.4 })
	elseif n == 2 then
		Stage.Sound:Play("ready", { at = at })
	end
end

function Plate:Reset()
	self.coloured = {}
	self.ctx.Stage.Sound:Play("sweep", { at = self.heel })
end

function Plate:Play()
	local eye = if Workspace.CurrentCamera
		then Workspace.CurrentCamera.CFrame.Position
		else self.heel + V(0, 0, 40)
	local way = V(self.heel.X - eye.X, 0, self.heel.Z - eye.Z)
	way = if way.Magnitude > 1 then way.Unit else V(0, 0, -1)
	local foot = self.heel + way * FAR
	self:_off()
	self.play = {
		t = 0,
		foot = V(foot.X, self.height(foot.X, foot.Z) + 2, foot.Z),
		side = V(-way.Z, 0, way.X),
		bars = {},
	}
	self.ctx.Stage.Sound:Play("breath", { at = self.heel })
end

function Plate:_point(at: { number }): Vector3
	local play = self.play
	return play.foot + play.side * (at[1] * TALL) + V(0, at[2] * TALL, 0)
end

-- So much of a line is drawn; rub = everything over this height is gone again, but the paw stays.
function Plate:_draw(name: string, line: { { number } }, share: number, rub: number)
	local play = self.play
	local count = #line - 1
	for i = 1, count do
		local k = math.clamp(share * count - (i - 1), 0, 1)
		local a, b = line[i], line[i + 1]
		local paw = math.min(a[1], b[1]) >= PAW[1] - 14
			and math.max(a[1], b[1]) < 100
			and math.min(a[2], b[2]) >= PAW[2] - 12
		local on = k > 0 and (math.max(a[2], b[2]) <= rub or paw and rub > -1e3)
		local key = name .. i
		local bar = play.bars[key]
		if on then
			if not bar then
				bar = Bits.bar(self.parent, GRAPHITE)
				bar.CastShadow = false
				play.bars[key] = bar
			end
			local from, to = self:_point(a), self:_point(b)
			-- A pencil presses now more, now less.
			Bits.span(bar, from, from:Lerp(to, k), 1.7 + 0.5 * math.sin(i * 2.3))
		elseif bar then
			self.ctx.Stage.Fx:Burst("crumbs", bar.Position, { size = 3, colour = GRAPHITE })
			bar:Destroy()
			play.bars[key] = nil
		end
	end
end

function Plate:_film(dt: number)
	local play, Stage = self.play, self.ctx.Stage
	local was = play.t
	play.t += dt
	local t = play.t
	local function at(moment: number): boolean
		return was < moment and t >= moment
	end
	local rub = if t < LOOKS then 1e3 else 170 * (1 - smooth((t - LOOKS) / (RUBBED - LOOKS))) - 1
	local over = t >= LONG
	self:_draw("line", LINE, (t - 0.6) / (DRAWN - 0.6), if over then -1e4 else rub)
	for i, line in FACE do
		self:_draw("face" .. i, line, (t - DRAWN + 0.9) * 2 - i * 0.4, rub)
	end
	play.scratch = (play.scratch or 0) - dt
	if play.scratch <= 0 and (t > 0.6 and t < DRAWN or t > LOOKS and t < RUBBED) then
		play.scratch = if t < DRAWN then 0.42 else 0.3
		Stage.Sound:Play(
			if t < DRAWN then "sniff" else "sweep",
			{ at = play.foot, pitch = 1.3 + 0.2 * math.sin(t * 7), volume = 0.5 }
		)
	end
	if at(RUNS) then
		Stage.Fx:Burst("stars", self.heel + V(0, 1, 0), { colour = GOLD, size = 1 })
	elseif at(DRAWN) then
		Stage.Sound:Play("surprised", { at = play.foot, pitch = 0.55 })
	elseif at(RUBBED + 0.6) then
		-- The paw taps, and what falls out of it is on your shoulder.
		local paw = self:_point({ 86, 92 })
		Stage.Fx:Burst("stars", paw, { colour = GOLD, size = 5 })
		Stage.Sound:Play("giggle", { at = self.heel, pitch = 0.8 })
		self.spark:Glow()
	end
	if over then
		self:_off()
	end
end

function Plate:_off()
	if self.play then
		for _, bar in self.play.bars do
			bar:Destroy()
		end
		self.play = nil
	end
end

function Plate:Step(dt: number, now: any)
	self.time += dt
	local stand = self.rule.stands[1]
	local pan = V(stand.x, self.height(stand.x, stand.z) + 0.1, stand.z)
	self.things:Put("pan", "painted/print_pan"):At(CFrame.new(pan))
	local paint = now.down["1"] == true and not now.found
	for i, at in self.plates do
		if i ~= WHITE then
			if now.found or now.down["2"] then
				self.coloured[i] = true
			elseif
				paint
				and now.feet
				and V(now.feet.X - at.X, 0, now.feet.Z - at.Z).Magnitude < 14
				and not self.coloured[i]
			then
				self.coloured[i] = true
				self.ctx.Stage.Fx:Burst("paint", at, { colour = TONES[i % #TONES + 1], size = 1 })
				self.ctx.Stage.Sound:Play("plink", { at = at, pitch = 0.8 + 0.05 * (i % ROW) })
			elseif not paint then
				self.coloured[i] = nil
			end
			self.things
				:Put(
					"plate" .. i,
					"painted/print_plate",
					if self.coloured[i] then TONES[i % #TONES + 1] else nil
				)
				:At(CFrame.new(at) * CFrame.Angles(0, i, 0))
		end
	end
	-- From above it looks like all the others, as long as they are white as well.
	local shows = now.found or now.down["2"] == true
	if shows then
		self.things:Drop("plate" .. WHITE)
		self.things:Put("hollow", "painted/print_hollow"):At(CFrame.new(self.heel) * CFrame.Angles(0, 0.4, 0))
	else
		self.things:Drop("hollow")
		self.things:Put("plate" .. WHITE, "painted/print_plate"):At(CFrame.new(self.plates[WHITE]))
	end
	self.ring = (self.ring or 0) - dt
	if now.ready and self.ring <= 0 then
		self.ring = 1.6
		local next_ = if now.down["2"] then 3 elseif now.down["1"] then 2 else 1
		local goal = self.rule.stands[next_]
		self.ctx.Stage.Fx:Wave(V(goal.x, self.heel.Y + 0.4, goal.z), { size = goal.r / 3 })
	end
	if self.play then
		self:_film(dt)
	end
end

function Plate:Clear()
	self:_off()
	self.things:Clear()
	self.coloured = {}
end

return Plate
