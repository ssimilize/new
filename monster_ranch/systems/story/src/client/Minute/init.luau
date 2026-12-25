--[[
	Minute: the first forty seconds of the game, played, not shown (lands/toon.md 8).

		wake    0 to 3 s     her face over the whole picture, asleep, and on her brow somebody tiny who waves: you. One eye opens,
		                     then the other; up she gets, and the eye flies over one ear and sits down behind her head. The four
		                     silhouettes are there, all lit
		ride    yours        she trots to the lake; a thumb down and she gallops wherever it points; a tap on a silhouette and she is
		                     that body under you. Geese and bales fly, the lake splashes, a duck sits on her nose
		thief   5.1 s        the whole machine, and how large she is beside it, in one picture; then his nose: a small man on a large
		                     vacuum. Shloop: the mill, far away, pop, pop, pop. He coughs, the washing swells. Then the mouth of the hose turns to you, and one sees both from the side: how small he is, how tall she
		pull    2.4 s, or    yours: pull away and each body holds a little longer. Pop: a house. Pop: a horse. Pop: a kitten. With each
		        twice that   one a silhouette goes out
		catch   up to 3 s    she lies in your hands, and the lights whirl past, close enough to tap. The one you tap is yours; who
		                     taps none gets one all the same
		sneeze  1.7 s        she sniffs at it and sneezes
		flight  2.4 s        the bag carries him off over the bridge; it leaks, and what it loses lies there like a path

		local minute = Minute.new(ctx, parent, mill, done)       done(): seen or skipped; the server may have her now
		minute:Step(dt)       every frame, until minute:Over(): the last of him is out of sight
		minute:Skip()         for those who know it
		minute.Phase          one of the words above, or "over"
		minute:Tap(size) -> boolean      a silhouette was tapped: true = that was for her
		minute:Catch(at?)     a finger on the glass, in pixels of the whole picture: the light nearest to it
		minute:Hint() -> "drag" | "size" | "light" | nil, at?      what a hand could show somebody who does nothing
		minute:Handover()     the real ones are there: rider and kitten of the film go
		minute.Dropped        fn(n, ground): a drop of gold lies there
		minute:Destroy()

	Nothing here waits for the server or for another system: without a body she is an egg that breathes, without a recipe a thing
	is plain, and it goes on. Only this player sees it.
]]

local GuiService = game:GetService("GuiService")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Big = require(ReplicatedStorage.Content.Big)
local Live = require(ReplicatedStorage.Packages.Live)
local Cover = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Cover) :: any
local Shared = ReplicatedStorage.Systems.Story
local Config = require(Shared.Config)
local Ride = require(Shared.Ride)
local Rules = require(Shared.Rules)
local Seats = require(ReplicatedStorage.Systems.Mount.Seats) :: any
local Sight = require(ReplicatedStorage.Systems.Mount.Sight)
local Solids = require(ReplicatedStorage.Systems.Mount.Solids)

local Flight = require(script.Flight)
local Flock = require(script.Flock)
local Most = require(script.Most)
local Rider = require(script.Rider)
local Steer = require(script.Steer)
local Thing = require(script.Thing)

local Minute = {}
Minute.__index = Minute

local LINE = "staticat"
local WAKE = 3.1
-- She sleeps, and he waves: when one eye opens and looks up at him, when it blinks, when the other opens, and when she walks off.
-- In seconds.
local EYES = { peep = 0.72, open = 0.86, blink = 1.42, both = 1.75, up = 1.9, hop = 1.95 }
local BLINK, HOP = 0.13, 0.42 -- seconds: of the blink, and of his hop from her brow onto the tip of her crown
local BROW = Vector3.new(0.031, -0.031, -0.106) -- from her crown to where he sits first, in shares of her height
local COVERED = 8 -- seconds the cover of the start may lie over the first picture, whatever is still missing
-- What stands so many studs round the first eye (it hangs 95 above the meadow) has its shape before the cover goes. When all else is
-- there, that is worth so many seconds more, and not one longer.
local ROUND, BARE = 170, 3
local NOD = 0.08 -- seconds the eye is behind the nodding of her head
local GLANCE = 0.16 -- radians to either side: from 0.2 on one of the tufts of her crown stands before him
-- All of her, when she has become a hill again: radians round to her right and to the front (from behind her castle hides her head and
-- him), studs away, degrees from above, and for how long.
local WHOLE = { side = 2.3, far = 172, pitch = 3, up = 0.62, fov = 58, long = 1.45 }
-- He falls after her, and the eye with him, so far behind and over him: it sees both, him and how small she is down there. When he
-- sits it goes back to its place behind her.
local AFTER = { back = 7, up = 6 }
local DEEP, SINKS, SLOW = -8, 5, 0.65 -- the lake: from this ground on she wades, a little deeper than it is, and slower
local POPS = { 0.8, 1.5, 2.2 } -- of the pull
local HOLDS = 0.53 -- so much slower while one pulls away from him
local THIEF, CATCH, SNEEZE, AWAY = 5.1, 3, 1.7, 2.4 -- 5.1 seconds without hands, then up to 3 for one tap, then 4.1 without
local JUMP = 0.45 -- of the light into the hand
local CHIN, FACES = 0.95, 0.75 -- studs under his eyes, and to both sides of them: no light that whirls past comes there
-- In the grass he sits with crossed legs, or the sole of a shoe is the largest thing in the picture; "sit" is made for the edge of
-- something, so on the ground all of him is so much lower.
local SUNK = 0.8
local CROSSED = {
	lefthip = Vector3.new(0, 40, -20),
	leftknee = Vector3.new(-105, 0, 0),
	righthip = Vector3.new(0, -40, 20),
	rightknee = Vector3.new(-105, 0, 0),
}
-- The cuts of the thief, in seconds: the mill, his bag, the washing, both of them.
local CUTS = { mill = 1.9, bag = 3, washing = 3.55, both = 4.4 }
-- The ladder has the right third of the glass: so far to the left of the middle is what one shall see, in shares of the width.
local ASIDE = { ride = 0.1, duel = 0.05 }
local LADDER = 0.6 -- so many seconds before she walks off it slides in
-- Both of them while he pulls, by her size: studs away, how far from him to her the picture looks, how high the eye stands, radians
-- from square to the line between them (towards his back; less than zero = towards hers), and studs the picture looks up. At first she
-- is the large one; at the end one looks past a kitten in the grass at a machine as big as a house.
local DUEL = {
	{ 34, 0.92, 8, -1.15, 7 },
	{ 74, 0.66, 18, -0.5, 0 },
	{ 108, 0.52, 30, 0.2, 0 },
	{ 156, 0.5, 38, 0.44, 13 },
}
local GOLD = Color3.fromRGB(255, 205, 60)
local LOOSE = 6 -- lights that whirl past
local AIR = 0.95 -- studs of room each of them keeps over the grass, so that its glow is never cut off
local KEYS = { [Enum.KeyCode.Space] = true, [Enum.KeyCode.ButtonA] = true, [Enum.KeyCode.E] = true }

local rad, sin, cos, exp, clamp, max, min =
	math.rad, math.sin, math.cos, math.exp, math.clamp, math.max, math.min
local V = Vector3.new

local function smooth(u: number): number
	u = clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

local function studs(size: number): number
	return Big.SIZES[size + 1].studs
end

-- ─── Who and what is there ───────────────────────────────────────────────────────────

-- Beside her way: share of it, studs to the right, kind, scale.
local BESIDE = {
	{ 0.05, 20, "goose" },
	{ 0.06, -26, "bale" },
	{ 0.09, 34, "sheep" },
	{ 0.1, -14, "goose" },
	{ 0.13, 12, "bale", 1.3 },
	{ 0.15, -36, "flower", 1.4 },
	{ 0.16, 30, "flower", 1.2 },
	{ 0.17, -10, "snail", 1.4 },
	{ 0.19, 24, "goose" },
	{ 0.2, -30, "bale" },
	{ 0.22, 6, "bale" },
	{ 0.24, -18, "sheep" },
	{ 0.26, 26, "bale", 1.3 },
	{ 0.62, -14, "goose" },
	{ 0.64, 22, "goose" },
	{ 0.66, -30, "bale" },
	{ 0.69, 10, "sheep" },
	{ 0.72, -22, "flower", 1.5 },
	{ 0.74, 28, "bale", 1.3 },
	{ 0.78, -8, "goose" },
	{ 0.8, 18, "snail", 1.5 },
	{ 0.84, -26, "flower", 1.3 },
	{ 0.87, 30, "goose" },
	{ 0.91, -30, "bale" },
}
-- Around the Baron, for the wind to take: x, z in studs from the last place of the way.
local AROUND = {
	{ -40, 34, "goose" },
	{ -26, -44, "bale" },
	{ -70, 26, "bale" },
	{ 22, 30, "goose" },
	{ -56, -34, "duck" },
	{ 10, -34, "sheep" },
	{ -84, 40, "goose" },
}

local function rows(): { any }
	local list = {}
	for _, row in BESIDE do
		local x, z, yaw = Ride.at(row[1])
		table.insert(
			list,
			{ x = x + cos(yaw) * row[2], z = z - sin(yaw) * row[2], kind = row[3], scale = row[4] }
		)
	end
	local last = Config.WAY[#Config.WAY]
	for _, row in AROUND do
		table.insert(list, { x = last.x + row[1], z = last.z + row[2], kind = row[3] })
	end
	return list
end

function Minute.new(ctx: any, parent: Instance, mill: any, done: () -> ()): any
	local self = setmetatable({
		ctx = ctx,
		parent = parent,
		done = done,
		Phase = "wake",
		time = 0, -- of the phase
		cues = {},
		balls = {},
		size = 3,
		far = 165, -- studs from the eye to her, when one sees all of her
		as = 3, -- the size the eye is at, on its way between two
		tall = studs(3),
		pulled = 0,
		wet = 0,
		flown = 0, -- seconds the thief is on his way home
		foot = 1,
		fall = nil,
		beat = Live.Value(0), -- the ladder looks again when it moves
		bodies = {}, -- the other three of her, out of sight
		tapped = 0, -- how often she has changed on the ride
		pushed = 0, -- seconds a thumb has led her
		loose = {},
	}, Minute) :: any
	local Land, Stage = ctx:Get("Land"), ctx.Stage
	function self.height(x: number, z: number): number
		return if Land then max(0, Land:Height(x, z)) else 0
	end
	local me = Ride.new()
	self.me = me
	self.y = self.height(me.x, me.z)
	self.yaw = me.yaw

	me.speed = 0 -- she sleeps
	ctx.World.Kit:Expect(Most.THINGS, 60)
	for form = 1, 4 do
		ctx.Critters.Preload(LINE, form)
	end
	self.mama = self:_body(3)
	self:_lids("shut", "shut")
	self.rider = Rider.new(ctx, parent)
	self.rider:Pose("sit")
	self.flock = Flock.new(ctx, parent, rows(), self.height)
	self.mill = mill
	mill:Set(1)
	mill.pants.x = 0
	self.most = Most.new(ctx, parent)
	local at = Config.BARON
	self.baron = V(at.x, self.height(at.x, at.z), at.z)
	local grass = Config.SNEEZE
	grass = V(grass.x, self.height(grass.x, grass.z), grass.z)
	self.grass = CFrame.lookAt(grass, V(self.baron.X, grass.Y, self.baron.Z)) -- where he will sit
	self.lap = self.grass * CFrame.new(0, -SUNK, 0)
	self:_seat(0)
	local Mount = ctx:Get("Mount")
	if Mount then
		Mount:Take("film")
		self.carry = { hero = self.grass, body = self.grass * CFrame.new(0, -400, 0), pose = "sit" }
		self:_carries()
		Mount:Carry(self.carry)
	end

	self.light = Stage.Light:Push("morning", nil, 0)
	Stage.Band:Energy(0.5)
	self:_ladder(false)
	self.camera = Stage.Camera:Take({
		name = "FirstMinute",
		priority = 60,
		blend = 0,
		step = function()
			return self:_film()
		end,
		subject = function(): (Vector3?, number, any)
			return self:_about()
		end,
		film = true,
	})
	return self
end

-- Her real character goes with the picture, deep under the hill: the land is there where the player is, and no other newcomer sees her
-- sitting in his own film. When it is over, she stands where she sat, with her face to where the gold leads.
local UNDER = CFrame.new(0, -60, 0)
function Minute:_carries()
	local on = self.Phase == "wake" or self.Phase == "ride"
	if self.carry then
		self.carry.hero = (if on then CFrame.new(self.me.x, 0, self.me.z) else self.grass) * UNDER
	end
end

function Minute:_body(size: number): any
	return self.ctx.Critters.New({
		line = LINE,
		form = size + 1,
		size = studs(size),
		own = true,
		detail = "full",
		still = true,
		parent = self.parent,
	})
end

-- ─── Small helpers ───────────────────────────────────────────────────────────────────

function Minute:_go(phase: string)
	self.Phase, self.time = phase, 0
	self.beat(self.beat() + 1)
	table.clear(self.cues)
end

-- Once in this phase, when its clock has passed `at`.
function Minute:_at(at: number, name: string, fn: () -> ())
	if self.time >= at and not self.cues[name] then
		self.cues[name] = true
		fn()
	end
end

function Minute:_play(name: string, options: any?)
	self.ctx.Stage.Sound:Play(name, options)
end

-- The four silhouettes are hers while she is hers: from the seat on, not over her sleeping face and not over the thief's five
-- cuts. Everything else of the hud stays away.
function Minute:_ladder(on: boolean)
	local Hud, Ladder = self.ctx:Get("Hud"), self.ctx:Get("Big")
	if Hud then
		Hud:Quiet("dream", on) -- of all reasons the one that keeps the ladder and nothing else
		Hud:Quiet("film", not on)
	end
	if self.lent then
		self.lent()
		self.lent = nil
	end
	if on and Ladder then
		self.lent = Ladder:LendLadder({
			Line = function()
				return LINE
			end,
			Size = function()
				self.beat()
				return self.size
			end,
			Free = function()
				self.beat()
				return if self.Phase == "pull" then 0 else Big.cost(3) - Big.cost(self.size) -- what he takes is gone
			end,
			State = function(size: number)
				self.beat()
				if size == self.size then
					return "now"
				end
				return if size < self.size or self.Phase ~= "pull" then "can" else "no"
			end,
		})
	end
end

-- Another of her four bodies, on the spot. Each is made once.
function Minute:_be(size: number, from: number, seconds: number)
	local place = self.mama.place
	self.bodies[self.size] = self.mama
	self.mama:Place(CFrame.new(self.baron + V(0, -400, 0)))
	self.size, self.tall = size, studs(size)
	self.mama = self.bodies[size] or self:_body(size)
	self.bodies[size] = nil
	self.mama:Place(place)
	self.mama:Resize(from, 0)
	self.mama:Resize(self.tall, seconds)
	self.beat(self.beat() + 1)
end

-- A tap on the ladder: the same cat in another size, and he on her, whatever happens.
function Minute:Tap(size: number): boolean
	if self.told or self.Phase == "over" then
		return false
	elseif self.Phase ~= "ride" or size == self.size then
		return true
	end
	local Stage = self.ctx.Stage
	local was, feet = self.size, self.at
	self.tapped += 1
	Stage.Freeze(0.04)
	Stage.Fx:Burst("smoke", feet + V(0, studs(max(was, size)) * 0.4, 0), { size = 3 + max(was, size) * 4 })
	Stage.Moment("size", feet, { body = size, was = was, stuff = "ink", line = LINE })
	Stage.Ground:Print(self.mama.place, self.tall * 0.36, { craft = "toon" })
	if size < was then
		self.fall = { x = self.sits.X, y = self.sits.Y, z = self.sits.Z, speed = 16 }
		self.rider:Pose("fall")
		if self.duck and not self.leaves then
			self.leaves = 0
		end
	else
		self.fall = nil
		self.rider:Pose("sit")
		self.flock:Stamp(feet.X, feet.Z, 40 + size * 24)
	end
	self:_be(size, if size < was then min(studs(was) * 0.5, studs(size) * 1.9) else studs(was), 0.3)
	self.mama:Mood("happy")
	self.mama:Squash(if size < was then -0.5 else 0.4)
	Stage.Sound:Voice(LINE, "happy", { body = size, at = feet })
	return true
end

function Minute:Hint(): (string?, Vector3?)
	if self.Phase == "ride" then
		-- First how one steers, then that the four beside her can be tapped; five seconds each, and who has understood sees neither.
		local steers, taps = self.pushed > 0.4, self.tapped > 0
		local turn = math.floor((self.time - 0.6) / 5)
		if self.time < 0.6 or steers and (taps or self.pushed < 4) then
			return nil
		elseif not steers and (taps or turn % 2 == 0) then
			return if turn % 3 < 2 then "drag" else nil
		end
		return "size"
	elseif self.Phase == "catch" and not self.caught and self.time > 0.8 then
		local first = select(2, next(self.loose))
		return "light", first and first.at
	end
	return nil
end

-- Something golden flies from here to there and is swallowed: Big on its way.
function Minute:_ball(
	from: Vector3,
	to: () -> Vector3,
	seconds: number,
	scale: number,
	arc: number,
	there: (() -> ())?
)
	local thing = Thing.new(self.ctx.World.Kit, "toon/most_drop", self.parent)
	thing:Tail(true)
	table.insert(self.balls, {
		thing = thing,
		from = from,
		to = to,
		long = seconds,
		t = 0,
		scale = scale,
		arc = arc,
		there = there,
	})
end

function Minute:_rollBalls(dt: number)
	for i = #self.balls, 1, -1 do
		local ball = self.balls[i]
		ball.t += dt / ball.long
		local k = min(1, ball.t)
		local goal = ball.to()
		local e = k * k * (1.6 - 0.6 * k)
		local at = ball.from:Lerp(goal, e) + V(0, sin(k * math.pi) * ball.arc, 0)
		local way = at - (ball.last or ball.from)
		ball.last = at
		local fast = clamp(way.Magnitude / max(dt, 1e-3) / 400, 0, 0.9)
		local look = if way.Magnitude > 0.01
			then CFrame.lookAlong(at, way) * CFrame.Angles(rad(-90), 0, 0)
			else CFrame.new(at)
		ball.thing:At(look, ball.scale * (1 - 0.55 * e), V(1 - fast * 0.3, 1 + fast, 1 - fast * 0.3))
		if k >= 1 then
			self.ctx.Stage.Fx:Burst("stars", at, { colour = GOLD, size = ball.scale * 0.8 })
			ball.thing:Destroy()
			table.remove(self.balls, i)
			if ball.there then
				ball.there()
			end
		end
	end
end

-- ─── She and he ──────────────────────────────────────────────────────────────────────

-- She stands on her mean ground and carries him; after a pop he falls until he sits again.
function Minute:_stand(x: number, z: number, yaw: number, dt: number, lean: number?)
	local reach = self.tall * 0.2
	local y = (
		self.height(x + reach, z)
		+ self.height(x - reach, z)
		+ self.height(x, z + reach)
		+ self.height(x, z - reach)
	) / 4
	self.deep = self.size == 3 and y < DEEP
	if self.deep then
		y -= SINKS -- up to her belly
	end
	self.y += (y - self.y) * (1 - exp(-dt * (if self.size == 3 then 5 else 18)))
	self.at = V(x, self.y, z)
	self.mama:Place(CFrame.new(self.at) * CFrame.Angles(rad(lean or 0), yaw, 0))
end

function Minute:_head(): CFrame
	return self.mama.place * self.mama:Local("head")
end

function Minute:_seat(dt: number)
	if not self.at then
		self:_stand(self.me.x, self.me.z, self.me.yaw, 1)
	end
	local head = self:_head()
	local tall = self.mama.height or self.tall
	-- On a hill he sits on the tip of her crown, for whoever looks from before or from the side, also while she grows: up he goes. When
	-- the eye comes to its seat behind him he lets himself down behind her crown, as on every ride.
	local rides = self.Phase == "wake" or self.Phase == "ride"
	local tip = if self.size ~= 3 then 0 elseif rides then 1 - (self.on or 0) else 1
	self.tip = (self.tip or tip) + (tip - (self.tip or tip)) * (1 - exp(-dt * 9))
	local seat = head * V(0, 0, -tall * 0.03 * self.tip) + V(0, tall * (0.012 + 0.07 * self.tip), 0)
	-- While she sleeps he sits on her brow, over her eyes; when both are open he hops up.
	local brow = if self.Phase == "wake" then 1 - smooth((self.time - EYES.hop) / HOP) else 0
	if brow > 0 then
		local low = head * (BROW * tall)
		seat = seat:Lerp(low, brow) + V(0, sin(brow * math.pi) * tall * 0.05, 0)
	end
	local fall = self.fall
	if fall then
		fall.speed -= 190 * dt
		fall.y += fall.speed * dt
		local k = 1 - exp(-dt * 9)
		fall.x += (seat.X - fall.x) * k
		fall.z += (seat.Z - fall.z) * k
		if fall.y <= seat.Y then
			self.fall = nil
			self.rider:Pose("sit")
			self.mama:Squash(0.35)
		else
			seat = V(fall.x, fall.y, fall.z)
		end
	end
	self.sits = seat
	-- On a kitten he is as small as somebody who rides a kitten; but he falls as large as he was, and only the last of the way shrinks him.
	local small = if self.size == 0 then 0.25 else 1
	if self.fall and small < 1 then
		fall.high = fall.high or max(fall.y - self.at.Y, 1)
		small = 1 - (1 - small) * smooth(1 - (fall.y - self.at.Y) / fall.high / 0.4)
	end
	self.small = (self.small or 1) + (small - (self.small or 1)) * (1 - exp(-dt * 14))
	self.rider:Size(self.small)
	local yaw = if self.Phase == "pull" or self.Phase == "thief" then self.yaw else self.me.yaw
	self.rider:Place(
		CFrame.new(seat) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(0, 0, sin(self.time * 3.1) * 0.03)
	)
end

-- Pop: the same cat, one body smaller, where the dent of that size will be.
function Minute:_pop(size: number)
	local Stage = self.ctx.Stage
	local was = self.size
	local feet = self.at
	local middle = feet + V(0, self.tall * 0.55, 0)
	self:_ball(
		middle,
		function()
			return self.most:At("mouth").Position
		end,
		0.42,
		2 + was * 1.6,
		8,
		function()
			self.most:Fill(({ [2] = 0.72, [1] = 0.86, [0] = 1 })[size])
		end
	)
	self:_play("shape.out", { body = was })
	Stage.Freeze(0.05)
	Stage.Fx:Burst("smoke", middle, { size = 2 + was * 4 })
	Stage.Moment("size", feet, { body = size, was = was, stuff = "ink", line = LINE })
	Stage.Ground:Print(self.mama.place, self.tall * 0.36, { craft = "toon" })
	self.flock:Stamp(feet.X, feet.Z, 50 + was * 14)
	self.fall = { x = self.sits.X, y = self.sits.Y, z = self.sits.Z, speed = 16 }
	self.rider:Pose("fall")
	self:_be(size, min(studs(was) * 0.5, studs(size) * 1.9), 0.3)
	self.mama:Mood("scared")
	self.mama:Squash(-0.5)
end

-- ─── The phases ──────────────────────────────────────────────────────────────────────

-- Under the cover (boot/first: her closed eyes over the whole screen) no second of the film passes. When she has her body, he is there
-- and the land stands, it may go: behind it she sleeps.
-- A slow save may find the cover gone: then she is waited for all the same, else the film would begin with an egg.
function Minute:_covered(dt: number): boolean
	if self.open then
		return false
	end
	self.waited = (self.waited or 0) + dt
	local Land, closed = self.ctx:Get("Land"), Cover.Closed()
	local stands = self.mama.mesh and self.rider.hero:Ready() and (not Land or Land:Settled())
	if stands and closed and (self.bare or 0) < BARE then
		if self.ctx.World.Kit:Plain(ROUND) > 0 or not self.ctx.Stage.Camera:Stands() then
			self.bare = (self.bare or 0) + dt
			stands = false
		end
	end
	if stands or self.waited > COVERED then
		if not closed then
			self.open = true
			return false
		elseif ReplicatedFirst:GetAttribute("Ready") == nil then
			ReplicatedFirst:SetAttribute("Ready", "asleep")
		end
	end
	return true
end

-- Each of her eyes by itself: "shut", "half", "open"; without names they are her own again.
function Minute:_lids(left: string?, right: string?)
	self.lids = if left then { left, right, "mSmile" } else nil
	self.held = if left then 1 else (self.held or 0)
	if left then
		self:_face()
	end
end

-- From now on `lids` and `held` say how this body looks.
function Minute:_face()
	local puppet = self.mama.puppet
	if puppet and not rawget(puppet, "_over") then
		local over = puppet._over
		puppet._over = function(this, pose, face, dt)
			over(this, pose, face, dt)
			-- Her head lies still and looks to the front, whatever she dreams of. Only the eye rolls: up to him.
			local held = self.held or 0
			if held > 0 then
				for _, name in
					{ "turn", "nod", "neck", "tilt", "side", "yaw", "roll", "x", "ear", "earL", "earR" }
				do
					pose[name] = (pose[name] or 0) * (1 - held)
				end
				pose.lookX, pose.lookY = 0.45 * held, held
			end
			if self.lids then
				face.eyeL, face.eyeR, face.mouth = self.lids[1], self.lids[2], self.lids[3]
			end
		end
	end
end

function Minute:_wake(dt: number)
	local me, t = self.me, self.time
	if t >= EYES.up then
		Ride.step(me, 0, 0, dt, self.size)
	end
	self:_walk(dt)
	-- He is up there already and waves at whoever looks.
	self:_at(0, "you", function()
		self.rider:Face("laugh")
		self.mama:Mood("calm")
		self.mama.squashX, self.mama.squashV = 0, 0 -- she sleeps: whatever has just put her on does not swing in the first picture
	end)
	if t < EYES.hop then
		self.rider:Pose("sit", {
			rightshoulder = V(-24, 0, 92 + 9 * sin(t * 13)),
			rightelbow = V(-18, 0, 12 + 20 * sin(t * 13 - 0.6)),
			rightwrist = V(0, 0, 14 * sin(t * 13 - 1.3)),
			neck = V(2, 0, -6),
		})
	else
		self:_at(EYES.hop, "hops", function()
			self.rider:Pose("fall")
			self:_play("jump", { at = self.sits, pitch = 1.3 })
		end)
		self:_at(EYES.hop + HOP, "sits", function()
			self.rider:Pose("sit")
			self.rider:Face("sparkle")
			self.mama:Squash(0.05)
		end)
	end
	local blinks = t >= EYES.blink and t < EYES.blink + BLINK
	if t < EYES.peep or blinks then
		self:_lids("shut", "shut")
	elseif t < EYES.open then
		self:_lids("shut", "half")
	elseif t < EYES.both then
		self:_lids("shut", "open")
	elseif self.lids then
		self:_lids()
	end
	if t >= EYES.both then
		self.held = max(0, self.held - dt * 4)
	end
	self:_at(EYES.peep, "peep", function()
		self:_play("pop", { at = self:_head().Position, pitch = 0.6 })
	end)
	self:_at(EYES.both, "awake", function()
		self.mama:Mood("happy")
		self.mama:Squash(-0.08) -- hardly: a whole hill stretches
		self:_play("pop", { at = self:_head().Position, pitch = 0.75 })
	end)
	-- Her other bodies are made while the picture is still close to his face.
	for i, at in { 0.1, 0.35, 0.6 } do
		self:_at(at, "body" .. i, function()
			local body = self:_body(i - 1)
			body:Place(CFrame.new(self.baron + V(0, -400, 0)))
			self.bodies[i - 1] = body
		end)
	end
	self:_at(WAKE - LADDER, "ladder", function()
		self:_ladder(true)
	end)
	self:_at(EYES.both, "purr", function()
		self.ctx.Stage.Sound:Voice(LINE, "happy", { body = 3, at = self:_head().Position })
	end)
	if self.time >= WAKE then
		self:_go("ride")
		self.ctx.Stage.Band:Energy(0.85)
	end
end

-- The first time she is up to her belly in the lake the eye goes round to her side, and he has both arms up.
function Minute:_wades()
	if
		self.deep
		and not self.waded
		and self.seated
		and (self.tapped > 0 or (self.circled or 0) > Flight.LONG)
	then
		self.waded, self.wade = true, 0
		self.rider:Face("laugh")
	end
	if self.wade and self.wade < Flight.WADE - 1.6 then
		local up, t = 128, self.time
		self.cheers = true
		self.rider:Pose("sit", {
			rightshoulder = V(-10, 0, up + 14 * sin(t * 11)),
			leftshoulder = V(-10, 0, -up - 14 * sin(t * 11 + 0.8)),
			neck = V(4 * sin(t * 11), 0, 6 * sin(t * 5.5)),
		})
	elseif self.cheers then
		self.cheers = nil
		self.rider:Pose("sit")
		self.rider:Face("sparkle")
	end
end

-- What she pushes before her in the water.
function Minute:_bow(dt: number)
	local on = self.deep and (self.Phase == "wake" or self.Phase == "ride")
	self.bow = clamp((self.bow or 0) + (if on then dt * 2.5 else -dt * 2.5), 0, 1)
	if self.bow == 0 then
		if self.breaker then
			self.breaker:Destroy()
			self.breaker = nil
		end
		return
	end
	self.breaker = self.breaker or Thing.new(self.ctx.World.Kit, "toon/most_wave", self.parent)
	local swell = sin(self.time * 5)
	self.breaker:At(
		CFrame.new(self.at.X, -1.5 + 1.2 * swell, self.at.Z)
			* CFrame.Angles(0, self.yaw, 0)
			* CFrame.new(0, 0, -10),
		0.6 + 0.4 * smooth(self.bow),
		V(1 + 0.05 * swell, (1.05 + 0.22 * swell) * smooth(self.bow), 1 + 0.05 * swell)
	)
end

function Minute:_walk(dt: number)
	local me = self.me
	self:_stand(me.x, me.z, me.yaw, dt, 0)
	self.mama:Drive(me.speed, me.turn)
	self.yaw = me.yaw
	-- The lake: every foot throws a wall of water, and somebody takes a seat on her nose.
	local ground = if self.ctx:Get("Land") then self.ctx:Get("Land"):Height(me.x, me.z) else 9
	if ground < 1.5 and self.size > 0 then
		self.wet -= dt
		if self.wet <= 0 then
			self.wet = 0.26
			self.foot = -self.foot
			local way = V(-sin(me.yaw), 0, -cos(me.yaw))
			local side = V(cos(me.yaw), 0, -sin(me.yaw)) * self.foot * self.tall * 0.15
			local at = V(me.x, 1, me.z) + way * self.tall * 0.27 + side
			self.ctx.Stage.Fx:Burst(
				"splash",
				at,
				{ size = 1 + self.tall / 8, colour = Color3.fromRGB(120, 214, 255) }
			)
			self:_play("splash", { at = at, pitch = 0.6, volume = 1 })
		end
		if not self.duck and not self.leaves and self.size == 3 then
			self.duck = Thing.new(self.ctx.World.Kit, "toon/duck", self.parent)
			self.ducked = 0
			self:_play("squeak", { at = self:_head().Position, pitch = 1.5 })
		end
	end
end

function Minute:_duckStep(dt: number)
	if not self.duck then
		return
	end
	self.ducked += dt
	if self.leaves then
		self.leaves += dt
		local k = self.leaves
		local at = self.duckAt * CFrame.new(sin(k * 5) * 4, k * 26, -k * 30)
		self.duck:At(at * CFrame.Angles(rad(-20), k * 2, 0), 1.9)
		if k > 3 then
			self.duck:Destroy()
			self.duck = nil
		end
		return
	end
	-- It drops out of the splash onto her nose and stays there, whatever she does.
	local nose = self.mama.place
		* self.mama:Local("mouth")
		* CFrame.new(0, self.tall * 0.075, self.tall * 0.02)
	local drop = max(0, 1 - self.ducked / 0.5) ^ 2 * 40
	self.duckAt = CFrame.new(nose.Position + V(0, drop, 0))
		* CFrame.Angles(0, self.yaw + math.pi + sin(self.ducked * 0.9) * 0.4, 0)
	local land = max(0, 1 - math.abs(self.ducked - 0.6) * 4)
	self.duck:At(self.duckAt, 1.9, V(1 + land * 0.2, 1 - land * 0.3, 1 + land * 0.2))
end

function Minute:_rides(dt: number)
	-- Wherever the eye flies, "forward" on the stick still means where she goes.
	local x, z = Steer.read(self.ctx, (self.turned or 0) + (self.leans or 0))
	self.pushed += if x ~= 0 or z ~= 0 then dt else 0
	local met = Ride.step(self.me, x, z, if self.deep then dt * SLOW else dt, self.size)
	self:_walk(dt)
	self:_wades()
	-- He sees her first: a dot with a hat that stops what it is doing.
	if (self.at - self.baron).Magnitude < 330 then
		self.most:Look(self:_head().Position)
	end
	if met then
		self:_go("thief")
		-- Whoever plays elsewhere finds herself before him: the first picture is his alone. And the fur of a cat that has seen a
		-- vacuum stands on end, so she is as large as she can be.
		local me, dent = self.me, Config.DENTS[1]
		if (self.at - V(dent.x, self.at.Y, dent.z)).Magnitude > 60 then
			local x1, z1, yaw1 = Ride.at(0.94)
			me.x, me.z, me.yaw = x1, z1, yaw1
			self.y = self.height(x1, z1)
		end
		self.from = { x = me.x, z = me.z, yaw = me.yaw }
		self.fall = nil
		self.rider:Pose("sit")
		if self.size ~= 3 then
			self:_be(3, studs(3), 0)
		end
	end
end

function Minute:_thief(dt: number)
	local most, mill, Stage = self.most, self.mill, self.ctx.Stage
	local dent = Config.DENTS[1]
	local k = smooth(self.time / 0.9)
	local x, z = self.from.x + (dent.x - self.from.x) * k, self.from.z + (dent.z - self.from.z) * k
	local to = math.atan2(-(self.baron.X - x), -(self.baron.Z - z))
	local turn = (to - self.from.yaw + math.pi) % (2 * math.pi) - math.pi
	self.yaw = self.from.yaw + turn * smooth(self.time / 1.2)
	self:_stand(x, z, self.yaw, dt)
	self.mama:Drive(if self.time < 0.9 then 14 else 0, 0)

	self:_at(0, "oh", function()
		most:Mood("oh")
		Stage.Band:Energy(0.2)
		self:_play("honk", { at = self.baron, pitch = 1.4 })
	end)
	self:_at(1.25, "greedy", function()
		most:Mood("greedy")
		most:Aim(mill:Hub())
		most:Look(mill:Hub())
	end)
	self:_at(1.65, "suck", function()
		most:Suck(1)
		self.wind = Stage.Sound:Loop("wind", { volume = 0.5 })
	end)
	-- Far away, on its hill.
	for i, at in { 2.1, 2.45, 2.8 } do
		self:_at(at, "mill" .. i, function()
			local hub = mill:Hub()
			mill:Go(({ 0.42, 0.13, 0 })[i], 0.25)
			self:_play("size", { body = 3 - i, was = 4 - i, stuff = "ink" })
			self:_play("shloop", { body = 3 - i, at = most:At("mouth").Position })
			Stage.Fx:Burst("smoke", hub, { size = 16 - i * 4 })
			self:_ball(
				hub,
				function()
					return most:At("mouth").Position
				end,
				0.45,
				9 - i * 1.5,
				40,
				function()
					most:Fill(({ 0.18, 0.36, 0.55 })[i])
				end
			)
		end)
	end
	-- Full. It coughs, and the washing gets it all.
	self:_at(3.32, "cough", function()
		most:Suck(0)
		most:Mood("oh")
		most:Fill(0.75)
		self:_play("sneeze", { at = self.baron, pitch = 0.6 })
		self:_ball(
			most:At("leak").Position,
			function()
				return mill:Cloth()
			end,
			0.62,
			7,
			150,
			function()
				mill:Pants(1, 0.4)
				self:_play("size", { body = 3, was = 0, stuff = "ink" })
				most:Fill(0.5)
			end
		)
	end)
	self:_at(0, "alone", function()
		self:_ladder(false)
	end)
	self:_at(CUTS.both, "ladder", function()
		self:_ladder(true)
	end)
	self:_at(CUTS.both + 0.1, "you", function()
		most:Mood("greedy")
		most:Aim(self:_head().Position)
		most:Look(self:_head().Position)
		self.mama:LookAt(self.baron)
		self.mama:Mood("scared")
		self.lids = { "dot", "dot", "mOh" }
		self:_face()
	end)
	if self.time >= THIEF then
		self:_go("pull")
		most:Suck(1)
		Stage.Fx:Lines(0.5)
		self.ctx.Stage.Band:Energy(0.6)
	end
end

function Minute:_pull(dt: number)
	local most = self.most
	-- Pull away from him and it takes longer. It is of no use, but one has fought.
	local x, z = Steer.read(self.ctx)
	local off = self.at - self.baron
	off = V(off.X, 0, off.Z).Unit
	local against = clamp(x * off.X + z * off.Z, 0, 1)
	self.brace = (self.brace or 0) + (against - (self.brace or 0)) * (1 - exp(-dt * 8))
	self.pulled += dt * (1 - HOLDS * self.brace)
	self:_face() -- a fright: two tiny pupils, in every body

	local n = 4 - self.size -- the dent she stands in: 1 for the hill
	local a, b = Config.DENTS[n], Config.DENTS[min(4, n + 1)]
	local from, to = POPS[n - 1] or 0, POPS[n]
	local k = if to then clamp((self.pulled - from) / (to - from), 0, 1) ^ 2 else 1
	local slip = if self.size == 0 then 1 else k * 0.8
	local px, pz = a.x + (b.x - a.x) * slip, a.z + (b.z - a.z) * slip
	px += off.X * self.brace * self.tall * 0.05
	pz += off.Z * self.brace * self.tall * 0.05
	self:_stand(px, pz, self.yaw, dt, 7 * k - 9 * self.brace + sin(self.time * 31) * k * 1.2)
	self.mama:Drive(-8 * (0.5 + k), 0)
	self.mama:Squash(-(0.3 + 0.7 * k) * (1 + 0.6 * (3 - self.size)) * dt) -- as long as he pulls she gets longer
	self.flock:Pull(most:At("mouth").Position, clamp(self.time / 1.5, 0, 1))
	most:Aim(self:_head().Position)

	for i, at in POPS do
		if self.pulled >= at and self.size == 4 - i then
			self:_pop(3 - i)
			if i == 1 and self.duck and not self.leaves then
				self.leaves = 0
			end
		end
	end
	if self.size == 0 and not self.fall and self.pulled > POPS[3] + 0.2 then
		self:_go("catch")
		self:_calm()
		self:_ladder(false)
		self:_whirl()
	end
end

function Minute:_calm()
	local Stage = self.ctx.Stage
	self.lids = nil
	self.most:Suck(0)
	self.most:Aim(nil)
	self.most:Mood("laugh")
	self.flock:Pull(nil, 0)
	Stage.Fx:Lines(0)
	Stage.Band:Energy(0.1)
	if self.wind then
		self.wind:Stop(0.4)
		self.wind = nil
	end
end

-- He sits in the grass and has her in his arms, across them, so that from half to his left one sees both faces. Both look small now.
function Minute:_sits(dt: number)
	self.rider:Place(self.lap)
	self.handsAt = self.rider:Cradle()
		or self.lap * CFrame.new(0.4, 0.5, -0.8) * CFrame.Angles(0, rad(100), 0)
	self.mama:Place(self.handsAt)
	self.mama:Drive(nil)
	self:_lightStep(dt)
	self:_cries(dt)
end

-- A tear in each of her eyes: it grows on the lower lid, rolls over her cheek and falls, first one, then the other. With the light
-- they are over.
function Minute:_cries(dt: number)
	local wet = self.Phase == "catch" and not self.caught and self.mama.mesh ~= nil
	self.wept = clamp((self.wept or 0) + (if wet then dt * 3 else -dt * 6), 0, 1)
	if self.wept == 0 then
		self:_dry()
		return
	end
	self.tears = self.tears or {}
	local tall = self.mama.height
	local eyes = self.mama.place * self.mama:Local("eyes")
	for i = 1, 2 do
		local tear = self.tears[i]
		if not tear then
			tear = Thing.new(self.ctx.World.Kit, "toon/most_tear", self.parent)
			self.tears[i] = tear
		end
		local u = (self.time / 1.5 + i * 0.5) % 1
		local side = if i == 1 then -1 else 1
		local swells, rolls = smooth(u / 0.45), smooth((u - 0.45) / 0.55)
		tear:At(
			eyes
				* CFrame.new(
					side * (0.165 + 0.03 * rolls) * tall,
					-(0.075 + 0.2 * rolls * rolls) * tall,
					-(0.045 - 0.02 * rolls) * tall
				),
			0.05 * tall * self.wept * (0.25 + 0.75 * swells) * (1 - 0.6 * smooth((u - 0.85) / 0.15))
		)
	end
end

function Minute:_dry()
	for _, tear in self.tears or {} do
		tear:Destroy()
	end
	self.tears = nil
end

-- Lights that came out of her and have not gone into the hose yet: round and round both of them, close by.
function Minute:_whirl()
	for i = 1, LOOSE do
		self.loose[i] = {
			thing = Thing.new(self.ctx.World.Kit, "toon/most_drop", self.parent),
			a = i / LOOSE * 2 * math.pi,
			r = 1.75 + 0.25 * (i % 3),
			up = SUNK + AIR + 0.35 + 0.42 * (i % 4),
			fast = 1.9 + 0.35 * (i % 3),
		}
	end
	-- A finger anywhere: the nearest one is meant.
	local gui = Instance.new("ScreenGui")
	gui.Name = "StoryCatch"
	gui.DisplayOrder = 27
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	local glass = Instance.new("TextButton")
	glass.Name = "Glass"
	glass.Text = ""
	glass.AutoButtonColor = false
	glass.BackgroundTransparency = 1
	glass.Size = UDim2.fromScale(1, 1)
	glass.Parent = gui
	gui.Parent = self.ctx.Player:WaitForChild("PlayerGui")
	self.glass = gui
	self.links = {
		glass.InputBegan:Connect(function(input)
			local kind = input.UserInputType
			if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 then
				local at, bar = input.Position, GuiService:GetGuiInset()
				self:Catch(Vector2.new(at.X + bar.X, at.Y + bar.Y))
			end
		end),
		UserInputService.InputBegan:Connect(function(input)
			if KEYS[input.KeyCode] then
				self:Catch(nil)
			end
		end),
	}
end

function Minute:_unglass()
	if self.glass then
		for _, link in self.links do
			link:Disconnect()
		end
		self.glass:Destroy()
		self.glass = nil
	end
end

function Minute:Catch(at: Vector2?)
	if self.Phase ~= "catch" or self.caught then
		return
	end
	local camera = Workspace.CurrentCamera
	local best, least = nil, math.huge
	for i, one in self.loose do
		local far
		if at then
			local seen = camera:WorldToViewportPoint(one.at)
			far = (Vector2.new(seen.X, seen.Y) - at).Magnitude + (if seen.Z < 0 then 1e4 else 0)
		else
			far = (one.at - self.lap.Position - V(0, 5, 0)).Magnitude
		end
		if far < least then
			best, least = i, far
		end
	end
	local one = self.loose[best]
	self.loose[best] = nil
	self.caught, self.sparked = one.at, 0
	self.spark = one.thing
	self:_unglass()
	self:_play("light.catch")
	self.ctx.Stage.Fx:Burst("stars", one.at, { colour = GOLD, size = 1 })
	self.rider:Face("sparkle")
	-- The others go where all the rest went.
	for i, other in self.loose do
		other.thing:Destroy()
		self:_ball(other.at, function()
			return self.most and self.most:At("mouth").Position or self.baron
		end, 0.5 + i * 0.07, 0.8, 5)
	end
	table.clear(self.loose)
end

-- Both faces are what one looks at here: a light that would pass before them dives and passes below his chin.
function Minute:_past(at: Vector3): Vector3
	local lens, chin = self:_lens(0), (self.mama.place * self.mama:Local("eyes")).Position - V(0, CHIN, 0)
	local way = chin - lens
	local deep = way.Magnitude
	way = way.Unit
	local to = at - lens
	local d = to:Dot(way)
	if d > deep + 0.2 or d < 1 then
		return at -- behind them
	end
	local right = way:Cross(V(0, 1, 0)).Unit
	local side = math.abs(to:Dot(right)) / d * deep -- as wide as it looks beside his face
	local dive = 1 - smooth((side - FACES) / 0.8)
	local low = chin.Y + (lens.Y - chin.Y) * (1 - d / deep) -- the height in which it looks as high as his chin
	return V(at.X, max(self.grass.Position.Y + AIR, at.Y + (min(at.Y, low) - at.Y) * dive), at.Z)
end

function Minute:_catches(dt: number)
	self:_at(0, "sit", function()
		self.small = 1
		self.rider:Size(1)
		self.rider:Pose("sit", CROSSED)
		self.rider:Hold("hold", self.mama) -- cheek to cheek his hand would lie over one of her eyes
		self.rider:Face("sad")
		self.rider:Look(nil)
		self.mama:Mood("sad")
		self:_mow("face")
		self:_sun(true)
	end)
	self:_sits(dt)
	self:_at(0.15, "looks", function()
		self.ctx.Stage.Sound:Voice(LINE, "sad", { body = 0, at = self.handsAt.Position })
	end)
	for i, one in self.loose do
		local a = one.a + self.time * one.fast
		local k = smooth(self.time / 0.35)
		one.at = self:_past(
			self.lap.Position
				+ V(cos(a) * one.r * k, one.up + 0.35 * sin(self.time * 2.6 + i), sin(a) * one.r * k - 0.4)
		)
		one.thing:At(
			CFrame.new(one.at) * CFrame.Angles(0, a * 2, 0),
			(0.36 + 0.05 * sin(self.time * 8 + i)) * max(0.05, k)
		)
	end
	if not self.caught then
		self.mama:LookAt(self:_lens(0)) -- at whoever sits before the screen: help
		if self.time >= CATCH then
			self:Catch(nil)
		end
	elseif self.sparked >= JUMP then
		self:_go("sneeze")
		self:_play("light", { count = 2 })
		self.ctx.Stage.Fx:Burst("stars", self.handsAt.Position + V(0, 1.4, 0), { colour = GOLD, size = 0.8 })
	end
end

-- The one light that is hers: into the hand, and then around both of them. A sneeze blows it away for a moment.
function Minute:_lightStep(dt: number)
	if not self.spark then
		return
	end
	self.sparked += dt
	local t = self.sparked
	local around = self.lap.Position + V(0, 2.9, 0)
	local hand = (self.handsAt * CFrame.new(0, 0.75, -0.55)).Position -- on her breast
	local at
	if t < JUMP then
		local k = smooth(t / JUMP)
		at = self.caught:Lerp(hand, k) + V(0, sin(k * math.pi) * 0.8, 0)
	else
		local since = if self.sneezed
			then self.time + (if self.Phase == "sneeze" then 0 else SNEEZE) - self.sneezed
			else -1
		local far = if since > 0 then 2.6 * exp(-since * 1.6) * smooth(since / 0.12) else 0
		local rest = smooth((t - JUMP - 0.7) / 0.9)
		local a = t * 2.6 + 1
		local r = 2.3 * rest
		at = hand:Lerp(around, rest)
			+ V(cos(a) * r, sin(t * 2.2) * 0.7 * rest, sin(a) * r)
			+ V(0, far, 0)
			+ self.lap.LookVector * far * 0.6
	end
	self.sparkAt = at
	self.spark:At(CFrame.new(at) * CFrame.Angles(0, t * 3, 0), 0.34 + 0.03 * sin(t * 9))
	-- It is in her: she looks at him. She has sneezed: with big eyes at whoever sits before the screen. Then at the light, and he too.
	local sneeze = self.Phase == "sneeze"
	self.mama:LookAt(
		if sneeze and not self.sneezed then self.rider:Head() elseif sneeze then self:_lens(1) else at
	)
	-- He looks after the thief, and only then at what is left to them.
	local thief = self.Phase == "flight" and self.time < AWAY * 0.75 and self.most
	self.rider:Look(if thief then thief:At("seat").Position elseif self.Phase == "flight" then at else nil)
end

function Minute:_sneeze(dt: number)
	self:_sits(dt)
	self:_at(0, "sniffs", function()
		self.mama:Mood("happy")
		self.rider:Face("love")
		self:_play("sniff", { at = self.handsAt.Position, pitch = 1.5 })
	end)
	self:_at(0.2, "sneeze", function()
		self.mama:Do("sneeze", { seconds = 0.9 })
	end)
	self:_at(0.75, "atchoo", function()
		self.sneezed = 0.75
		self.rider:Face(nil)
		self.rider:Hold("holdsneeze", self.mama)
		self:_play("sneeze", { at = self.handsAt.Position, pitch = 1.3 })
		self.ctx.Stage.Fx:Burst("stars", self.handsAt.Position + V(0, 1.6, 0), { colour = GOLD, size = 0.8 })
		self.mama:Mood("happy")
	end)
	if self.time >= SNEEZE then
		self:_go("flight")
	end
end

function Minute:_flies(dt: number)
	local most = self.most
	-- Up, and off to the west over the bridge, faster and faster.
	local t = self.flown
	most:Lift(smooth(t / 1.6) * 34 + max(0, t - 1.4) * 9)
	local far = max(0, t - 1) ^ 2 * 17
	local a, b = self.baron, Config.BRIDGE
	local way = V(b.x - 60 - a.X, 0, b.z - 30 - a.Z).Unit
	local at = a + way * far
	most:Place(CFrame.lookAt(at, at + V(-way.X, 0, -way.Z):Lerp(way, smooth((t - 1.2) / 0.8)) + way * 0.001))
	self.flown += dt
	-- Every drop falls where the path to the bridge will want it.
	self.dropped = self.dropped or 0
	local many = #Config.GOLD
	while self.dropped < many and t > 0.5 + self.dropped * 0.13 do
		self.dropped += 1
		local x, z, up = Rules.drop(self.dropped)
		local ground = V(x, self.height(x, z) + 1.6 + up, z)
		self:_ball(
			most:At("leak").Position,
			function()
				return ground
			end,
			0.7,
			1.6,
			10,
			function()
				self.ctx.Stage.Fx:Burst("land", ground, { size = 0.8, colour = GOLD })
				self:_play("light", { count = self.dropped, at = ground })
				if self.Dropped then
					self.Dropped(self.dropped, ground)
				end
			end
		)
	end
end

-- And three things he should not have swallowed: { seconds, name }.
local LOST = { { 0.9, "bale" }, { 1.35, "ring" }, { 1.8, "puddle" } }

function Minute:_loses()
	for i, row in LOST do
		if self.flown > row[1] and (self.lostOnes or 0) < i then
			self.lostOnes = i
			local at = Config.HOP[row[2]]
			local goal = V(at.x, self.height(at.x, at.z) + at.up, at.z)
			self:_ball(
				self.most:At("leak").Position,
				function()
					return goal
				end,
				0.55,
				3,
				14,
				function()
					self.ctx.Stage.Fx:Burst("smoke", goal, { size = 3 })
					self:_play("pop", { at = goal, pitch = 1.2 - i * 0.15 })
					if self.Lost then
						self.Lost(row[2])
					end
				end
			)
		end
	end
end

function Minute:_away(dt: number)
	self:_at(0, "off", function()
		self:_mow("back")
		self:_sun(false)
		self:_play("giggle", { at = self.baron, pitch = 0.7 })
	end)
	if not self.told then
		self:_sits(dt)
	end
	if self.time >= AWAY and not self.told then
		self.told = true
		self:_release(0.9)
		self.done()
		self:_play("shape.lit", { body = 1 }) -- one light: she could be a horse
	end
end

function Minute:_release(seconds: number)
	if self.camera then
		self.camera:Release(seconds)
		self.camera = nil
	end
	if self.light then
		self.light:Release(6)
		self.light = nil
	end
	self:_ladder(false)
	self:_mow(nil)
	self:_sun(false)
	self:_dry()
	local Hud = self.ctx:Get("Hud")
	if Hud then
		Hud:Quiet("film", false)
	end
end

-- The rider and the kitten of the film go when the real ones are there.
function Minute:Handover()
	local Mount = self.ctx:Get("Mount")
	if Mount then
		Mount:Give("film")
	end
	if self.rider then
		self.rider:Destroy()
		self.rider = nil
		self.mama:Destroy()
		self.mama = nil
		for _, body in self.bodies do
			body:Destroy()
		end
		table.clear(self.bodies)
		if self.spark then
			self.spark:Destroy()
			self.spark = nil
		end
	end
end

-- Something in here is broken: her hands, her picture and her light come back one by one, whatever else can no longer be put away.
function Minute:Break()
	self.told, self.open = true, true
	for _, name in { "_release", "Handover", "Destroy" } do
		local fine, why = pcall(self[name], self, 0)
		if not fine then
			warn("[Story] " .. name .. " of the broken film: " .. tostring(why))
		end
	end
	self.Phase = "over"
end

function Minute:Skip()
	if self.told then
		return
	end
	self:_calm()
	self.mill:Set(0)
	self.mill:Pants(1, 0.01)
	self.ctx.Stage.Fx:Flash(Color3.new(1, 1, 1), 0.15, 0.4)
	self:_drop()
	if self.size ~= 0 then
		self:_be(0, studs(0), 0)
	end
	if self.duck then
		self.duck:Destroy()
		self.duck = nil
	end
	self.fall = nil
	self:_go("flight")
	self.small = 1
	self.rider:Size(1)
	self.rider:Pose("sit", CROSSED)
	self.rider:Face(nil)
	self.rider:Hold("hold", self.mama)
	self:_sits(0)
	self.told = true
	self:_release(0.2)
	self.done()
end

-- What whirls is out of sight, and the glass with it.
function Minute:_drop()
	self:_unglass()
	for _, one in self.loose do
		one.thing:Destroy()
	end
	table.clear(self.loose)
end

function Minute:Over(): boolean
	return self.Phase == "over"
end

function Minute:Step(dt: number)
	if self.Phase == "over" then
		return
	elseif self:_covered(dt) then
		self.rider:Step(dt)
		return
	end
	self.time += dt
	self.clock = (self.clock or 0) + dt
	self:_carries()
	local phase = self.Phase
	if phase == "wake" then
		self:_wake(dt)
	elseif phase == "ride" then
		self:_rides(dt)
	elseif phase == "thief" then
		self:_thief(dt)
	elseif phase == "pull" then
		self:_pull(dt)
	elseif phase == "catch" then
		self:_catches(dt)
	elseif phase == "sneeze" then
		self:_sneeze(dt)
	elseif phase == "flight" then
		self:_away(dt)
	end
	if self.Phase ~= "catch" and self.Phase ~= "sneeze" and self.Phase ~= "flight" then
		self:_seat(dt)
		self.most:Place(CFrame.lookAt(self.baron, V(Config.DENTS[1].x, self.baron.Y, Config.DENTS[1].z)))
	elseif self.Phase == "flight" then
		self:_flies(dt)
		self:_loses()
		if self.flown > 9 and self.told and not self.rider then
			self:_go("over")
			self.most:Destroy()
			self.most = nil
			return
		end
	else
		self.most:Place(CFrame.lookAt(self.baron, V(Config.SNEEZE.x, self.baron.Y, Config.SNEEZE.z)))
	end
	if self.rider then
		self.rider:Step(dt)
	end
	self:_duckStep(dt)
	self:_bow(dt)
	self.most:Step(dt)
	self:_rollBalls(dt)
	local fast = if self.Phase == "wake" or self.Phase == "ride" then self.me.speed else 0
	local small = if self.Phase == "ride" and self.size < 3 then studs(self.size) else nil
	self.flock:Step(dt, self.at and self.at.X or 0, self.at and self.at.Z or 0, fast, small)
end

-- ─── The picture ─────────────────────────────────────────────────────────────────────

-- All of her, who has just become a hill again.
function Minute:_whole(dt: number): (Vector3, Vector3, number)
	local slow = 1 - exp(-dt * 5)
	self.far += (WHOLE.far - self.far) * slow
	self.pitched = (self.pitched or WHOLE.pitch) + (WHOLE.pitch - (self.pitched or WHOLE.pitch)) * slow
	self.round = (self.round or 0) + (WHOLE.side - (self.round or 0)) * slow
	local seen = (self.mama.height or self.tall) * WHOLE.up
	self.eyeTall = (self.eyeTall or seen) + (seen - (self.eyeTall or seen)) * (1 - exp(-dt * 7))
	local ahead = V(-sin(self.eyeYaw), 0, -cos(self.eyeYaw)) * self.tall * 0.1
	local goal = self.at + V(0, self.eyeTall, 0) + ahead
	local back = CFrame.Angles(0, self.eyeYaw + self.round, 0) * CFrame.Angles(-rad(self.pitched), 0, 0)
	local from = goal + back:VectorToWorldSpace(V(0, 0, self.far))
	local floor = self.height(from.X, from.Z) + 4
	return V(from.X, max(from.Y, floor), from.Z), goal, WHOLE.fov
end

-- Where he sits on her head, seen from her feet, front -z, for a height of 1; a little late, for she nods.
function Minute:_nods(dt: number): Vector3
	local now = self.mama:Local("head").Position / (self.mama.height or self.tall)
	local was = if self.noddedBy == self.mama then self.nod else now
	self.noddedBy, self.nod = self.mama, was:Lerp(now, 1 - exp(-dt / NOD))
	return self.nod
end

local function never(): boolean
	return false
end

-- Behind her who is a kitten, a horse or a house: as the real ride films it (systems/mount: Sight), so that nothing stands between
-- the eye and her, no ground and no thing. A house that runs is seen from right behind him on her head.
function Minute:_behind(dt: number): (Vector3, Vector3, number)
	local Mount = self.ctx:Get("Mount")
	self.nothing = self.nothing or Solids.new()
	self.sight = self.sight or { height = self.height, bodies = {}, through = never }
	local look = self.sight
	look.solids = Mount and Mount.Solids and Mount:Solids() or self.nothing
	look.tall = self.tall
	self.as += (self.size - self.as) * (1 - exp(-dt * 11))
	local runs = self.size == 2 and self.me.speed > 2
	self.near = (self.near or 0) + ((if runs then 1 else 0) - (self.near or 0)) * (1 - exp(-dt * 1.7))
	local tall = self.mama.height or self.tall
	local rig = Sight.rig(self.as, self.near, tall, self:_nods(dt) * tall, Seats[LINE])
	local s, c = sin(self.me.yaw), cos(self.me.yaw)
	local goal = self.at + V(c * rig.side - s * rig.ahead, rig.up, -s * rig.side - c * rig.ahead)
	self.looks = (self.looks or 0) - dt
	if self.looks <= 0 then
		self.looks = 0.12
		self.rise = Sight.rise(look, rig, goal, self.eyeYaw, 0, self.rise or 0)
	end
	self.lift = (self.lift or self.rise) + (self.rise - (self.lift or self.rise)) * (1 - exp(-dt * 4))
	local from = Sight.from(rig, goal, self.eyeYaw, rad(self.lift), self.height)
	-- in at once, out slowly
	local share = min(Sight.clear(look, goal, from), 1)
	self.share = (self.share or share)
		+ (share - (self.share or share))
			* (1 - exp(-dt * (if share < (self.share or share) then 34 else 2.6)))
	self.far, self.pitched, self.eyeTall, self.round = rig.far, rig.pitch, rig.up, 0
	return goal:Lerp(from, self.share), goal + V(0, tall * 0.08 * (1 - self.near), 0), rig.fov
end

-- With him behind her head she looks where she walks and a little to both sides. Left to herself she turns to whatever there is, and
-- her ear sweeps through the eye.
function Minute:_ahead()
	if self.looksAhead == self.mama then
		return
	end
	self.looksAhead = self.mama
	self.mama:LookAt(function()
		local a = self.me.yaw + GLANCE * sin(self.time * 0.9)
		return self.at + V(-sin(a), 0, -cos(a)) * (3 * self.tall) + V(0, 0.8 * self.tall, 0)
	end)
end

-- On her: first round her face and over one ear, then behind her head. As a smaller one she is seen from behind; when she
-- becomes a hill again one sees all of her for a moment, from the front side, and then flies back to the seat. In the lake the eye
-- goes round to her side once.
function Minute:_after(dt: number, from: Vector3, goal: Vector3, place: CFrame): (Vector3, Vector3)
	local a, sits = self.after, self.sits
	if self.fall and (not a or a.fall ~= self.fall) then
		local eye, at = place * self.leftFrom, place * self.leftGoal
		-- From far away or from before him it is a cut, in the smoke: on the way behind him it would go through him.
		local cut = (eye - sits).Magnitude > 30 or place:VectorToObjectSpace(eye - sits).Z < 1
		a = {
			fall = self.fall,
			from = eye - sits,
			way = (at - eye).Unit,
			time = if cut then 9 else 0,
			share = 1,
		}
		self.after = a
	end
	a.time += dt
	if not self.fall then
		a.share *= exp(-dt * 12)
		if a.share < 0.01 then
			self.after, self.leftAt = nil, nil
			return from, goal
		end
	end
	local u = 1 - exp(-a.time * 10)
	local wide = 1 + 0.6 * clamp(((self.small or 1) - 0.25) / 0.75, 0, 1) -- all of him, as long as he is large
	local eye = place:VectorToWorldSpace(V(0, AFTER.up, AFTER.back) * wide)
	local to = sits + eye
	local him = V(0, 3.4 * (self.small or 1), 0) - eye -- his face, and it counts more than she does
	local way = him.Unit * 1.4 + (self.at + V(0, self.tall * 0.5, 0) - to).Unit
	local now = sits + a.from:Lerp(eye, u)
	return from:Lerp(now, a.share), goal:Lerp(now + a.way:Lerp(way.Unit, u) * 12, a.share)
end

function Minute:_rideEye(dt: number): (CFrame, number)
	local yaw = self.me.yaw
	self.eyeYaw = self.eyeYaw or yaw
	local off = (yaw - self.eyeYaw + math.pi) % (2 * math.pi) - math.pi
	self.eyeYaw += off * (1 - exp(-dt * (if self.size == 3 then 5 else 2.6)))
	local tall = studs(3)
	local place = CFrame.new(self.at) * CFrame.Angles(0, self.eyeYaw, 0)
	local from, goal, fov
	local nods = 0 -- how much of her nodding the eye goes with: all of it on the first flight, for she breathes and he sits on her
	if self.size ~= 3 then
		if self.seated or self.boards then
			-- She shrank under the eye: down after her.
			self.leftAt = 0
			self.seated, self.boards, self.wade = nil, nil, nil
			self.as, self.near, self.share, self.looks, self.lift = self.size, 0, nil, nil, nil
		end
		from, goal, fov = self:_behind(dt)
		self.on = 0
		if self.leftAt then
			from, goal = self:_after(dt, from, goal, place)
			from = V(from.X, max(from.Y, self.height(from.X, from.Z) + 0.6), from.Z)
		end
	elseif not self.seated and self.tapped > 0 then
		-- A hill again.
		self.leftAt = nil
		self.boards = (self.boards or 0) + dt
		if self.boards < WHOLE.long then
			from, goal, fov = self:_whole(dt)
			self.stood = { place:PointToObjectSpace(from) / tall, place:PointToObjectSpace(goal) / tall, fov }
			self.on, self.as = 0, 3
		else
			local a = self.stood
			local f, g, wide, on = Flight.aboard(self.boards - WHOLE.long, a[1], a[2], a[3])
			from, goal, fov = place * (f * tall), place * (g * tall), wide
			self.on = on
			self.seated = self.boards - WHOLE.long >= Flight.ABOARD
		end
	else
		self.seated = true
		self.circled = (self.circled or 0) + dt
		if self.Phase ~= "wake" or self.time > EYES.both then
			self:_ahead()
		end
		local f, g, wide, on
		nods = 1
		if self.wade then
			self.wade += dt
			f, g, wide, on = Flight.wade(self.wade)
			if self.wade >= Flight.WADE then
				self.wade = nil
			end
			-- Beside her ear all of it, or the eye brushes her skin; far off over the water none, or the lake would rock.
			nods = 1 - smooth(((f - Flight.CROWN).Magnitude - 0.45) / 0.5)
		else
			f, g, wide, on = Flight.first(if self.tapped > 0 then Flight.LONG else self.circled)
		end
		from, goal, fov = place * (f * tall), place * (g * tall), wide
		self.on = on
	end
	if self.size == 3 then
		-- Near him the eye goes where her head goes: he is close there, and would nod out of the picture.
		local head = CFrame.new(self.at) * CFrame.Angles(0, yaw, 0) * (self:_nods(dt) * tall)
		local off = (head - place * (Flight.CROWN * tall)) * max(nods, self.on)
		from, goal = from + off, goal + off
		self.leftFrom, self.leftGoal = place:PointToObjectSpace(from), place:PointToObjectSpace(goal)
	end
	local way = goal - from
	self.turned = math.atan2(-way.X, -way.Z) - self.eyeYaw
	return self.ctx.Stage.Camera.look(from, goal), fov
end

-- From him to her along the ground, and to the right of that: there is meadow, in the north stands the dog.
function Minute:_line(to: any?): (Vector3, Vector3)
	local way = (if to then V(to.x, 0, to.z) else self.at) - self.baron
	way = V(way.X, 0, way.Z).Unit
	return way, V(-way.Z, 0, way.X)
end

-- Five cuts in five seconds, each with one thing to see.
function Minute:_robs(t: number): (CFrame, number)
	local look = self.ctx.Stage.Camera.look
	local baron = self.baron
	local way, right = self:_line()
	if t < CUTS.mill then
		-- Who is that? All of his machine, and all of her above it; and then up to his face.
		local k = smooth((t - 0.75) / 0.65)
		local near = smooth((t - 1.2) / 0.7)
		way, right = self:_line(Config.DENTS[1]) -- she still walks: the picture waits for her where she will stand
		local from = (baron + right * 125 + way * 62 + V(0, 24, 0)):Lerp(
			baron + way * (56 - 7 * near) + right * 17 + V(0, 34, 0),
			k
		)
		local goal = (baron + way * 62 + V(0, 44, 0)):Lerp(baron + V(0, 26.5, 0), k)
		return look(from, goal), 60 - 30 * k
	elseif t < CUTS.bag then
		-- Far away in the north, from behind the mill: over the dog one sees her stand there.
		local k = smooth((t - CUTS.mill) / (CUTS.bag - CUTS.mill))
		local hill = V(Config.MILL.x, self.height(Config.MILL.x, Config.MILL.z), Config.MILL.z)
		return look(hill + V(-78, 92 - 22 * k, -148 + 30 * k), hill + V(6, 52 - 44 * k, 0)), 52 - 16 * k
	elseif t < CUTS.washing then
		-- It does not fit: the bag stands over him like a hill.
		local k = smooth((t - CUTS.bag) / 0.8)
		return look(baron + way * 62 + right * 30 + V(0, 14, 0), baron + V(0, 36, 0)), 60 - 6 * k
	elseif t < CUTS.both then
		local k = smooth((t - CUTS.washing) / 0.9)
		local cloth = self.mill:Cloth()
		return look(V(cloth.X - 74, 34, cloth.Z - 196), cloth + V(0, -26 + 8 * k, 0)), 40 + 14 * k
	end
	return self:_duel(0)
end

-- He and she from the side, nearer with every pop. She pulls away from him: that is to the right in the picture.
function Minute:_duel(dt: number): (CFrame, number)
	local want = DUEL[self.size + 1]
	local now = self.duel or table.clone(want)
	self.duel = now
	for i, goal in want do
		now[i] += (goal - now[i]) * (1 - exp(-dt * 4))
	end
	local way, right = self:_line()
	local her = self.at + V(0, self.tall * 0.5, 0)
	local goal = (self.baron + V(0, 20, 0)):Lerp(her, now[2])
	local from = goal + right * now[1] * cos(now[4]) - way * now[1] * sin(now[4])
	from = V(from.X, max(self.baron.Y + now[3], self.height(from.X, from.Z) + 5), from.Z)
	return self.ctx.Stage.Camera.look(from, goal + V(0, now[5], 0)), 52
end

-- Where the eye stands while he holds her: as low as they sit, half to his left.
function Minute:_lens(k: number): Vector3
	local a = rad(52 - 6 * k)
	local at = (self.lap * CFrame.new(-6.7 * sin(a), 0, -6.7 * cos(a))).Position
	return V(at.X, max(self.lap.Y + 2.5, self.height(at.X, at.Z) + 1.4), at.Z)
end

-- In the morning the eye looks at the two of them against the sun, and she, whom one has to love now, would be a dark lump. So for these
-- two pictures, between two cuts, it stands behind the lens.
function Minute:_sun(on: boolean)
	if on and not self.sun then
		self.sun = self.ctx.Stage.Light:Push("face", { clock = 16.1 }, 0)
	elseif not on and self.sun then
		self.sun:Release(0)
		self.sun = nil
	end
end

-- No blade of grass between the eye and the two of them: "face", "back" (over his shoulder) or nil.
function Minute:_mow(where: string?)
	local Land = self.ctx:Get("Land")
	if Land and Land.Roof then
		local at = if where == "back"
			then (self.lap * CFrame.new(1, 0, 1.5)).Position
			else self.lap.Position:Lerp(self:_lens(0), 0.6)
		Land:Roof("minute", if where then { x = at.X, z = at.Z, r = 5.5, low = -1e6, high = -1e6 } else nil)
	end
end

function Minute:_film(): (CFrame, number)
	-- The eye has no clock of its own: when the film stands still, so does it.
	local dt = (self.clock or 0) - (self.filmed or 0)
	self.filmed = self.clock or 0
	local at, fov = self:_eye(dt)
	return self:_makeRoom(at, fov, dt), fov
end

-- Who the picture is about, for the guard behind every camera (Stage/Guard): his middle, how tall, whose body that is.
function Minute:_about(): (Vector3?, number, any)
	local phase, t = self.Phase, self.time
	local most, mama = self.most, self.mama
	if phase == "wake" and t < EYES.hop then
		return mama.place * mama:Local("eyes").Position, self.tall * 0.14, mama
	elseif phase == "wake" or phase == "ride" then
		if self.fall then
			return self.sits + V(0, 2, 0), 4, mama
		end
		local whole = self.boards and self.boards < WHOLE.long and self.size == 3
		if self.size == 3 and not whole or self.size == 2 and (self.near or 0) > 0.5 then
			return self.sits + V(0, 2, 0), 4, mama
		end
	elseif phase == "thief" and t < CUTS.mill or phase == "thief" and t >= CUTS.bag and t < CUTS.washing then
		return most:At("bag").Position, 20, nil
	elseif phase == "thief" and t < CUTS.bag then
		return self.mill:Hub(), 20, nil
	elseif phase == "thief" and t < CUTS.both then
		return self.mill:Cloth() + V(0, -18, 0), 30, nil
	elseif phase == "catch" or phase == "sneeze" then
		return self.handsAt and self.handsAt.Position + V(0, 0.8, 0), 2, mama
	elseif phase == "flight" or phase == "over" then
		return if self.rider then self.rider:Head() else self.lap.Position + V(0, 3, 0), 1.6, nil
	end
	return self.at + V(0, self.tall * 0.5, 0), self.tall, mama
end

-- While the ladder is there the eye turns a little to the right: so she stands beside it and not behind it.
function Minute:_makeRoom(at: CFrame, fov: number, dt: number): CFrame
	local phase, t = self.Phase, self.time
	local want = if phase == "ride" or phase == "wake" and t >= WAKE - LADDER
		then ASIDE.ride
		elseif phase == "pull" or phase == "thief" and t >= CUTS.both then ASIDE.duel
		else 0
	-- These begin with a cut; only on her back it goes slowly.
	self.aside = if phase == "ride" or phase == "wake"
		then (self.aside or 0) + (want - (self.aside or 0)) * (1 - exp(-dt * 4))
		else want
	if self.aside < 1e-3 then
		self.leans = 0
		return at
	end
	local glass = Workspace.CurrentCamera.ViewportSize
	self.leans = -math.atan(2 * self.aside * math.tan(rad(fov / 2)) * glass.X / glass.Y)
	return at * CFrame.Angles(0, self.leans, 0)
end

function Minute:_eye(dt: number): (CFrame, number)
	local phase, t = self.Phase, self.time
	local look = self.ctx.Stage.Camera.look
	if phase == "wake" or phase == "ride" then
		return self:_rideEye(dt)
	elseif phase == "thief" then
		return self:_robs(t)
	elseif phase == "pull" then
		return self:_duel(dt)
	elseif phase == "catch" or phase == "sneeze" then
		-- Close, from where she looks to: two faces, cheek to cheek.
		local k = smooth((if phase == "catch" then t else t + CATCH) / (CATCH + SNEEZE))
		return look(self:_lens(k), (self.lap * CFrame.new(0.05, 2.7, -0.45)).Position), 41 - 5 * k
	end
	-- From behind his shoulder, along his own gaze: the head lower left, the thief over the land, higher and smaller.
	local k = smooth(t / AWAY)
	local from = self.lap * CFrame.new(2, 3.5 + 0.3 * k, 4.5 + 1.3 * k)
	return from * CFrame.Angles(0, rad(2), 0) * CFrame.Angles(rad(3 + 11 * smooth(t / 1.8)), 0, 0), 58
end

function Minute:Destroy()
	if self.wind then
		self.wind:Stop(0)
	end
	self:_release(0)
	for _, ball in self.balls do
		ball.thing:Destroy()
	end
	self:_drop()
	if self.duck then
		self.duck:Destroy()
	end
	if self.breaker then
		self.breaker:Destroy()
		self.breaker = nil
	end
	self:Handover()
	if self.most then
		self.most:Destroy()
	end
	self.flock:Destroy()
end

return Minute
