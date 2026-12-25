--[[
	Shade, client: the sheet with the light of his lamp on it, the outline of a beast in it, and the shadow of everybody who stands in the light. The
	shadows do what those before the lamp do: they grow when one goes towards it. One that fits hops.
]]

local Own = game:GetService("ReplicatedStorage").Systems.Dusk.Own
local Rule = require(Own.Shade)

local Shade = {}
Shade.__index = Shade

local C, V = CFrame.new, Vector3.new
local AWAY = C(0, -4000, 0)
local MOST = 8 -- shadows

function Shade.Names(): { string }
	return { "angler/sheet", "angler/beast", "angler/outline" }
end

function Shade.new(ctx: any, ground: any, who: any): any
	local Kit, Life = ctx.World.Kit, ctx.World.Life
	local self =
		setmetatable({ ctx = ctx, ground = ground, who = who, shadows = {}, high = 0, side = 0 }, Shade)
	self.sheet = Kit:Put("angler/sheet", AWAY)
	local function flat(name: string): any
		local thing = Kit:Put(name, AWAY, { shadow = false })
		return { thing = thing, life = Life:Add(thing, { far = 1400 }) }
	end
	self.outline = flat("angler/outline")
	for i = 1, MOST do
		self.shadows[i] = flat("angler/beast")
	end
	return self
end

local function lay(one: any, at: CFrame, wide: number, high: number)
	if one.life then
		one.life:Move(at)
		one.life:Stretch(V(wide / 10, high / 10, 1))
	else
		one.thing:PivotTo(at)
	end
end

function Shade:Step(dt: number, now: number, see: any, up: number)
	local play = see.play
	if see.wish ~= "shade" or not play or up <= 0 then
		self.sheet:PivotTo(AWAY)
		lay(self.outline, AWAY, 10, 10)
		for _, one in self.shadows do
			lay(one, AWAY, 10, 10)
		end
		return
	end
	local x, z = see.x - see.fx * Rule.SHEET, see.z - see.fz * Rule.SHEET
	local y = self.ground(x, z)
	-- Its picture to him. A shadow stands on the lower hem.
	local base = C(x, y - (1 - up) * 130, z) * CFrame.Angles(0, math.atan2(-see.fx, -see.fz), 0)
	self.sheet:PivotTo(base)
	local function on(aside: number, lift: number, out: number): CFrame
		return base * C(aside, 4.5 + lift, -1.9 - out)
	end
	local ease = 1 - math.exp(-dt * 9)
	self.high += (play.high - self.high) * ease
	self.side += (play.side - self.side) * ease
	local breath = 1 + (if play.fits then 0 else 0.02 * math.sin(now * 5))
	lay(self.outline, on(self.side, 0, 0.7), self.high * breath, self.high * breath)
	local n = 0
	for _, me in if see.mood == "wish" then self.who() else {} do
		local aside, high = Rule.cast(see, me.x, me.z, me.size)
		if aside and high and n < MOST then
			n += 1
			local fits = play.fits
				and math.abs(high / play.high - 1) < Rule.EXACT
				and math.abs(aside - play.side) < Rule.ASIDE
			-- What is larger than the sheet is cut off by it.
			high = math.min(high, Rule.HIGH - 10)
			local edge = Rule.WIDE / 2 - high * 0.4
			local hop = if fits then math.abs(math.sin(now * 9)) * high * 0.05 else 0
			lay(
				self.shadows[n],
				on(math.clamp(aside, -edge, edge), hop, 0.1 + n * 0.05),
				high * (if fits then 1.04 else 1),
				high
			)
		end
	end
	for i = n + 1, MOST do
		lay(self.shadows[i], AWAY, 10, 10)
	end
end

function Shade:Pose(how: any, see: any)
	local play = see.play
	if see.wish == "shade" and play then
		how.eyes = V(
			see.x - see.fx * Rule.SHEET - see.fz * play.side * 0.5,
			self.ground(see.x, see.z) + 20 + play.high * 0.5,
			see.z - see.fz * Rule.SHEET + see.fx * play.side * 0.5
		)
	end
end

function Shade:Fact(fact: any)
	if fact.what == "fits" then
		local at = V(fact.x, self.ground(fact.x, fact.z) + 14, fact.z)
		self.ctx.Stage.Fx:Burst("stars", at, { size = 5 })
		self.ctx.Stage.Sound:Play("pop", { at = at, pitch = 1.2 })
	end
end

function Shade:Destroy()
	local Kit = self.ctx.World.Kit
	Kit:Drop(self.sheet)
	Kit:Drop(self.outline.thing)
	for _, one in self.shadows do
		Kit:Drop(one.thing)
	end
end

return Shade
