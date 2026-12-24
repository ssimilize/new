--[[
	Light: the ledger of a night. Every light is in a thing, in a hand, in the air, in a sack or in the Baron's cart, and their sum never
	changes: that sum is the home, there is no other score. Pure; the server keeps one, the lab as well. It never writes into the home.

	  Light.awake(lights of the home, guests, night?) -> n    how many are awake tonight (the giant lends a small home some; one more from
	                                                      night 25, two from 50)
	  Light.new({ hands = { [user] = lights }, things = { [id] = natural size | { natural, size = as it stands there, cap } } }) -> book
	  book.things[id] = { natural, size, lights, awake, by = whose light it is | nil, coming = lights on their way to it }
	  book.hands[user]  book.sacks[who]  book.cart  book.air = { { at, to, lights, size, by } }

	  book:Draw(by, from, to, size, now) -> flight | nil, why      from, to = id of a thing | "me"; size = what `to` shall be (0..3)
	        into "me" it is there at once. why = "none" nothing in it | "same" | "short" not enough light | "thing"
	  book:Shrink(by, id) -> boolean        its light flies back to whose it is, it is a kitten and awake (unless it is one by nature)
	  book:Land(now) -> { { id, size } }    what has arrived since
	  book:Suck(id, who) -> lights          out of a thing, one size down, into his sack        book:Grab(user, who) out of a hand
	  book:Burst(who, user) -> lights       he laughs: all of it into a hand                    book:Cart(who) he is home with it
	  book:Tip(user) -> lights              the machine laughs: the cart into a hand            book:Take(id) -> lights   the machine's own grip
	  book:Join(user, lights)   book:Leave(user, brought, heir) -> lights she takes with her
	  book:Strange(user, on)                she is a stranger: her fingers move her own light and nobody else's
	  book:Sum() == book.total, always   book:Home() = all that is neither in a sack nor in the cart

	What it costs to be awake: 0, 1, 3, 8. A thing that is a kitten by nature costs one light too; what one shrinks on purpose is free.
	Whose light it is, only she pulls it out for herself; anybody may shrink it, then it flies to her. Not a stranger (why = "theirs"):
	she lights what sleeps and has no light yet, and what she lets go of is as it was before her.
]]

local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Rules = require(script.Parent.Rules)

local Light = {}
Light.__index = Light

function Light.awake(home: number, guests: number, night: number?): number
	return math.min(Rules.AWAKE, home + Rules.LENT)
		+ math.min(2, (night or 1) // 25)
		+ Rules.GUEST * math.clamp(guests, 0, Rules.RIDERS - 1)
end

function Light.price(natural: number, size: number): number
	return if size == 0 then (if natural == 0 then 1 else 0) else Big.cost(size)
end
local price = Light.price

function Light.new(options: any): any
	local self: any =
		setmetatable({ things = {}, hands = {}, sacks = {}, cart = 0, air = {}, strange = {} }, Light)
	for user, lights in options.hands do
		self.hands[user] = lights
	end
	for id, row in options.things do
		local thing = if type(row) == "table" then row else { natural = row }
		self.things[id] = {
			natural = thing.natural,
			size = thing.size or thing.natural,
			cap = thing.cap or 3,
			lights = 0,
			awake = false,
			coming = 0,
		}
	end
	self.total = self:Sum()
	return self
end

function Light:Sum(): number
	local sum = self:Home() + self.cart
	for _, lights in self.sacks do
		sum += lights
	end
	return sum
end

function Light:Home(): number
	local sum = 0
	for _, thing in self.things do
		sum += thing.lights
	end
	for _, lights in self.hands do
		sum += lights
	end
	for _, one in self.air do
		sum += one.lights
	end
	return sum
end

-- As large as its light lets it be, `want` at most; what is left over goes back into the hand it came from.
local function settle(self: any, thing: any, want: number)
	local size = math.min(want, Big.sizeOf(thing.lights))
	local cost = price(thing.natural, size)
	if thing.lights < cost then -- a kitten by nature without its one light: it sleeps
		size, cost, thing.awake = thing.natural, 0, false
	else
		thing.awake = true
	end
	local rest = thing.lights - cost
	thing.size, thing.lights = size, cost
	if rest > 0 then
		self.hands[thing.by] += rest
	end
	if thing.lights == 0 and thing.coming == 0 then
		thing.by = nil
	end
end

function Light:Strange(user: any, on: boolean)
	self.strange[user] = if on then true else nil
end

function Light:Shrink(by: any, id: any): boolean
	local thing = self.things[id]
	local strange = self.strange[by]
	if strange and thing and thing.by ~= by then
		return false
	end
	if not thing or thing.coming > 0 or thing.lights == 0 and (thing.size == 0 or not self.hands[by]) then
		return false
	end
	if thing.lights > 0 then
		self.hands[thing.by or by] += thing.lights
		thing.lights = 0
	end
	thing.by = nil
	if strange then
		thing.size, thing.awake = thing.natural, false
	else
		thing.size, thing.awake = 0, thing.natural > 0
	end
	return true
end

function Light:Draw(by: any, from: any, to: any, size: number, now: number): (any, string?)
	local hands = self.hands
	local giver, taker = self.things[from], self.things[to]
	if hands[by] == nil or from == to or from ~= "me" and not giver or to ~= "me" and not taker then
		return nil, "thing"
	end
	if self.strange[by] then
		for _, thing in { giver or false, taker or false } do
			if thing and thing.by ~= by and (thing.by ~= nil or thing.awake) then
				return nil, "theirs"
			end
		end
	end
	if to == "me" then
		local lights, whose = giver.lights, giver.by
		if lights == 0 or not self:Shrink(by, from) then
			return nil, "none"
		end
		return { at = now, to = "me", lights = lights, size = 0, by = whose }
	end
	-- What lies in it already counts when it is mine; somebody else's flies back to her.
	local own = if taker.by == nil or taker.by == by then taker.lights + taker.coming else 0
	if taker.coming > 0 and taker.by ~= by then
		return nil, "same"
	end
	local can = hands[by] + (if giver and giver.by == by then giver.lights else 0)
	local want = math.clamp(size, 0, taker.cap)
	while want > 0 and price(taker.natural, want) > own + can do
		want -= 1 -- not enough for a hill: then a house
	end
	local need = price(taker.natural, want) - own
	if need <= 0 then
		return nil, if want < size then "short" else "same"
	elseif need > can then
		return nil, "short"
	end
	if taker.by ~= nil and taker.by ~= by then
		hands[taker.by] += taker.lights
		taker.lights = 0
		taker.size = 0
	end
	-- First out of the thing one pulls at, then out of the hand.
	local out = 0
	if giver and giver.by == by then
		out = math.min(need, giver.lights)
		giver.lights -= out
		settle(self, giver, giver.size)
	end
	hands[by] -= need - out
	taker.by = by
	taker.coming += need
	local flight =
		{ at = now + Rules.FLY[1] + Rules.FLY[2] * need, to = to, lights = need, size = want, by = by }
	table.insert(self.air, flight)
	return flight
end

function Light:Land(now: number): { any }
	local list, still = {}, {}
	table.sort(self.air, function(a, b) -- what was sent first is there first
		return a.at < b.at
	end)
	for _, one in self.air do
		if one.at > now then
			table.insert(still, one)
		else
			local thing = self.things[one.to]
			thing.coming -= one.lights
			thing.lights += one.lights
			thing.by = one.by
			settle(self, thing, one.size)
			table.insert(list, { id = one.to, size = thing.size })
		end
	end
	self.air = still
	return list
end

-- One size down: that is what comes out, for a hose as for the machine.
local function down(thing: any): number
	local was = thing.lights
	if was == 0 then
		return 0
	end
	local size = if was > 1 then Big.sizeOf(was - 1) else 0
	thing.lights = if was > 1 then Big.cost(size) else 0
	thing.size = size
	if thing.lights == 0 then
		thing.awake = thing.natural > 0
		thing.by = if thing.coming > 0 then thing.by else nil
	end
	return was - thing.lights
end

-- A guest hangs her lantern on the fence, and takes it with her: what is hers in hand, air and things, never more than she brought.
function Light:Join(user: any, lights: number)
	self.hands[user] = (self.hands[user] or 0) + lights
	self.total += lights
end

function Light:Leave(user: any, brought: number, heir: any): number
	for index = #self.air, 1, -1 do
		local one = self.air[index]
		if one.by == user then
			self.things[one.to].coming -= one.lights
			self.hands[user] += one.lights
			table.remove(self.air, index)
		end
	end
	for id, thing in self.things do
		if thing.by == user then
			if thing.lights > 0 then
				self:Shrink(user, id)
			end
			thing.by = nil
		end
	end
	local took = math.min(brought, self.hands[user])
	self.hands[heir] += self.hands[user] - took
	self.hands[user], self.strange[user] = nil, nil
	self.total -= took
	return took
end

function Light:Suck(id: any, who: any): number
	local got = down(self.things[id])
	self.sacks[who] = (self.sacks[who] or 0) + got
	return got
end

function Light:Take(id: any): number
	local got = down(self.things[id])
	self.cart += got
	return got
end

function Light:Grab(user: any, who: any): number
	if (self.hands[user] or 0) < 1 then
		return 0
	end
	self.hands[user] -= 1
	self.sacks[who] = (self.sacks[who] or 0) + 1
	return 1
end

function Light:Burst(who: any, user: any): number
	local lights = self.sacks[who] or 0
	self.sacks[who] = nil
	self.hands[user] += lights
	return lights
end

function Light:Cart(who: any): number
	local lights = self.sacks[who] or 0
	self.sacks[who] = nil
	self.cart += lights
	return lights
end

function Light:Tip(user: any): number
	local lights = self.cart
	self.cart = 0
	self.hands[user] += lights
	return lights
end

return Light
