--[[
	The floor is soup as one sees it: the bowl that comes out of the rim, the soup that rises, what floats in it and goes soft, bubbles, the ladle.
	What floats runs here by the same numbers as on the server. The rules: shared/Games/Soup. A game module of Lawn: see there.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BigRules = require(ReplicatedStorage.Content.Big)
local Soup = require(ReplicatedStorage.Systems.Plays.Games.Soup)
local Reach = require(script.Parent.Parent.Reach)
local Thing = require(script.Parent.Parent.Thing)

local Game = {}
Game.__index = Game

local KINDS = { "plays/toast", "plays/carrot", "plays/lemon", "plays/potato" }
-- tomato, pea, pumpkin
local SOUPS = { Color3.fromRGB(255, 96, 64), Color3.fromRGB(126, 214, 88), Color3.fromRGB(255, 176, 48) }
local BOWL = 9.5 -- studs that its wall stands over the grass
local FAR = { 6, 12, 26, 70 }

function Game.new(view: any): any
	local ctx = view.ctx
	local self = setmetatable({
		view = view,
		ctx = ctx,
		LONG = Soup.LONG,
		QUIET = "game",
		spoon = Thing.new(ctx, "plays/spoon"),
		ladle = Thing.new(ctx, "plays/ladle"),
		bowl = Thing.new(ctx, "plays/bowl"),
		things = {},
		sink = {},
		sizes = {},
		list = {},
		high = 0, -- how far the bowl has come out
		level = 0,
		t = 0,
		clock = 0,
		tap = 0,
	}, Game)
	for n, one in Soup.THINGS do
		self.things[n] = Thing.new(ctx, KINDS[one.kind])
		self.sink[n], self.sizes[n] = 0, 1
	end
	self.reach = Reach.new(ctx, "plays_" .. view.at.land, function()
		return if self.playing and view.row.who[view.my] then self.list else {}
	end)
	return self
end

-- ─── Before it, and in the picture ───────────────────────────────────────────────────

-- A spoon as tall as a tree stands in the lawn and taps on the ground: it is hungry.
function Game:Sign(dt: number, now: number, _row: any, at: CFrame, scale: number, landed: boolean)
	self.clock += dt
	self:_sinks(dt)
	self.playing = false
	local lean = math.sin(now * 2.1)
	self.spoon:Put(at * CFrame.Angles(0, 0.3 * math.sin(now * 0.7), 0.09 * lean), scale)
	if landed and self.view:Near() then
		self.ctx.Stage.Sound:Play("ding", { at = at.Position, pitch = 0.6 })
	end
end

function Game:Photo(dt: number, _now: number, _row: any, at: CFrame, high: number)
	self:_sinks(dt)
	self.playing = false
	self.spoon:Put(at * CFrame.new(0, 0, -11) * CFrame.Angles(0, 0, 0.12), 0.62)
	for n, thing in self.things do
		if n <= 3 then -- a pile of what is left
			thing:Put(at * CFrame.new(0, high * n / 3, 0) * CFrame.Angles(0, n * 1.1, 0), 3.6 - n * 0.4)
		else
			thing:Hide()
		end
	end
end

function Game:Points(key: string, _now: number, row: any): number
	return row.who[key].points
end

function Game:Over(): number
	return 0
end

function Game:Look(_key: string, _now: number, row: any): any
	local size = self.view.Mount:Size()
	local wet = self.wet or 0
	local pace = ({ 20, 28, 24, 20 })[size + 1] / BigRules.SIZES[size + 1].speed
	return {
		far = FAR[size + 1] + 8,
		share = 0.34,
		start = if row.phase == "play" and self.playing
			then { id = row.round, to = self.view.base.Position }
			else nil,
		towards = if row.phase == "play" and self.t > Soup.LADLE then self.view.base.Position else nil,
		pace = math.clamp((1 - pace) * 2 + (if wet > 0 then 0.8 else 0), 0, 1),
	}
end

-- ─── The floor ───────────────────────────────────────────────────────────────────────

function Game:Ground(x: number, z: number): number?
	if self.level <= 0.05 and not self.playing then
		return nil
	end
	local at = self.view.at
	local dx, dz = x - at.x, z - at.z
	if dx * dx + dz * dz > 54 * 54 then
		return nil
	end
	local n, over = Soup.on(dx, dz, self.t, function(k)
		return self.sizes[k]
	end)
	local wade = math.max(self.level - Soup.WADE * BigRules.SIZES[1].studs, 0)
	if n then
		local top = self.level + self:_top(n) - self.sink[n] * (Soup.TOP + 1.6)
		-- up its edge without a step
		return at.y + math.max(wade + (top - wade) * math.clamp(-over / 0.9, 0, 1), 0)
	end
	return at.y + wade
end

function Game:_top(n: number): number
	return Soup.TOP + 0.12 * math.sin(self.clock * 2.2 + n * 1.7)
end

-- What she stands on takes her along.
function Game:Drift(x: number, z: number): (number, number)
	local was, now = self.drifted or self.t, self.t
	self.drifted = now
	if not self.playing or now <= was or now - was > 0.5 then
		return x, z
	end
	local at = self.view.at
	local body = self.view.Mount:Place().Position
	local dx, dz = x - at.x, z - at.z
	local n = Soup.on(dx, dz, was, function(k)
		return self.sizes[k]
	end)
	if not n or body.Y > at.y + self.level + Soup.TOP + 1.5 then
		return x, z
	end
	local ax, az = Soup.thing(n, was)
	local bx, bz = Soup.thing(n, now)
	return x + bx - ax, z + bz - az
end

-- ─── A round ─────────────────────────────────────────────────────────────────────────

function Game:Told(more: any)
	self.told = more
end

function Game:_soup(round: number)
	if self.kind ~= round then
		if self.soup then
			self.soup:Destroy()
		end
		self.kind = round
		self.soup = Thing.new(self.ctx, "plays/soup", { colour = SOUPS[(round - 1) % #SOUPS + 1] })
	end
end

-- The soup runs out again and the bowl goes back into the rim.
function Game:_sinks(dt: number)
	self.level = math.max(self.level - dt * 3.4, 0)
	self.high = math.max(self.high - dt * 0.8, 0)
	self:_vessel()
	self.ladle:Hide()
	for _, thing in self.things do
		thing:Hide()
	end
end

function Game:_vessel()
	local view = self.view
	if self.high > 0.01 then
		self.bowl:Put(view.base * CFrame.new(0, (self.high - 1) * (BOWL + 1), 0), 1)
	else
		self.bowl:Hide()
	end
	if self.soup then
		if self.level > 0.05 then
			self.soup:Put(
				view.base * CFrame.new(0, self.level, 0) * CFrame.Angles(0, self.clock * 0.05, 0),
				1
			)
		else
			self.soup:Hide()
		end
	end
end

function Game:_bubbles(dt: number)
	local view, Stage = self.view, self.ctx.Stage
	self.boil = (self.boil or 0) - dt
	if self.boil > 0 or self.level < 0.3 or not view:Near() then
		return
	end
	self.boil = 0.35
	local a, r = math.random() * 2 * math.pi, 8 + math.random() * 42
	local at = Vector3.new(view.at.x + math.sin(a) * r, view.at.y + self.level, view.at.z + math.cos(a) * r)
	Stage.Fx:Burst(
		"bubbles",
		at,
		{ size = 2 + math.random() * 2, colour = SOUPS[(self.kind - 1) % #SOUPS + 1] }
	)
	if math.random() < 0.5 then
		Stage.Sound:Play("bubble", { at = at, pitch = 0.7 + math.random() * 0.5, volume = 0.5 })
	end
end

function Game:_steps()
	local step = Soup.step(self.t)
	if step ~= self.stepped then
		self.stepped = step
		local view, Stage = self.view, self.ctx.Stage
		if step > 0 and view:Near() then
			Stage.Sound:Play("pour", { at = view.base.Position, pitch = 0.6 + step * 0.08 })
			Stage.Sound:Play("sizzle", { at = view.base.Position, volume = 0.6 })
			Stage.Camera:Shake(0.18, view.base.Position)
			for n = 0, 5 do
				local a = n / 6 * 2 * math.pi
				Stage.Fx:Burst(
					"splash",
					view.base * Vector3.new(math.sin(a) * 50, self.level + 1, math.cos(a) * 50),
					{ size = 4 }
				)
			end
		end
	end
end

function Game:_pops(now: number, row: any)
	for key, pop in row.now.pops do
		if self.popped[key] ~= pop.at then
			self.popped[key] = pop.at
			local body = self.view:Body(key)
			if body and now - pop.at < 1 then
				local Stage, at = self.ctx.Stage, body.at.Position
				Stage.Sound:Play("burp", { at = at, pitch = 1.3 })
				Stage.Sound:Play("launch", { at = at, pitch = 1.5, volume = 0.6 })
				Stage.Fx:Burst("splash", at, { size = 5 })
				Stage.Fx:Burst("bubbles", at, { size = 4 })
				if body.mine then
					Stage.Buzz("heavy")
					body.critter:Do("trick")
					self.view.Mount:Fling(64, (pop.x - at.X) / Soup.POP, (pop.z - at.Z) / Soup.POP)
				end
			end
		end
	end
end

function Game:Step(dt: number, now: number, row: any)
	local view, state = self.view, row.now
	if not state or not state.fed then
		return
	end
	self.clock += dt
	if self.round ~= row.round or not self.playing then
		self.round, self.playing = row.round, true
		self.stepped, self.popped, self.rode, self.drifted = 0, {}, nil, nil
		self:_soup(row.round)
		if self.spoon.thing then
			self.ctx.Stage.Fx:Burst("poof", view.base * Vector3.new(0, 8, 0), { size = 9 })
			self.spoon:Hide()
		end
	end
	self.t = now - row.at
	self.level = Soup.level(math.min(self.t, Soup.LONG))
	self.high = math.min(self.high + dt * 0.9, 1)
	self:_vessel()
	self:_bubbles(dt)
	self:_steps()
	self:_pops(now, row)
	table.clear(self.list)
	local Big = self.ctx:Get("Big")
	for n, thing in self.things do
		local key = "l_" .. view.at.land .. "_" .. n
		local size = Big:Size(key, 1)
		if state.fed[tostring(n)] then
			size = math.min(size + 1, 2)
		end
		if size ~= self.sizes[n] then
			self.sizes[n] = size
		end
		local told = self.told and self.told[n] or 0
		self.sink[n] += (told - self.sink[n]) * math.min(dt * 6, 1)
		local want = Soup.radius(size, self.t)
		thing.r = (thing.r or 0.1) + (want - (thing.r or 0.1)) * math.min(dt * 7, 1)
		local x, z = Soup.thing(n, self.t)
		local y = self.level + self:_top(n) - self.sink[n] * (Soup.TOP + 1.6)
		local at = Vector3.new(view.at.x + x, view.at.y + math.max(y, 0.5), view.at.z + z)
		-- it nods, and more when it can no longer carry them
		local rock = 0.03 + self.sink[n] * 0.12
		thing:Put(
			CFrame.new(at)
				* CFrame.Angles(
					math.sin(self.clock * 1.9 + n) * rock,
					n + self.clock * 0.12,
					math.cos(self.clock * 1.6 + n) * rock
				),
			thing.r
		)
		table.insert(self.list, {
			key = key,
			natural = 1,
			at = at - Vector3.new(0, 1, 0),
			tall = 3,
			wide = thing.r * 1.6,
			root = thing.thing,
		})
		if told > 0.3 and (thing.sad or 0) < self.clock and view:Near() then
			thing.sad = self.clock + 0.8
			self.ctx.Stage.Fx:Burst("bubbles", at, { size = thing.r * 0.7 })
			self.ctx.Stage.Sound:Play("wobble", { at = at, pitch = 0.9, volume = 0.5 })
		end
	end
	self:_mine()
	for key in view.cast.all do
		view.cast:Size(key, BigRules.SIZES[(row.who[key].size or 0) + 1].studs)
	end
	self:_ladle(now, row)
end

-- Am I in it? Then I am slow, and it is hot.
function Game:_mine()
	local view = self.view
	local body = view:Body(view.my)
	if not body then
		return
	end
	local p = body.at.Position
	local n = Soup.on(p.X - view.at.x, p.Z - view.at.z, self.t, function(k)
		return self.sizes[k]
	end)
	local wet = self.level > 0.7 and (not n or self.sink[n] > 0.9) and p.Y < view.at.y + self.level + 0.5
	if wet and (self.wet or 0) == 0 then
		self.ctx.Stage.Sound:Play("splash", { at = p })
		self.ctx.Stage.Fx:Burst("splash", p, { size = 3 })
		self.ctx.Stage.Buzz("medium")
		body.critter:Mood("scared")
	elseif not wet and (self.wet or 0) > 0 then
		body.critter:Mood("excited")
	end
	self.wet = if wet then (self.wet or 0) + 0.02 else 0
end

-- ─── The ladle ───────────────────────────────────────────────────────────────────────

-- It hangs over the middle from the moment it is needed, scoops, and carries them up: everybody looks over its rim.
function Game:_ladle(now: number, row: any)
	local view, state = self.view, row.now
	if self.t < Soup.LADLE then
		self.ladle:Hide()
		return
	end
	local down = Soup.reach(self.t)
	local up = self.t - Soup.LONG
	local y = 58 * (1 - down) + self.level + 9
	local tilt = 0
	if state.saved then
		local s = math.clamp(up / Soup.SHOW, 0, 1)
		-- down into it, then up with everybody
		y = self.level
			- 1
			+ (if up < 0.4 then 9 * (1 - up / 0.4) else 34 * math.clamp((s - 0.09) / 0.6, 0, 1) ^ 0.7)
		tilt = 0.05 * math.sin(now * 3)
	end
	local at = view.base * CFrame.new(0, y, 0) * CFrame.Angles(0, 0.25 * math.sin(now * 0.8), tilt)
	self.ladle:Put(at, 1)
	if self.came ~= row.round then
		self.came = row.round
		if view:Near() then
			self.ctx.Stage.Sound:Play("asks", { at = at.Position, pitch = 0.6 })
			self.ctx.Stage.Sound:Play("whoosh", { at = at.Position })
		end
	end
	if state.saved then
		self:_ride(row, at, up)
	end
end

function Game:_ride(row: any, at: CFrame, up: number)
	local view, Stage = self.view, self.ctx.Stage
	local saved = row.now.saved
	if self.rode ~= row.round then
		self.rode = row.round
		self.ride = nil
		local many = 0
		for _ in saved do
			many += 1
		end
		Stage.Sound:Play("splash", { at = at.Position })
		Stage.Fx:Burst("splash", at.Position, { size = 12 })
		Stage.Sound:Play(if many > 0 then "fanfare" else "sad", { at = at.Position })
		if many > 0 then
			Stage.Sound:Play("cheer", { at = at.Position })
		end
		if
			saved[view.my]
			and view.Mount:Take("plays", function()
				self.ride = nil
				view.eye:Film(nil)
			end)
		then
			self.ride = true
			Stage.Buzz("heavy")
			view.eye:Film(function()
				local p = self.at or at.Position
				local from = p + view.base:VectorToWorldSpace(Vector3.new(10, 17, 34))
				return Stage.Camera.look(from, p + Vector3.new(0, 2, 0)), 58, p
			end)
		end
	end
	self.at = at.Position
	local keys = {}
	for key in saved do
		table.insert(keys, key)
	end
	table.sort(keys)
	for i, key in keys do
		if not row.who[key] then
			continue
		end
		local a = i / #keys * 2 * math.pi
		local r = if #keys == 1 then 0 else 6.5
		local hop = math.abs(math.sin(up * 7 + i * 1.3)) * 0.9
		-- each looks outwards over the rim
		local place = at
			* CFrame.new(math.sin(a) * r, 3.2 + hop, math.cos(a) * r)
			* CFrame.Angles(0, a + math.pi, 0)
		if key == view.my then
			if self.ride then
				local body = view.Mount:Body()
				view.Mount:Carry({
					body = place,
					hero = if body then place * body:Local("back") else place,
					pose = "ride",
					studs = BigRules.SIZES[1].studs,
					speed = 0,
				})
			end
		elseif not row.who[key].user then
			view.cast:Hold(key, place)
		end
	end
	if up > Soup.SHOW - 0.25 then
		self:_drop()
	end
end

function Game:_drop()
	if self.ride then
		self.ride = nil
		self.view.eye:Film(nil)
		self.view.Mount:Give("plays")
		self.view.Mount:Fling(20)
	end
	for key in self.view.cast.all do
		self.view.cast:Hold(key, nil)
	end
end

function Game:Rest()
	self:_drop()
	self.playing = false
end

-- Between two rounds nobody calls Step or Sign.
function Game:Pause(dt: number)
	self:_sinks(dt)
end

function Game:Clear()
	self:_drop()
	self.reach:Destroy()
	for _, thing in self.things do
		thing:Destroy()
	end
	self.spoon:Destroy()
	self.ladle:Destroy()
	self.bowl:Destroy()
	if self.soup then
		self.soup:Destroy()
	end
end

return Game
