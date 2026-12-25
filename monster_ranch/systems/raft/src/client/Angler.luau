--[[
	Angler: tails in the water. Whoever stands still at his rim fishes; the float goes under, a hop, and it flies up and comes to lie round his navel.
	The whale swims ahead of him on somebody's tail.

		local angler = Angler.new(near)      angler:Step(dt, now, at)      angler:Fact(fact)      angler:Clear()
]]

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Raft
local Body = require(Shared.Body)
local Catch = require(Shared.Catch)
local Config = require(Shared.Config)
local Swim = require(Shared.Swim)

local Angler = {}
Angler.__index = Angler

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local PIECES = 5
local FLIES = 1.3 -- seconds
local REST = { boot = 0.7, teapot = 0.8, chair = 0.62, moon = 0.4 } -- how large it lies there
local ACTS = 0.35 -- seconds between two words to the server
local AGAIN = 1 -- seconds without a line in the store

function Angler.new(near: any): any
	return setmetatable({
		near = near,
		ctx = near.ctx,
		lines = {}, -- [name] = { bars, float, dip, n }
		shelf = {}, -- [n] = { thing, born, from }
		still = 0,
		on = false,
		air = false,
		said = 0,
	}, Angler)
end

local function rope(): { Part }
	local bars = {}
	for n = 1, PIECES do
		local part = Instance.new("Part")
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
			true, false, false, false, false
		part.Material, part.Color = Enum.Material.SmoothPlastic, Color3.fromRGB(255, 246, 236)
		part.Parent = Workspace
		bars[n] = part
	end
	return bars
end

local function hang(bars: { Part }, from: Vector3, to: Vector3, wide: number, sag: number)
	local last = from
	for n, part in bars do
		local k = n / #bars
		local at = from:Lerp(to, k) - V3(0, sag * 4 * k * (1 - k), 0)
		local long = (at - last).Magnitude
		part.Size = V3(wide, wide, long + wide * 0.4)
		if long > 0.02 then
			part.CFrame = CFrame.lookAt(last:Lerp(at, 0.5), at)
		end
		last = at
	end
end

local function gone(line: any)
	for _, part in line.bars do
		part:Destroy()
	end
	line.float:Destroy()
end

function Angler:Clear()
	for _, line in self.lines do
		gone(line)
	end
	for _, one in self.shelf do
		one.thing:Destroy()
	end
	table.clear(self.lines)
	table.clear(self.shelf)
	self:_whaleGone()
	if self.offer then
		self.offer()
		self.offer = nil
	end
end

-- Where the float of somebody swims: straight out from the rim, further for a larger one. In his numbers.
local function water(x: number, z: number, size: number): (number, number)
	local rx, rz = Body.rim(x, z)
	local dx, dz = rx, rz * 0.35
	local far = math.max(1e-3, math.sqrt(dx * dx + dz * dz))
	local out = 5 + size * 3.5
	return rx + dx / far * out, rz + dz / far * out
end
Angler.Water = water

-- ─── Mine ────────────────────────────────────────────────────────────────────────────

function Angler:_ask(action: string, args: any?, done: ((any) -> ())?)
	local ctx = self.ctx
	task.spawn(function()
		local ok, answer = ctx.Net:Request(action, args)
		if ok and done then
			done(answer)
		end
	end)
end

function Angler:_pull(now: number)
	if now - self.said < ACTS then
		return
	end
	self.said = now
	self:_ask("Pull")
end

function Angler:_mine(dt: number, now: number)
	local ctx, near = self.ctx, self.near
	local Mount = ctx:Get("Mount")
	local user = ctx.Player.UserId
	local me, line = near.guests[user], ctx.Store:Get("global.Raft.lines.u" .. user)
	local fits = me ~= nil
		and Mount:Deck() == "raft"
		and not Mount:Busy()
		and Body.out(me.x, me.z) > -(Config.RIM + ({ 0, 1, 4, 12 })[me.size + 1])
		and Swim.dry(now) < 0.3
	-- a hop: she is off the ground
	local floor = me and Body.floor(near.pose, me.x, me.z)
	local air = me ~= nil and floor ~= nil and me.y > floor + 0.7 + me.size * 0.6
	if me and air and not self.air and line then
		self:_pull(now)
	elseif me and self.air and not air and not line and Mount:Deck() == "raft" and now - self.said > 0.2 then
		self.said = now
		self:_ask("Hop")
		ctx.Stage.Sound:Play(
			"bounce",
			{ at = Mount:Place().Position, pitch = 1.1 - me.size * 0.2, volume = 0.5 }
		)
	end
	self.air = air
	if fits and not air and me.still > 0 then
		self.still += dt
	elseif not air or not fits then
		self.still = 0
	end
	local want = fits and (self.still > Config.SITS or self.on and (air or me.still > 0))
	if want ~= self.on and now - self.said > ACTS then
		self.on, self.said = want, now
		self:_ask("Line", { on = want })
		if want then
			ctx.Stage.Sound:Play("plink", { at = Mount:Place().Position })
		end
	end
	-- the server has said no, or has let the line go since: it is asked for again
	if self.on and want and not line and not air and now - self.said > AGAIN then
		self.said = now
		self:_ask("Line", { on = true })
	end
	-- the one button of the game says it as well
	local Hud = ctx:Get("Hud")
	local bites = line and Catch.pulls(line, now) == "now"
	if bites and not self.offer and Hud then
		local at = Mount:Place().Position
		self.offer = Hud:Offer("raft", {
			icon = "jump",
			x = at.X,
			z = at.Z,
			at = function()
				return Mount:Place().Position
			end,
			reach = 60,
			order = 20,
			fn = function()
				self:_pull(ctx:Now())
			end,
		})
	elseif not bites and self.offer then
		self.offer()
		self.offer = nil
	end
end

-- ─── Everybody's ─────────────────────────────────────────────────────────────────────

function Angler:_lines(now: number, at: CFrame)
	local ctx, near = self.ctx, self.near
	local rows = ctx.Store:Get("global.Raft.lines") or {}
	for name, line in table.clone(self.lines) do
		if not rows[name] then
			gone(line)
			self.lines[name] = nil
		end
	end
	for name, row in rows do
		local user = tonumber(string.sub(name, 2)) :: number
		local one = near.guests[user]
		local seen = ctx:Get("Mount"):Seen(user)
		if one and seen then
			local line = self.lines[name]
			if not line then
				line = { bars = rope(), float = near:Thing("jelly/raft_float"), dip = 0, n = row.n }
				self.lines[name] = line
			end
			local x, z = water(one.x, one.z, one.size)
			local bites = Catch.pulls(row, now) == "now"
			local strength = 1 + one.size * 0.7
			local dip = if bites
				then -1.2 - 0.9 * math.abs(math.sin(now * 7))
				else 0.18 * math.sin(now * 2.1) - 0.5 * math.max(0, math.sin(now * 0.9 + user)) ^ 12
			local cast = math.clamp((now - row.at) / 0.6, 0, 1)
			local spot = (at * CF(x, 0.35 + dip * strength + math.sin(cast * math.pi) * 5, z)).Position
			local from = seen.at + V3(0, seen.tall * 0.28, 0)
			spot = from:Lerp(spot, cast)
			line.float:At(
				CF(spot) * ANG(if bites then 0.5 * math.sin(now * 23) else 0.12 * math.sin(now), 0, 0),
				strength
			)
			hang(
				line.bars,
				from,
				spot + V3(0, 0.7 * strength, 0),
				0.1 + one.size * 0.09,
				if bites then 0.05 else 0.7 + one.size * 0.5
			)
			if bites and not line.bit then
				ctx.Stage.Fx:Burst("splash", spot, { size = 1.2 + one.size })
				ctx.Stage.Sound:Play("plink", { at = spot, pitch = 0.7 })
			end
			line.bit = bites
		elseif self.lines[name] then
			gone(self.lines[name])
			self.lines[name] = nil
		end
	end
end

-- Round his navel, until the day is over.
function Angler:_lies(now: number)
	local near = self.near
	local rows = self.ctx.Store:Get("global.Raft.shelf") or {}
	local there = {}
	for _, row in rows do
		there[row.n] = true
		local one = self.shelf[row.n]
		if not one then
			local fresh = self.caught and self.caught.id == row.id and now - self.caught.t < 2
			one = {
				thing = near:Thing(Catch.ById[row.id].recipe, true),
				id = row.id,
				born = if fresh then now else now - FLIES,
				from = if fresh then self.caught.at else nil,
			}
			self.shelf[row.n] = one
		end
		local a = row.n * 1.13
		local far = 9.5 + row.n % 2 * 3
		local x, z = math.cos(a) * far, Body.NAVEL.Z + math.sin(a) * far * 0.9
		local size = REST[row.id] or 1
		local y = (Body.floor(near.pose, x, z) or 14) - (if row.id == "button" then -0.4 else 0.15)
		local up = if row.id == "button" or row.id == "fish"
			then 0.8
			elseif row.id == "letter" then 1.4
			elseif row.id == "chair" then 1
			else 0
		local lies = near.at * CF(x, y + up * size, z) * ANG(0, math.rad(180) + a * 0.4, 0)
		local u = math.clamp((now - one.born) / FLIES, 0, 1)
		if u < 1 and one.from then
			local spot = one.from:Lerp(lies.Position, u) + V3(0, math.sin(u * math.pi) * 16, 0)
			one.thing:At(CF(spot) * lies.Rotation * ANG((1 - u) * 9, (1 - u) * 5, 0), size * (0.5 + 0.5 * u))
		else
			if one.from then
				one.from = nil
				self.ctx.Stage.Sound:Play("thud", { at = lies.Position, volume = 0.6 })
				self.ctx.Stage.Fx:Burst("stars", lies.Position + V3(0, 2, 0), { size = 1.5 })
			end
			local land = math.exp(-(now - one.born - FLIES) * 5)
			local squash = 1 - 0.3 * land * math.cos((now - one.born - FLIES) * 20)
			one.thing:At(lies, size, V3(2 - squash, squash, 2 - squash))
		end
	end
	for n, one in table.clone(self.shelf) do
		if not there[n] then
			one.thing:Destroy()
			self.shelf[n] = nil
		end
	end
end

-- ─── The whale ───────────────────────────────────────────────────────────────────────

function Angler:_whaleGone()
	if self.whale then
		self.whale.thing:Destroy()
		for _, part in self.whale.bars do
			part:Destroy()
		end
		self.whale = nil
	end
end

function Angler:_whale(now: number, at: CFrame)
	local row = self.ctx.Store:Get("global.Raft.whale")
	if not row or row == true or now > row.till + 3 then
		self:_whaleGone()
		return
	end
	if not self.whale then
		self.whale = { thing = self.near:Thing("jelly/raft_whale", true), bars = rope(), splash = 0 }
	end
	local whale = self.whale
	-- she comes up beside him, swims ahead, and sinks again when she has had enough
	local up = math.clamp((now - row.at) / 2.5, 0, 1)
	local down = math.clamp((now - row.till) / 3, 0, 1)
	up = up * up * (3 - 2 * up)
	local v, w = self.near.swim:Speed(now)
	local ahead = at
		* CF(-w * 260 * up, -2.5 - 22 * (1 - up) - 26 * down + 1.1 * math.sin(now * 1.5), -104)
		* ANG(0, math.pi + w * 2, 0)
	local tail = 1.5 * math.sin(now * 1.5 + 1)
	whale.thing:At(
		ahead * ANG(math.rad(tail * 2 + down * 24 - (1 - up) * 30), math.rad(3 * math.sin(now * 0.8)), 0),
		1
	)
	local seen = self.ctx:Get("Mount"):Seen(row.user)
	local from = if seen then seen.at + V3(0, seen.tall * 0.3, 0) else (at * CF(0, 20, -20)).Position
	hang(whale.bars, from, (ahead * CF(0, 3, -20)).Position, 0.5, 1.5)
	for _, part in whale.bars do
		part.Transparency = if down > 0.1 then 1 else 0
	end
	if now > whale.splash and v > 1 then
		whale.splash = now + 1.1
		local Fx = self.ctx.Stage.Fx
		for _, side in { -1, 1 } do
			Fx:Burst("splash", (ahead * CF(side * 11, 2, 4)).Position, { size = 2.6 })
		end
	end
end

function Angler:Fact(fact: any)
	local ctx = self.ctx
	local seen = ctx:Get("Mount"):Seen(fact.user)
	local one = self.near.guests[fact.user]
	local at = if one and self.near.at
		then (function()
			local x, z = water(one.x, one.z, one.size)
			return (self.near.at * CF(x, 0, z)).Position
		end)()
		elseif seen then seen.at
		else nil
	if at then
		self.caught = { id = fact.id, t = ctx:Now(), at = at }
		ctx.Stage.Fx:Burst("splash", at, { size = if fact.id == "whale" then 9 else 2.5 })
		ctx.Stage.Sound:Play(if fact.id == "whale" then "tally" else "splash", { at = at })
		ctx.Stage.Sound:Play("pop", { at = at, delay = 0.1 })
	end
	if fact.user == ctx.Player.UserId then
		local Hud = ctx:Get("Hud")
		if Hud then
			Hud:Toast({ Text = Catch.ById[fact.id].name, Icon = "gift" })
		end
		ctx.Stage.Sound:Play("coin")
	end
end

function Angler:Step(dt: number, now: number, at: CFrame)
	self:_mine(dt, now)
	self:_lines(now, at)
	self:_lies(now)
	self:_whale(now, at)
end

return Angler
