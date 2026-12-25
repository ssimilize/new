--[[
	Puddle: the footprint of Clay Canyon (lands/clay.md 7). The land is dusty everywhere, only here it is wet, and around it are more prints:
	two hands, two knees, the tip of a nose. Somebody has knelt here to look at himself. Who kneels in them as a house hears two notes, a
	middle one from where the hands were and a small one from the nose; who gives them back sees whose face was in it first. It comes from
	behind, looks whether anybody watches, bows over the water, and for the first time in its life the water is large enough for all of it.
	It smiles, and lets one light drop, plip. That one lies there from now on.

	A show for client/Treads.
]]

local Workspace = game:GetService("Workspace")
local Face = require(script.Parent.Face)
local Giant = require(script.Parent.Giant)
local Lights = require(script.Parent.Lights)
local Thing = require(script.Parent.Minute.Thing)

local V = Vector3.new
local PITCH = { 0.5, 0.75, 1.12 } -- house, horse, kitten
local GOLD = Color3.fromRGB(255, 205, 60)
local LARGE, FACE = 0.34, 0.25
local ASKS = 7 -- seconds from one time the puddle plays its two notes to the next
-- Seconds of the film: it is there; has looked about; bows; the smile; the light; gone.
local THERE, SHY, BOWED, SMILES, DROPS, LONG = 1.3, 3.6, 4.8, 7, 9.4, 13.5

local Puddle = { STANDS = true }
Puddle.__index = Puddle

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function Puddle.new(shelf: any): any
	local heel = shelf.rule.heel
	return setmetatable({
		ctx = shelf.ctx,
		parent = shelf.parent,
		rule = shelf.rule,
		spark = shelf.spark,
		heel = V(heel.x, shelf.height(heel.x, heel.z) + 0.25, heel.z),
		giant = Giant.new(shelf.ctx, shelf.parent),
		lights = Lights.new(shelf.ctx, shelf.parent, shelf.spark),
		glows = {},
		time = 0,
		asked = -ASKS,
	}, Puddle)
end

function Puddle:_place(n: number): Vector3
	local stand = self.rule.stands[n]
	return V(stand.x, self.heel.Y + 0.1, stand.z)
end

function Puddle:_note(n: number, loud: number)
	self.ctx.Stage.Sound:Play("bell", { at = self:_place(n), pitch = PITCH[n], volume = loud })
	self.ctx.Stage.Fx:Wave(self:_place(n), { size = self.rule.stands[n].r / 3 })
end

function Puddle:Press(n: number)
	self:_note(n, 1)
	self.ctx.Stage.Fx:Burst(
		"stars",
		self:_place(n) + V(0, 2, 0),
		{ colour = GOLD, size = 1.4 + self.rule.stands[n].r / 6 }
	)
	self.asked = self.time - ASKS + 1.2 -- and answers soon
end

function Puddle:Reset()
	self.ctx.Stage.Sound:Play("splash", { at = self.heel, pitch = 0.7 })
end

function Puddle:Play()
	local eye = if Workspace.CurrentCamera
		then Workspace.CurrentCamera.CFrame.Position
		else self.heel + V(0, 0, 60)
	local way = V(eye.X - self.heel.X, 0, eye.Z - self.heel.Z)
	way = if way.Magnitude > 1 then way.Unit else V(0, 0, 1)
	self.play = { t = 0, way = way, eye = eye, feet = self.heel - way * 24 - V(0, 6, 0) }
	self.ctx.Stage.Sound:Play("size", { at = self.heel, pitch = 0.7 })
end

function Puddle:_looks(dt: number)
	local play, Stage = self.play, self.ctx.Stage
	local was = play.t
	play.t += dt
	local t = play.t
	local function at(moment: number): boolean
		return was < moment and t >= moment
	end
	local up, over = smooth(t / THERE), smooth((t - LONG + 1.4) / 1.4)
	-- Left, right: nobody watches. Then down on its knees and over the water.
	local shy = if t > THERE and t < SHY then math.sin((t - THERE) / (SHY - THERE) * 2 * math.pi) else 0
	local bow = smooth((t - SHY) / (BOWED - SHY)) * (1 - 0.75 * smooth((t - DROPS - 1.2) / 0.8))
	local glad = if t > SMILES then math.sin((t - SMILES) * 5) * math.min(1, t - SMILES) else 0
	self.giant:Stand(play.feet, play.eye, LARGE, 0.1 + 0.9 * math.max(over, 1 - up), {
		turn = shy * 26,
		nod = shy * -8 + glad * 6,
		bow = bow * 34,
		squash = math.max(0.05, up) * (1 - 0.3 * bow),
	})
	-- What it sees: first a little, then all of itself.
	local seen = smooth((t - BOWED) / 1.2) * (1 - smooth((t - DROPS - 0.7) / 0.5))
	if seen > 0.02 then
		self.face = self.face or Face.new(self.ctx, self.parent)
		local neck = self.heel - play.way * 6 + V(0, 0.2, 0)
		self.face:At(
			Giant.lying(neck, play.way) * CFrame.Angles(0, math.rad(glad * -6), 0),
			FACE * (0.7 + 0.3 * seen)
		)
		self.face:Veil(1 - 0.75 * seen)
	elseif self.face then
		self.face:Destroy()
		self.face = nil
	end
	if at(SHY) then
		Stage.Sound:Play("step", { at = play.feet, pitch = 0.7 })
	elseif at(BOWED) then
		Stage.Fx:Wave(self.heel, { size = 4 })
	elseif at(SMILES) then
		Stage.Sound:Play("giggle", { at = play.feet, pitch = 0.65 })
		Stage.Fx:Burst("hearts", self.heel + V(0, 14, 0), { size = 2 })
	elseif at(DROPS) then
		self.lights:Give(self.giant:Heart(), self.heel, { high = 9, seconds = 0.7, size = 1.8 }, function()
			Stage.Sound:Play("drop", { at = self.heel, pitch = 1.3 })
			Stage.Fx:Burst("splash", self.heel, { size = 2 })
			Stage.Fx:Wave(self.heel, { size = 7 })
			self.spark:Glow()
		end)
	end
	if t >= LONG then
		self:_off()
	end
end

function Puddle:_off()
	self.play = nil
	self.lights:Clear()
	self.giant:Away()
	if self.face then
		self.face:Destroy()
		self.face = nil
	end
end

function Puddle:_glow(n: number, at: Vector3, wide: number, veil: number)
	local glow = self.glows[n]
	if not glow then
		glow = Thing.new(self.ctx.World.Kit, "toon/print_toe", self.parent)
		glow:At(CFrame.new(at), wide / 44)
		self.glows[n] = glow
	end
	glow:Veil(veil)
end

function Puddle:Step(dt: number, now: any)
	self.time += dt
	if not self.water then
		self.water = Thing.new(self.ctx.World.Kit, "clay/print_puddle", self.parent)
		self.water:At(CFrame.new(self.heel))
	end
	self.lights:Step(dt)
	if self.play then
		self:_looks(dt)
	end
	if now.found then
		-- Its light lies in the water.
		if not self.play or self.play.t > DROPS + 0.7 then
			self:_glow(0, self.heel + V(0, 0.15, 0), 5, 0.3 + 0.12 * math.sin(self.time * 1.3))
		end
	elseif now.ready then
		for n, stand in self.rule.stands do
			local lit = now.down[tostring(n)] == true
			self:_glow(
				n,
				self:_place(n),
				stand.r * 1.5,
				if lit then 0.15 else 0.68 + 0.1 * math.sin(self.time * 1.8 - n)
			)
		end
		-- She kneels as a house: it plays what it wants to hear.
		local since = self.time - self.asked
		if now.down["1"] and since >= ASKS then
			self.asked, self.told = self.time, 1
		elseif self.told and since >= 0.55 * self.told then
			self.told += 1
			self:_note(self.told, 0.55)
			if self.told == 3 then
				self.told = nil
			end
		end
	end
	if now.found then
		for n = 1, #self.rule.stands do
			if self.glows[n] then
				self.glows[n]:Destroy()
				self.glows[n] = nil
			end
		end
	end
end

function Puddle:Clear()
	self:_off()
	for n, glow in self.glows do
		glow:Destroy()
		self.glows[n] = nil
	end
	if self.water then
		self.water:Destroy()
		self.water = nil
	end
end

return Puddle
