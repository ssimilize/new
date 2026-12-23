--[[
	Runs: how a coat runs over somebody who has just hatched. She comes out in her own colours; then her weather finds
	her, each in its own way, and from then on she wears it (how it looks on her for good: core/client/Critters/Looks).

		local run = Runs.new(ctx, body, coat)      body: a critter; coat: an id of content/Coats
		run:Step(dt) -> boolean                    false: it is over
		run:Destroy()                              she wears it at once, and nothing stays behind

	One row for each coat: `count` pieces, how they look, `path(i, u, k)` where each is (in heights of the body around her
	middle; k = share of the piece in the row, 0 to 1) and how big, `at` = when the coat is on her, and what bursts then.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)

type Any = any

local Runs = {}
Runs.__index = Runs

local SECONDS = 1.25
local v3 = Vector3.new
local sin, cos, pi, max, min = math.sin, math.cos, math.pi, math.max, math.min
local TAU = 2 * pi
local WHITE = Color3.new(1, 1, 1)
local BOW = {
	Color3.fromRGB(255, 92, 92),
	Color3.fromRGB(255, 176, 60),
	Color3.fromRGB(255, 232, 80),
	Color3.fromRGB(98, 220, 120),
	Color3.fromRGB(80, 190, 255),
	Color3.fromRGB(178, 120, 255),
}

local function out(u: number): number
	return 1 - (1 - u) ^ 3
end
-- 0 at both ends, 1 in the middle
local function hill(u: number): number
	return sin(math.clamp(u, 0, 1) * pi)
end

local ROWS: { [string]: Any } = {
	-- One bolt out of a clear sky, in five crooked pieces, twice. Her hair stands on end.
	thunder = {
		count = 5,
		shape = "Block",
		at = 0.45,
		burst = "sparks",
		sound = "crack",
		act = "shake",
		path = function(i, u)
			local on = (u > 0.3 and u < 0.42) or (u > 0.48 and u < 0.62)
			local side = if i % 2 == 0 then 1 else -1
			return v3(0, 0.45 + 0.62 * (i - 0.5), 0),
				if on then v3(0.1, 0.74, 0.1) else Vector3.zero,
				CFrame.Angles(0, 0, side * 0.45)
		end,
	},
	-- A ring of flakes comes down over her like a hoop, and she shivers once.
	frost = {
		count = 9,
		shape = "Block",
		at = 0.7,
		burst = "snow",
		sound = "gust",
		act = "shiver",
		path = function(_, u, k)
			local a = k * TAU + u * 5
			local size = 0.12 * hill(u * 0.96 + 0.02)
			return v3(cos(a) * 0.75, 1.5 - 2 * u, sin(a) * 0.75),
				v3(size, size, size * 0.3),
				CFrame.Angles(u * 7, a, pi / 4)
		end,
	},
	-- A bow swings over her from one side to the other, one colour after the next, like a skipping rope.
	rainbow = {
		count = 6,
		shape = "Ball",
		at = 0.62,
		burst = "stars",
		sound = "tally",
		colours = BOW,
		trail = true,
		path = function(i, u)
			local s = math.clamp(u * 1.5 - i * 0.07, 0, 1)
			local r = 1.35 - 0.1 * i
			return v3(-cos(s * pi) * r, sin(s * pi) * r - 0.4, 0),
				Vector3.one * 0.13 * hill(s),
				CFrame.identity
		end,
	},
	-- A big drop of gold gathers above her, falls, and runs down on all sides.
	golden = {
		count = 7,
		shape = "Ball",
		at = 0.45,
		burst = "coin",
		sound = "pour",
		act = "proud",
		path = function(i, u, k)
			if u < 0.45 then
				local fall = max(0, (u - 0.25) / 0.2)
				return v3(0, 1.75 - 1.2 * fall * fall, 0),
					if i == 1 then v3(0.42, 0.42 + 0.25 * fall, 0.42) * min(1, u / 0.2) else Vector3.zero,
					CFrame.identity
			end
			local s = (u - 0.45) / 0.55
			local a = k * TAU
			local r = 0.25 + 0.4 * out(s)
			return v3(cos(a) * r, 0.5 - 1.05 * s * s, sin(a) * r),
				v3(0.17, 0.26, 0.17) * (1 - s * 0.8),
				CFrame.identity
		end,
	},
	-- Her own shadow gets up from the ground, closes over her head, and is gone.
	shadow = {
		count = 8,
		shape = "Ball",
		at = 0.6,
		burst = "smoke",
		sound = "whoosh",
		pitch = 0.7,
		dark = true,
		path = function(_, u, k)
			local a = k * TAU + u * 1.5
			local rise = out(min(1, u / 0.6))
			local r = 0.85 * (1 - rise ^ 3) + 0.05
			local gone = if u > 0.6 then 1 - (u - 0.6) / 0.4 else 1
			return v3(cos(a) * r, -0.5 + 1.25 * rise, sin(a) * r),
				v3(0.36, 0.14 + 0.4 * hill(u), 0.36) * gone,
				CFrame.identity
		end,
	},
	-- It rains sprinkles. They stick.
	candy = {
		count = 12,
		shape = "Block",
		at = 0.6,
		burst = "crumbs",
		sound = "bounce",
		colours = BOW,
		path = function(i, u, k)
			local s = math.clamp(u * 1.7 - k * 0.6, 0, 1)
			local a = i * 2.4
			local r = 0.16 + 0.34 * (i * 0.37 % 1)
			return v3(cos(a) * r, 1.7 - 1.5 * s * s, sin(a) * r),
				v3(0.055, 0.17, 0.055) * (if s <= 0 or s >= 1 then 0 else 1),
				CFrame.Angles(i + s * 6, i * 2, s * 9)
		end,
	},
	-- A little comet flies around her twice, closer and closer, and goes in.
	comet = {
		count = 1,
		shape = "Ball",
		at = 0.78,
		burst = "comet",
		big = 0.5,
		sound = "rocket",
		pitch = 1.5,
		trail = true,
		path = function(_, u)
			local s = min(1, u / 0.78)
			local a = s * 2.2 * TAU
			local r = 1.4 * (1 - s) + 0.1
			return v3(cos(a) * r, 0.9 - 0.9 * s + 0.25 * sin(a), sin(a) * r),
				Vector3.one * (if u < 0.78 then 0.2 else 0),
				CFrame.identity
		end,
	},
	-- Two ribbons climb around her from the feet to the ears and wave good night.
	aurora = {
		count = 2,
		shape = "Ball",
		at = 0.75,
		burst = "sparkle",
		sound = "chain",
		trail = true,
		wide = 0.5,
		path = function(i, u)
			local a = (i - 1) * pi + u * 1.4 * TAU
			local r = 0.75 + 0.1 * sin(u * 20)
			return v3(cos(a) * r, -0.5 + 1.8 * u, sin(a) * r), Vector3.one * 0.05, CFrame.identity
		end,
	},
	-- A warm wind lifts sparks out of the grass; they go up along her, and she glows from below.
	ember = {
		count = 10,
		shape = "Block",
		at = 0.55,
		burst = "embers",
		sound = "fire",
		path = function(i, u, k)
			local s = math.clamp(u * 1.6 - k * 0.6, 0, 1)
			local a = i * 2.4 + s * 2
			local r = 0.62 - 0.25 * s
			return v3(cos(a) * r + 0.06 * sin(s * 14 + i), -0.5 + 1.7 * s, sin(a) * r),
				Vector3.one * 0.1 * hill(s),
				CFrame.Angles(s * 6, i, s * 4)
		end,
	},
	-- Splinters of light come from everywhere, stand still for a moment, and click into place.
	prism = {
		count = 10,
		shape = "Wedge",
		at = 0.72,
		burst = "shatter",
		sound = "clink",
		colours = {
			Color3.fromRGB(233, 244, 255),
			Color3.fromRGB(255, 157, 240),
			Color3.fromRGB(150, 225, 255),
		},
		path = function(i, u, k)
			local a = i * 2.4
			local tall = 1 - 2 * k
			local flat = math.sqrt(max(0, 1 - tall * tall)) + 0.1
			local r = if u < 0.35
				then 2.1 - 1.1 * out(u / 0.35)
				elseif u < 0.55 then 1
				else 1 - 0.7 * min(1, (u - 0.55) / 0.17)
			return v3(cos(a) * flat, tall * 0.8, sin(a) * flat) * r,
				v3(0.07, 0.24, 0.16) * (if u > 0.72 then 0 else min(1, u / 0.12)),
				CFrame.Angles(a + u * 2, k * 6, u * 3)
		end,
	},
}
Runs.ROWS = ROWS

function Runs.new(ctx: Any, body: Any, coat: string): Any
	local row, look = ROWS[coat], Coats.ById[coat]
	local folder = Instance.new("Folder")
	folder.Name = "CoatRun"
	folder.Parent = workspace
	local self: Any = setmetatable({
		_ctx = ctx,
		_body = body,
		_coat = coat,
		_row = row,
		_look = look,
		_folder = folder,
		_time = 0,
		_parts = {},
		_trails = {},
	}, Runs)
	for i = 1, row.count do
		local part = if row.shape == "Wedge" then Instance.new("WedgePart") else Instance.new("Part")
		if row.shape == "Ball" then
			-- A ball of any size: only the mesh is round.
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = part
		end
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
			true, false, false, false, false
		part.Material = if row.dark then Enum.Material.SmoothPlastic else Enum.Material.Neon
		part.Color = if row.colours
			then row.colours[(i - 1) % #row.colours + 1]
			elseif i % 3 == 2 then look.glow
			else look.colour
		part.Size = Vector3.one * 0.05
		part.Transparency = 1
		part.Parent = folder
		self._parts[i] = part
	end
	-- First where they begin, then the trails: a trail draws every way its part goes.
	self:_draw(0)
	for i, part in if row.trail then self._parts else {} do
		table.insert(
			self._trails,
			ctx.Stage.Fx:Trail(part, {
				colour = if row.wide and i == 2 then look.glow else part.Color,
				width = (row.wide or 0.13) * body.height,
				life = 0.45,
				glow = 0.8,
			})
		)
	end
	ctx.Stage.Sound:Play(row.sound, { at = body:Anchor("head"), pitch = row.pitch or 1.2, volume = 0.7 })
	return self
end

function Runs:_draw(u: number)
	local body, row = self._body, self._row
	local h = body.height
	-- Turned with her: a bow stands across her, not behind her nose.
	local middle = body.place.Rotation + body.place.Position + v3(0, h / 2, 0)
	for i, part in self._parts do
		local at, size, turn = row.path(i, u, (i - 1) / row.count)
		local seen = size.X > 0.004
		part.Transparency = if seen then 0 else 1
		part.CFrame = middle * CFrame.new(at * h) * turn
		if seen then
			part.Size = size * h
		end
	end
end

function Runs:_on()
	if self._worn then
		return
	end
	self._worn = true
	local body = self._body
	if not body.gone then
		body:Coat(self._coat)
	end
end

function Runs:Step(dt: number): boolean
	local body = self._body
	self._time += dt
	local u = self._time / SECONDS
	if body.gone or u >= 1 then
		self:Destroy()
		return false
	end
	self:_draw(u)
	local row = self._row
	if u >= row.at and not self._worn then
		self:_on()
		body:Squash(0.18)
		self._ctx.Stage.Fx:Burst(row.burst, body.place.Position + v3(0, body.height / 2, 0), {
			colour = self._look.colour:Lerp(WHITE, if row.dark then 0 else 0.2),
			size = max(0.6, 0.6 * body.height) * (row.big or 1),
		})
		if row.act then
			body:Do(row.act)
		end
	end
	return true
end

function Runs:Destroy()
	if self._gone then
		return
	end
	self._gone = true
	self:_on()
	for _, trail in self._trails do
		trail:Stop()
	end
	self._folder:Destroy()
end

return Runs
