--[[
	Meal: a food pulled to a pet. She smells it from afar; over her it grows as big as she needs. Then she eats it bite by bite, or
	she loves it and dances, or she makes a face and out it comes again, and somebody who likes it is there already.
]]

local replicated = game:GetService("ReplicatedStorage")
local DecorRules = require(replicated.Systems.Decor.Rules)

local Aim = require(script.Parent.Aim)

local Meal = {}
Meal.__index = Meal

local FLAT = Vector3.new(1, 0, 1)
local BITE = 0.55
local PINK, GREEN = Color3.fromRGB(255, 140, 190), Color3.fromRGB(150, 214, 92)
local ALL = 30 -- seconds of a guest who was called for a bite

function Meal.new(hand: any, row: any)
	local self = setmetatable({
		hand = hand,
		ctx = hand.ctx,
		crew = hand.crew,
		row = row,
		flying = {},
		size = 0.62,
		over = nil,
	}, Meal)
	self.crew:Watch(function()
		return hand.plot * (self.at or hand:Rest())
	end)
	return self
end

-- How big a bite for this body: a crumb for nobody, a car for a giant.
local function portion(body: any): number
	return math.clamp(body.height * 0.13, 0.4, 5)
end

function Meal:_bodies(): { [string]: any }
	local Decor = self.ctx:Get("Decor")
	local cast = Decor and Decor:Cast()
	return if cast then cast:Bodies() else {}
end

function Meal:_drag(ground: Vector3, at: Vector2?)
	self.finger, self.ground = at, ground
	if not self.hand.thing then
		self.over = nil
		return
	end
	local line = at and Aim.pet(self.hand.plot, at, self:_bodies())
	if line ~= self.over then
		self.over = line
		if line then
			self.ctx.Stage.Sound:Play("tick", { pitch = 1.4, volume = 0.5 })
			local member = self.crew.all[line]
			if member and not member:Gone() then
				member.body:Mood("hungry")
			end
		end
	end
end

function Meal:Down(ground: Vector3, at: Vector2?)
	self.pulled = true
	self:_drag(ground, at)
end
function Meal:Move(ground: Vector3, at: Vector2?)
	self:_drag(ground, at)
end
function Meal:Up(ground: Vector3, at: Vector2?)
	self:_drag(ground, at)
	local line = self.over
	if not at then
		-- A key: whoever sits nearest and has nothing to do.
		local member = self.crew:Near(self.hand.look, true)
		line = member and member.line
	end
	self.pulled, self.over, self.finger = false, nil, nil
	if line and self.hand.thing then
		self:Feed(line)
		self.hand:Learned()
	end
end

-- ─── She has it ──────────────────────────────────────────────────────────────────────

-- From here to there in so many seconds; `size` from and to.
function Meal:_toss(
	one: any,
	from: Vector3,
	to: any,
	seconds: number,
	high: number,
	size: { number },
	done: () -> ()
)
	one.t, one.seconds, one.from, one.to, one.high, one.size, one.done =
		0, seconds, from, to, high, size, done
end

function Meal:_drop(one: any)
	local index = table.find(self.flying, one)
	if index then
		table.remove(self.flying, index)
		one.gone = true
		if one.thing then
			self.hand:Drop(one.thing)
			one.thing = nil
		end
	end
end

local function resize(self: any, one: any, size: number)
	local wanted = math.max(0.05, math.round(size * 12) / 12)
	if one.shown ~= wanted then
		one.shown = wanted
		if one.thing then
			self.hand:Drop(one.thing)
		end
		one.thing = self.hand:Put(self.hand.recipe, wanted)
	end
end

function Meal:Feed(line: string)
	local member = self.crew:Call(line, ALL)
	if not member then
		return
	end
	local hand, from = self.hand, self.at or self.hand:Rest()
	hand:Empty()
	hand:Fill(0.7)
	local one: any = { line = line }
	table.insert(self.flying, one)
	member:Hold(8)
	member.body:Stop()
	member.body:Face(workspace.CurrentCamera.CFrame.Position)
	self:_toss(
		one,
		from,
		function()
			return if member:Gone() then from else member:Mouth()
		end,
		0.32,
		1.5,
		{ 0.62, portion(member.body) },
		function()
			self:_taste(one, member)
		end
	)
	resize(self, one, 0.62)
end

function Meal:_taste(one: any, member: any)
	if member:Gone() then
		self:_drop(one)
		return
	end
	local taste = DecorRules.taste(member.line, self.row.id)
	self.ctx.Cue:Publish("Ate", member.line, self.row.id, taste)
	if taste == "no" then
		self:_refuse(one, member)
	else
		self:_eat(one, member, taste)
	end
end

function Meal:_eat(one: any, member: any, taste: string)
	local body, Stage = member.body, self.ctx.Stage
	local bites, big = self.row.bites, portion(body)
	one.hold = member
	member:Hold(bites * BITE + 4)
	member:Do("eat", { seconds = bites * BITE })
	one.bites = {
		left = bites,
		next = 0.12,
		bite = function(left: number)
			body:Gulp(0.7)
			body:Squash(0.12)
			local mouth = body:Anchor("mouth").WorldPosition
			Stage.Fx:Burst("crumbs", mouth, { size = math.max(0.5, big) })
			Stage.Sound:Play("eat", { at = mouth, line = member.line, kg = body.kg })
			resize(self, one, big * left / bites)
			if left == 0 then
				self:_drop(one)
				self:_happy(member, taste)
			end
		end,
	}
end

function Meal:_happy(member: any, taste: string)
	local body, Stage = member.body, self.ctx.Stage
	local head = body:Anchor("head")
	local size = math.clamp(body.height / 6, 0.6, 5)
	body:Mood(if taste == "love" then "excited" else "happy")
	Stage.Fx:Burst("hearts", head, { size = size * (if taste == "love" then 1.6 else 0.8) })
	if taste ~= "love" then
		member:Hold(1.4)
		member:Do("cheer")
		member:Say("happy")
		return
	end
	member:Hold(4)
	member:Say("proud")
	member:Do("jump", { to = member:At() * FLAT, height = 2 + body.height * 0.5, seconds = 0.6 }, function()
		member:Do("dance", { seconds = 2.4 })
	end)
	Stage.Buzz("medium")
	local loved = self.ctx.Store:Get("profile.Decor.loved") or {}
	Stage.Fx:Pop(self.ctx.UI.Say("Favourite!"), head.WorldPosition + Vector3.new(0, size, 0), {
		colour = PINK,
		size = 1.5,
		life = 2,
	})
	if loved[member.line] == nil then
		local line, food = member.line, self.row.id
		task.spawn(function()
			local ok, data = self.ctx:Get("Decor"):Treat(line, food)
			if ok and data.first then
				self.ctx.Stage.Sound:Play("unlock")
				self.ctx.UI.Toast({
					Text = { "You found what she loves: %s", self.ctx.UI.Say(self.row.name) },
					Icon = "heart",
					Kind = "good",
				})
			end
		end)
	end
end

-- Out it comes. No tears: somebody else is glad.
function Meal:_refuse(one: any, member: any)
	local body, Stage = member.body, self.ctx.Stage
	one.hold = member
	member:Hold(3)
	member:Do("eat", { seconds = 0.5 }, function()
		if one.gone then
			return
		end
		one.hold = nil
		body:Mood("sad")
		member:Say("surprised")
		Stage.Sound:Play("splat", { at = body.place.Position, pitch = 1.4 })
		Stage.Fx:Pop(self.ctx.UI.Say("Yuck!"), body:Anchor("head").WorldPosition + Vector3.new(0, 1, 0), {
			colour = GREEN,
			size = 1.3,
			life = 1.3,
		})
		member:Do("shake", nil, function()
			body:Mood("happy")
		end)
		local out = self.hand.plot:VectorToObjectSpace(body.place.LookVector) * FLAT
		local lies = member:At() * FLAT + out * (5 + body.height * 0.5) + Vector3.new(0, 0.1, 0)
		local size = math.min(1, one.shown)
		self:_toss(one, member:Mouth(), lies, 0.55, 4, { size, size }, function()
			Stage.Sound:Play("bump", { at = self.hand.plot * lies })
			one.lies, one.t = lies, 0
			for _, other in self.crew:Free() do
				if DecorRules.taste(other.line, self.row.id) ~= "no" then
					other:Hold(6)
					other:Run(lies, function()
						if not one.gone and one.lies then
							one.lies = nil
							self:_eat(one, other, DecorRules.taste(other.line, self.row.id))
						end
					end)
					return
				end
			end
		end)
	end)
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Meal:Step(dt: number): CFrame?
	local hand = self.hand
	for index = #self.flying, 1, -1 do
		local one = self.flying[index]
		if not one then
			continue
		end
		if one.hold then
			one.age = (one.age or 0) + dt
			if one.hold:Gone() or one.age > 9 then
				self:_drop(one)
				continue
			end
			if one.thing then
				one.thing:PivotTo(CFrame.new(hand.plot * one.hold:Mouth()) * one.hold.body.place.Rotation)
			end
			local bites = one.bites
			if bites then
				bites.next -= dt
				if bites.next <= 0 then
					bites.next = BITE
					bites.left -= 1
					bites.bite(bites.left)
				end
			end
		elseif one.lies then
			one.t += dt
			if one.t > 7 then
				self.ctx.Stage.Fx:Burst("smoke", hand.plot * one.lies, { size = 0.5 })
				self:_drop(one)
			end
		elseif one.done then
			one.t += dt
			local share = math.min(1, one.t / one.seconds)
			local to = if type(one.to) == "function" then one.to() else one.to
			local at = one.from:Lerp(to, share) + Vector3.new(0, 4 * one.high * share * (1 - share), 0)
			resize(self, one, one.size[1] + (one.size[2] - one.size[1]) * share)
			one.thing:PivotTo(hand.plot * CFrame.new(at) * CFrame.Angles(share * 6, math.pi, 0))
			if share >= 1 then
				local done = one.done
				one.done = nil
				done()
			end
		end
	end
	if self.pulled and self.finger and hand.thing then
		self.at = hand:Rest(self.finger, 9)
		local lean = if self.over then math.sin(hand.clock * 18) * 0.12 else 0
		return CFrame.new(self.at) * CFrame.Angles(0, math.pi, lean)
	end
	self.at = nil
	return nil
end

function Meal:Clear()
	self.crew:Watch(nil)
	for _, one in table.clone(self.flying) do
		self:_drop(one)
	end
end

return Meal
