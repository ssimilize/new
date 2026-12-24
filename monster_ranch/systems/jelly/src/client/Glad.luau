--[[
	Glad: the pudding and his spoon, the ring of bears, the octopus and his balls. Rules: shared/Glad. Who leans on the spoon every
	screen sees for itself, from where the riders are; the balls are those of whoever has given them.

		local glad = Glad.new(ctx)
		glad:Step(beat, dt)            near the lagoon
		glad:Aim(what) -> { x, y, z, high } | nil      from paw to paw (see Bouncer)
		glad:Middle(x, z) -> { x, y, z, high } | nil      she stands between the bears: onto the nearest one
		glad:Bounced(what)
		glad:Clear()                   as they stood
]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Systems.Jelly
local Rules = require(Shared.Glad)
local Place = require(Shared.Place)
local Thing = require(script.Parent.Thing)

local Glad = {}
Glad.__index = Glad

local V, CF, ANGLES = Vector3.new, CFrame.new, CFrame.Angles
local AWAY = CF(0, -900, 0)
local LIES = math.rad(84)
local RING = 60 -- studs round the middle of the bears: these eight, not those in the tubs
local INSIDE = 17
local THINK = 0.2
local COLOURS = { 0xFF6FB0, 0xFFD84D, 0x53E0D0, 0xB48CFF, 0xFF9A4D, 0x7FE06A, 0x6FB8FF }

function Glad.new(ctx: any): any
	return setmetatable({
		ctx = ctx,
		rows = nil,
		run = Rules.paws(),
		dips = {}, -- bear -> seconds since somebody came down on him
		cheer = 0,
		think = 0,
		pushed = nil, -- { t, yaw }
		balls = {},
		given = 0,
		since = 0, -- the beat of the last gift
		now = 0,
	}, Glad)
end

function Glad:_rows(): any
	if self.rows then
		return self.rows
	end
	local rows = { bears = {} }
	local bears = {}
	for _, row in self.ctx:Get("Land"):Rows("jelly") do
		local x, z = row.x - Place.X, row.z - Place.Z
		if row.recipe == "jelly/pudding" and (x - 215) ^ 2 + (z - 490) ^ 2 < 900 then
			rows.pudding = row
		elseif row.recipe == "jelly/spoon" and (x - 262) ^ 2 + (z - 440) ^ 2 < 900 then
			rows.spoon = row
		elseif row.recipe == "jelly/octo" then
			rows.octo = row
		elseif row.recipe == "jelly/bear_glad" and (x + 392) ^ 2 + (z - 540) ^ 2 < RING * RING then
			table.insert(bears, row)
		end
	end
	local mx, mz = 0, 0
	for _, row in bears do
		mx += row.x / #bears
		mz += row.z / #bears
	end
	table.sort(bears, function(a, b)
		return math.atan2(a.z - mz, a.x - mx) < math.atan2(b.z - mz, b.x - mx)
	end)
	rows.bears, rows.x, rows.z = bears, mx, mz
	self.rows = rows
	return rows
end

function Glad:_bear(x: number, z: number): number?
	local best, near = nil, 26 * 26
	for n, row in self:_rows().bears do
		local far = (row.x - x) ^ 2 + (row.z - z) ^ 2
		if far < near then
			best, near = n, far
		end
	end
	return best
end

-- The top of his head, or of his paws, whatever is highest over his feet.
function Glad:_top(n: number, y0: number): any
	local row = self:_rows().bears[n]
	local solids = self.ctx:Get("Mount"):Solids()
	local y = solids and solids:Floor(row.x, row.z, math.huge, 2)
	if not y then
		return nil -- he is not here yet
	end
	return { x = row.x, y = y, z = row.z, high = math.max(0, y - y0) + 16 }
end

function Glad:Aim(what: any): any
	if what.recipe ~= "jelly/bear_glad" then
		return nil
	end
	local n = self:_bear(what.x, what.z)
	if not n then
		return nil
	end
	local to = Rules.paw(self.run, n, what.tapped)
	if to == Rules.OVER then
		local rows = self:_rows()
		self.cheer = 5
		self.ctx.Stage.Sound:Play("call", { land = "jelly", count = 3, at = V(rows.x, 20, rows.z) })
		self.ctx.Stage.Fx:Burst("stars", V(rows.x, 40, rows.z), { size = 16 })
		return { x = rows.x, y = self.ctx:Get("Land"):Height(rows.x, rows.z), z = rows.z, high = 96 }
	end
	return if to then self:_top(to, what.y) else nil
end

function Glad:Middle(x: number, z: number): any
	local rows = self:_rows()
	if #rows.bears == 0 or (x - rows.x) ^ 2 + (z - rows.z) ^ 2 > INSIDE * INSIDE then
		return nil
	end
	local best, near = 1, math.huge
	for n, row in rows.bears do
		local far = (row.x - x) ^ 2 + (row.z - z) ^ 2
		if far < near then
			best, near = n, far
		end
	end
	return self:_top(best, self.ctx:Get("Land"):Height(x, z))
end

function Glad:Bounced(what: any)
	if what.recipe == "jelly/bear_glad" then
		local n = self:_bear(what.x, what.z)
		if n then
			self.dips[n] = 0
			self.ctx.Stage.Sound:Play("wobble", { at = V(what.x, what.y, what.z), pitch = 0.7 + n * 0.06 })
		end
	elseif what.recipe == "jelly/octo" and what.tapped then
		self.given = Rules.balls(self.given, self.now - self.since)
		self.given = math.min(math.max(self.given, 2) + 1, Rules.MOST) -- one alone is no juggling: he starts with three
		self.since = self.now
		self.ctx.Stage.Fx:Burst("bubbles", V(what.x, what.y + 4, what.z), { size = 6 })
	end
end

function Glad:_spoon(dt: number)
	local rows = self:_rows()
	local spoon, pudding = rows.spoon, rows.pudding
	if not spoon or not pudding then
		return
	end
	local Land, Mount, Stage = self.ctx:Get("Land"), self.ctx:Get("Mount"), self.ctx.Stage
	local push = self.pushed
	if not push then
		self.think -= dt
		if self.think > 0 then
			return
		end
		self.think = THINK
		for _, player in Players:GetPlayers() do
			local seen = Mount:Seen(player.UserId)
			local dx, dz = 0, 0
			if seen then
				dx, dz = spoon.x - seen.at.X, spoon.z - seen.at.Z
			end
			if seen and seen.at.Y < 40 and Rules.leans(dx, dz, seen.tall) then
				self.pushed = { t = 0, yaw = math.atan2(-dx, -dz) }
				Stage.Sound:Play("wobble", { at = V(spoon.x, 20, spoon.z), pitch = 0.4 })
				return
			end
		end
		return
	end
	local was = push.t
	push.t += dt
	local base = CF(spoon.x, Land:Height(spoon.x, spoon.z), spoon.z) * ANGLES(0, push.yaw, 0)
	Land:Lay(spoon, base * ANGLES(-LIES * Rules.spoon(push.t), 0, 0) * base:Inverse())
	local there = Land:Place(pudding, 1)
	local head = V(pudding.x, pudding.tall * 0.8, pudding.z)
	if was <= Rules.FALL and push.t > Rules.FALL then
		Land:Lay(pudding, AWAY)
		self.glad = Thing.new(self.ctx, "jelly/pudding_glad", there)
		Stage.Fx:Burst("stars", head, { size = 14 })
		Stage.Sound:Play("hill.laugh", { at = head, pitch = 1.2 })
	end
	if Rules.happy(push.t) and self.glad then
		-- He hops for joy at first, and hums for as long as it lies.
		local joy = 0.25 + 0.75 * math.exp(-(push.t - Rules.FALL) * 0.25)
		local hop = math.sin(self.now * math.pi) * 0.07 * joy
		self.glad:Set(there, V(1 - hop * 0.6, 1 + hop, 1 - hop * 0.6) * (pudding.scale or 1))
	elseif self.glad then
		self.glad:Drop()
		self.glad = nil
		Land:Lay(pudding, nil)
		Land:Lay(spoon, nil)
		self.pushed = nil
	end
end

function Glad:_bears(dt: number)
	local rows, Land = self:_rows(), self.ctx:Get("Land")
	self.cheer = math.max(0, self.cheer - dt)
	for n, row in rows.bears do
		local t = self.dips[n]
		if t then
			t += dt
			self.dips[n] = if t > 1.2 then nil else t
		end
		if not t and self.cheer <= 0 then
			if self.hopped and self.hopped[n] then
				self.hopped[n] = nil
				Land:Lay(row, nil)
			end
			continue
		end
		local dip = if t then -2.6 * math.exp(-t * 3) * math.cos(t * 14) else 0
		local hop = if self.cheer > 0 then 5 * math.abs(math.sin((self.now + n / 4) * math.pi / 2)) else 0
		self.hopped = self.hopped or {}
		self.hopped[n] = true
		Land:Lay(row, CF(0, dip + hop, 0))
	end
end

function Glad:_juggle()
	local octo = self:_rows().octo
	local count = if octo then Rules.balls(self.given, self.now - self.since) else 0
	for n = #self.balls, count + 1, -1 do
		local ball = self.balls[n]
		self.ctx.Stage.Fx:Burst("bubbles", ball.at.Position, { size = 3 })
		ball:Drop()
		self.balls[n] = nil
	end
	if count == 0 then
		self.given = 0
		return
	end
	local frame = self.ctx:Get("Land"):Place(octo, 1)
	local top = octo.foot + octo.tall
	for n = 1, count do
		if not self.balls[n] then
			self.balls[n] = Thing.new(
				self.ctx,
				"jelly/toy_ball",
				frame,
				{ colour = Color3.fromHex(string.format("%06X", COLOURS[n])) }
			)
		end
		local side, high = Rules.ball(n, count, self.now)
		local at = V(side * octo.wide * 0.55, top * 0.6 + high * (18 + 4 * count), -octo.wide * 0.5)
		self.balls[n]:Set(frame * CF(at) * ANGLES(self.now * 2 + n, 0, n), 3 + n % 3)
	end
end

function Glad:Step(beat: number, dt: number)
	self.now = beat
	self:_spoon(dt)
	self:_bears(dt)
	self:_juggle()
end

function Glad:Clear()
	local rows, Land = self.rows, self.ctx:Get("Land")
	if not rows then
		return
	end
	if self.pushed then
		Land:Lay(rows.spoon, nil)
		Land:Lay(rows.pudding, nil)
		self.pushed = nil
	end
	if self.glad then
		self.glad:Drop()
		self.glad = nil
	end
	for n in self.hopped or {} do
		Land:Lay(rows.bears[n], nil)
	end
	self.hopped, self.cheer, self.given = nil, 0, 0
	table.clear(self.dips)
	for _, ball in self.balls do
		ball:Drop()
	end
	table.clear(self.balls)
end

return Glad
