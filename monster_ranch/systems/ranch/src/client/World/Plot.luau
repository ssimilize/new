--[[
	Plot: the own ranch as a thing. Lawn, paths, fence, gate, hill and pond come from Ground; here is what lives: the
	flower that catches a flyer, the wind socks, the bell, the frog and the fish are in Pond.

		local own = Plot.new(ctx, slices, plot)
		own:Socks(count, quick)      so many of them blow
		own:Catch(hard)              somebody lands on the flower: it closes around him and lets him go
		own:Step(dt, seen, me)       me = where the player stands, in the frame of the plot, or nil
		own.Folder   own:At(vector) -> Vector3 in the world   own:Put(name, cframe, options) -> thing, life
		                             options.hop: it stands still, so it may hop when a giant lands (Stage.Ground)
]]

local replicated = game:GetService("ReplicatedStorage")
local Ranch = require(replicated.Content.Ranch)
local Spring = require(replicated.Packages.Spring)

local Cat = require(script.Parent.Cat)
local Ground = require(script.Parent.Ground)

local Plot = {}
Plot.__index = Plot

local SIGN = Font.new("rbxasset://fonts/families/FredokaOne.json")
local PETALS = 9
local SOCKS = {
	{ x = -47, tint = 0xFF86AC },
	{ x = -34, tint = 0xFFBE55 },
	{ x = -21, tint = 0x6CF5DC },
	{ x = 17, tint = 0x7FCEFF },
	{ x = 36, tint = 0xCDAEFF },
	{ x = 50, tint = 0xFFB8DE },
}
local PINK, PALE = Color3.fromRGB(255, 138, 200), Color3.fromRGB(255, 226, 240)

local function wall(folder: any, size: Vector3, cframe: CFrame, shape: Enum.PartType?)
	local part = Instance.new("Part")
	part.Name = "Wall"
	part.Anchored = true
	part.Shape = shape or Enum.PartType.Block
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false
	part.Transparency = 1
	part.Size, part.CFrame = size, cframe
	part.Parent = folder
end

function Plot.new(ctx: any, slices: any, plot: CFrame)
	local folder = Instance.new("Folder")
	folder.Name = "Ranch"
	folder.Parent = workspace
	local self = setmetatable({
		ctx = ctx,
		plot = plot,
		Folder = folder,
		things = {},
		hops = {}, -- [thing] = takes it off the ground that shakes
		petals = {},
		pieces = {}, -- of the gate
		bloom = Spring.new(0, 2.2, 0.35), -- 0 = open, 1 = closed around somebody
		socks = {},
		bell = Spring.new(0, 1.1, 0.12),
		on = false,
	}, Plot)
	Ground.near(function(name, cframe, options)
		slices:Add(self, function()
			local thing = self:Put(name, cframe, options)
			if options and options.as then
				self.pieces[options.as] = thing
			end
		end)
	end, true)
	self.cat = Cat.new(ctx, plot, self.pieces)
	slices:Add(self, function()
		-- She can be climbed: a part of a ball, as round as the hill.
		local r, h = Ranch.HILL_RADIUS - 1.5, Ground.HILL - 0.3
		local ball = (r * r + h * h) / (2 * h)
		wall(
			folder,
			Vector3.one * ball * 2,
			plot * CFrame.new(Ranch.HILL + Vector3.new(0, h - ball, 0)),
			Enum.PartType.Ball
		)
		for _, side in { -1, 1 } do
			wall(folder, Vector3.new(0.6, 9, 120), plot * CFrame.new(side * 60, 4.5, 0))
			wall(folder, Vector3.new(51, 9, 0.6), plot * CFrame.new(side * 34.5, 4.5, -60))
		end
		wall(folder, Vector3.new(120, 9, 0.6), plot * CFrame.new(0, 4.5, 60))
	end)
	slices:Add(self, function()
		self:Put("toon/pad", CFrame.new(Ranch.PAD) * CFrame.Angles(0, math.rad(160), 0))
		for index = 1, PETALS do
			self.petals[index] = self:Put("toon/petal", self:_petal(index, 0), {
				colour = if index % 2 == 0 then PALE else PINK,
				shadow = false,
			})
		end
	end)
	for index, row in SOCKS do
		slices:Add(self, function()
			self:_sock(index, row)
		end)
	end
	slices:Add(self, function()
		local at = CFrame.new(Ground.BELL)
		self:Put("toon/sock_pole", at, { scale = 0.85 })
		self.bellAt = at * CFrame.new(1.36, 7.25, 0)
		self.bellThing = self:Put("toon/bell", self.bellAt, { scale = 0.8 })
	end)
	slices:Add(self, function()
		self:_garden()
	end)
	slices:Add(self, function()
		Ground.sign(folder, plot, ctx.Player.DisplayName, SIGN)
	end)
	return self
end

function Plot:At(spot: Vector3): Vector3
	return (self.plot * CFrame.new(spot)).Position
end

function Plot:Put(name: string, cframe: CFrame, options: any?): (any, any)
	local o = options or {}
	local World = self.ctx.World
	local thing = World.Kit:Put(name, self.plot * cframe, {
		parent = self.Folder,
		scale = o.scale,
		colour = o.colour,
		shadow = o.shadow,
	})
	table.insert(self.things, thing)
	if o.hop then
		self.hops[thing] = self.ctx.Stage.Ground:Add(thing)
	end
	local life = o.live and World.Life:Add(thing, o.live)
	return thing, life
end

function Plot:Drop(thing: any)
	local index = table.find(self.things, thing)
	if index then
		table.remove(self.things, index)
		if self.hops[thing] then
			self.hops[thing]()
			self.hops[thing] = nil
		end
		self.ctx.World.Kit:Drop(thing)
	end
end

-- What others have drawn already and what fits here too.
function Plot:_garden()
	local Kit = self.ctx.World.Kit
	for _, row in
		{
			{ "toon/lolly", 51, 48, 1.1 },
			{ "toon/lolly", -53, 12, 0.8 },
		}
	do
		if Kit:Has(row[1]) then
			self:Put(row[1], CFrame.new(row[2], 0, row[3]) * CFrame.Angles(0, row[2], 0), {
				scale = row[4],
				live = { sway = 3, period = 6 },
			})
		end
	end
end

-- ─── The flower ──────────────────────────────────────────────────────────────────────

function Plot:_petal(index: number, closed: number): CFrame
	local a = index / PETALS * 2 * math.pi
	local up = 0.1 + 1.15 * closed + 0.06 * math.sin(index * 2.1)
	return CFrame.new(Ranch.PAD)
		* CFrame.Angles(0, a, 0)
		* CFrame.new(0, 0.05 + 0.02 * (index % 2), 2.9)
		* CFrame.Angles(-up, 0, 0)
end

function Plot:Catch(hard: number?)
	self.bloom:Kick(5 * (hard or 1))
	self.moving = true
end

-- ─── The socks ───────────────────────────────────────────────────────────────────────

function Plot:_sock(index: number, row: any)
	local Colour = Color3.fromRGB(row.tint // 65536, row.tint // 256 % 256, row.tint % 256)
	local at = CFrame.new(row.x, 0, -56.6) * CFrame.Angles(0, math.rad(8 * math.sin(index * 3)), 0)
	self:Put("toon/sock_pole", at)
	local hang = at * CFrame.new(1.6, 8.5, 0)
	local sock = {
		hang = hang,
		thing = self:Put("toon/sock", hang, { colour = Colour }),
		up = Spring.new(0, 1.5, 0.4),
		blows = false,
		phase = index * 0.37,
	}
	self.socks[index] = sock
	self:_blow(sock, index <= (self.wind or 0))
	sock.up:Set(sock.up.Goal)
end

function Plot:_blow(sock: any, on: boolean)
	sock.blows = on
	sock.up.Goal = if on then 1 else 0
end

function Plot:Socks(count: number)
	self.wind = count
	for index, sock in self.socks do
		local on = index <= count
		if sock.blows ~= on then
			self:_blow(sock, on)
			local Stage = self.ctx.Stage
			local at = (self.plot * sock.hang).Position
			if on then
				Stage.Fx:Burst("feathers", at, { size = 1 })
				Stage.Sound:Play("gust", { at = at })
			else
				-- The wind has gone along with a flight.
				Stage.Fx:Burst("dust", at, { size = 0.8 })
				Stage.Sound:Play("deflate", { at = at })
			end
		end
	end
end

local function windy(self: any, dt: number)
	-- Filled with wind they stand up and flutter, empty they hang and sway; one after the other, a few each frame.
	local beat = self.ctx.Stage.Beat()
	local much = if self.ctx.Prefs.Motion() then 1 else 0.3
	local turn = self.gust or 0
	self.frame = (self.frame or 0) + 1
	for index, sock in self.socks do
		sock.up:Step(dt)
		if (index + self.frame) % 2 == 0 then
			continue
		end
		local up = sock.up.Position
		local wave = beat * math.pi * (0.25 + 0.75 * math.clamp(up, 0, 1)) + sock.phase * 6
		local wag = (0.1 + 0.12 * math.clamp(up, 0, 1)) * much
		sock.thing:PivotTo(
			self.plot
				* sock.hang
				* CFrame.Angles(0, turn + 0.25 * math.sin(wave * 0.4), 0)
				* CFrame.Angles(wag * math.sin(wave), 0, -2.45 * up + wag * math.cos(wave * 0.7))
		)
	end
end

-- ─── The bell ────────────────────────────────────────────────────────────────────────

function Plot:Ring()
	self.bell:Kick(if self.bell.Velocity > 0 then 6 else -6)
	self.ringing = true
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Plot:Step(dt: number, seen: boolean, me: Vector3?)
	if self.moving then
		self.bloom:Step(dt)
		local closed = math.clamp(self.bloom.Position, -0.12, 1)
		for index, petal in self.petals do
			petal:PivotTo(self.plot * self:_petal(index, closed))
		end
		self.moving = not self.bloom:Asleep()
	end
	if self.ringing and self.bellThing then
		self.bell:Step(dt)
		self.bellThing:PivotTo(self.plot * self.bellAt * CFrame.Angles(0, 0, self.bell.Position))
		self.ringing = not self.bell:Asleep()
	end
	if seen then
		self.cat:Step(dt, me)
		windy(self, dt)
	end
end

function Plot:Destroy()
	for _, stop in self.hops do
		stop()
	end
	self.hops = {}
	for _, thing in self.things do
		self.ctx.World.Kit:Drop(thing)
	end
	self.things = {}
	self.Folder:Destroy()
end

return Plot
