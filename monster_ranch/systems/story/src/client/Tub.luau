--[[
	Tub: the footprint of Foil Fair (lands/foil.md 7). A small tub in the ground full of rain, and beside it a door frame without a door.
	Somebody had itself measured on it, as children do at home, only that the oldest line is at the top, almost gone, and the newest at the
	bottom: it was proud each time that it had become smaller. Whoever sets a house, a horse and a kitten under the lines sees it once more:
	for one breath the frame is full to the top. Then it gives its lights to somebody beside it who grows and grows, and looks up at somebody
	for the first time in its life. It likes that very much, and has itself measured.

	A show for client/Treads.
]]

local Workspace = game:GetService("Workspace")
local Giant = require(script.Parent.Giant)
local Lights = require(script.Parent.Lights)
local Thing = require(script.Parent.Minute.Thing)

local V = Vector3.new
local LINES = { 26, 8.4, 2.8 } -- how high they are over the stands, for house, horse and kitten
local OLDEST = 96
local PITCH = { 0.5, 0.75, 1.25 }
local GOLD = Color3.fromRGB(255, 205, 60)
local TALL = 166 -- of a Giant at scale 1
-- Seconds of the film: it has risen; the first of its lights goes; one each; measured; over.
local RISEN, GIVES, EACH, LONG = 1.4, 3.1, 0.75, 13.5
local COUNT = 6
local LARGE, HOUSE, SMALL, FRIEND = 104 / TALL, 25 / TALL, 9 / TALL, 58 / TALL

local Tub = { STANDS = true }
Tub.__index = Tub

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function Tub.new(shelf: any): any
	local rule = shelf.rule
	return setmetatable({
		ctx = shelf.ctx,
		parent = shelf.parent,
		rule = rule,
		spark = shelf.spark,
		floor = shelf.height(rule.stands[1].x, rule.stands[1].z) + 0.3,
		giant = Giant.new(shelf.ctx, shelf.parent),
		friend = Giant.new(shelf.ctx, shelf.parent, Giant.FRIEND),
		lights = Lights.new(shelf.ctx, shelf.parent, shelf.spark),
		lines = {},
		glows = {},
		time = 0,
	}, Tub)
end

function Tub:_place(n: number): Vector3
	local stand = self.rule.stands[n]
	return V(stand.x, self.floor, stand.z)
end

-- The middle of the threshold.
function Tub:_door(): Vector3
	return self:_place(1) + V(0, 0, -6)
end

function Tub:_note(n: number)
	self.ctx.Stage.Sound:Play("honk", { at = self:_place(n), pitch = PITCH[n], volume = 0.8 })
end

function Tub:Press(n: number)
	self:_note(n)
	self.ctx.Stage.Fx:Burst(
		"stars",
		self:_door() + V(0, LINES[n], 2),
		{ colour = GOLD, size = 1.5 + LINES[n] / 9 }
	)
end

function Tub:Reset()
	self.ctx.Stage.Sound:Play("bounce", { at = self:_door(), pitch = 0.8 })
end

function Tub:Play()
	self.play = { t = 0, given = 0, landed = 0 }
	for n = 1, 3 do
		self:_note(n)
	end
end

function Tub:_measures(dt: number)
	local play, Stage = self.play, self.ctx.Stage
	local was = play.t
	play.t += dt
	local t = play.t
	local function at(moment: number): boolean
		return was < moment and t >= moment
	end
	local door = self:_door()
	local eye = if Workspace.CurrentCamera
		then Workspace.CurrentCamera.CFrame.Position
		else door + V(0, 0, 90)
	-- They stand where the frame looks, so that it frames them; somebody else waits beside it.
	local feet = door + V(0, 0, 1.5)
	local beside = door + V(if eye.X > door.X then -44 else 44, 0, 8)
	local toward = V(door.X + (eye.X - door.X) * 0.4, 0, eye.Z)
	if at(0.3) then
		Stage.Sound:Play("size", { at = door, pitch = 0.6 })
	elseif at(RISEN) then
		Stage.Fx:Burst("stars", door + V(0, OLDEST, 2), { colour = GOLD, size = 8 })
	end
	while play.given < COUNT and t >= GIVES + play.given * EACH do
		play.given += 1
		play.last = t
		local n = play.given
		self.lights:Give(
			self.giant:Heart(),
			self.friend:Heart(),
			{ high = 26, seconds = 0.6, size = 3.4 },
			function()
				local now = self.play
				if now then
					now.landed, now.took = n, now.t
					Stage.Sound:Play("bell", { at = beside, pitch = 0.6 + 0.1 * n })
				end
			end
		)
	end
	local function between(from: number, to: number, count: number, since: number?): number
		local k = if count == 0 then 0 else count - 1 + smooth((t - (since or t)) / 0.4)
		return from * (to / from) ^ (k / COUNT)
	end
	local large = between(LARGE, HOUSE, play.given, play.last)
	local small = between(SMALL, FRIEND, play.landed, play.took)
	local up = smooth(t / RISEN)
	local done = GIVES + COUNT * EACH + 0.8
	local over = smooth((t - LONG + 1.3) / 1.3)
	-- Up on its toes, to be measured; and then a hop for every bar of being proud.
	local after = t - done
	local hop = if after > 1.6 and after < 4.1 then math.abs(math.sin((after - 1.6) * math.pi / 0.62)) else 0
	local glad = if after > 0 then math.sin(after * 4.6) else 0
	local side = if beside.X > door.X then 1 else -1
	self.giant:Stand(feet + V(0, hop * 5, 0), toward, large, 0.1 + 0.9 * over, {
		-- Looking up at somebody: the whole figure leans back for it.
		nod = if after > 0 then side * 16 * smooth(after / 0.7) + glad * 3 else 0,
		lean = if hop > 0 then glad * 6 else 0,
		squash = math.max(0.05, up) * (1 + 0.08 * hop),
	})
	self.friend:Stand(beside, toward, small, 0.1 + 0.9 * math.max(over, 1 - up), {
		nod = if after > 0 then -side * 15 * smooth(after / 0.7) - glad * 3 else 0,
		lean = if after > 1.6 then -glad * 4 else 0,
		squash = 1 + (if play.took then 0.12 * math.max(0, 1 - (t - play.took) / 0.3) else 0),
	})
	if at(done + 1.5) then -- the new line: it is as small as a house, and how proud it is
		play.proud = true
		Stage.Sound:Play("honk", { at = door, pitch = 1.25 })
		Stage.Fx:Burst("stars", door + V(0, LINES[1], 2), { colour = GOLD, size = 5 })
		Stage.Fx:Burst("hearts", feet + V(0, 22, 0), { size = 3 })
		self.spark:Glow()
	end
	if t >= LONG then
		self:_off()
	end
end

function Tub:_off()
	self.play = nil
	self.lights:Clear()
	self.giant:Away()
	self.friend:Away()
end

function Tub:Step(dt: number, now: any)
	self.time += dt
	self.frame = self.frame
		or Thing.new(self.ctx.World.Kit, "foil/print_frame", self.parent, { shadow = true })
	if not self.stood then
		self.stood = true
		self.frame:At(CFrame.new(self:_door()))
	end
	self.lights:Step(dt)
	if self.play then
		self:_measures(dt)
	end
	if not now.ready and not now.found then
		return
	end
	for n, stand in self.rule.stands do
		local line, glow = self.lines[n], self.glows[n]
		if not line then
			line = Thing.new(self.ctx.World.Kit, "foil/print_line", self.parent)
			line:At(CFrame.new(self:_door() + V(0, LINES[n], 0)))
			glow = Thing.new(self.ctx.World.Kit, "toon/print_toe", self.parent)
			glow:At(CFrame.new(self:_place(n)), stand.r * 1.5 / 44)
			self.lines[n], self.glows[n] = line, glow
		end
		local lit = now.down[tostring(n)] or self.play ~= nil
		local rest = (if now.found then 0.8 else 0.6) + 0.1 * math.sin(self.time * 1.8 + n * 2)
		line:Veil(if lit then 0 else rest)
		glow:Veil(if lit then 0.1 else rest)
	end
end

function Tub:Clear()
	self:_off()
	for _, list in { self.lines, self.glows } do
		for n, thing in list do
			thing:Destroy()
			list[n] = nil
		end
	end
	if self.frame then
		self.frame:Destroy()
		self.frame, self.stood = nil, nil
	end
end

return Tub
