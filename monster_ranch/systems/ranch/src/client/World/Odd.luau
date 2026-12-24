--[[
	Odd: thirteen things on the plot that nobody asked for. Nothing explains them; whoever finds one shows it to a friend.

	  gnome       stands somewhere else whenever nobody looks          mole       pops up beside whoever stands still
	  duck        each squeeze makes her bigger, until she pops        carrot     thirteen studs long, one tug at a time
	  drizzle     a sulking cloud over one small pet; cheer it up      snail      slow, until somebody taps the rocket button
	  butterflies sit down on heads that hold still                    sunflower  watches the player, not the sun
	  scarecrow   does what the player does, a little late             sprinkler  a round shower with small pets in it
	  stones      play a tune when one walks along the path            fence      rattles like under a stick
	  daisies     loves me, loves me not

		local odd = Odd.new(ctx, plot, slices, tools)      odd:Step(dt, me)      odd:Destroy()
		odd.things[name]       what it knows; `do`, if it has one, is what a finger on it does

	To add one: a function in THINGS that builds it and returns { step?(dt, me), act?(), at?(), icon, size }.
]]

local replicated = game:GetService("ReplicatedStorage")
local Ranch = require(replicated.Content.Ranch)
local Stones = require(replicated.Systems.Ranch.Stones)

local Ground = require(script.Parent.Ground)

local Odd = {}
Odd.__index = Odd

local THINGS: { [string]: (any) -> any } = {}
local ORDER = {
	"gnome",
	"mole",
	"duck",
	"carrot",
	"drizzle",
	"snail",
	"butterflies",
	"sunflower",
	"scarecrow",
	"sprinkler",
	"stones",
	"fence",
	"daisies",
}
local FLAT = Vector3.new(1, 0, 1)
local PERCH = 14 -- seconds somebody stands still before a butterfly takes a head for a flower
-- What dawdles is moved only every so many frames; for HOT seconds after a touch everything runs at full speed.
local EVERY =
	{ gnome = 8, duck = 3, drizzle = 2, snail = 4, butterflies = 2, sunflower = 3, scarecrow = 2, mole = 2 }
local HOT = 4
local EYE = 6 -- what flies keeps so far away from the camera, or one wing is half the picture
local WATER = Color3.fromRGB(150, 222, 255)

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local function yaw(from: Vector3, to: Vector3): number
	return math.atan2(to.X - from.X, to.Z - from.Z)
end

function Odd.new(ctx: any, plot: CFrame, slices: any, tools: any)
	local self = setmetatable(
		{ ctx = ctx, plot = plot, tools = tools, things = {}, stops = {}, time = 0, frame = 0 },
		Odd
	)
	for order, name in ORDER do
		slices:Add(tools.own, function()
			local thing = THINGS[name](self)
			if not thing then
				return -- its shape belongs to somebody who is not here
			end
			self.things[name] = thing
			if thing.act then
				table.insert(
					self.stops,
					ctx.UI.Touch({
						Name = "Odd_" .. name,
						At = function()
							return (plot * CFrame.new(thing.at())).Position
						end,
						Size = thing.size,
						Far = 48,
						Near = 10,
						Icon = thing.icon,
						Order = 2 + order / 100,
						Do = function()
							ctx.Stage.Buzz("light")
							thing.hot = self.time + HOT
							thing.act()
						end,
					})
				)
			end
		end)
	end
	return self
end

-- ─── What all of them use ────────────────────────────────────────────────────────────

function Odd:_put(name: string, cframe: CFrame, options: any?): any
	return if self.ctx.World.Kit:Has(name) then self.tools.put(name, cframe, options) else nil
end

function Odd:_say(name: string, at: Vector3, options: any?)
	local o = options or {}
	o.at = (self.plot * CFrame.new(at)).Position
	self.ctx.Stage.Sound:Play(name, o)
end

function Odd:_burst(name: string, at: Vector3, options: any?)
	self.ctx.Stage.Fx:Burst(name, (self.plot * CFrame.new(at)).Position, options)
end

-- Where something that wants to be at `at` may be: not closer to the camera than `room`, and not in the ground.
function Odd:_clear(at: Vector3, room: number): Vector3
	local eye = self.plot:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)
	local way = at - eye
	if way.Magnitude >= room then
		return at
	end
	local to = eye + (if way.Magnitude > 0.01 then way.Unit else Vector3.xAxis) * room
	if to.Y >= 1 then
		return to
	end
	-- Pushed down onto the lawn: the rest of the way goes to the side.
	local flat = way * FLAT
	local down = eye.Y - 1
	local out = math.sqrt(math.max(room * room - down * down, 0))
	return Vector3.new(eye.X, 1, eye.Z) + (if flat.Magnitude > 0.01 then flat.Unit else Vector3.xAxis) * out
end

-- Can the player see this spot of the plot?
function Odd:_seen(at: Vector3): boolean
	local camera = workspace.CurrentCamera
	if not camera then
		return true
	end
	local there = camera.CFrame:PointToObjectSpace((self.plot * CFrame.new(at)).Position)
	return there.Z < 2 and math.abs(there.X) < -there.Z * 1.5 + 5
end

-- ─── The gnome ───────────────────────────────────────────────────────────────────────

local HAUNTS = {
	Vector3.new(39.5, 0, 16.5), -- in the first picture of the ranch, looking into it
	Vector3.new(29, 0, -13),
	Vector3.new(55, 0, 24),
	Vector3.new(21, 0, 35),
	Vector3.new(-14, 0, 26),
	Vector3.new(-24, 0, -20),
	Vector3.new(17, 0, -19), -- not on the way to the medal shelf
}
function THINGS.gnome(self)
	local gnome: any = { spot = HAUNTS[1], size = 4, icon = "question", wait = 6, moves = 0 }
	gnome.thing = self:_put("toon/gnome", CFrame.new(gnome.spot))
	if not gnome.thing then
		return nil
	end
	gnome.place = self.plot
		* CFrame.new(gnome.spot)
		* CFrame.Angles(0, yaw(gnome.spot, Vector3.new(57, 0, 21)), 0)
	gnome.thing:PivotTo(gnome.place)
	-- A giant lands: he hops higher than anybody, and pretends that it was nothing.
	table.insert(
		self.stops,
		self.ctx.Stage.Ground:Add(function(rise, tilt)
			gnome.thing:PivotTo((gnome.place + Vector3.new(0, rise * 1.6, 0)) * tilt)
		end)
	)
	function gnome.at()
		return gnome.spot + Vector3.new(0, 2, 0)
	end
	local function go(to: Vector3, me: Vector3?)
		gnome.spot = to
		gnome.moves += 1
		gnome.wait = 9 + gnome.moves % 4 * 3
		gnome.place = self.plot
			* CFrame.new(to)
			* CFrame.Angles(0, if me then yaw(to, me) else gnome.moves * 2, 0)
		gnome.thing:PivotTo(gnome.place)
	end
	function gnome.act()
		self:_say("giggle", gnome.spot, { pitch = 1.3 })
		self:_burst("smoke", gnome.at(), { size = 1 })
		go(HAUNTS[(gnome.moves + 2) % #HAUNTS + 1], self.me)
		self:_burst("smoke", gnome.at(), { size = 1 })
	end
	function gnome.step(dt: number, me: Vector3)
		gnome.wait -= dt
		if gnome.wait > 0 or self:_seen(gnome.at()) then
			return
		end
		if gnome.moves % 4 == 3 and me.Y < 6 then
			-- And sometimes he is right behind one.
			local camera = workspace.CurrentCamera
			local back = self.plot:VectorToObjectSpace(-camera.CFrame.LookVector) * FLAT
			local to = (me + (if back.Magnitude > 0.1 then back.Unit else Vector3.zAxis) * 26) * FLAT
			if math.abs(to.X) < 55 and math.abs(to.Z) < 55 and not self:_seen(to) then
				go(to, me)
				return
			end
		end
		local to = HAUNTS[(gnome.moves * 5 + 1) % #HAUNTS + 1]
		if not self:_seen(to) then
			go(to, me)
		end
	end
	return gnome
end

-- ─── The mole ────────────────────────────────────────────────────────────────────────

function THINGS.mole(self)
	local mole: any =
		{ spot = Vector3.new(27, 0, -4), up = 0, goal = 0, wait = 5, size = 3.4, icon = "star", taps = 0 }
	local down = CFrame.new(0, -9, 0)
	mole.hill = self:_put("toon/molehill", down, { scale = 0.36 })
	mole.thing = self:_put("toon/mole", down, { scale = 0.65 })
	if not mole.hill or not mole.thing then
		return nil
	end
	function mole.at()
		return mole.spot + Vector3.new(0, 1.2, 0)
	end
	local function pop(at: Vector3, me: Vector3)
		mole.spot = at * FLAT
		mole.goal, mole.wait, mole.turn = 1, 7, yaw(at, me)
		mole.hill:PivotTo(self.plot * CFrame.new(mole.spot))
		self:_say("pop", at, { pitch = 0.8 })
		self:_burst("dust", mole.spot, { size = 1 })
	end
	function mole.act()
		if mole.goal == 0 then
			return
		end
		mole.taps += 1
		self:_say(if mole.taps % 3 == 0 then "burp" else "squeak", mole.at(), { pitch = 0.9 })
		self:_burst(
			if mole.taps % 3 == 0 then "crumbs" else "stars",
			mole.at() + Vector3.yAxis,
			{ size = 0.8 }
		)
		mole.goal, mole.wait = 0, 1.2 -- down, and up again somewhere near
		mole.again = true
	end
	function mole.step(dt: number, me: Vector3)
		mole.wait -= dt
		mole.up += (mole.goal - mole.up) * math.min(1, dt * 9)
		mole.thing:PivotTo(
			self.plot
				* CFrame.new(mole.spot + Vector3.new(0, -3.2 * (1 - mole.up), 0))
				* CFrame.Angles(0, (mole.turn or 0) + 0.3 * math.sin(self.time * 2), 0)
		)
		if mole.wait > 0 then
			return
		end
		if mole.goal == 1 then
			mole.goal, mole.wait = 0, 14
		elseif me.Y < 6 and (self.still > 3 or mole.again) then
			mole.again = false
			-- Before the player, a little aside: he wants to be seen.
			local look = self.plot:VectorToObjectSpace(workspace.CurrentCamera.CFrame.LookVector)
			local a = math.atan2(look.X, look.Z) + 0.7 * math.sin(self.time * 2.4)
			local at = me + Vector3.new(math.sin(a), 0, math.cos(a)) * 7
			if math.abs(at.X) < 54 and math.abs(at.Z) < 54 and (at - Ground.POND).Magnitude > 13 then
				pop(at, me)
			end
		end
	end
	return mole
end

-- ─── The duck ────────────────────────────────────────────────────────────────────────

function THINGS.duck(self)
	local duck: any = { big = 1, size = 4, icon = "drop", a = 0, squash = 0, taps = 0 }
	local function build()
		if duck.thing then
			self.tools.drop(duck.thing)
		end
		-- The pool has her in every size; so she is one part, whatever she weighs.
		duck.thing = self:_put("toon/duck", CFrame.new(0, -9, 0), { scale = 0.8 * duck.big, shadow = false })
	end
	build()
	if not duck.thing then
		return nil
	end
	function duck.at()
		return duck.place or Ground.POND
	end
	function duck.act()
		duck.taps += 1
		duck.greet = 3
		duck.squash = 1
		self:_say("honk", duck.at(), { pitch = 1.9 / duck.big ^ 0.5 })
		if duck.big >= 3.2 then
			self:_say("deflate", duck.at())
			self:_say("splash", duck.at())
			self:_burst("splash", duck.at(), { size = 2.6, colour = WATER })
			self:_burst("feathers", duck.at() + Vector3.new(0, 3, 0), { size = 2 })
			duck.big = 1
			duck.pops = (duck.pops or 0) + 1
		else
			duck.big *= 1.3
			self:_burst("splash", duck.at(), { size = 0.6 * duck.big, colour = WATER })
		end
		build()
	end
	function duck.step(dt: number, me: Vector3)
		duck.a += dt * 0.25
		duck.squash = math.max(0, duck.squash - dt * 2.5)
		duck.greet = math.max(0, (duck.greet or 0) - dt)
		-- Whoever squeezes her is looked at for a while.
		local want = if duck.greet > 0 then yaw(duck.at(), me) else -duck.a
		duck.turn = (duck.turn or want)
			+ ((want - (duck.turn or want) + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 6)
		local far = 5.2 - duck.big * 0.9
		duck.place = Ground.POND
			+ Vector3.new(
				math.cos(duck.a) * far,
				Ground.WATER + 0.12 * math.sin(self.time * 2),
				math.sin(duck.a) * far
			)
		duck.thing:PivotTo(
			self.plot
				* CFrame.new(duck.place)
				* CFrame.Angles(
					0,
					duck.turn,
					0.08 * math.sin(self.time * 1.7) + duck.squash * 0.4 * math.sin(self.time * 30)
				)
		)
	end
	return duck
end

-- ─── The carrot ──────────────────────────────────────────────────────────────────────

function THINGS.carrot(self)
	local spot = Vector3.new(13, 0, -13) -- outside the round grass, where pets are looked at and filmed
	local carrot: any = { out = 0, goal = 0, size = 3, icon = "leaf", tugs = 0 }
	carrot.thing = self:_put("toon/carrot", CFrame.new(spot))
	if not carrot.thing then
		return nil
	end
	local LONG = 13
	function carrot.at()
		return spot + Vector3.new(0, math.max(1, carrot.out * 0.6), 0)
	end
	function carrot.act()
		if carrot.fly then
			return
		end
		carrot.tugs += 1
		carrot.goal += 2.2
		carrot.shake = 1
		self:_say("effort", spot, { pitch = 1 + 0.06 * carrot.tugs })
		self:_say("creak", spot, { pitch = 0.8 + 0.06 * carrot.tugs })
		self:_burst("dust", spot, { size = 0.8 })
		if carrot.goal >= LONG then
			-- Out! And up, over the fence, and somebody has dinner.
			carrot.fly, carrot.tugs = 0, 0
			self:_say("pop", spot, { pitch = 0.6 })
			self:_burst("impact", spot, { size = 1.4 })
			for _, line in self.tools.friends:Near((self.plot * CFrame.new(spot)).Position, 60, 3, 12) do
				local guest = self.tools.friends:Take(line, 5)
				if guest then
					guest.body:LookAt((self.plot * CFrame.new(spot + Vector3.new(0, 20, 0))).Position)
					guest.body:Do("cheer")
					guest.over = function()
						if not guest.body.gone then
							guest.body:LookAt(nil)
						end
					end
				end
			end
		end
	end
	function carrot.step(dt: number)
		if carrot.fly then
			carrot.fly += dt
			local t = carrot.fly
			carrot.thing:PivotTo(
				self.plot
					* CFrame.new(spot + Vector3.new(10 * t, LONG + 46 * t - 30 * t * t, 22 * t))
					* CFrame.Angles(t * 5, 0, t * 3)
			)
			if t > 1.9 then
				self:_say("gulp", spot + Vector3.new(20, 0, 40), { pitch = 0.6 })
				carrot.fly, carrot.out, carrot.goal, carrot.shake = nil, -2.6, 0, 1 -- a new one grows
			end
			return
		end
		if math.abs(carrot.goal - carrot.out) < 0.01 and not carrot.shake then
			return
		end
		carrot.out += (carrot.goal - carrot.out) * math.min(1, dt * (if carrot.out < 0 then 0.6 else 10))
		carrot.shake = math.max(0, (carrot.shake or 0) - dt * 2)
		local wag = 0.16 * carrot.shake * math.sin(self.time * 34)
		carrot.thing:PivotTo(
			self.plot * CFrame.new(spot + Vector3.new(0, carrot.out, 0)) * CFrame.Angles(wag, 0, wag)
		)
		if carrot.shake == 0 then
			carrot.shake = nil
		end
	end
	return carrot
end

-- ─── The cloud ───────────────────────────────────────────────────────────────────────

function THINGS.drizzle(self)
	local GREY, PINK = rgb(0x9FB2CC), rgb(0xFFC2E2)
	local cloud: any = { place = Vector3.new(4, 9, 14), size = 3.6, icon = "cloud", glad = 0, drop = 0 }
	local function build()
		if cloud.thing then
			self.tools.drop(cloud.thing)
		end
		cloud.thing = self:_put("toon/drizzle", CFrame.new(cloud.place), {
			colour = if cloud.glad > 0 then PINK else GREY,
			shadow = false,
		})
	end
	build()
	if not cloud.thing then
		return nil
	end
	function cloud.at()
		return cloud.place
	end
	function cloud.act()
		local was = cloud.glad
		cloud.glad = 22
		self:_say("giggle", cloud.place, { pitch = 1.1 })
		self:_burst("hearts", cloud.place, { size = 1 })
		if was <= 0 then
			build()
		end
	end
	local function under(me: Vector3): Vector3
		if cloud.glad > 0 then
			return me + Vector3.new(0, 7, 0) -- it has a new friend
		end
		local body = cloud.whom
		if not body or body.gone or self.time > cloud.till then
			cloud.whom = nil
			for _, critter in self.ctx.Critters.Near((self.plot * CFrame.new(Ranch.MEADOW)).Position, 40) do
				if critter.height < 7 and critter ~= cloud.last and not critter.portrait then
					cloud.whom = critter
					break
				end
			end
			body = cloud.whom
			cloud.last, cloud.till = body, self.time + 25
		end
		if not body then
			return Ranch.MEADOW + Vector3.new(0, 9, 0)
		end
		return self.plot:PointToObjectSpace(body.place.Position) + Vector3.new(0, body.height + 4, 0)
	end
	function cloud.step(dt: number, me: Vector3)
		if cloud.glad > 0 then
			cloud.glad -= dt
			if cloud.glad <= 0 then
				build()
			end
		end
		local to = under(me)
		cloud.place = self:_clear(cloud.place + (to - cloud.place) * math.min(1, dt * 1.1), EYE + 2) -- it is 2 thick
		cloud.drop -= dt
		if cloud.drop <= 0 then
			cloud.drop = if cloud.glad > 0 then 0.8 else 0.35
			self:_burst(if cloud.glad > 0 then "petals" else "splash", cloud.place - Vector3.new(0, 1.2, 0), {
				size = 0.45,
				count = 0.4,
				colour = if cloud.glad > 0 then PINK else WATER,
			})
		end
		cloud.thing:PivotTo(
			self.plot
				* CFrame.new(cloud.place + Vector3.new(0, 0.3 * math.sin(self.time * 2), 0))
				* CFrame.Angles(0, yaw(cloud.place, me), 0)
		)
	end
	return cloud
end

-- ─── The snail ───────────────────────────────────────────────────────────────────────

function THINGS.snail(self)
	local snail: any = { along = 0.3, speed = 0.4, size = 3.4, icon = "rocket" }
	snail.thing = self:_put("toon/snail", CFrame.new(0, -9, 0), { scale = 0.38 })
	if not snail.thing then
		return nil
	end
	-- Along the fence behind the pond: the medal shelf has the other side for itself.
	local A, B = Vector3.new(-56, 0, -22), Vector3.new(-56, 0, 6)
	local long = (B - A).Magnitude
	snail.way = 1
	function snail.at()
		return A:Lerp(B, snail.along) + Vector3.new(0, 1.2, 0)
	end
	function snail.act()
		snail.speed = 62
		self:_say("rocket", snail.at(), { volume = 0.5 })
		self:_burst("rocket", snail.at(), { size = 1.2 })
	end
	function snail.step(dt: number)
		snail.speed += (0.4 - snail.speed) * math.min(1, dt * 1.6)
		snail.along += snail.way * snail.speed * dt / long
		if snail.along > 1 or snail.along < 0 then
			snail.along = math.clamp(snail.along, 0, 1)
			snail.way = -snail.way
			if snail.speed > 8 then
				self:_say("bump", snail.at())
				self:_burst("stars", snail.at(), { size = 1 })
			end
		end
		local fast = math.clamp(snail.speed / 30, 0, 1)
		if fast > 0.25 then
			snail.puff = (snail.puff or 0) - dt
			if snail.puff <= 0 then
				snail.puff = 0.09
				self:_burst("dust", snail.at(), { size = 0.7 })
			end
		end
		snail.thing:PivotTo(
			self.plot
				* CFrame.new(snail.at() - Vector3.new(0, 1.2, 0))
				* CFrame.Angles(0, if snail.way > 0 then 0 else math.pi, 0)
				* CFrame.Angles(-0.35 * fast, 0, 0.12 * fast * math.sin(self.time * 40))
		)
	end
	return snail
end

-- ─── Butterflies ─────────────────────────────────────────────────────────────────────

function THINGS.butterflies(self)
	local all: any = { list = {} }
	for index, tint in { 0xC4EEFF, 0xFFA94D } do -- the first one sits on heads: light, so its shady side is too
		local one: any = {
			place = Vector3.new(38 - index * 22, 3, 4 + index * 6),
			wings = {},
			turn = 0,
			tip = 0,
			wait = 3 * index,
		}
		for side = 1, 2 do
			one.wings[side] = self:_put(
				"toon/flutter",
				CFrame.new(one.place),
				{ colour = rgb(tint), shadow = false, scale = 0.5 }
			)
			if not one.wings[side] then
				return nil
			end
		end
		all.list[index] = one
	end
	function all.step(dt: number, me: Vector3)
		for index, one in all.list do
			local t = self.time * 0.5 + index * 3
			local to =
				Vector3.new(24 * math.sin(t * 0.7) + 14, 3.4 + math.sin(t * 2.3), 20 * math.cos(t * 0.45))
			-- A head that holds still for long is a flower; sooner it would be a stray bow in the first picture of every visit.
			local flower = index == 1 and self.still > PERCH
			if flower then
				to = me + Vector3.new(0, 3.05, 0)
			end
			local way = to - one.place
			one.sits = way.Magnitude < 0.4 and self.still > PERCH
			local pull = math.min(1, dt * (if flower then 2.2 else 0.9))
			local place = self:_clear(one.place + way * pull, if self.shy then 2.5 * EYE else EYE)
			local step = place - one.place
			one.place = place
			if one.sits then
				-- It rests with its open wings towards whoever looks; seen from the edge it would be a propeller.
				local eye = self.plot:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)
				local off = (yaw(one.place, eye) - one.turn + math.pi) % (2 * math.pi) - math.pi
				one.turn += off * math.min(1, dt * 4)
			elseif (step * FLAT).Magnitude > 0.004 then
				one.turn = yaw(step, Vector3.zero) -- its big wings, which lie towards -z, go first
			end
			one.tip += ((if one.sits then 0.95 else 0) - one.tip) * math.min(1, dt * 4)
			local flap = if one.sits
				then 0.3 + 0.16 * math.sin(self.time * 1.7) -- open, a flat V: closed wings look like a stick
				else 0.5 + 0.8 * math.sin(self.time * 17 + index)
			local at = self.plot
				* CFrame.new(one.place)
				* CFrame.Angles(0, one.turn, 0)
				* CFrame.Angles(one.tip, 0, 0)
			one.wings[1]:PivotTo(at * CFrame.Angles(0, 0, flap))
			one.wings[2]:PivotTo(at * CFrame.Angles(0, 0, math.pi - flap)) -- turned over, so both are the same way round
		end
	end
	return all
end

-- ─── The sunflower and the scarecrow ─────────────────────────────────────────────────

function THINGS.sunflower(self)
	local spot = Vector3.new(38, 0, -26) -- between ruler and jar: nothing hides the gate in the first picture
	local flower: any = { size = 4, icon = "heart", turn = 0, nod = 0 }
	flower.thing = self:_put("toon/sunflower", CFrame.new(spot), { scale = 0.55 })
	if not flower.thing then
		return nil
	end
	function flower.at()
		return spot + Vector3.new(0, 5, 0)
	end
	function flower.act()
		flower.nod = 1
		self:_say("heart", flower.at())
		self:_burst("petals", flower.at(), { size = 1.3, colour = rgb(0xFFD23F) })
	end
	function flower.step(dt: number, me: Vector3)
		local want = yaw(spot, me)
		local off = (want - flower.turn + math.pi) % (2 * math.pi) - math.pi
		flower.turn += off * math.min(1, dt * 2)
		flower.nod = math.max(0, flower.nod - dt)
		-- Whoever comes close makes her shy.
		local near = math.clamp(1 - ((me - spot) * FLAT).Magnitude / 9, 0, 1)
		flower.thing:PivotTo(
			self.plot
				* CFrame.new(spot)
				* CFrame.Angles(0, flower.turn, 0)
				* CFrame.Angles(
					0.3 * near + 0.25 * flower.nod * math.sin(self.time * 12),
					0,
					0.03 * math.sin(self.time)
				)
		)
	end
	return flower
end

function THINGS.scarecrow(self)
	local spot = Vector3.new(-26, 0, -46) -- behind the run-up: nothing stands before the medal shelf
	local crow: any = { size = 5, icon = "hand", turn = 0, high = 0, late = {} }
	crow.thing = self:_put("toon/scarecrow", CFrame.new(spot))
	if not crow.thing then
		return nil
	end
	function crow.at()
		return spot + Vector3.new(0, 4.5, 0)
	end
	function crow.act()
		crow.spin = 1
		self:_say("ratchet", crow.at())
		self:_burst("crumbs", crow.at(), { size = 1.2, colour = rgb(0xFFD98A) })
	end
	function crow.step(dt: number, me: Vector3)
		-- What the player did half a second ago: how high, how he looked, whether he walked.
		local character = self.ctx.Player.Character
		local root = character and character.PrimaryPart
		if not root then
			return
		end
		local look = self.plot:VectorToObjectSpace(root.CFrame.LookVector)
		table.insert(crow.late, {
			t = self.time,
			y = math.max(0, me.Y - 3.3),
			turn = math.atan2(look.X, look.Z),
			walk = self.pace,
		})
		local now = crow.late[1]
		while crow.late[2] and crow.late[2].t < self.time - 0.5 do
			table.remove(crow.late, 1)
			now = crow.late[1]
		end
		crow.spin = math.max(0, (crow.spin or 0) - dt * 0.7)
		local off = (now.turn - crow.turn + math.pi) % (2 * math.pi) - math.pi
		crow.turn += off * math.min(1, dt * 7)
		local walk = math.clamp(now.walk / 22, 0, 1)
		crow.high = if ((me - spot) * FLAT).Magnitude < 70 then math.min(now.y, 12) else 0
		crow.thing:PivotTo(
			self.plot
				* CFrame.new(
					spot + Vector3.new(0, crow.high + 0.35 * walk * math.abs(math.sin(self.time * 11)), 0)
				)
				* CFrame.Angles(
					0,
					crow.turn + crow.spin * crow.spin * 18,
					0.14 * walk * math.sin(self.time * 11)
				)
		)
	end
	return crow
end

-- ─── The sprinkler ───────────────────────────────────────────────────────────────────

function THINGS.sprinkler(self)
	local spot = Vector3.new(14, 0, 4)
	local thing: any = { size = 3, icon = "drop", left = 0, turn = 0, puff = 0 }
	thing.thing = self:_put("toon/sprinkler", CFrame.new(spot))
	if not thing.thing then
		return nil
	end
	function thing.at()
		return spot + Vector3.new(0, 1.4, 0)
	end
	function thing.act()
		self:_say("splash", spot)
		if thing.left <= 0 then
			local friends = self.tools.friends
			local middle = (self.plot * CFrame.new(spot)).Position
			for index, line in friends:Near(middle, 50, 4, 8) do
				local guest = friends:Take(line, 9)
				if guest then
					local a = index * 1.57
					local to = self.plot * CFrame.new(spot + Vector3.new(math.cos(a), 0, math.sin(a)) * 5.5)
					guest.body:WalkTo(to.Position, { speed = "run", face = middle }):Then(function(walk)
						if not walk.Cut and not guest.gone then
							guest.body:Do(if index % 2 == 0 then "dance" else "hop", { seconds = 4 })
						end
					end)
					guest.over = function()
						if not guest.body.gone then
							guest.body:Do("shake")
						end
					end
				end
			end
		end
		thing.left = 9
	end
	function thing.step(dt: number, me: Vector3)
		if thing.left <= 0 then
			return
		end
		thing.left -= dt
		thing.turn += dt * 7 * math.min(1, thing.left)
		thing.thing:PivotTo(self.plot * CFrame.new(spot) * CFrame.Angles(0, thing.turn, 0))
		thing.puff -= dt
		if thing.puff <= 0 then
			thing.puff = 0.12
			for side = 0, 1 do
				local a = -thing.turn + side * math.pi
				local far = 3 + 3 * ((self.time * 3) % 1)
				self:_burst(
					"splash",
					spot + Vector3.new(math.cos(a) * far, 1.6, math.sin(a) * far),
					{ size = 0.55, colour = WATER }
				)
			end
		end
		if ((me - spot) * FLAT).Magnitude < 7 and self.time > (thing.wet or 0) then
			thing.wet = self.time + 1.2
			self:_say("squeak", me)
			self:_burst("splash", me, { size = 1, colour = WATER })
		end
	end
	return thing
end

-- ─── What the feet find ──────────────────────────────────────────────────────────────

-- Along each path one line of a song, up and down again.
local TUNE = { 0, 2, 4, 2, 5, 4, 2, 0, 1, 3, 5, 7, 6, 4, 2, 1 }
function THINGS.stones(self)
	local stones: any = { list = Stones, played = 0 }
	function stones.step(_: number, me: Vector3)
		if me.Y > 5 or self.pace < 2 then
			return
		end
		for path, list in Stones do
			for index, at in list do
				local dx, dz = at[1] - me.X, at[2] - me.Z
				if dx * dx + dz * dz < 4.4 then
					local id = path * 100 + index
					if stones.last ~= id then
						stones.last = id
						stones.played += 1
						self.ctx.Stage.Sound:Note(
							TUNE[(stones.played - 1) % #TUNE + 1],
							{ volume = 0.5, grid = 0.25 }
						)
					end
					return
				end
			end
		end
		stones.last = nil
	end
	return stones
end

function THINGS.fence(self)
	local fence: any = { way = 0, count = 0 }
	function fence.step(dt: number, me: Vector3)
		local edge = math.max(math.abs(me.X), math.abs(me.Z))
		if edge < 56.8 or edge > 60 or me.Y > 7 or self.pace < 4 then
			return
		end
		fence.way += self.pace * dt
		if fence.way > 2.2 then
			fence.way = 0
			fence.count += 1
			self:_say("wood", me, { pitch = 1.1 + 0.12 * (fence.count * 5 % 7), volume = 0.5 })
		end
	end
	return fence
end

function THINGS.daisies(self)
	local daisies: any = { yes = false, count = 0 }
	function daisies.step(_: number, me: Vector3)
		if me.Y > 5 then
			return
		end
		local inside
		for index, row in Ground.DAISIES do
			local dx, dz = row[1] - me.X, row[2] - me.Z
			if dx * dx + dz * dz < 7 then
				inside = index
			end
		end
		if inside and inside ~= daisies.inside then
			daisies.yes = not daisies.yes
			daisies.count += 1
			self:_burst("petals", me - Vector3.new(0, 2, 0), { size = 0.9, colour = rgb(0xFFFFFF) })
			self:_say("plink", me, { pitch = if daisies.yes then 1.2 else 0.9 })
			if daisies.yes then
				self:_burst("hearts", me + Vector3.yAxis, { size = 0.6 })
			end
		end
		daisies.inside = inside
	end
	return daisies
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Odd:Step(dt: number, me: Vector3?)
	if not me then
		return
	end
	self.time += dt
	local way = if self.me then ((me - self.me) * FLAT).Magnitude else 0
	self.pace = if dt > 0 then math.min(40, way / dt) else 0
	-- While the opening shows how to jump, everybody holds still for it: then nobody pops up or sits down in the picture.
	local opening = self.ctx.Store:Get("profile.Opening")
	self.shy = opening ~= nil and not opening.done
	self.still = if self.pace > 0.6 or self.shy then 0 else (self.still or 0) + dt
	self.me = me
	self.frame += 1
	for index, name in ORDER do
		local thing = self.things[name]
		if thing and thing.step then
			local every = if self.time < (thing.hot or 0) then 1 else EVERY[name] or 1
			thing.owed = (thing.owed or 0) + dt
			if (self.frame + index) % every == 0 then
				thing.step(thing.owed, me)
				thing.owed = 0
			end
		end
	end
end

function Odd:Destroy()
	for _, stop in self.stops do
		stop()
	end
end

return Odd
