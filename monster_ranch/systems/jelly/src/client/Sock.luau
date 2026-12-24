--[[
	Sock: the sock in the jar of the hippo, and the toe of the day in it (shared/Toe). A gumdrop under it hops a kitten on the beat; a
	tap in time throws her up to the toe, and when it is out just then she tickles it.

		local sock = Sock.new(ctx)
		sock:Step(at, beat)                    every frame near the lagoon
		sock:Under(x, z, top) -> y, recipe | nil       what lies there inside; nil: I am not in there
		sock:Aim(recipe, tapped) -> { x, y, z, high, exact } | nil
		sock:In() -> boolean                   sock:Clear()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Jelly
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Jar = require(script.Parent.Jar)
local Place = require(Shared.Place)
local Toe = require(Shared.Toe)

local Sock = {}
Sock.__index = Sock

local V, CF = Vector3.new, CFrame.new
local GUM = { x = 30, r = 6, high = 3.2, scale = 0.32 }
local FOOT = { from = -5, to = 18, r = 7 } -- of the sock, along x: one walks round it
local IN, OUT = V(17, 8, 0), V(25, 16, 0) -- the middle of the toe, over the plate
local TIP = V(30, 23, 0)
local COLOURS = {
	Color3.fromRGB(255, 92, 122),
	Color3.fromRGB(255, 200, 70),
	Color3.fromRGB(110, 232, 150),
	Color3.fromRGB(90, 190, 255),
	Color3.fromRGB(226, 120, 255),
}

local function within(x: number, z: number): (number?, string?)
	local r2 = ((x - GUM.x) ^ 2 + z * z) / (GUM.r * GUM.r)
	if r2 < 1 then
		return Jar.FLOOR + GUM.high * math.sqrt(1 - r2 * 0.8), "jelly/gum"
	end
	return nil, nil
end

local function wall(x: number, z: number, r: number): (number, number)
	local nearest = math.clamp(x, FOOT.from, FOOT.to)
	local dx, dz = x - nearest, z
	local far, least = math.sqrt(dx * dx + dz * dz), FOOT.r + r
	if far >= least then
		return x, z
	elseif far < 1e-3 then
		return nearest, least
	end
	return nearest + dx / far * least, dz / far * least
end

function Sock.new(ctx: any): any
	local self = setmetatable({ ctx = ctx, run = Toe.new(), laughs = -math.huge }, Sock)
	self.jar = Jar.new(ctx, Place.HIPPO, {
		id = "jelly_sock",
		within = within,
		wall = wall,
		went = function()
			self.run = Toe.new()
		end,
	})
	return self
end

function Sock:In(): boolean
	return self.jar.inside
end

function Sock:Under(x: number, z: number, top: number): (number?, string?)
	return self.jar:Under(x, z, top)
end

function Sock:Aim(recipe: string, tapped: boolean): any
	if not self:In() or recipe ~= "jelly/gum" then
		return nil
	end
	local to = self.jar:Frame() * V(GUM.x, Jar.FLOOR + GUM.high, 0)
	return { x = to.X, y = to.Y, z = to.Z, high = if tapped then Toe.HIGH else Toe.HOP, exact = true }
end

function Sock:_build(frame: CFrame, n: number)
	local Kit = self.ctx.World.Kit
	self.toe = Kit:Put("jelly/toe_" .. n, frame * CF(IN), { shadow = false })
	self.n = n
	self.things = {
		self.toe,
		Jar.door(Kit, frame),
		Kit:Put(
			"jelly/gum",
			frame * CF(GUM.x, Jar.FLOOR + GUM.high - 19 * GUM.scale, 0),
			{ scale = GUM.scale, shadow = false }
		),
	}
end

function Sock:_tickled(count: number, beat: number)
	local frame, Stage = self.jar:Frame(), self.ctx.Stage
	local at = frame * TIP
	Stage.Sound:Note(count + 2)
	Stage.Buzz("light")
	Stage.Fx:Burst("ring", at, { size = 2, colour = COLOURS[self.n] })
	if count < Toe.TICKLES then
		Stage.Sound:Play("giggle", { at = at, pitch = 0.8 + 0.12 * count, volume = 0.6 })
		return
	end
	self.laughs = beat
	Stage.Sound:Play("giggle", { at = at, pitch = 0.45, volume = 1.2 })
	Stage.Camera:Shake(0.25, at)
	Stage.Fx:Burst("bubbles", at, { size = 6, colour = COLOURS[self.n] })
	Stage.Fx:Burst("bubbles", frame * V(0, 118, 34), { size = 8, colour = COLOURS[self.n] }) -- he feels it too
	Stage.Fx:Pop(
		self.ctx.UI.Say("HEE HEE HEE!"),
		at + V(0, 4, 0),
		{ colour = COLOURS[self.n], size = 1.6, life = 1.4 }
	)
	task.spawn(function()
		self.ctx.Net:Request("Toe")
	end)
end

function Sock:Step(at: Vector3, beat: number)
	local mine = self.jar:Step(at)
	if not mine then
		self:Clear()
		return
	end
	local frame = self.jar:Frame()
	local n = Toe.today(Calendar.day(self.ctx:Now()))
	if n ~= self.n then
		self:_drop()
		self:_build(frame, n)
	end
	local out = Toe.out(n, beat)
	local since = beat - self.laughs
	local wild = if since >= 0 and since < 4 then 1 - since / 4 else 0
	local bend = math.sin(beat * 26) * (0.35 * wild + 0.04 * out)
	self.toe:PivotTo(
		frame
			* CF(IN:Lerp(OUT, math.max(out, math.min(1, wild * 3))))
			* CFrame.Angles(0, 0, bend - math.atan2(OUT.X - IN.X, OUT.Y - IN.Y))
	)
	if
		self:In()
		and mine.Y >= Jar.FLOOR + GUM.high + Toe.REACH - 0.4
		and (mine.X - GUM.x) ^ 2 + mine.Z ^ 2 < GUM.r * GUM.r
	then
		local count = Toe.tickle(self.run, n, beat)
		if count then
			self:_tickled(count, beat)
		end
	end
end

function Sock:_drop()
	if self.things then
		for _, thing in self.things do
			self.ctx.World.Kit:Drop(thing)
		end
		self.things, self.toe, self.n = nil, nil, nil
	end
end

function Sock:Clear()
	self.jar:Leave()
	self:_drop()
end

return Sock
