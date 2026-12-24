--[[
	Pond: the second footprint, in Jelly Lagoon (lands/jelly.md 7). Whoever steps into the heel sends one wave round the toes, and three
	of them sound: small, middle, large. Stood upon in that order, each by a body as large as its note is deep, the pond gets up as a
	figure of water, as tall as the sky, and dances; at every step it gives a light away and is a little smaller. The player keeps his hands.

	A show for client/Treads. The recipes of the toes and of whoever dances are in Kit/print.
]]

local Workspace = game:GetService("Workspace")
local Giant = require(script.Parent.Giant)
local Lights = require(script.Parent.Lights)
local Thing = require(script.Parent.Minute.Thing)

local V = Vector3.new
local EACH = 0.42 -- seconds from toe to toe, when the wave runs round
local AGAIN = 14 -- and so long until the pond asks once more
local NOTE = { 12, 7, 0 } -- half tones of the three stands
local RISES, BEAT, STEPS, FALLS = 2.2, 1.35, 7, 1.6 -- seconds, seconds, how many steps it dances, seconds
local LONG = RISES + BEAT * STEPS + FALLS + 1
local GOLD = Color3.fromRGB(255, 205, 60)

local Pond = {}
Pond.__index = Pond

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function Pond.new(shelf: any): any
	return setmetatable({
		ctx = shelf.ctx,
		parent = shelf.parent,
		rule = shelf.rule,
		height = shelf.height,
		giant = Giant.new(shelf.ctx, shelf.parent),
		toes = {},
		lights = Lights.new(shelf.ctx, shelf.parent, shelf.spark),
		time = 0,
		wave = nil, -- seconds since the wave has left the heel
		asked = -AGAIN,
	}, Pond)
end

function Pond:_y(x: number, z: number): number
	return self.height(x, z) + 0.35
end

function Pond:_toe(i: number): Vector3
	local toe = self.rule.toes[i]
	return V(toe.x, self:_y(toe.x, toe.z), toe.z)
end

function Pond:_ring(i: number, loud: number)
	local toe, at = self.rule.toes[i], self:_toe(i)
	self.ctx.Stage.Fx:Wave(at, { size = toe.wide / 4 })
	if toe.stand then
		self.ctx.Stage.Sound:Play(
			"bell",
			{ at = at, pitch = 0.5 * 2 ^ (NOTE[toe.stand] / 12), volume = loud }
		)
		self.ctx.Stage.Fx:Burst("splash", at, { size = toe.wide / 7 })
	end
end

function Pond:Press(n: number)
	for i, toe in self.rule.toes do
		if toe.stand == n then
			self:_ring(i, 1)
			self.ctx.Stage.Fx:Burst(
				"stars",
				self:_toe(i) + V(0, 2, 0),
				{ colour = GOLD, size = toe.wide / 9 }
			)
		end
	end
end

function Pond:Reset()
	self.ctx.Stage.Sound:Play("bounce", { at = V(self.rule.heel.x, 8, self.rule.heel.z), pitch = 0.7 })
end

function Pond:Play()
	self.play = { t = 0, step = 0 }
	self.wave = nil
end

-- ─── It dances ───────────────────────────────────────────────────────────────────────

function Pond:_light(from: Vector3, n: number)
	-- Six go up and far away over the land; the last one is for somebody small, right here in the lagoon.
	local last = n == STEPS
	local a = n * 2.4
	local to = if last
		then V(self.rule.heel.x + 95, 6, self.rule.heel.z - 30)
		else V(self.rule.heel.x + math.cos(a) * 520, 150, self.rule.heel.z + math.sin(a) * 520)
	self.lights:Give(
		from,
		to,
		{ high = if last then 30 else 90, seconds = if last then 2.4 else 2, size = 5 }
	)
end

function Pond:_dances(dt: number)
	local play, Stage = self.play, self.ctx.Stage
	play.t += dt
	local t = play.t
	local feet = V(self.rule.heel.x, self:_y(self.rule.heel.x, self.rule.heel.z) - 1, self.rule.heel.z)
	local eye = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position or feet + V(0, 0, 1)
	local beats = (t - RISES) / BEAT
	local step = math.clamp(math.floor(beats) + 1, 0, STEPS)
	if step > play.step then
		play.step = step
		Stage.Sound:Play("bell", { at = feet, pitch = 0.5 * 2 ^ (({ 0, 7, 12, 4, 7, 12, 16 })[step] / 12) })
		Stage.Fx:Burst("splash", feet + V(step % 2 * 24 - 12, 1, 0), { size = 6 })
		self:_light(self.giant:Heart(), step)
	end
	-- With every light it is smaller; between two of them it sways to the other side and lands softly.
	local gone = math.clamp(beats, 0, STEPS)
	local scale = 1 - 0.72 * (math.floor(gone) + smooth((gone % 1) * 2.2)) / STEPS
	local up = smooth(t / RISES)
	local down = smooth((t - RISES - STEPS * BEAT) / FALLS)
	local swing = if beats > 0 and down == 0 then math.sin(beats * math.pi) else 0
	local hop = if beats > 0 and down == 0 then math.abs(math.sin(beats * math.pi)) else 0
	if up * (1 - down) < 0.02 then
		self.giant:Away()
	else
		self.giant:Stand(feet + V(0, hop * 7 * scale, 0), eye, scale, 0.42 + 0.5 * down, {
			lean = swing * 9,
			nod = swing * -12,
			turn = swing * 14,
			squash = math.max(0.05, up * (1 - 0.95 * down)) * (1 + 0.06 * hop),
		})
	end
	if down > 0 and not play.fell then
		play.fell = true
		Stage.Sound:Play("giggle", { at = feet, pitch = 0.8 })
		Stage.Sound:Play("splash", { at = feet, pitch = 0.6 })
		Stage.Fx:Burst("splash", feet + V(0, 10, 0), { size = 12 })
		Stage.Fx:Wave(feet, { size = 14 })
	end
	if t >= LONG then
		self.giant:Away()
		self.play = nil
	end
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Pond:_waves(dt: number, feet: Vector3?)
	local heel = self.rule.heel
	local inside = feet ~= nil and (feet.X - heel.x) ^ 2 + (feet.Z - heel.z) ^ 2 <= heel.r * heel.r
	if inside and not self.wave and self.time - self.asked >= AGAIN then
		self.asked, self.wave, self.waved = self.time, 0, 0
		self.ctx.Stage.Fx:Wave(V(heel.x, self:_y(heel.x, heel.z), heel.z), { size = 9 })
		self.ctx.Stage.Sound:Play("splash", { at = feet, pitch = 0.8 })
	end
	if self.wave then
		self.wave += dt
		local n = math.min(#self.rule.toes, math.floor((self.wave - 0.7) / EACH) + 1)
		while self.waved < n do
			self.waved += 1
			self:_ring(self.waved, 0.8)
		end
		if self.waved >= #self.rule.toes then
			self.wave = nil
		end
	end
end

function Pond:Step(dt: number, now: any)
	self.time += dt
	self.lights:Step(dt)
	if self.play then
		self:_dances(dt)
	end
	if now.ready then
		self:_waves(dt, now.feet)
	end
	for i, toe in self.rule.toes do
		local thing = self.toes[i]
		if not thing then
			thing = Thing.new(self.ctx.World.Kit, "toon/print_toe", self.parent)
			self.toes[i] = thing
			thing:At(CFrame.new(self:_toe(i)), toe.wide / 44)
		end
		local pressed = toe.stand and (now.down[tostring(toe.stand)] or self.play)
		thing:Veil(
			if pressed then 0.1 else (if now.found then 0.75 else 0.62) + 0.08 * math.sin(self.time * 1.6 + i)
		)
	end
end

function Pond:Clear()
	for i, thing in self.toes do
		thing:Destroy()
		self.toes[i] = nil
	end
	self.lights:Clear()
	self.giant:Away()
	self.wave, self.play = nil, nil
end

return Pond
