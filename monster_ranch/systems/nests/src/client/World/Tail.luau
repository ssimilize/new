--[[
	Tail: the egg that hops after me on two feet. When I turn round it stands still, as if it had always stood there. Now and
	then it wishes for somebody of one size to sit on it: a bubble with four paws, the right one is lit.

		local tail = Tail.new(ctx, { line, coat }, at?)      at: where it is met for the first time
		tail:Wish({ size } | false)     tail:Sits(n)     tail:Sat(well)
		tail:Stand(on)              a stray: it does not come along yet
		tail:Step(dt)   tail:Away() -> egg, cframe, k   tail:Destroy()      tail.At = Vector3, its feet
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Sizes = require(ReplicatedStorage.Content.Big)
local Egg = require(script.Parent.Egg)
local Me = require(script.Parent.Me)

type Any = any

local Tail = {}
Tail.__index = Tail

local K = 0.7
local TALL = 2 * K -- from its feet to its middle
local LEG = 0.55
local PAWS = { 15, 20, 26, 33 } -- pixels: kitten, horse, house, hill
local FASTER = 1.25
local PATIENT = 3 -- seconds after it has asked: only then a wrong size is felt

function Tail.new(ctx: Any, row: Any, at: Vector3?): Any
	local feet = Me.feet(ctx) or CFrame.new()
	local start = at or (feet * CFrame.new(0, 0, 7)).Position
	local self: Any = setmetatable({
		_ctx = ctx,
		_turn = 0,
		_hop = 0,
		_speed = 0,
		_still = 0,
		At = start,
		Line = row.line,
		Egg = Egg.new(ctx, { line = row.line, coat = row.coat, boots = true }),
	}, Tail)
	self.Egg:Look(false, 1) -- it has a hole already: it looks
	return self
end

function Tail:Stand(on: boolean)
	self._stray = on
end

function Tail:Sits(n: number)
	if n ~= self._sits then
		self._sits = n
		self.Egg:Shake(0.06 * n)
	end
end

function Tail:Wish(wish: any)
	local size
	size = wish and wish.size
	if size == self._wish then
		return
	end
	self._wish, self._asked = size, 0
	if self._bubble then
		self._bubble()
		self._bubble = nil
	end
	if not size then
		return
	end
	local ctx = self._ctx
	local UI = ctx.UI
	ctx.Stage.Sound:Play("asks", { at = self.Egg.Host, pitch = 1.4 })
	self.Egg:Hop(0.8)
	self._bubble = UI.Mount(nil, function()
		local paws = {}
		-- The one I ride in its four sizes, when the screen can cut it out.
		local Hud = self._ctx:Get("Hud")
		local lead = Hud and Hud:Lead()
		for index, pixels in PAWS do
			local lit = index == size + 1
			table.insert(
				paws,
				if lead and lead.line
					then Hud.Kit.Outline({
						Line = lead.line,
						Form = index,
						Size = pixels + 4,
						State = if lit then "now" else "chalk",
						LayoutOrder = index,
					})
					else UI.Icon("paw", { Size = pixels, Shadow = not lit, LayoutOrder = index })
			)
		end
		return UI.Bubble({
			At = self.Egg.Host,
			Up = 1.6,
			Size = Vector2.new(134, 52),
			Children = {
				UI.Row({ Gap = 4, Size = UDim2.fromScale(1, 1), Align = "center", Children = paws }),
			},
		})
	end)
end

-- Somebody sat on it long enough, or nobody did.
function Tail:Sat(well: boolean)
	local ctx, egg = self._ctx, self.Egg
	if well then
		egg:Squash(-5)
		egg:Hop(1.1)
		ctx.Stage.Sound:Play("purr", { at = egg.Host, pitch = 1.2 })
		ctx.Stage.Fx:Burst("feathers", egg.Host, { size = 0.9 })
		ctx.Stage.Fx:Burst("hearts", egg.Host, { size = 0.8 })
	else
		-- It is not cross. It shakes itself and hops on.
		egg:Kick(1)
		ctx.Stage.Sound:Play("yawn", { at = egg.Host, pitch = 1.5, volume = 0.6 })
	end
end

function Tail:Step(dt: number)
	local ctx, egg = self._ctx, self.Egg
	local feet = Me.feet(ctx)
	if not feet or dt <= 0 then
		return
	end
	dt = math.min(dt, 0.1)
	local me = feet.Position
	local way = (me - self.At) * Vector3.new(1, 0, 1)
	local far = way.Magnitude
	local apart = 5.5 + Me.studs(ctx) * 0.55
	-- She looks at it: she has turned round.
	local seen = far > 0.1 and feet.LookVector:Dot(-way.Unit) > 0.35 and far < apart * 3
	self._still = if seen then 0.6 else math.max(0, self._still - dt)
	local want = 0
	if not self._stray and self._still <= 0 and far > apart then
		want = math.clamp((far - apart) * 3, 0, 90) * FASTER
	end
	if far > 260 and not self._stray then
		-- She has flown or run through a dream: it is there first, as always.
		self.At = me - (if far > 0.1 then way.Unit else Vector3.zAxis) * apart
		ctx.Stage.Fx:Burst("dust", self.At, { size = 0.6 })
	elseif want > 0 then
		self.At += way.Unit * math.min(want * dt, far - apart)
	end
	self._speed += (want - self._speed) * math.min(1, dt * (if want == 0 then 26 else 6))
	if self._speed > 1 then
		self._hop += dt * (4 + math.min(self._speed, 60) * 0.12)
		if self._hop >= 1 then
			self._hop %= 1
			egg:Squash(-1.4)
			ctx.Stage.Sound:Play("tap", { at = egg.Host, pitch = 1.3 + 0.2 * math.random(), volume = 0.3 })
		end
	else
		self._hop = 0
	end
	local goal = if far > 0.1 then math.atan2(way.X, way.Z) else self._turn
	local turn = (goal - self._turn + math.pi) % (2 * math.pi) - math.pi
	self._turn += turn * math.min(1, dt * 8)
	local high = 4 * self._hop * (1 - self._hop) * math.min(1.6, 0.5 + self._speed * 0.03)
	local y = Me.floor(ctx, self.At.X, self.At.Z)
	self.At = Vector3.new(self.At.X, y, self.At.Z)
	egg.Quiet = seen -- caught: not a move
	egg:Walk(self._speed)
	local hero = Me.hero(ctx)
	egg:Gaze(if seen then nil elseif hero then hero:Head().Position else me)
	-- Beside somebody of the wrong size: too little of her is cold, too much of her is hot.
	local wish, feels = self._wish, 0
	if wish then
		self._asked += dt
		local size, studs = 0, Me.studs(ctx)
		for index, row in Sizes.SIZES do
			size = if studs >= row.studs then index - 1 else size
		end
		if self._asked > PATIENT and far < apart * 2.2 then
			feels = math.sign(size - wish)
		end
	end
	egg:Feel(feels)
	egg:Step(dt)
	egg:Place(
		CFrame.new(self.At + Vector3.new(0, high + TALL + LEG * K, 0)) * CFrame.Angles(0, self._turn, 0),
		K
	)
end

function Tail:Away(): (Any, CFrame, number)
	local egg = self.Egg
	self.Egg = nil
	self:Destroy()
	return egg, egg._base, K
end

function Tail:Destroy()
	self:Wish(nil)
	if self.Egg then
		self.Egg:Destroy()
		self.Egg = nil
	end
end

return Tail
