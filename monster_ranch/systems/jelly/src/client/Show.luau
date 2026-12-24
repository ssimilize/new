--[[
	Show: what moves with the beat and what one sees of a bounce. The bubble Medusa blows, the cow on her diving board, rings where
	somebody has touched the skin of a thing.

		local show = Show.new(ctx)
		show:Step(dt, beat, was, held) both only near the lagoon; held = Clock.breath: her bubble is the lagoon, as long as she holds it
		show:Bounced(what)             see Bouncer
		show:Pluck(rib, got)           a rib of the harp
		show:Clear()
]]

local Shared = game:GetService("ReplicatedStorage").Systems.Jelly
local Beat = require(Shared.Beat)
local Clock = require(Shared.Clock)
local Place = require(Shared.Place)

local Show = {}
Show.__index = Show

local HELD = 1.9 -- how much larger than ever her bubble is, with the lagoon in it

local PINK, LEMON, MINT =
	Color3.fromRGB(255, 150, 210), Color3.fromRGB(255, 236, 130), Color3.fromRGB(150, 255, 220)

function Show.new(ctx: any): any
	return setmetatable({ ctx = ctx, theirs = nil }, Show)
end

-- As long as the land puts a bubble and a cow there itself, mine stay away.
function Show:_mine(name: string): boolean
	if not self.theirs then
		self.theirs = {}
		for _, row in self.ctx:Get("Land"):Rows("jelly") do
			if row.recipe == "jelly/cow" then
				self.theirs.cow = true
			elseif
				row.recipe == "jelly/gum" and (row.x - Place.BUBBLE.x) ^ 2 + (row.z - Place.BUBBLE.z) ^ 2 < 9
			then
				self.theirs.gum = true
			end
		end
	end
	return not self.theirs[name]
end

-- One thing of the kit that changes its size every frame.
local function thing(self: any, name: string, cframe: CFrame): any
	local instance = self.ctx.World.Kit:Put(name, cframe, { shadow = false })
	local one = { instance = instance, parts = {} }
	local function read()
		table.clear(one.parts)
		local list = instance:GetDescendants()
		table.insert(list, instance)
		for _, part in list do
			if part:IsA("BasePart") then
				table.insert(one.parts, {
					part = part,
					size = part.Size,
					offset = instance:GetPivot():ToObjectSpace(part.CFrame),
				})
			end
		end
	end
	read()
	one.stop = self.ctx.World.Kit:Watch(instance, read)
	return one
end

local function set(one: any, cframe: CFrame, scale: number)
	if one.instance:IsA("Model") then
		one.instance.WorldPivot = cframe
	end
	for _, row in one.parts do
		row.part.Size = row.size * scale
		row.part.CFrame = cframe * (row.offset.Rotation + row.offset.Position * scale)
	end
end

local function drop(self: any, one: any)
	if one.stop then
		one.stop()
	end
	set(one, one.instance:GetPivot(), 1)
	self.ctx.World.Kit:Drop(one.instance)
end

function Show:_gum(beat: number, was: number, held: number)
	local at = Place.BUBBLE
	if not self.gum then
		self.gum = thing(self, "jelly/gum", CFrame.new(at.x, at.y, at.z))
	end
	local size = Clock.gum(beat)
	local scale = math.max(0.02, size) * at.scale
	-- It trembles before it bursts.
	local fear = math.max(0, size - 0.97) * 30
	scale *= 1 + 0.05 * fear * math.sin(beat * 40)
	-- In the Long Breath it does not burst: it has swallowed the lagoon, and quivers with it.
	scale += (at.scale * HELD * (1 + 0.012 * math.sin(beat * 2.4)) - scale) * held
	set(self.gum, CFrame.new(at.x, at.y - 14 + 19 * scale, at.z), scale)
	if held == 0 and Beat.passed(was, beat, Clock.GUM) then
		local middle = Vector3.new(at.x, at.y, at.z)
		self.ctx.Stage.Fx:Burst("bubbles", middle, { size = 10, colour = PINK })
		self.ctx.Stage.Sound:Play("pop", { at = middle, pitch = 0.5 })
	end
end

function Show:_cow(beat: number, was: number)
	local at = Place.COW
	local home = CFrame.lookAt(Vector3.new(at.x, at.y, at.z), Vector3.new(Place.X, at.y, Place.Z))
		* CFrame.Angles(0, math.pi, 0) -- a front is +z
	if not self.cow then
		self.cow = thing(self, "jelly/cow", home)
	end
	local what, share = Clock.cow(beat)
	local way = Vector3.new(Place.X - at.x, 0, Place.Z - at.z).Unit
	local cframe, scale = home, 1
	if what == "wiggles" then
		cframe = home * CFrame.Angles(0, 0, math.sin(share * 40) * 0.12 * share)
	elseif what == "dives" then
		local out = way * 70 * share
		local up = 60 * 4 * share * (1 - share) - (at.y - 6) * share
		cframe = CFrame.new(out.X, up, out.Z) * home * CFrame.Angles(share * math.pi * 2, 0, 0)
	elseif what == "swims" then
		-- A bubble brings her home.
		local out = way * 70 * (1 - share)
		local up = -(at.y - 6) * (1 - share * share)
		cframe = CFrame.new(out.X, up, out.Z) * home * CFrame.Angles(0, share * 9, 0)
	else
		cframe = home * CFrame.new(0, math.abs(math.sin(beat * math.pi / 2)) * 1.2, 0)
	end
	set(self.cow, cframe, scale)
	local splash = Clock.WIGGLE + Clock.DIVE
	if Beat.passed(was, beat, Clock.COW, splash) then
		local wet = Vector3.new(at.x, 0, at.z) + way * 70
		self.ctx.Stage.Fx:Burst("splash", wet, { size = 30 })
		self.ctx.Stage.Sound:Play("splash", { at = wet, pitch = 0.4 })
		self.ctx.Stage.Camera:Shake(0.4, wet)
	end
end

function Show:Step(_dt: number, beat: number, was: number, held: number)
	if self:_mine("gum") then
		self:_gum(beat, was, held)
	end
	if self:_mine("cow") then
		self:_cow(beat, was)
	end
	local before = self.held or held
	self.held = held
	if before == 0 and held > 0 or before == 1 and held < 1 then
		-- In, and eight minutes later out.
		local mouth = Vector3.new(Place.BUBBLE.x, Place.BUBBLE.y, Place.BUBBLE.z)
		self.ctx.Stage.Sound:Play("breath", { at = mouth, pitch = 0.35, volume = 1.5 })
		self.ctx.Stage.Camera:Shake(0.5, mouth)
	end
	if held == 0 and Beat.passed(was, beat, Clock.PULSE) then
		self.ctx.Stage.Sound:Play("hill.laugh", { at = Vector3.new(Place.X, 40, Place.Z), volume = 0.15 })
	end
end

function Show:Bounced(what: any)
	local Stage = self.ctx.Stage
	local at = Vector3.new(what.x, what.y + 0.3, what.z)
	Stage.Sound:Play(
		"bounce",
		{ pitch = if what.tapped then 1 else 0.75, volume = if what.tapped then 1 else 0.6 }
	)
	if what.tapped then
		Stage.Sound:Note(what.count) -- one note above the last
		Stage.Fx:Burst("ring", at, {
			size = 2 + math.min(what.count, 8),
			colour = if what.count >= 5 then LEMON elseif what.recipe == "water" then MINT else PINK,
		})
		Stage.Buzz("medium")
	else
		Stage.Buzz("light")
	end
end

function Show:Pluck(rib: number, got: any)
	local at = Vector3.new(Place.RIBS[rib], 20, Place.Z + 330)
	self.ctx.Stage.Sound:Note(if got.even then rib + 5 else rib)
	self.ctx.Stage.Fx:Burst(
		"ring",
		at,
		{ size = if got.even then 14 else 8, colour = if got.even then LEMON else PINK }
	)
	if got.song then
		self.ctx.Stage.Sound:Play("call", { land = "jelly", count = 3, at = at })
	end
end

function Show:Clear()
	self.held = nil
	for _, name in { "gum", "cow" } do
		if self[name] then
			drop(self, self[name])
			self[name] = nil
		end
	end
end

return Show
