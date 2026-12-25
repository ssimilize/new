--[[
	Cord: the cord of a land (shared/Cords). Ten threads out of the ten beds, each in the colour of its heart, run together high over the middle and
	hang down there as one cord with a tassel. Under their knot hangs a hoop with ten toys, one for each heart, like the mobile over a cradle.

		local cord = Cord.new(ctx, row)                 row of Cords.List
		cord:Step(now, dt, me, size, state)             me = where I am, state = { shows, down, grown, lit, all, could, where, spent, wonder, flowers,
		                                                hands, mine, free }: is it there for me; does it hang down to me; how far the light has
		                                                climbed the threads after my tenth heart, 0 to 1; the threads I light and those all hands
		                                                light (bits); could = { ["3"] = user }, where(user) = where she is; pulled today; the rest
		                                                from global.Hills
		cord:Destroy()

	- Whoever is under it has hold of it: a kitten hangs from the tassel, a hill has it between two fingers. It gives way with a rising note; let go
	  in time and it springs back. After Cords.HOLD it has been pulled: light runs up the cord and out along all ten threads into the beds.
	- When the land still has to rest my mitten stays on the cord and the tassel winds itself up with it, as high as it takes: the next wonder
	  here is that of everybody whose mitten hangs there. Until then I may do what I like.
	- As soon as the land is ready again the tassel trembles and jingles every few seconds: come and pull.
	- Has it been mine today it hangs high and sways; tomorrow it is down again.
	- A thread is dark, and its toy grey, as long as neither I nor a hand at the cord has its heart. What the hands light together glows. If
	  somebody here has a heart that is missing, its toy sends her a trail of sparks: come, it is you.
	- As long as all who are here could not do it together the tassel hangs high: one sees what is missing, there is nothing to pull.
	- While the land does its wonder the threads are out of the way. Round the foot of the cord lies a flower for each guest who has stayed.
	- When somebody has pulled, for three seconds the light out of everybody's hand flies the way of that land (Cord.lights).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Cords = require(ReplicatedStorage.Systems.Hills.Cords)
local Lands = require(ReplicatedStorage.Content.Lands)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Beds = require(ReplicatedStorage.Systems.Story.Config).BEDS

local Cord = {}
Cord.__index = Cord

local C, A, V = CFrame.new, CFrame.Angles, Vector3.new
local sin, cos, exp, clamp = math.sin, math.cos, math.exp, math.clamp
local FAR = 950
local ROPE, ROPES = 12, 9 -- studs of one piece of the cord, and so many
local BITS = 5 -- pieces of a thread
local HANDS = 12 -- mittens one can count
local KNOT = 8 -- studs over a bed where its thread begins
local UP = 46 -- so high it hangs when it has been pulled
local RISES = 2.6 -- seconds of the light from the tassel to the beds
local DARK = Color3.fromRGB(92, 86, 116)
local GREY = Color3.new(0.34, 0.33, 0.44)
local HANGS = 24 -- the hoop, studs under the knot
local CALLS = 5 -- seconds between two trails of sparks
local NOTES = { 1, 1.26, 1.5, 2 }
local HUES =
	{ 0xFF4A5C, 0xFF8328, 0xFFC21F, 0xB9E34B, 0x4FD07A, 0x35CDF2, 0x4A84FF, 0x8757F2, 0xD65BFF, 0xFF6DB4 }

local function hue(n: number): Color3
	local c = HUES[n]
	return Color3.fromRGB(c // 65536, c // 256 % 256, c % 256)
end

function Cord.new(ctx: any, row: any): any
	local Land = ctx:Get("Land")
	local function high(x: number, z: number): number
		return math.max(Land:Height(x, z), Land:Water(x, z))
	end
	local self = setmetatable({
		ctx = ctx,
		row = row,
		beds = {},
		flowers = {},
		hands = {},
		there = false,
		give = 0, -- how far it has been pulled, 0 to 1
		up = 0, -- how far it is wound up, studs
		note = 0,
	}, Cord)
	for n, bed in Beds[row.land] do
		self.beds[n] = V(bed.x, high(bed.x, bed.z) + KNOT, bed.z)
	end
	self:_foot()
	return self
end

-- Over whatever one stands on there: in the lagoon that is the bell of Medusa, and under it nobody would see the tassel. Asked again whenever it
-- appears, for the land of another system may be told later than this one begins.
function Cord:_foot()
	local Land, row = self.ctx:Get("Land"), self.row
	self.foot = V(row.x, math.max(Land:Height(row.x, row.z), Land:Water(row.x, row.z)), row.z)
end

function Cord.names(land: string): { string }
	local list = { "cord/rope", "cord/knot", "cord/" .. land, "cord/flower", "cord/hand", "cord/hoop" }
	for n in Cords.KINDS do
		table.insert(list, "cord/mark_" .. n)
	end
	return list
end

function Cord:_show(on: boolean)
	if on == self.there then
		return
	end
	local Kit = self.ctx.World.Kit
	if on and not Kit:Expect(Cord.names(self.row.land)) then
		return
	end
	self.there = on
	if on then
		self:_foot()
	else
		for _, list in { self.ropes, self.hands } do
			for _, one in list do
				Kit:Drop(one)
			end
		end
		self.hands = {}
		for _, toy in self.toys do
			Kit:Drop(toy.thing)
		end
		Kit:Drop(self.hoop)
		Kit:Drop(self.knot)
		Kit:Drop(self.tassel)
		self.folder:Destroy()
		self.ropes, self.tassel, self.folder, self.threads, self.toys = nil, nil, nil, nil, nil
		return
	end
	self.ropes = {}
	for i = 1, ROPES do
		self.ropes[i] = Kit:Put("cord/rope", C(0, -500, 0))
	end
	self.knot = Kit:Put("cord/knot", C(self.foot + V(0, Cords.TOP, 0)))
	self.tassel = Kit:Put("cord/" .. self.row.land, C(0, -500, 0))
	self.hoop = Kit:Put("cord/hoop", C(self.foot + V(0, Cords.TOP - HANGS, 0)))
	self.toys, self.look = {}, nil
	for n in Cords.KINDS do
		self.toys[n] = { thing = Kit:Put("cord/mark_" .. n, C(0, -500, 0), { colour = GREY }), glad = -99 }
	end
	self.folder = Instance.new("Folder")
	self.folder.Name = "HillCord"
	self.threads = {}
	local top = self.foot + V(0, Cords.TOP, 0)
	for n, from in self.beds do
		-- A thread hangs through a little; it does not move, only its light does.
		local pieces, was = {}, from
		for i = 1, BITS do
			local u = i / BITS
			local at = from:Lerp(top, u) - V(0, 0.09 * (top - from).Magnitude * 4 * u * (1 - u), 0)
			local part = Instance.new("Part")
			part.Shape = Enum.PartType.Cylinder
			part.Size = V((at - was).Magnitude + 0.6, 1.8, 1.8)
			part.CFrame = CFrame.lookAt((at + was) / 2, at) * A(0, math.pi / 2, 0)
			part.Color, part.Material = DARK, Enum.Material.SmoothPlastic
			part.Anchored, part.CastShadow = true, false
			part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
			part.Parent = self.folder
			pieces[i], was = part, at
		end
		self.threads[n] = pieces
	end
	self.folder.Parent = workspace
end

-- Which threads are lit, and by whom. Only when something has changed.
function Cord:_threads(now: number, state: any)
	local grown = math.floor((state.grown or 0) * BITS + 0.001)
	local mine, all = state.lit or 0, state.all or 0
	local look = mine * 4096 + all + grown * 0.1
	if look == self.look then
		return
	end
	local Kit, first = self.ctx.World.Kit, self.look == nil
	self.look = look
	local new = 0
	for n, pieces in self.threads do
		local by = Cords.has(all, n)
		local on = by or Cords.has(mine, n)
		for i, part in pieces do
			part.Color = if on or i <= grown then hue(n) else DARK
			part.Material = if by then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
		local toy = self.toys[n]
		on = on or grown >= BITS
		if toy.on ~= on then
			toy.on = on
			local at = toy.thing:GetPivot()
			Kit:Drop(toy.thing)
			toy.thing = Kit:Put("cord/mark_" .. n, at, if on then nil else { colour = GREY })
		end
		if by and not toy.by and not first then
			new += 1
			toy.glad = now + new * 0.14 -- one after the other, a note higher each
			toy.pitch = 0.9 * 2 ^ (new / 7)
		end
		toy.by = by
	end
end

-- The hoop turns, the toys turn the other way; one that has just been lit hops. A missing one calls whoever has it.
function Cord:_toys(now: number, state: any)
	local Stage = self.ctx.Stage
	local middle = C(self.foot + V(0, Cords.TOP - HANGS + 0.6 * sin(now * 0.6), 0))
		* A(0, now * 0.05, 0.03 * sin(now * 0.8))
	self.hoop:PivotTo(middle)
	for n, toy in self.toys do
		local a = n / #self.toys * 2 * math.pi
		local s = now - toy.glad
		local hop = if s > 0 and s < 2 then 5 * exp(-s * 2.4) * sin(s * 12) else 0
		if s > 0 and toy.pitch then
			Stage.Sound:Play("bell", { at = self.foot + V(0, 40, 0), pitch = toy.pitch, volume = 0.7 })
			Stage.Fx:Burst("stars", toy.at or self.foot, { size = 5, colour = hue(n) })
			toy.pitch = nil
		end
		local at = middle
			* C(cos(a) * Cords.HOOP, -1 + hop, sin(a) * Cords.HOOP)
			* A(0.08 * sin(now * 1.1 + n), now * 0.35 + n, 0.08 * cos(now * 0.9 + n * 2))
		toy.at = (at * C(0, -11, 0)).Position
		toy.thing:PivotTo(at)
	end
	local beat = now % CALLS
	if beat < 1.6 and now >= (self.trail or 0) then
		self.trail = now + 0.1
		for id, user in state.could or {} do
			local toy, goal = self.toys[tonumber(id)], state.where and state.where(user)
			if goal then
				local u = beat / 1.6
				local at = toy.at:Lerp(goal + V(0, 4, 0), u) + V(0, 14 * math.sin(u * math.pi), 0)
				Stage.Fx:Burst("sparkle", at, { size = 2.4 - u, colour = hue(tonumber(id) :: number) })
			end
		end
	end
end

-- Light on its way up the cord and out to the beds.
function Cord:_shines(now: number)
	local s = now - (self.pulled or -99)
	if s > RISES + 1.2 then
		if self.lit then
			self.lit, self.look = false, nil -- each as it was
		end
		return
	end
	self.lit = true
	local Stage = self.ctx.Stage
	local u = (s - RISES * 0.35) / (RISES * 0.65) -- 0 at the knot, 1 in the bed
	for _, pieces in self.threads do
		for i, part in pieces do
			local here = u - (BITS - i) / BITS
			part.Material = if here > 0 and here < 0.5
				then Enum.Material.Neon
				else Enum.Material.SmoothPlastic
		end
	end
	if u >= 1 and not self.rang then
		self.rang = true
		for n, bed in self.beds do
			Stage.Fx:Burst(if n % 2 == 0 then "sparkle" else "stars", bed, { size = 4 })
		end
		Stage.Sound:Play("bell", { at = self.foot + V(0, 30, 0), pitch = 0.5 })
	end
end

function Cord:_holds(dt: number, me: Vector3?, size: number, state: any): boolean
	local Stage, foot = self.ctx.Stage, self.foot
	local far = if me then ((me - foot) * V(1, 0, 1)).Magnitude else math.huge
	local near = me ~= nil and far < Cords.REACH[size + 1] and me.Y < foot.Y + 60
	if not near then
		self.free = true
	end
	local down = self.up < 2
	local holds = near and down and self.free == true and not state.spent and not state.mine and not self.asks
	if holds then
		self.give = math.min(1, self.give + dt / Cords.HOLD)
		local note = math.floor(self.give * #NOTES + 0.001)
		if note > self.note then
			self.note = note
			Stage.Sound:Play("bell", { at = foot + V(0, 10, 0), pitch = 0.8 * NOTES[note], volume = 0.6 })
			Stage.Buzz("light")
		end
		if self.give >= 1 then
			self.asks, self.free = true, false
			local ctx = self.ctx
			task.spawn(function()
				local ok, said = ctx.Net:Request("Cord", { land = self.row.land })
				local at = ctx:Now()
				self.asks = false
				if ok and said.at then
					self.pulled, self.rang = at, false
					Stage.Sound:Play("hill.gong", { at = foot + V(0, 20, 0), pitch = 1.8 })
					Stage.Fx:Burst("stars", foot + V(0, Cords.LOW + 12, 0), { size = 5 })
				elseif ok and said.rest then
					self.grabs = at
					Stage.Sound:Play("whoosh", { at = foot + V(0, 10, 0) })
				end
			end)
		end
	else
		self.give = math.max(0, self.give - dt * 3)
		if self.give == 0 then
			self.note = 0
		end
	end
	return holds
end

function Cord:Step(now: number, dt: number, me: Vector3?, size: number, state: any)
	local eye = workspace.CurrentCamera.CFrame.Position
	self:_flowers(if (eye - self.foot).Magnitude < FAR / 2 then state.flowers or 0 else 0)
	local wonder = if state.wonder and state.wonder.land == self.row.land then state.wonder else nil
	self:_show(state.shows and (eye - self.foot).Magnitude < FAR and not (wonder and now >= wonder.at))
	if not self.there then
		self.give, self.note = 0, 0
		return
	end
	local holds = self:_holds(dt, me, size, state)
	if not self.lit then
		self:_threads(now, state)
	end
	self:_toys(now, state)
	self:_shines(now)
	-- How high it hangs: wound up while the land rests, high when it has been pulled today, else down where one can take it.
	local rests = (state.free or 0) - now
	local want = if now - math.max(self.pulled or -99, self.grabs or -99) < 1
		then 0
		elseif state.spent or not state.down then UP
		elseif state.mine and state.all ~= Cords.ALL then 3
		elseif state.mine then 8 + (UP - 8) * clamp(rests / Cords.SAME, 0, 1)
		else 0
	self.up += (want - self.up) * math.min(1, dt * 1.6)
	local s = now - (self.pulled or -99)
	local bounce = if s < 3 then 5 * exp(-s * 2) * sin(s * 11) else 0
	-- Ready again: it cannot keep still.
	local shiver = 0
	if
		rests <= 0
		and state.down
		and not state.spent
		and not state.mine
		and not state.wonder
		and not holds
	then
		local beat = now % 7
		shiver = if beat < 1.1 then sin(beat / 1.1 * math.pi) else 0
		if beat < 1.1 and now - (self.rung or -9) > 3 then
			self.rung = now
			self.ctx.Stage.Sound:Play("bell", { at = self.foot + V(0, 20, 0), pitch = 1.6, volume = 0.35 })
			self.ctx.Stage.Fx:Burst(
				"sparkle",
				self.foot + V(0, Cords.LOW + Cords.LONG * 0.6, 0),
				{ size = 4 }
			)
		end
	end
	local sag = 4 * self.give + bounce + shiver * 0.7 * sin(now * 31)
	local lean = V(0.8 * sin(now * 0.9), 0, 0.8 * cos(now * 0.7))
	if holds and me then
		local way = (me - self.foot) * V(1, 0, 1)
		lean = lean:Lerp(way * 0.7 + V(1.6 * sin(now * 5), 0, 0), math.min(1, self.give * 3)) -- she swings from it
	end
	local top = self.foot + V(0, Cords.TOP, 0)
	local high = Cords.LOW + Cords.LONG + self.up - sag
	local knot = self.foot + V(0, high, 0) + lean
	local long = (top - knot).Magnitude
	local down = CFrame.lookAt(knot, top) * A(-math.pi / 2, 0, 0) -- y runs up the cord
	local twist = 0.25 * sin(now * 0.5) + self.give * 2.4
	for i, rope in self.ropes do
		local from = (i - 1) * ROPE
		rope:PivotTo(if from < long then down * C(0, from, 0) * A(0, twist, 0) else C(0, -500, 0)) -- what is wound up is in the knot
	end
	self.tassel:PivotTo(down * A(0, 0.5 * sin(now * 0.6), 0) * A(0, 0, shiver * 0.09 * sin(now * 27)))
	self:_mittens(#(state.hands or {}), down * A(0, twist, 0), now)
end

-- One above the other, round the cord, over the tassel. A new one slaps on.
function Cord:_mittens(n: number, down: CFrame, now: number)
	local Kit = self.ctx.World.Kit
	n = math.min(n, HANDS)
	while #self.hands > n do
		Kit:Drop(table.remove(self.hands))
	end
	for i = #self.hands + 1, n do
		self.hands[i] = Kit:Put("cord/hand", down)
		self.slap = now
		self.ctx.Stage.Sound:Play("pop", { at = down.Position, pitch = 0.9 + i * 0.05 })
	end
	for i, one in self.hands do
		local hop = if i == n then 1.5 * exp(-(now - (self.slap or -9)) * 6) else 0
		one:PivotTo(
			down * C(0, 3.5 + (i - 1) * 3.4, 0) * A(0, i * 2.1, 0) * C(0, 0, -2.4 - hop) * A(0, math.pi, 0)
		)
	end
end

-- Of the guests, one beside the other, for everybody to see until the next one is pulled here.
function Cord:_flowers(n: number)
	local Kit = self.ctx.World.Kit
	while #self.flowers > n do
		Kit:Drop(table.remove(self.flowers))
	end
	for i = #self.flowers + 1, math.min(n, 12) do
		local a, r = i * 2.4, 15 + 1.1 * i
		local at = self.foot + V(cos(a) * r, 0.2, sin(a) * r)
		self.flowers[i] = Kit:Put("cord/flower", C(at) * A(0, a, 0))
		self.ctx.Stage.Sound:Play("pop", { at = at, pitch = 1 + i * 0.06 })
		self.ctx.Stage.Fx:Burst("petals", at, { size = 1.5 })
	end
end

function Cord:Destroy()
	self:_flowers(0)
	self:_show(false)
end

-- Somebody has pulled: for three seconds the light out of my hand flies there.
function Cord.lights(ctx: any, me: Vector3, land: string, s: number)
	local middle = Lands.ById[land]
	local way = (V(middle.x, me.Y, middle.z) - me) * V(1, 0, 1)
	if way.Magnitude > 60 then
		local u = s % 0.5 / 0.5
		ctx.Stage.Fx:Burst(
			"sparkle",
			me + way.Unit * (3 + 26 * u) + V(0, 4 + 5 * u, 0),
			{ size = 1.6 - u * 0.6, colour = Worlds.ById[land].colours.accent }
		)
	end
end

return Cord
