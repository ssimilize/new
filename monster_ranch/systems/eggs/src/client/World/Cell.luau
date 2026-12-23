--[[
	Cell: the weather beside the way down: a wreath of eight little clouds around an empty middle. While the flyer is inside,
	one after the other lights up; when all do, they rush into the egg.

		local cell = Cell.new(ctx, "frost", 5)
		cell:Place(cframe)    every frame; LookVector = the way ahead, the clouds look back at the camera
		cell:Fill(share)      0 to 1
		cell:Step(dt)         cell:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)

local Puppet = require(script.Parent.Puppet)

type Any = any

local Cell = {}
Cell.__index = Cell

local COUNT = 8
local DULL = 0.66 -- how bright a cloud is before its turn
local RUSH = 0.4 -- seconds into the egg
local TAU = 2 * math.pi

-- What falls and flies inside: an effect of Stage and how much of it.
Cell.INSIDE = {
	thunder = { "sparks", 1.4 },
	frost = { "snow", 2 },
	rainbow = { "bubbles", 1.2 },
	golden = { "sparks", 1.6 },
	shadow = { "smoke", 0.7 },
	candy = { "petals", 1.6 },
	comet = { "comet", 1 },
	aurora = { "bubbles", 1 },
	ember = { "embers", 2 },
	prism = { "sparks", 1.6 },
}

function Cell.new(ctx: Any, coat: string, radius: number): Any
	local row = Coats.ById[coat] or Coats.List[1]
	local folder = Instance.new("Folder")
	folder.Name = "Cell"
	folder.Parent = workspace
	local host = Instance.new("Part")
	host.Name = "Host"
	host.Anchored, host.CanCollide, host.CanQuery, host.CanTouch, host.CastShadow =
		true, false, false, false, false
	host.Transparency = 1
	host.Size = Vector3.one * radius * 1.5
	host.CFrame = CFrame.new(0, -500, 0)
	host.Parent = folder
	local self: Any = setmetatable({
		_ctx = ctx,
		_folder = folder,
		_host = host,
		_puppet = Puppet.new(ctx, folder),
		_row = row,
		_radius = radius,
		_time = 0,
		_lit = 0,
		_pops = table.create(COUNT, 0),
		_share = 0,
	}, Cell)
	for index = 1, COUNT do
		local id = "cloud" .. index
		self._puppet:Set(id, "toon/cloud_" .. row.id, {
			scale = radius / 5 * (if index % 2 == 0 then 1.08 else 0.9),
		})
		self._puppet:Shade(id, DULL)
	end
	local inside = Cell.INSIDE[row.id]
	self._loop =
		ctx.Stage.Fx:Loop(inside[1], host, { colour = row.glow, size = radius / 5, count = inside[2] })
	return self
end

function Cell:Place(cframe: CFrame)
	self._at = cframe
	self._host.CFrame = cframe
end

function Cell:Fill(share: number)
	if self._full then
		return
	end
	local lit = math.floor(share * COUNT + 1e-6)
	local Stage = self._ctx.Stage
	while self._lit < lit do
		self._lit += 1
		self._puppet:Shade("cloud" .. self._lit, 1)
		self._pops[self._lit] = 1
		Stage.Sound:Play("tick", { pitch = 2 ^ (self._lit / 12), volume = 0.7 })
	end
	if lit == 0 and self._lit > 0 then
		-- Out again: from the beginning.
		for index = 1, self._lit do
			self._puppet:Shade("cloud" .. index, DULL)
		end
		self._lit = 0
	end
	if share > self._share and share < 1 then
		self._loop:Set(1 + 2 * share)
	end
	self._share = share
	if share >= 1 then
		self._full = 0
		self._loop:Stop()
		Stage.Fx:Burst("stars", self._host, { colour = self._row.glow, size = self._radius / 4 })
	end
end

function Cell:Step(dt: number)
	local at = self._at
	if not at or self._over then
		return
	end
	self._time += dt
	local pull = 0
	if self._full then
		self._full += dt
		pull = math.min(1, self._full / RUSH)
		pull = pull * pull
		if pull >= 1 then
			self._over = true
			self._puppet:Destroy()
			return
		end
	end
	local r = self._radius * (1 - pull)
	local turn = self._time * 0.35 + pull * 3
	for index = 1, COUNT do
		local layer = self._puppet.layers["cloud" .. index]
		local pop = self._pops[index]
		self._pops[index] = math.max(0, pop - dt * 3)
		local a = -index / COUNT * TAU + turn
		local out = r * (0.98 + 0.05 * math.sin(self._time * 2 + index * 2))
		layer.offset = CFrame.new(
			math.sin(a) * out,
			math.cos(a) * out,
			0.4 * math.sin(self._time * 1.6 + index)
		)
			-- Every cloud keeps its belly below on the screen, and only nods.
			* CFrame.Angles(0, 0, 0.14 * math.sin(self._time * 2.3 + index * 1.3))
		layer.grown = (1 + 0.3 * math.sin(pop * math.pi)) * (1 - 0.75 * pull)
	end
	self._puppet:Draw(at, 1, 1)
end

function Cell:Destroy()
	if self._dead then
		return
	end
	self._dead = true
	self._loop:Destroy()
	if not self._over then
		self._puppet:Destroy()
	end
	self._folder:Destroy()
	if self.Gone then
		self.Gone()
	end
end

return Cell
