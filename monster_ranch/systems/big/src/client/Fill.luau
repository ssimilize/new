--[[
	Fill: several hands in one thing (global Big.fills). The lights fly in from whoever gives them, each in the colour of its hand, ring
	one after the other as ONE row of sounds that climbs, whoever they belong to, and then they circle over the thing. What is still
	missing hangs there as pale ones: one sees that two more would make it a hill. When somebody's time is over they fly back to him.

		local fill = Fill.new(ctx, Big, lights)
		fill:Has(key) -> lights in it | nil, mine      nil = not more than one hand is in it
		fill:Owns(key) -> boolean                      its lights are shown here and nowhere else
		fill:Ahead(key, n)                             so many of mine go in (out: less than 0), the server does not know it yet
		fill:Back(key)                                 it said no
		fill:Last(key) -> user id | nil                who has given last
		fill:Step(dt)

	Whoever came first has gold, the others Light.HANDS in the order in which they came: everybody sees the same colours.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Light = require(ReplicatedStorage.Content.Light)
local Rules = require(ReplicatedStorage.Content.Big)

local Fill = {}
Fill.__index = Fill

function Fill.new(ctx: any, big: any, lights: any): any
	local self = setmetatable({
		ctx = ctx,
		big = big,
		lights = lights,
		shown = {}, -- [key] = { of = { [user] = { n, colour, there } }, order = { user }, count = the last ring, want }
		wait = 0,
	}, Fill) :: any
	local begun = false
	ctx.Store:Watch("global.Big.fills", function(fills)
		fills = fills or {}
		for key, now in fills do
			self:_become(key, now, begun)
		end
		for key in table.clone(self.shown) do
			if not fills[key] and not self.shown[key].ahead then
				self:_become(key, nil, begun)
			end
		end
		begun = true
	end)
	return self
end

function Fill:_state(key: string): any
	return self.ctx.Store:Get("global.Big.fills." .. key)
end

function Fill:Has(key: string): (number?, number)
	local now = self:_state(key)
	if not now then
		return nil, 0
	end
	local mine = 0
	for _, hand in now.hands do
		mine += if hand.user == self.ctx.Player.UserId then hand.n else 0
	end
	return now.has, mine
end

function Fill:Owns(key: string): boolean
	return self.shown[key] ~= nil or self:_state(key) ~= nil
end

function Fill:Last(key: string): number?
	local shown = self.shown[key]
	return shown and shown.last
end

-- A hand's lights in the picture: the colour stays with it as long as the thing is shared.
function Fill:_hand(shown: any, user: number): any
	local hand = shown.of[user]
	if not hand then
		table.insert(shown.order, user)
		hand = { n = 0, there = 0, colour = Light.HANDS[(#shown.order - 1) % #Light.HANDS + 1] }
		shown.of[user] = hand
	end
	return hand
end

function Fill:_fly(key: string, shown: any, user: number, n: number)
	local hand = self:_hand(shown, user)
	hand.n += n
	local thing = self.big:Find(key)
	if not thing then
		hand.there = hand.n
		return
	end
	local Sound = self.ctx.Stage.Sound
	local crown = thing.at + Vector3.new(0, thing.tall * 0.62, 0) -- `at` is its middle
	if n > 0 then
		shown.last = user
		self.lights:Fly({
			from = user,
			to = crown,
			count = n,
			tall = thing.tall,
			colour = hand.colour,
			each = function(count)
				hand.there = math.min(hand.there + count, hand.n)
				local all = 0
				for _, one in shown.of do
					all += one.there
				end
				Sound:Play("light", { count = math.clamp(all, 1, 12), at = crown })
			end,
		})
	elseif n < 0 then
		hand.there = math.min(hand.there, hand.n)
		self.lights:Fly({ from = crown, to = user, count = -n, tall = thing.tall, colour = hand.colour })
		Sound:Play("light.fly", { count = -n, at = crown })
	end
end

function Fill:_become(key: string, now: any, seen: boolean)
	local shown = self.shown[key]
	if not now then
		if shown then
			for user, hand in shown.of do
				if hand.n > 0 then
					self:_fly(key, shown, user, -hand.n)
				end
			end
			self.shown[key] = nil
			self.lights:Ring(key, nil)
		end
		return
	end
	if not shown then
		-- the first of them was in it before anybody else came
		shown = { of = {}, order = {} }
		self.shown[key] = shown
		for index, one in now.hands do
			if index < #now.hands or not seen then
				local hand = self:_hand(shown, one.user)
				hand.n, hand.there = one.n, one.n
			end
		end
	end
	local me, ahead = self.ctx.Player.UserId, shown.ahead
	shown.ahead = nil
	local unknown = shown.of[0]
	for _, one in if unknown then now.hands else {} do
		if one.user ~= me then
			shown.of[0], shown.of[one.user], shown.order[1] = nil, unknown, one.user
			unknown.n, unknown.there = one.n, one.n
			break
		end
	end
	shown.want, shown.has = now.want, now.has
	local there = {}
	for _, one in now.hands do
		there[one.user] = true
		local hand = self:_hand(shown, one.user)
		if hand.n ~= one.n then
			self:_fly(key, shown, one.user, one.n - hand.n)
		end
	end
	for user, hand in shown.of do
		if not there[user] and hand.n > 0 and not (ahead and user == me) then
			self:_fly(key, shown, user, -hand.n)
		end
	end
end

function Fill:Ahead(key: string, n: number)
	local shown = self.shown[key]
	if not shown then
		shown = { of = {}, order = {} }
		self.shown[key] = shown
		-- a friend's are in it, and whose they are is known in a moment: they keep the first colour
		self:_hand(shown, 0)
	end
	shown.ahead = (shown.ahead or 0) + n
	self:_fly(key, shown, self.ctx.Player.UserId, n)
end

function Fill:Back(key: string)
	local shown = self.shown[key]
	local n = shown and shown.ahead
	if n then
		shown.ahead = nil
		self:_fly(key, shown, self.ctx.Player.UserId, -n)
		if not self:_state(key) then
			self.shown[key] = nil
			self.lights:Ring(key, nil)
		end
	end
end

function Fill:Step(dt: number)
	self.wait -= dt
	if self.wait > 0 then
		return
	end
	self.wait = 0.1
	for key, shown in self.shown do
		local thing = self.big:Find(key)
		if thing then
			local colours = {}
			for _, user in shown.order do
				local hand = shown.of[user]
				for _ = 1, hand.there do
					table.insert(colours, hand.colour)
				end
			end
			local missing = if shown.want then Rules.cost(shown.want) - (shown.has or 0) else 0
			self.lights:Ring(key, {
				at = thing.at,
				tall = thing.tall,
				wide = thing.wide,
				colours = colours,
				missing = math.max(missing, 0),
			})
		else
			self.lights:Ring(key, nil)
		end
	end
end

return Fill
