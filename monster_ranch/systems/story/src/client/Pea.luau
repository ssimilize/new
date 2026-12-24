--[[
	Pea: the footprint of the Fluff Clouds (lands/fluff.md 7), only as large as a pea, and it lies below eight cushions. The larger you
	are, the more it hurts: a house sits up again, a hill rubs its back and cannot lie there at all. On that side something shines
	through the feathers. A kitten curls up in it, and it fits. The land holds its breath: the whole bed was somebody's bed once. It gets
	up, a finger on its lips, so as not to wake anybody, and goes away on tiptoe, and one of its lights stays under the cushion.

	A show for client/Treads.
]]

local Workspace = game:GetService("Workspace")
local Bits = require(script.Parent.Bits)
local Giant = require(script.Parent.Giant)
local Lights = require(script.Parent.Lights)

local V = Vector3.new
local GOLD = Color3.fromRGB(255, 205, 60)
-- Seconds of the film: it sits up; stands; a light for you; the first step; gone.
local SITS, STANDS, GIVES, GOES, LONG = 1.4, 3.4, 5, 6.4, 14
local LARGE, STEP = 1.25, 0.62 -- its size, and seconds from one toe to the other
local OUCH = { 0.9, 0.55 } -- how the two large ones say it: pitch

local Pea = {}
Pea.__index = Pea

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function Pea.new(shelf: any): any
	local heel, pile = shelf.rule.heel, shelf.rule.stands[1]
	return setmetatable({
		ctx = shelf.ctx,
		parent = shelf.parent,
		rule = shelf.rule,
		spark = shelf.spark,
		heel = V(heel.x, shelf.height(heel.x, heel.z) + 0.25, heel.z),
		pile = V(pile.x, shelf.height(pile.x, pile.z), pile.z),
		things = Bits.things(shelf.ctx.World.Kit, shelf.parent),
		giant = Giant.new(shelf.ctx, shelf.parent),
		lights = Lights.new(shelf.ctx, shelf.parent, shelf.spark),
		time = 0,
	}, Pea)
end

function Pea:Press(n: number)
	local Stage = self.ctx.Stage
	if n <= 2 then
		-- Something down there pricks: the whole pile gives a hop, and on one side it glimmers.
		Stage.Sound:Play("squeak", { at = self.pile, pitch = OUCH[n] })
		Stage.Sound:Play("creak", { at = self.pile, pitch = 0.7, volume = 0.7 })
		Stage.Fx:Burst("feathers", self.pile + V(0, 40 * n, 0), { size = 6 * n })
		Stage.Fx:Burst("dizzy", self.pile + V(0, 60 * n, 0), { size = 4 * n })
		if n == 2 then
			Stage.Camera:Shake(0.25, self.pile)
		end
	end
end

function Pea:Reset()
	self.ctx.Stage.Sound:Play("poof", { at = self.pile, volume = 0.6 })
end

function Pea:Play()
	local eye = if Workspace.CurrentCamera
		then Workspace.CurrentCamera.CFrame.Position
		else self.heel + V(-40, 20, 40)
	local way = V(self.pile.X - eye.X, 0, self.pile.Z - eye.Z)
	way = if way.Magnitude > 1 then way.Unit else V(0, 0, -1)
	self.play = { t = 0, eye = eye, feet = self.pile + way * 70, steps = 0 }
	self.ctx.Stage.Sound:Play("breath", { at = self.heel })
end

function Pea:_tiptoes(dt: number)
	local play, Stage = self.play, self.ctx.Stage
	local was = play.t
	play.t += dt
	local t = play.t
	local function at(moment: number): boolean
		return was < moment and t >= moment
	end
	local up = 0.45 * smooth(t / SITS) + 0.55 * smooth((t - SITS - 0.5) / (STANDS - SITS - 0.5))
	local gone = smooth((t - LONG + 2) / 2)
	-- On tiptoe to the east, where the Moon is: a little up and down, and it looks round after every second step.
	local walk = math.max(0, t - GOES) / STEP
	local step, k = math.floor(walk), walk % 1
	local along = (step + smooth(k)) * 26
	local feet = play.feet + V(along, 9 * math.sin(k * math.pi) * (if walk > 0 then 1 else 0), 0)
	if step > play.steps and gone < 1 then
		play.steps = step
		Stage.Sound:Play("press", { at = feet, pitch = 0.6, volume = 0.35 })
		Stage.Fx:Burst("feathers", V(feet.X, self.pile.Y + 2, feet.Z), { size = 4 })
	end
	local shy = if t > STANDS and t < GOES then math.sin((t - STANDS) / (GOES - STANDS) * 2 * math.pi) else 0
	self.giant:Stand(feet, play.eye, LARGE, 0.22 + 0.78 * math.max(gone, 1 - smooth(t / 0.8)), {
		lean = (if walk > 0 then 5 * math.sin(walk * math.pi) else 0) + 2 * math.sin(t * 1.6),
		nod = shy * 10,
		turn = shy * 12,
		squash = math.max(0.06, up) * (1 + (if walk > 0 then 0.05 * math.sin(k * math.pi) else 0)),
	})
	if at(SITS) then
		Stage.Sound:Play("yawn", { at = play.feet, pitch = 0.55, volume = 0.8 })
	elseif at(GIVES) then
		self.lights:Give(self.giant:Heart(), self.heel, { high = 26, seconds = 1.3, size = 2.2 }, function()
			Stage.Sound:Play("light", { count = 1 })
			Stage.Fx:Burst("stars", self.heel + V(0, 1, 0), { colour = GOLD, size = 1.4 })
			self.spark:Glow()
		end)
	elseif at(GOES - 0.5) then
		Stage.Sound:Play("rustle", { at = play.feet, volume = 0.5 }) -- psst
	end
	if t >= LONG then
		self:_off()
	end
end

function Pea:_off()
	self.play = nil
	self.lights:Clear()
	self.giant:Away()
end

function Pea:Step(dt: number, now: any)
	self.time += dt
	self.lights:Step(dt)
	if self.play then
		self:_tiptoes(dt)
	end
	-- What pricks is seen only by whoever has lain on it.
	local shows = now.found or now.down["2"] == true
	if shows then
		self.things:Put("pea", "fluff/print_pea"):At(CFrame.new(self.heel) * CFrame.Angles(0, -0.8, 0))
		if not now.found or self.play == nil or self.play.t > GIVES + 1.3 then
			local glow = self.things:Put("glow", "toon/print_toe")
			glow:At(CFrame.new(self.heel + V(0, 0.2, 0)), 3.4 / 44)
			glow:Veil(0.35 + 0.15 * math.sin(self.time * 2))
		end
	else
		self.things:Clear()
	end
	self.ring = (self.ring or 0) - dt
	if now.ready and self.ring <= 0 then
		self.ring = 1.8
		if shows then
			self.ctx.Stage.Fx:Wave(self.heel + V(0, 0.3, 0), { size = 2 })
		else
			-- The pile fidgets, as if somebody in it could not find his sleep.
			self.ctx.Stage.Fx:Burst("feathers", self.pile + V(0, 30 + 60 * math.random(), 0), { size = 3 })
		end
	end
end

function Pea:Clear()
	self:_off()
	self.things:Clear()
end

return Pea
