--[[
	Hill: everything on one kite hill, while she is near: eight reels with ropes, the washing line, the heaps, slender trees that tell the gusts,
	and all kites that are up.

	  Hill.new(ctx, id) -> hill      hill:Step(dt, now)      hill:Destroy()      hill.mine = my own part of it (Mine) or nil
	  hill:Caught(id, kind)  hill:Sheep(at | nil, gently)  hill:Nosed(a, b)  hill:Done(n)  hill:Dive(kite)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Kites.Config)
local Spot = require(ReplicatedStorage.Systems.Kites.Spot)
local Wind = require(ReplicatedStorage.Systems.Kites.Wind)
local Air = require(script.Parent.Air)
local Kite = require(script.Parent.Kite)
local Mine = require(script.Parent.Mine)
local Rope = require(script.Parent.Rope)
require(script.Parent.Poses)

local Hill = {}
Hill.__index = Hill

local V3, UP = Vector3.new, Vector3.yAxis
local sin, exp, clamp, max = math.sin, math.exp, math.clamp, math.max
-- one colour for each place; its rope has it, and one finds one's own by it
local COLOURS = {
	Color3.fromRGB(255, 90, 95),
	Color3.fromRGB(74, 168, 255),
	Color3.fromRGB(255, 201, 60),
	Color3.fromRGB(95, 208, 138),
	Color3.fromRGB(255, 154, 196),
	Color3.fromRGB(155, 123, 255),
	Color3.fromRGB(255, 154, 60),
	Color3.fromRGB(120, 230, 226),
}
local TREES = { { -33, 27, 1 }, { 38, 34, 1.15 }, { -62, 40, 0.9 }, { 68, 22, 0.95 } } -- to the side, ahead, how large
local LINE = { ahead = -24, half = 30, high = 12.9, sag = 2.6 }
local SHOWS = 3.4 -- seconds the camera looks at the line when the rope is in

local function suffix(hill: any): string
	return if hill.land == "plush" then "_plush" else ""
end

function Hill.names(id: string): { string }
	local more = suffix(Config.HILLS[id])
	local names = {
		"kites/reel" .. more,
		"kites/post" .. more,
		"kites/heap" .. more,
		"kites/tree" .. more,
		"kites/sheep",
	}
	for _, kind in Spot.KINDS do
		table.insert(names, "kites/" .. kind)
	end
	return names
end

function Hill.new(ctx: any, id: string): any
	local hill = Config.HILLS[id]
	local folder = Instance.new("Folder")
	folder.Name = "KiteHill"
	folder.Parent = workspace
	local air = Air.new(ctx:Get("Land"), hill)
	local self = setmetatable({
		ctx = ctx,
		id = id,
		hill = hill,
		air = air,
		folder = folder,
		put = {},
		trees = {},
		reels = {},
		kites = {},
		line = {},
		loose = {},
		time = 0,
		gust = nil,
		wind = nil,
	}, Hill) :: any
	local Kit, more = ctx.World.Kit, suffix(hill)
	local turn = CFrame.lookAt(Vector3.zero, -air.way) -- front +z looks where the wind blows
	local function put(name: string, side: number, ahead: number, scale: number?, back: boolean?): any
		local at = air:Spot(side, ahead)
		local it = Kit:Put(
			"kites/" .. name .. more,
			CFrame.new(at) * turn * CFrame.Angles(0, if back then math.pi else 0, 0),
			{ scale = scale or 1, parent = folder, shadow = true }
		)
		table.insert(self.put, it)
		return it
	end
	for n = 1, Config.PLACES do
		self.reels[n] = {
			thing = ctx:Get("Folk"):Thing("kites/reel" .. more, folder, { shadow = true }),
			at = CFrame.new(air:Spot(Spot.offset(n), 0)) * turn,
			k = 0,
		}
	end
	for _, side in { -1, 1 } do
		put("post", side * LINE.half, LINE.ahead, 1)
	end
	for n, at in Config.HAY do
		put("heap", at[1], at[2], if n == 2 then 1.55 else 1.4, true)
	end
	for n, row in TREES do
		local thing = ctx:Get("Folk"):Thing("kites/tree" .. more, folder, { shadow = true })
		self.trees[n] = { thing = thing, at = air:Spot(row[1], row[2]), scale = row[3], lean = 0, speed = 0 }
	end
	self.rope = Rope.new(folder, Color3.fromRGB(255, 244, 220), 0.24, true)
	return self
end

-- Where the nth of the line hangs, and where the line is there.
function Hill:_peg(n: number): Vector3
	local u = (n - 0.5) / Config.HANGS * 2 - 1
	local a, b = self.air:Spot(-LINE.half, LINE.ahead), self.air:Spot(LINE.half, LINE.ahead)
	local at = a:Lerp(b, (u + 1) / 2)
	return V3(at.X, at.Y + LINE.high - LINE.sag * (1 - u * u), at.Z)
end

function Hill:_washing(dt: number, bends: number)
	local row = self.ctx.Store:Get("global.Kites.lines." .. self.id)
	local things = row and row.things or {}
	local Folk = self.ctx:Get("Folk")
	local a = self.air:Spot(-LINE.half, LINE.ahead) + UP * LINE.high
	local b = self.air:Spot(LINE.half, LINE.ahead) + UP * LINE.high
	self.rope:Set(a, b, LINE.sag)
	for n = 1, max(#things, #self.line) do
		local kind, one = things[n] and Spot.KINDS[things[n]], self.line[n]
		if one and one.kind ~= kind then
			one.thing:Destroy()
			self.line[n], one = nil, nil
		end
		if kind and not one then
			one = { kind = kind, thing = Folk:Thing("kites/" .. kind, self.folder), t = 0, from = nil }
			-- From my tail it hops onto the line, one after the other.
			local brought = self.brings and table.remove(self.brings, 1)
			if brought then
				one.from, one.t = brought, -0.09 * (self.brought or 0)
				self.brought = (self.brought or 0) + 1
			end
			self.line[n] = one
		end
		if one then
			one.t += dt
			local at, scale = self:_peg(n), 0.92
			if one.from then
				local u = clamp(one.t / 0.5, 0, 1)
				at = one.from:Lerp(at, u * u * (3 - 2 * u)) + UP * (26 * u * (1 - u))
				if u >= 1 then
					one.from = nil
					self.ctx.Stage.Sound:Play("plink", { at = at, pitch = 0.9 + 0.05 * (n % 8) })
				end
			end
			local swing = 0.12 * sin(self.time * 2.1 + n) * (0.4 + bends)
			one.thing:At(
				CFrame.lookAt(at, at + self.air.way)
					* CFrame.Angles(-0.1 - 0.75 * bends + swing, 0.12 * sin(n * 2.4), swing * 0.6),
				scale
			)
		end
	end
end

-- ─── The wind one sees ───────────────────────────────────────────────────────────────

function Hill:_trees(dt: number, bends: number)
	-- Whoever looks only at the trees knows it: they bow a second before, for a great gust to the ground.
	local axis = self.air.right
	for n, tree in self.trees do
		local goal = bends * 0.62 * (1 + 0.06 * sin(self.time * 17 + n * 2))
		tree.speed += ((goal - tree.lean) * 90 - tree.speed * 9) * math.min(dt, 1 / 30)
		tree.lean += tree.speed * math.min(dt, 1 / 30)
		tree.thing:At(
			CFrame.new(tree.at)
				* CFrame.fromAxisAngle(axis, -clamp(tree.lean, -0.4, 1.25))
				* CFrame.Angles(0, n * 1.7, 0),
			tree.scale
		)
	end
end

function Hill:_gusts(t: number)
	local gust = Wind.next(self.gusts, t)
	local Stage, air = self.ctx.Stage, self.air
	if gust and gust ~= self.gust and t > gust.at - Config.TELLS then
		self.gust, self.puffs = gust, 0
		self.ctx:Get("Land"):Round("kites", {
			x = self.hill.x - air.way.X * 40,
			z = self.hill.z - air.way.Z * 40,
			r = if gust.need == 2 then 150 else 105,
		})
		Stage.Sound:Play("gust", {
			at = air:Spot(0, -20),
			pitch = if gust.need == 2 then 0.72 else 1.05,
			volume = if gust.need == 2 then 1 else 0.7,
		})
	end
	local now = self.gust
	if now then
		if t > now.at + now.long and self.gust.lies ~= false then
			self.gust.lies = false
			self.ctx:Get("Land"):Round("kites", nil)
		elseif t < now.at + now.long and t > now.at - Config.TELLS + self.puffs * 0.22 then
			self.puffs += 1
			local far = (self.puffs * 37) % 90 - 45
			Stage.Fx:Burst(
				"feathers",
				air:Spot(far, -14 + (self.puffs * 13) % 30) + UP * (3 + (self.puffs * 5) % 11),
				{
					size = if now.need == 2 then 2.6 else 1.7,
					colour = if self.puffs % 2 == 0
						then Color3.fromRGB(126, 220, 96)
						else Color3.fromRGB(255, 240, 200),
					stream = air.way * (if now.need == 2 then 46 else 32),
				}
			)
		end
	end
end

-- ─── What happens ────────────────────────────────────────────────────────────────────

function Hill:Caught(id: number, kind: string)
	if self.mine then
		self.mine:Caught(id, kind)
	end
end

-- at = where it is; nil: my own has been set down, Mine knows where.
function Hill:Sheep(at: Vector3?, gently: boolean)
	if not at then
		if self.mine then
			self.mine:Sheep(gently)
		end
		return
	end
	local Stage = self.ctx.Stage
	local land = self.air.Land
	table.insert(self.loose, {
		thing = self.ctx:Get("Folk"):Thing("kites/sheep", self.folder, { shadow = true }),
		at = at,
		t = 0,
		gently = gently,
		floor = land:Floor(at.X, at.Z),
	})
	if gently then
		Stage.Sound:Play("land", { at = at, pitch = 1.3, volume = 0.5 })
		Stage.Sound:Play("heart", { at = at, pitch = 1.2 })
		Stage.Fx:Burst("hearts", at + UP * 3, { size = 3 })
	else
		Stage.Sound:Play("bounce", { at = at, pitch = 1.2 })
		Stage.Fx:Burst("dust", at, { size = 3, ground = land:Floor(at.X, at.Z) })
	end
end

-- Set down, it shakes itself and hops off; dropped, it bounces three times, and is none the worse for it.
function Hill:_sheep(dt: number)
	for n = #self.loose, 1, -1 do
		local one = self.loose[n]
		one.t += dt
		local t, air = one.t, self.air
		local aside = (if one.gently then max(0, t - 0.8) * 7 else t * 13) * (if n % 2 == 0 then 1 else -1)
		local at = one.at + air.right * aside + air.way * (t * 2)
		local floor = air.Land:Floor(at.X, at.Z)
		local hop = if one.gently
			then (if t < 0.3 then (one.at.Y - one.floor) * (1 - t / 0.3) else math.abs(sin(t * 8)) * 1.3)
			else math.abs(math.cos(t * 3.4)) * 9 * exp(-t * 0.9)
		local size = 1.3 * clamp((3.4 - t) / 0.5, 0, 1)
		one.thing:At(
			CFrame.lookAt(V3(at.X, floor + 2.4 + hop, at.Z), V3(at.X, floor + 2.4 + hop, at.Z) + air.way)
				* CFrame.Angles(
					0,
					0.5 * sin(t * 5),
					if one.gently then 0.12 * sin(t * 16) else -t * 7 * exp(-t * 0.6)
				),
			max(0.02, size),
			V3(1, if hop < 0.6 then 0.86 else 1.05, 1)
		)
		if t > 3.4 then
			one.thing:Destroy()
			table.remove(self.loose, n)
		end
	end
end

function Hill:Dive(kite: any)
	local Stage = self.ctx.Stage
	Stage.Sound:Play("rustle", { at = kite.at, pitch = 0.8 })
	Stage.Sound:Play("poof", { at = kite.at })
	Stage.Fx:Burst("feathers", kite.at + UP * 3, { size = 5, colour = Color3.fromRGB(255, 212, 92) })
	Stage.Fx:Burst("poof", kite.at, { size = 4, colour = Color3.fromRGB(255, 226, 140) })
	Stage.Buzz("light")
end

function Hill:Nosed(a: string, b: string)
	local one, two = self.kites[a], self.kites[b]
	if not one or not two or not one.at or not two.at then
		return
	end
	local Stage, at = self.ctx.Stage, one.at:Lerp(two.at, 0.5)
	Stage.Fx:Burst("hearts", at, { size = 5 })
	Stage.Fx:Burst("stars", at, { size = 4 })
	Stage.Sound:Play("heart", { at = at })
	Stage.Sound:Play("squeak", { at = at, pitch = 1.3, delay = 0.12 })
	one.flight.vx += 9 * math.sign(one.x + Spot.offset(one.n) - two.x - Spot.offset(two.n) + 0.01)
	two.flight.vx -= 9 * math.sign(one.x + Spot.offset(one.n) - two.x - Spot.offset(two.n) + 0.01)
	one.nose, two.nose = 1.2, 1.2
end

-- The rope is in. A look back at what hangs there now: that is the picture to show a friend.
function Hill:Done(n: number)
	if n <= 0 or self.films then
		return
	end
	local air, since = self.air, 0
	local a = air:Spot(0, LINE.ahead)
	local eye = a + air.way * 31 + UP * 9.5 + air.right * 7
	self.films = self.ctx.Stage.Camera:Take({
		name = "KitesLine",
		priority = 6,
		blend = 0.9,
		step = function(dt)
			since += dt
			if since > SHOWS and self.films then
				local film = self.films
				self.films = nil
				task.defer(function()
					film:Release(0.9)
				end)
			end
			return CFrame.lookAt(eye - air.right * since * 2, a + UP * 8.6), 62, a + UP * 9
		end,
		subject = function()
			return a + UP * 9, 8
		end,
	})
	self.ctx.Stage.Sound:Play("fanfare", {})
	self.ctx.Stage.Fx:Burst("confetti", a + UP * 13, { size = 7 })
end

-- ─── ───────────────────────────────────────────────────────────────────────────────

function Hill:_ends(key: string)
	local kite = self.kites[key]
	if kite then
		if kite.mine and self.mine then
			self.brings, self.brought = {}, 0
			for _, one in kite.tail do
				if one.kind ~= "sheep" and one.at then
					table.insert(self.brings, one.at)
				end
			end
			-- Only the new ones at its end come from me.
			self.mine:Destroy()
			self.mine = nil
		end
		kite:Destroy()
		self.kites[key] = nil
	end
end

function Hill:Step(dt: number, now: number)
	self.time += dt
	local see = self.ctx.Store:Get("global.Kites.hills." .. self.id) or nil
	if see ~= self.see and (not see or not self.wind or see.from ~= self.wind.from) then
		for key in table.clone(self.kites) do
			self:_ends(key)
		end
		self.wind = see and { seed = see.seed, from = see.from, till = see.till } or nil
		self.gusts = see and Wind.gusts(see.seed, see.till - see.from) or nil
		self.gust = nil
		self.ctx:Get("Land"):Round("kites", nil)
	end
	self.see = see
	local bends = 0.08 + 0.05 * sin(self.time * 1.2)
	if see then
		local t = now - see.from
		bends = Wind.bends(self.gusts, t)
		self:_gusts(t)
		for key in table.clone(self.kites) do
			if not see.kites[key] or see.kites[key].since ~= self.kites[key].since then
				self:_ends(key)
			end
		end
		local world = {
			ctx = self.ctx,
			air = self.air,
			folder = self.folder,
			gusts = self.gusts,
			wind = self.wind,
			place = self.hill,
			hill = self,
			colours = COLOURS,
		}
		for key, row in see.kites do
			local kite = self.kites[key]
			if not kite then
				kite = Kite.new(world, key, row)
				kite.since = row.since
				self.kites[key] = kite
				if kite.mine then
					self.mine = Mine.new(world, kite)
				end
			elseif kite.row ~= row then
				kite:Row(row)
			end
			if kite.mine and self.mine then
				self.mine:Step(dt, now)
			else
				kite:Step(dt, now)
			end
		end
	end
	self:_trees(dt, bends)
	self:_washing(dt, bends)
	self:_sheep(dt)
	-- A free reel says "me": it breathes.
	for n, reel in self.reels do
		local busy = false
		for _, kite in self.kites do
			busy = busy or kite.n == n
		end
		local k = if see and not busy then 1.4 + 0.1 * sin(self.time * 4 - n) else 1.25
		if math.abs(k - reel.k) > 0.012 then
			reel.k = k
			reel.thing:At(reel.at, k)
		end
	end
end

function Hill:Destroy()
	for key in table.clone(self.kites) do
		self:_ends(key)
	end
	self.ctx:Get("Land"):Round("kites", nil)
	if self.films then
		self.films:Release(0.5)
		self.films = nil
	end
	for _, one in self.line do
		one.thing:Destroy()
	end
	for _, one in self.loose do
		one.thing:Destroy()
	end
	for _, tree in self.trees do
		tree.thing:Destroy()
	end
	for _, reel in self.reels do
		reel.thing:Destroy()
	end
	self.rope:Destroy()
	for _, it in self.put do
		self.ctx.World.Kit:Drop(it)
	end
	self.folder:Destroy()
end

return Hill
