--[[
	Shadow, client: way 9. A long shadow in the evening grass that nobody throws, with two eyes that blink now and then, and two prints where
	one would have to stand. When mine covers it, gold runs around it; when an ear sticks out it shrugs and slides on. In the end it stands up.

	Store     global.Odd.shades        Told   shrug, stands (src/server/Shadow.luau)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local GOLD = require(ReplicatedStorage.Content.Light).GOLD
local Config = require(ReplicatedStorage.Systems.Odd.Config)

local SHADOW = Config.SHADOW
local V3, UP = Vector3.new, Vector3.yAxis
local SEEN = 340 -- studs
local PIECE, HEAD = 0.145, 0.275 -- shares of its length
local HINTS = 2 -- so many shrugs, then a finger shows the size

local Shadow = {}
Shadow.__index = Shadow

function Shadow.new(shelf: any): any
	local self = setmetatable({ shelf = shelf, rows = {}, seen = {}, shows = {}, time = 0 }, Shadow) :: any
	shelf.ctx.Store:Watch("global.Odd.shades", function(now)
		self.rows = now or {}
	end)
	return self
end

function Shadow:_make(row: any): any
	local shelf = self.shelf
	local model = Instance.new("Model")
	model.Name = "OddShade"
	model.Parent = workspace
	local one: any = {
		model = model,
		x = row.x,
		z = row.z,
		tall = Big.SIZES[row.size + 1].studs,
		size = row.size,
		step = row.step,
		pieces = {},
		eyes = shelf.Thing("odd/shade_eyes", nil, model),
		feet = shelf.Thing("odd/feet"),
		blink = 1.5,
		wide = 1,
		giggle = 5,
		shrug = 0,
		much = 0,
	}
	for n = 1, 6 do
		one.pieces[n] = shelf.Thing("odd/shade" .. n, nil, model)
	end
	if row.heads > 1 then
		one.twin = shelf.Thing("odd/shade6", nil, model)
	end
	local rim = Instance.new("Highlight")
	rim.Name, rim.DepthMode = "Rim", Enum.HighlightDepthMode.Occluded
	rim.OutlineColor, rim.FillColor = GOLD, GOLD
	rim.FillTransparency, rim.OutlineTransparency = 1, 1
	rim.Enabled = false
	rim.Parent = model
	one.rim = rim
	return one
end

local function gone(one: any)
	for _, piece in one.pieces do
		piece:Destroy()
	end
	if one.twin then
		one.twin:Destroy()
	end
	one.eyes:Destroy()
	one.feet:Destroy()
	one.model:Destroy()
end

-- Piece after piece over the ground, all with the same tilt to the side: so no joint gapes.
function Shadow:_lay(one: any, side: number, long: number, wave: number)
	local Land = self.shelf.Land()
	local tall, length = one.tall, one.tall * SHADOW.long * long
	local function ground(far: number, across: number): Vector3
		local x, z = one.x + side * far, one.z + across
		return V3(x, math.max(Land:Floor(x, z), 0), z)
	end
	local half = 0.3 * tall
	local tilt = (ground(length * 0.5, half).Y - ground(length * 0.5, -half).Y) / (2 * half)
	local across = V3(0, math.clamp(tilt, -0.5, 0.5), 1).Unit
	local far = 0
	local from = ground(0, 0)
	local lift = 0.12 + 0.02 * tall -- the drawn ground is coarser than the true one
	local head
	for n = 1, 6 do
		local share = if n == 6 then HEAD else PIECE
		far += length * share
		local to = ground(far, wave * tall * 0.05 * n * n / 12)
		local along = to - from
		local size = along.Magnitude
		along = along.Unit
		local normal = along:Cross(across)
		normal = (if normal.Y < 0 then -normal else normal).Unit
		local right = normal:Cross(along).Unit
		local at = CFrame.fromMatrix(from + normal * lift, right, normal, along)
		one.pieces[n]:At(at, 1, V3(tall, tall, size))
		if n == 6 then
			-- Ears are what one sees first: they are never still, and now and then they twitch.
			local time = self.time
			local twitch = math.max(0, math.sin(time * 1.3)) ^ 6 * math.sin(time * 26)
			at *= CFrame.Angles(0, 0.13 * math.sin(time * 2.3) + 0.1 * twitch, 0)
			one.pieces[n]:At(
				at,
				1,
				V3(tall * (1 + 0.1 * twitch), tall, size * (1 + 0.07 * math.sin(time * 3.7)))
			)
			head = { at = at, size = size }
			if one.twin then
				one.twin:At(
					at * CFrame.Angles(0, 0.75, 0) * CFrame.new(-0.12 * tall, 0.02, 0),
					1,
					V3(tall * 0.8, tall, size * 0.8)
				)
			end
		end
		from = to
	end
	one.head = head
end

function Shadow:_lives(one: any, row: any, dt: number)
	local shelf = self.shelf
	local ctx = shelf.ctx
	local rule = Big.SIZES[row.size + 1]
	if one.step ~= row.step or one.size ~= row.size then
		one.step, one.size = row.step, row.size
		shelf.Sound("whoosh", V3(one.x, 0, one.z), { pitch = 1.4, volume = 0.7 })
		shelf.Sound("giggle", V3(row.x, 0, row.z), { pitch = 1.3 })
	end
	local share = 1 - math.exp(-dt * 6)
	one.x += (row.x - one.x) * share
	one.z += (row.z - one.z) * share
	one.tall += (rule.studs - one.tall) * share
	one.shrug = math.max(0, one.shrug - dt)
	local shrug = if one.shrug > 0 then math.sin(one.shrug * 22) * one.shrug else 0
	local moves = math.abs(row.x - one.x) + math.abs(row.z - one.z)
	self:_lay(
		one,
		row.side,
		1 + 0.03 * math.sin(self.time * 1.7) + 0.12 * shrug,
		0.35 * math.sin(self.time * 1.1) + shrug * 1.5 + math.min(1, moves / 8) * math.sin(self.time * 16)
	)

	-- Its eyes: shut most of the time, so that one is not sure; open when it is covered.
	one.blink -= dt
	if one.blink <= 0 then
		one.blink = if one.wide > 0.5 then 2.2 else 1.6
		one.wide = if one.wide > 0.5 then 0 else 1
	end
	local open = if row.fit then 1.25 else one.wide
	one.lid = (one.lid or 0) + (open - (one.lid or 0)) * math.min(1, dt * 16)
	local head = one.head
	one.eyes:At(
		head.at * CFrame.new(0, 0.02 * one.tall * 0.2 + 0.03, head.size * 0.36),
		one.tall,
		V3(1, 0.4, math.max(0.08, one.lid))
	)

	local Land = shelf.Land()
	local ground = math.max(Land:Floor(one.x, one.z), 0)
	local beat = 1 + 0.06 * math.sin(self.time * 4)
	one.feet:At(
		CFrame.new(one.x - row.side * 0.12 * one.tall, ground + 0.08, one.z)
			* CFrame.Angles(0, row.side * math.pi / 2, 0),
		math.max(one.tall, 3) * beat
	)

	-- Gold around it, the more the longer it fits.
	local fit = if row.fit then math.clamp((ctx:Now() - row.fit) / SHADOW.holds, 0.05, 1) else 0
	one.much += (fit - one.much) * math.min(1, dt * 9)
	one.rim.Enabled = one.much > 0.02
	one.rim.OutlineTransparency = 1 - one.much
	one.rim.FillTransparency = 1 - 0.35 * one.much
	local beats = math.floor(fit * SHADOW.holds + 0.3)
	if row.fit and beats ~= one.beats then
		shelf.Sound("star", V3(one.x, ground, one.z), { pitch = 0.9 + 0.2 * beats, volume = 0.7 })
		ctx.Stage.Fx:Burst(
			"sparkle",
			V3(one.x + row.side * one.tall * 0.8, ground + 1, one.z),
			{ size = 0.5 + one.tall * 0.06 }
		)
	end
	one.beats = if row.fit then beats else nil
end

function Shadow:_finger(size: number?)
	local Hud = self.shelf.Hud()
	if self.finger and self.finger.size ~= size then
		self.finger.stop()
		self.finger = nil
	end
	if size and not self.finger and Hud then
		self.finger = { size = size, stop = Hud:Finger("tap", size, 0) }
	end
end

function Shadow:Step(dt: number)
	if not next(self.rows) and not next(self.seen) and #self.shows == 0 then
		return
	end
	self.time += dt
	local shelf = self.shelf
	local me, size = shelf.Mount():Place().Position, shelf.Mount():Size()
	local hint = nil
	for key, one in self.seen do
		if not self.rows[key] then
			self.seen[key] = nil
			gone(one)
		end
	end
	for key, row in self.rows do
		local far = V3(row.x - me.X, 0, row.z - me.Z).Magnitude
		local one = self.seen[key]
		if self.over == key then
			continue
		elseif far > SEEN then
			if one then
				self.seen[key] = nil
				gone(one)
			end
			continue
		end
		if not one then
			one = self:_make(row)
			self.seen[key] = one
		end
		self:_lives(one, row, dt)
		if far < 60 then
			one.giggle -= dt
			if one.giggle <= 0 then
				one.giggle = 11
				shelf.Sound("giggle", V3(one.x, me.Y, one.z), { pitch = 0.8, volume = 0.4 })
			end
		end
		if far < 12 + SHADOW.reach[row.size + 1] and row.tries >= HINTS and size ~= row.size then
			hint = row.size
		end
	end
	self:_finger(hint)
	for n = #self.shows, 1, -1 do
		local show = self.shows[n]
		if not self:_up(show, dt) then
			show.guest:Destroy()
			if show.one then
				gone(show.one)
			end
			table.remove(self.shows, n)
			self.over = nil
		end
	end
end

function Shadow:Told(news: any)
	local one = self.seen[news.key]
	if news.what == "shrug" and one then
		one.shrug = 0.7
		self.shelf.Sound("asks", V3(one.x, 0, one.z), { pitch = 0.8 })
	elseif news.what == "stands" then
		self.seen[news.key] = nil
		self.over = news.key
		self:_finger(nil)
		local tall = Big.SIZES[news.size + 1].studs
		table.insert(self.shows, {
			one = one,
			news = news,
			t = 0,
			tall = tall,
			guest = self.shelf.Guest({
				line = news.line,
				stuff = news.stuff,
				tall = tall,
				own = true,
				form = news.size + 1,
			}),
		})
	end
end

local RISES, FULL = 0.45, 0.9

-- It gets up as one gets up from the grass, feet first, and its shadow grows as short as it should be.
function Shadow:_up(show: any, dt: number): boolean
	local shelf, news = self.shelf, show.news
	local ctx = shelf.ctx
	local before = show.t
	show.t += dt
	local t = show.t
	local Land = shelf.Land()
	local at = V3(news.x, math.max(Land:Floor(news.x, news.z), 0), news.z)
	local u = math.clamp((t - RISES) / FULL, 0, 1)
	local spring = 1 - (1 - u) ^ 2 * math.cos(u * 6)
	if show.one then
		show.one.much = 1
		if u >= 1 then
			gone(show.one)
			show.one = nil
		else
			self:_lay(show.one, news.side, math.max(0.04, 1 - u), 0)
			local head = show.one.head
			show.one.eyes:At(
				head.at * CFrame.new(0, 0.05, head.size * 0.36),
				show.one.tall,
				V3(1, 0.4, 1.25 * (1 - u) + 0.02)
			)
		end
	end
	if t >= RISES then
		local me = shelf.Mount():Place().Position
		local face = math.atan2(-(me.X - at.X), -(me.Z - at.Z))
		show.guest:Place(
			CFrame.new(at)
				* CFrame.Angles(0, 0, -news.side * (1 - spring) * math.pi / 2 * 0.95)
				* CFrame.Angles(0, face, 0)
		)
		if before < RISES then
			shelf.Sound("whoosh", at, { pitch = 0.9 })
			ctx.Stage.Fx:Burst("smoke", at + UP, { size = 0.6 + show.tall * 0.08 })
		end
	end
	if before < RISES + FULL and t >= RISES + FULL then
		show.guest:Do("shake")
		show.guest.critter:Squash(0.3)
		shelf.Sound("surprised", at + UP * show.tall)
		ctx.Stage.Fx:Burst("stars", at + UP * show.tall, { size = 0.6 + show.tall * 0.06 })
	elseif before < 2.1 and t >= 2.1 then
		show.guest:Do("jump")
		shelf.Sound("giggle", at, { pitch = 1.3 })
	end
	return t < SHADOW.stands + 0.1
end

function Shadow:Destroy()
	for _, one in self.seen do
		gone(one)
	end
	table.clear(self.seen)
	for _, show in self.shows do
		show.guest:Destroy()
		if show.one then
			gone(show.one)
		end
	end
	table.clear(self.shows)
	self:_finger(nil)
end

return Shadow
