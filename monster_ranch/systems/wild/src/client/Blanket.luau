--[[
	Blanket: who is not due yet lies beside the road under a blanket of cloud wool, for me alone (server/Blankets, NUMBERS.md 21.4).
	Two feet look out, a cord holds it, with a knot for each of my days that it takes. It breathes, and it giggles when it is poked.
	On its day the cord springs open, the wool flies off, and the whole family tumbles out.

		local blanket = Blanket.start(ctx)
		blanket:Hides(line) -> boolean           my screen does not show this family now
		blanket:Out(row, now) -> x, z, r, speed | nil      one that tumbles out is on its way from there to where it really is
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Lines = require(ReplicatedStorage.Content.Lines)
local Config = require(ReplicatedStorage.Systems.Wild.Config)
local Lump = require(ReplicatedStorage.Systems.Wild.Lump)
local Thing = require(script.Parent.Thing)

local Blanket = {}
Blanket.__index = Blanket

local SCALE = 1.25
local NEAR = 130 -- studs from the camera: so near it breathes
local SHAKES = 0.9 -- seconds it trembles before the wool flies off
local FLIES = 1.5 -- seconds until the wool is a dot in the sky
local TUMBLES = 1.1 -- seconds one takes from there to its place
local REACH = 13 -- studs: from so near one pokes it

local sin, exp, clamp = math.sin, math.exp, math.clamp
local ICON = "hand"

local function clear(lump)
	if lump.stop then
		lump.stop()
	end
	lump.wool:Destroy()
	for _, thing in lump.feet do
		thing:Destroy()
	end
	for _, thing in lump.knots do
		thing:Destroy()
	end
end

function Blanket:_poke(lump)
	local now = self.ctx:Now()
	if now < lump.laughs + 0.9 then
		return
	end
	lump.laughs = now
	self.ctx.Stage.Sound:Voice(lump.line, "giggle", { at = lump.place.Position, kg = 3 })
	self.ctx.Stage.Fx:Burst("feathers", lump.place * CFrame.new(0, 3.4 * SCALE, 0), {
		colour = Color3.new(1, 1, 1),
		size = 0.7,
		count = 0.4,
	})
end

function Blanket:_make(line: string, at): any
	local ctx = self.ctx
	local Hud, Kit = ctx:Get("Hud"), ctx.World.Kit
	local lump = {
		line = line,
		x = at.x,
		z = at.z,
		many = at.knots,
		-- The recipe looks along +z, whoever lies in it along -z.
		place = CFrame.new(at.x, ctx:Get("Land"):Height(at.x, at.z) - 0.1, at.z)
			* CFrame.Angles(0, at.r + math.pi, 0),
		wool = Thing.new(Kit, "wild/blanket", Workspace, { shadow = true }),
		feet = {},
		knots = {},
		laughs = -9,
		beside = false,
	}
	for n in Lump.FEET do
		lump.feet[n] = Thing.new(Kit, "wild/foot", Workspace, { colour = Lines.ById[line].colour })
	end
	for n = 1, at.knots do
		lump.knots[n] = Thing.new(Kit, "wild/knot", Workspace)
	end
	if Hud then
		lump.stop = Hud:Offer("wild_blanket_" .. line, {
			icon = ICON,
			x = at.x,
			z = at.z,
			up = 6,
			reach = REACH,
			order = -1, -- whoever wants to play comes first
			fn = function()
				self:_poke(lump)
			end,
		})
	end
	return lump
end

-- fly = seconds since the cord sprang open, or nil.
function Blanket:_pose(lump, now: number, fly: number?)
	local since = now - lump.laughs
	local laugh = if since < 1.6 then exp(-since * 2.2) else 0
	local fear = if fly and fly < 0 then 1 + fly / SHAKES else 0 -- it can hardly wait
	local breath = sin(now * 1.7 + lump.x)
	local shake = laugh * sin(since * 34) + fear * 0.7 * sin(now * 46)
	local squash =
		Vector3.new(1 - 0.018 * breath - 0.05 * shake, 1 + 0.045 * breath + 0.09 * shake, 1 - 0.018 * breath)
	local place = lump.place * CFrame.Angles(0, 0, 0.05 * shake)
	local size = SCALE
	if fly and fly > 0 then
		local k = clamp(fly / FLIES, 0, 1)
		place = place
			* CFrame.new(5 * sin(k * 5) * k, 46 * k * k + 9 * k, -7 * k)
			* CFrame.Angles(k * 2.2, k * 3, 0.5 * sin(k * 9))
		size = SCALE * (1 - 0.93 * k * k)
		squash = Vector3.new(1 + 0.25 * sin(k * 14) * (1 - k), 1 - 0.35 * sin(k * 3.1), 1)
	end
	lump.wool:At(place, size, squash)
	for n, thing in lump.feet do
		local foot = Lump.FEET[n]
		if fly and fly > 0 then
			thing:Show(false)
		else
			-- Now and then a foot rubs the other one; in a giggle both kick.
			local rub = math.max(0, sin(now * 0.9 + n * 2.6 + lump.z)) ^ 12
			local kick = laugh * sin(since * 26 + n * 3) + 0.35 * fear * sin(now * 30 + n * 2)
			thing:At(
				lump.place
					* CFrame.new(foot[1] * SCALE, 0, foot[3] * SCALE)
					* CFrame.Angles(
						-0.22 + 0.5 * kick,
						foot[4] + 0.25 * rub,
						0.2 * rub * (if n == 1 then -1 else 1)
					),
				SCALE
			)
		end
	end
	for n, thing in lump.knots do
		thing:At(
			place
				* CFrame.new(Lump.knot(n, #lump.knots).Position * size * squash)
				* Lump.knot(n, #lump.knots).Rotation
				* CFrame.Angles(0, 0, 0.12 * sin(now * 1.3 + n) + 0.5 * laugh * sin(since * 20 + n)),
			size
		)
	end
end

function Blanket.start(ctx: any): any
	local self = setmetatable({
		ctx = ctx,
		lumps = {} :: { [string]: any },
		flying = {} :: { [string]: any }, -- [line] = { lump, at = when the wool flies, x, z }
		fresh = -1,
		known = {},
	}, Blanket)

	local function list(): any
		return ctx.Store:Get("session.Wild.blankets") or {}
	end
	self.list = list

	-- Which of them are near enough to be there at all.
	ctx:OnStep(function()
		local camera = Workspace.CurrentCamera
		if not camera or not ctx:Get("Land") then
			return
		end
		local eye, all = camera.CFrame.Position, list()
		for line, lump in self.lumps do
			local at = all[line]
			local far = math.sqrt((lump.x - eye.X) ^ 2 + (lump.z - eye.Z) ^ 2)
			if
				not at
				or at.x ~= lump.x
				or at.z ~= lump.z
				or at.knots ~= lump.many
				or far > Config.BLANKET.sees + 40
			then
				if not self.flying[line] then
					clear(lump)
					self.lumps[line] = nil
				end
			end
		end
		for line, at in all do
			if not self.lumps[line] and (at.x - eye.X) ^ 2 + (at.z - eye.Z) ^ 2 < Config.BLANKET.sees ^ 2 then
				self.lumps[line] = self:_make(line, at)
				self:_pose(self.lumps[line], ctx:Now())
			end
		end
	end, { hz = 2, name = "blankets" })

	ctx:OnStep(function()
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local now, eye = ctx:Now(), camera.CFrame.Position
		local body = ctx.Player.Character
		local root = body and body.PrimaryPart
		for line, lump in self.lumps do
			local fly = self.flying[line]
			if fly or (lump.place.Position - eye).Magnitude < NEAR then
				self:_pose(lump, now, if fly then now - fly.at else nil)
			end
			-- Whoever brushes past it pokes it.
			local touch = root
				and (root.Position.X - lump.x) ^ 2 + (root.Position.Z - lump.z) ^ 2 < (6.5 * SCALE) ^ 2
			if touch and not lump.beside and not fly then
				self:_poke(lump)
			end
			lump.beside = touch
		end
		for line, fly in self.flying do
			local lump = self.lumps[line]
			if lump and not fly.off and now >= fly.at then
				fly.off = true
				ctx.Stage.Sound:Play("pop", { volume = 0.8, at = lump.place.Position })
				ctx.Stage.Sound:Voice(line, "happy", { at = lump.place.Position, kg = 3 })
				ctx.Stage.Fx:Burst("feathers", lump.place * CFrame.new(0, 2 * SCALE, 0), {
					colour = Color3.new(1, 1, 1),
					size = 1.6,
				})
			end
			if now > fly.at + FLIES then
				if lump then
					clear(lump)
					self.lumps[line] = nil
				end
				if now > fly.at + 2 * FLIES + TUMBLES then
					self.flying[line] = nil
				end
			end
		end
	end, { name = "blanket" })

	ctx.Net:On("Woke", function(woke)
		self.flying[woke.line] = { at = ctx:Now() + SHAKES, x = woke.x, z = woke.z }
		local lump = self.lumps[woke.line]
		if lump and lump.stop then
			lump.stop()
			lump.stop = nil
		end
	end)

	ctx.Bin:Add(function()
		for _, lump in self.lumps do
			clear(lump)
		end
		table.clear(self.lumps)
	end)
	return self
end

function Blanket:Hides(line: string): boolean
	local fly = self.flying[line]
	if fly then
		return self.ctx:Now() < fly.at
	end
	-- Asked for every guest in every picture; a blanket is laid out in the morning.
	local now = self.ctx:Now()
	if now > self.fresh then
		self.fresh, self.known = now + 0.25, self.list()
	end
	return self.known[line] ~= nil
end

-- Not every one at once: the kittens first, so one sees them roll out one after the other.
function Blanket:Out(row, now: number): (number?, number?, number?, number?)
	local fly = self.flying[row.line]
	if not fly or now < fly.at then
		return nil
	end
	local late = 0.12 * (row.id % 5) + 0.25 * row.size
	local k = (now - fly.at - late) / TUMBLES
	if k >= 1 then
		return nil
	end
	k = clamp(k, 0, 1)
	local dx, dz = row.x - fly.x, row.z - fly.z
	local far = math.sqrt(dx * dx + dz * dz)
	if far > 90 or far < 1 then
		return nil -- it has gone somewhere else long ago
	end
	local ease = 1 - (1 - k) ^ 2
	return fly.x + dx * ease, fly.z + dz * ease, math.atan2(-dx, -dz), far / TUMBLES * 2 * (1 - k)
end

return Blanket
