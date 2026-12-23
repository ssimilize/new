--[[
	Tower: pets on top of each other on the plaza. Mine hangs from a balloon over the last one and swings; a tap lets her go.
	The state (global.Together.tower) says who stands where; this file only makes it look like that.

		local tower = Tower.new(world)
		tower.Near     Live: I stand beside it        tower.Holding   Live: one of mine hangs up there
		tower:Take()   my next pet up to the balloon  tower:Drop()    she falls
		tower:Sync(state)     tower:Step(dt)     tower:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local shared = ReplicatedStorage.Systems.Together
local Config = require(shared.Config)
local Rules = require(shared.Play)
local Spots = require(shared.Spots)

local Ask = require(script.Parent.Ask)
local Tag = require(script.Parent.Tag)

local PAD = 1.3 -- top of the pad
local NEAR = 17
local OVER = 4.5 -- so high above the last one she hangs
local FALL = 60 -- studs a second, each second
local PATIENCE = 12 -- then the balloon takes her home again

local Tower = {}
Tower.__index = Tower

local function peek(value: any): any
	return Live.Untrack(function()
		return value()
	end)
end

function Tower.new(world: any)
	-- Everybody comes from the clock: pets look that way (-z), and x runs across.
	local self = setmetatable({
		world = world,
		at = Spots.PLAZA * CFrame.new(Spots.TOWER) * CFrame.new(0, PAD, 0),
		Near = Live.Value(false),
		Holding = Live.Value(false),
		state = { rows = {}, state = "up", best = 0 },
		bodies = {}, -- { row, critter, x, y, fall, high }
		leaving = {}, -- { critter, left }
		turn = 0,
		t = 0,
		frame = 0,
		built = -1,
		more = false,
		wild = 0,
		seen = false,
	}, Tower)
	self.pad = world.ctx.World.Kit:Put(
		"toon/plaza_pad",
		Spots.PLAZA * CFrame.new(Spots.TOWER),
		{ parent = world.folder, shadow = false }
	)
	return self
end

function Tower:_critter(row: any): any
	local ctx = self.world.ctx
	return ctx.Critters.New({
		line = row.line,
		kg = row.kg,
		size = Rules.size(row.kg),
		own = row.user == ctx.Player.UserId,
		still = true,
		quiet = true,
		parent = self.world.folder,
	})
end

local function same(a: any, b: any): boolean
	return a.user == b.user and a.line == b.line
end

function Tower:Sync(state: any)
	-- The store changes its tables in place: what it was before has to be written down.
	self.state = state or { rows = {}, state = "up", best = 0 }
	if self.state.state ~= self.was then
		self.was = self.state.state
		self.changedIn = if self.state.state == "fell" then 1 else 0.7
	end
	self:_label()
	if self.seen then
		self:_settle()
	end
end

-- "Best tower: 7 pets", over the pad.
function Tower:_label()
	local best = self.state.best
	if best ~= self.shown then
		self.shown = best
		if self.tag then
			self.tag:Destroy()
			self.tag = nil
		end
		if best > 1 then
			self.tag = Tag.new(self.world, tostring(best), { up = 0, size = 1.1, icon = "tower", far = 130 })
			self.tag:Place((self.at * CFrame.new(5.4, 1.4, 0)).Position)
		end
	end
end

function Tower:_settle()
	local rows = self.state.rows
	local kept = {}
	for _, body in self.bodies do
		local stays = false
		for _, row in rows do
			stays = stays or same(row, body.row)
		end
		if stays then
			table.insert(kept, body)
		else
			self:_leave(body)
		end
	end
	self.bodies = kept
	self.more = false
	for index, row in rows do
		local body = kept[index]
		if not body or not same(body.row, row) then
			local critter, high = nil, 16
			local mine = self.mine
			if not (mine and same(mine, row)) then
				-- Ten bodies in one frame are a hiccup: one at a time.
				if self.t - self.built < 0.12 then
					self.more = true
					break
				end
				self.built = self.t
			else
				-- The one that hung there a moment ago.
				critter, high = mine.critter, mine.y
				self.mine = nil
			end
			body =
				{ row = row, critter = critter or self:_critter(row), high = high, speed = 0, land = false }
			body.critter:Mood("happy")
			body.x = if critter then mine.x else 0
			table.insert(kept, index, body)
		end
		body.row = row
	end
	for index, place in Rules.places(rows) do
		local body = kept[index]
		if body then
			body.toX, body.toY = place.x, place.y
		end
	end
end

-- Down onto the lawn in a wide hop, a shake, and home in a puff.
function Tower:_leave(body: any, after: number?)
	local critter = body.critter
	if critter.gone then
		return
	end
	table.insert(self.leaving, { critter = critter, left = 2.3 + (after or 0) })
	task.delay(after or 0, function()
		if critter.gone then
			return
		end
		self.turn += 1
		local angle = self.turn * 2.4
		local out = 6 + (self.turn % 3) * 2
		local to = self.at * Vector3.new(math.cos(angle) * out, -PAD, math.sin(angle) * out)
		critter
			:Do("jump", {
				to = to,
				seconds = 0.55 + math.max(0, body.high or 0) * 0.014,
				height = 3,
				crouch = 0.02,
			})
			:Then(function(handle)
				if not handle.Cut and not critter.gone then
					self.world.ctx.Stage.Sound:Play("squeak", { at = to, volume = 0.5 })
					critter:Do("shake")
				end
			end)
	end)
end

-- ─── My turn ─────────────────────────────────────────────────────────────────────────

function Tower:_top(): number
	local y = 0
	for _, row in self.state.rows do
		y += Rules.step(row.kg)
	end
	return y
end

function Tower:Take()
	local world, ctx = self.world, self.world.ctx
	local Pets = ctx:Get("Pets")
	if self.mine or not Pets or world.busy() then
		return
	elseif self.state.state ~= "up" then
		ctx.UI.Toast({ Text = "They are still climbing down.", Icon = "tower" })
		return
	end
	local free = {}
	for _, line in Pets:Lines() do
		local up = false
		for _, row in self.state.rows do
			up = up or same(row, { user = ctx.Player.UserId, line = line })
		end
		if not up then
			table.insert(free, line)
		end
	end
	if #free == 0 then
		ctx.UI.Toast({ Text = "All your pets are up there already.", Icon = "tower" })
		return
	end
	self.next = (self.next or 0) % #free + 1
	local line = free[self.next]
	local row = { user = ctx.Player.UserId, line = line, kg = math.max(1, Pets:Kg(line)) }
	local mine: any = row
	mine.critter = self:_critter(row)
	mine.critter:Mood("happy")
	mine.critter:Do("fly")
	mine.balloon = ctx.World.Kit:Put("toon/plaza_balloon", self.at, { parent = world.folder, shadow = false })
	mine.age, mine.x, mine.y = 0, 0, self:_top() + OVER
	self.mine = mine
	self.Holding(true)
	ctx.UI.Hud:Only("together_tower", { "together_tower", "Pets.Stars" })
	ctx.Stage.Sound:Play("whoosh", { at = self.at.Position, pitch = 1.4, volume = 0.6 })
	local camera = ctx.Stage.Camera:Take({
		name = "Tower",
		priority = 11,
		blend = 0.6,
		step = function()
			local top = self:_top() + 3.5
			local from = self.at * Vector3.new(3, top + 2.5, -22 - top * 0.2)
			return CFrame.lookAt(from, self.at * Vector3.new(0, top, 0)), 60
		end,
	})
	self.camera = camera
end

function Tower:_done()
	self.Holding(false)
	self.world.ctx.UI.Hud:Only("together_tower", nil)
	local camera = self.camera
	self.camera = nil
	if camera then
		-- One look at how it stands, or does not.
		task.delay(1.3, function()
			camera:Release(0.6)
		end)
	end
end

function Tower:_balloon(mine: any)
	local balloon = mine.balloon
	if balloon then
		mine.balloon = nil
		table.insert(self.leaving, { thing = balloon, at = balloon:GetPivot(), left = 1.6 })
	end
end

function Tower:Cancel()
	local mine = self.mine
	if not mine then
		return
	end
	self.mine = nil
	self:_balloon(mine)
	self.world.ctx.Stage.Fx:Burst("dust", mine.critter:Bounds().Position, { size = 1 })
	mine.critter:Destroy()
	self:_done()
end

function Tower:Drop()
	local mine, ctx = self.mine, self.world.ctx
	if not mine or mine.gone then
		return
	end
	mine.gone = true
	self:_balloon(mine)
	ctx.Stage.Sound:Play("pop", { at = mine.critter.place.Position })
	mine.critter:Mood("surprised")
	self:_done()
	local x = math.clamp(math.floor(mine.share * 100 + 0.5), -100, 100)
	task.spawn(function()
		local ok, answer = Ask(ctx, "Stack", { line = mine.line, x = x }, 4)
		if ok then
			return
		end
		if self.mine == mine then
			self.mine = nil
			ctx.Stage.Fx:Burst("dust", mine.critter:Bounds().Position, { size = 1 })
			mine.critter:Destroy()
		end
		ctx.UI.Toast({ Text = answer or "Connection problem. Try again.", Icon = "tower" })
	end)
end

function Tower:_hang(dt: number)
	local mine, rows = self.mine, self.state.rows
	mine.age += dt
	if mine.gone then
		-- Falling already; the server's word is on its way.
		mine.speed = (mine.speed or 0) + FALL * dt
		mine.y = math.max(self:_top(), mine.y - mine.speed * dt)
		mine.critter:Place(self.at * CFrame.new(mine.x, mine.y, 0))
		return
	end
	local places = Rules.places(rows)
	local last = places[#places]
	local half = (if #rows > 0 then Rules.size(rows[#rows].kg) else Config.TOWER_PAD) / 2
	-- Faster the higher the tower: at ten pets once in two seconds.
	mine.phase = (mine.phase or 0) + dt * (1.7 + 0.15 * #rows)
	mine.share = 0.98 * math.sin(mine.phase)
	mine.x = (if last then last.x else 0) + mine.share * half
	mine.y += (self:_top() + OVER - mine.y) * math.min(1, dt * 6)
	local tilt = -0.28 * math.cos(mine.phase)
	local at = self.at * CFrame.new(mine.x, mine.y, 0)
	mine.critter:Place(at * CFrame.Angles(0, 0, tilt * 0.5))
	mine.balloon:PivotTo(at * CFrame.new(0, Rules.size(mine.kg) * 0.86, 0) * CFrame.Angles(0, 0, tilt))
	local far = (self.world.feet() - self.at.Position).Magnitude
	if mine.age > PATIENCE or far > NEAR + 14 or self.world.busy() or self.state.state ~= "up" then
		self:Cancel()
	end
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Tower:_land(index: number)
	local body, Stage = self.bodies[index], self.world.ctx.Stage
	local at = body.critter.place.Position
	body.land = true
	body.critter:Do("sit")
	self.wild = math.min(1, self.wild + 0.5)
	Stage.Sound:Play("land", { at = at, line = body.row.line, kg = body.row.kg, volume = 0.7 })
	Stage.Sound:Play("squeak", { at = at, pitch = 0.9 + 0.05 * index })
	Stage.Fx:Burst("land", at, { size = 0.7 })
	if body.row.user == self.world.ctx.Player.UserId then
		Stage.Buzz("light")
	end
	-- Everybody below feels it, one after the other.
	for below = index, 1, -1 do
		local one = self.bodies[below].critter
		task.delay((index - below) * 0.05, function()
			if not one.gone then
				one:Squash(0.32 / (1 + 0.35 * (index - below)))
			end
		end)
	end
end

function Tower:_party()
	local Stage = self.world.ctx.Stage
	local top = self.at * Vector3.new(0, self:_top() + 2, 0)
	Stage.Sound:Play("cheer", { at = top })
	Stage.Moment("record", top)
	Stage.Fx:Burst("confetti", top, { size = 4 })
	for index, body in self.bodies do
		task.delay(index * 0.08, function()
			if not body.critter.gone then
				body.critter:Do("cheer", { seconds = 3 })
			end
		end)
	end
	self.world.ctx.UI.Toast({ Text = "The tower is full. Hooray!", Icon = "tower" })
end

function Tower:_crash()
	local Stage, count = self.world.ctx.Stage, #self.bodies
	local top = self.at * Vector3.new(0, 3, 0)
	Stage.Sound:Play("giggle", { at = top })
	Stage.Sound:Play("bounce", { at = top })
	Stage.Fx:Burst("dizzy", self.at * Vector3.new(0, self:_top() + 1, 0), { size = 1.4 })
	-- The upper ones first, all of them laughing.
	for index = count, 1, -1 do
		self:_leave(self.bodies[index], (count - index) * 0.09)
	end
	self.bodies = {}
	self.fallen = true
	-- How high it stood before the last one.
	if count > 3 then
		self.world.ctx.UI.Toast({ Text = { "%s pets high!", tostring(count - 1) }, Icon = "tower" })
	end
end

function Tower:Step(dt: number)
	local world = self.world
	local seen = world.near(self.at.Position, 150)
	if seen ~= self.seen then
		self.seen = seen
		if seen then
			self:_settle()
		else
			self:Cancel()
			for _, body in self.bodies do
				body.critter:Destroy()
			end
			self.bodies = {}
		end
	end
	for index = #self.leaving, 1, -1 do
		local row = self.leaving[index]
		row.left -= dt
		if row.thing then
			row.at += Vector3.new(0.6 * dt, (4 + 7 * (1.6 - row.left)) * dt, 0)
			row.thing:PivotTo(row.at)
		end
		if row.left <= 0 then
			table.remove(self.leaving, index)
			if row.thing then
				world.ctx.World.Kit:Drop(row.thing)
			elseif not row.critter.gone then
				world.ctx.Stage.Fx:Burst("dust", row.critter:Bounds().Position, { size = 0.8 })
				row.critter:Destroy()
			end
		end
	end
	local near = seen and not world.busy() and (world.feet() - self.at.Position).Magnitude < NEAR
	if peek(self.Near) ~= near then
		self.Near(near)
	end
	if not seen then
		return
	end
	if self.mine then
		self:_hang(dt)
	end
	self.t += dt
	self.frame += 1
	if self.more then
		self:_settle()
	end
	self.wild = math.max(0, self.wild - dt * 0.6)
	local state = self.state.state
	if state == "up" then
		self.fallen = false
	end
	local landed = not self.more
	for index, body in self.bodies do
		if not body.land then
			body.speed += FALL * dt
			body.high = math.max(body.toY, body.high - body.speed * dt)
			body.x += (body.toX - body.x) * math.min(1, dt * 14)
			body.critter:Place(self.at * CFrame.new(body.x, body.high, 0))
			if body.high <= body.toY then
				self:_land(index)
			else
				landed = false
			end
		elseif self.wild > 0 or (index + self.frame) % 2 == 0 then
			body.high += (body.toY - body.high) * math.min(1, dt * 9)
			body.x += (body.toX - body.x) * math.min(1, dt * 9)
			-- It sways as one: a little at the feet, much at the top, more after each landing.
			local sway = (0.004 + 0.012 * self.wild + (if state == "fell" then 0.05 else 0)) * body.high
			local bend = sway * math.sin(self.t * 2.3 - body.high * 0.06)
			body.critter:Place(
				self.at * CFrame.new(body.x + bend * 3, body.high, 0) * CFrame.Angles(0, 0, -bend * 0.4)
			)
		end
	end
	if self.changedIn and landed and state ~= "up" then
		self.changedIn -= dt
		if self.changedIn <= 0 then
			self.changedIn = nil
			if state == "full" then
				self:_party()
			elseif not self.fallen then
				self:_crash()
			end
		end
	end
end

function Tower:Destroy()
	self:Cancel()
	for _, body in self.bodies do
		body.critter:Destroy()
	end
	for _, row in self.leaving do
		if row.thing then
			self.world.ctx.World.Kit:Drop(row.thing)
		elseif not row.critter.gone then
			row.critter:Destroy()
		end
	end
	table.clear(self.bodies)
	table.clear(self.leaving)
	if self.tag then
		self.tag:Destroy()
	end
	self.world.ctx.World.Kit:Drop(self.pad)
end

return Tower
