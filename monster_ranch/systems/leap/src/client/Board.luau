--[[
	Board: the seesaw at a seam: block, seven boards that bend like one plank, ramp. After the plank of the old ranch.

		local board = Board.new(kit, base, parent?)     base = on the ground under the block; its right side is the player's end
		board:Size(studs)            as long as the biggest jumper asks for (Ranch.plank)
		board:Low() -> CFrame        on the player's end, upright        board:High()   the monster's end
		board:HighAt(bend)           where the monster's end is when the plank hangs through by `bend` (0 to 1)
		board:At(share)              a place on it, -1 to 1              board:Lip()    the end of the ramp    board:Foot()   where it begins
		board:Hit(bend, kick)        somebody landed: hangs through this far from now on, and swings
		board:Snap()                 the player's end goes up, at once   board:Jolt(kick)   only the swing
		board:Rest()                 back to how it stands all day       board:Glow(share)  light along the edges
		board:Step(dt)               costs nothing while nothing moves
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ranch = require(ReplicatedStorage.Content.Ranch)
local Bin = require(ReplicatedStorage.Packages.Bin)
local Spring = require(ReplicatedStorage.Packages.Spring)

local BOARDS = 7
local MOST = 0.86 -- how much of its height the jumpers' end loses at most
local WARM, HOT = Color3.fromRGB(80, 200, 255), Color3.fromRGB(225, 250, 255)
local RED = Color3.fromRGB(255, 122, 118)

local Board = {}
Board.__index = Board

function Board.new(kit: any, base: CFrame, parent: any?)
	local self = setmetatable({
		kit = kit,
		base = base,
		bin = Bin.new(),
		things = {}, -- what the Kit gave us
		boards = {},
		glows = {},
		tilt = Spring.new(1, 1.5, 0.42), -- 1: the jumpers' end is up, -1: the player's
		bend = Spring.new(0, 5.2, 0.2),
		studs = 0,
		half = 6,
		middle = 1.2,
		light = 0,
		lit = 0,
		idle = 5,
		dirty = true,
	}, Board)
	self.folder = self.bin:Add(Instance.new("Folder"))
	self.folder.Name = "Seesaw"
	for index = 1, BOARDS do
		local glow = Instance.new("Part")
		glow.Name = "Glow"
		glow.Anchored = true
		glow.CanCollide, glow.CanQuery, glow.CanTouch, glow.CastShadow = false, false, false, false
		glow.Material = Enum.Material.Neon
		glow.Color = WARM
		glow.Transparency = 1
		glow.Parent = self.folder
		self.glows[index] = glow
	end
	self.folder.Parent = parent or workspace
	self:Size(2)
	return self
end

function Board:Destroy()
	self:_clear()
	self.bin:Destroy()
end

function Board:_clear()
	for _, thing in self.things do
		self.kit:Drop(thing)
	end
	table.clear(self.things)
	table.clear(self.boards)
end

-- How big the things of the kit are for a plank of this size (they are made for the smallest).
function Board:Scale(): number
	return self.half / 6
end

function Board:Size(studs: number)
	-- She grows all the time while she eats; the plank follows in steps one can see.
	if math.abs(studs - self.studs) < 0.06 * self.studs then
		return
	end
	local grown = self.studs > 0
	self.studs = studs
	self.half, self.middle = Ranch.plank(studs)
	self:_clear()
	local Kit, s = self.kit, self:Scale()
	local function put(name: string, at: CFrame, scale: number, colour: Color3?): any
		local thing =
			Kit:Put(name, at, { parent = self.folder, scale = scale, colour = colour, shadow = true })
		table.insert(self.things, thing)
		return thing
	end
	for index = 1, BOARDS do
		local ending = index == 1 or index == BOARDS
		self.boards[index] = put(
			if ending then "toon/plank_end" else "toon/plank",
			self.base,
			s,
			if not ending and index % 2 == 1 then RED else nil
		)
		self.glows[index].Size = Vector3.new(2 * self.half / BOARDS * 1.04, 0.16 * s, 4.15 * s)
	end
	put("toon/block", self.base, math.max(0.2, (self.middle + 0.3 - 0.5 * s) / 1.0))
	self.rampScale = math.clamp(s, 1, 2.2)
	put(
		"toon/ramp",
		CFrame.new(self:Lip() - Vector3.yAxis * 2.6 * self.rampScale) * self.base.Rotation,
		self.rampScale
	)
	if grown then
		self:Jolt(0.5)
	end
	self.dirty = true
	self:Step(0)
end

-- ─── Its line ────────────────────────────────────────────────────────────────────────

-- Height of the upper side at x (-half to half), in studs over the grass, and how steep it is there.
function Board:_line(x: number, tilt: number, bend: number): (number, number)
	local half, middle = self.half, self.middle
	local u = x / half
	local arm = middle - 0.3
	local deep = (2 * middle - 0.4) * MOST * bend
	-- The jumpers' half hangs through; the player's half answers a little the other way.
	local curve = if u < 0 then -deep else 0.16 * deep
	return middle + 0.3 - tilt * arm * u + curve * u * u, (-tilt * arm + 2 * curve * u) / half
end

function Board:_on(x: number, tilt: number, bend: number): CFrame
	local y, slope = self:_line(x, tilt, bend)
	return self.base * CFrame.new(x, y, 0) * CFrame.Angles(0, 0, math.atan(slope))
end

function Board:Low(): CFrame
	local y = self:_line(self.half, self.tilt.Position, self.bend.Position)
	return self.base * CFrame.new(self.half, y, 0)
end

function Board:High(): CFrame
	local y = self:_line(-self.half, self.tilt.Position, self.bend.Position)
	return self.base * CFrame.new(-self.half, y, 0)
end

function Board:HighAt(bend: number): Vector3
	local y = self:_line(-self.half, 1, bend)
	return (self.base * CFrame.new(-self.half, y, 0)).Position
end

-- A place on it for something that rides along, -1 to 1.
function Board:At(share: number): CFrame
	return self:_on(share * self.half, self.tilt.Position, self.bend.Position)
end

function Board:Lip(): Vector3
	local s = self.rampScale
	return (self.base * CFrame.new(-self.half - 3.2 * s, 2.6 * s, 0)).Position
end

function Board:Foot(): Vector3
	local s = self.rampScale
	return (self.base * CFrame.new(-self.half - 12.4 * s, 0, 0)).Position
end

-- ─── What happens to it ──────────────────────────────────────────────────────────────

function Board:Hit(bend: number, kick: number)
	self.bend.Goal = bend
	self.bend:Kick(kick * 14)
end

function Board:Jolt(kick: number)
	self.bend:Kick(kick * 4)
end

function Board:Snap()
	self.tilt.Speed, self.tilt.Damping = 4.6, 0.3
	self.tilt:Set(-0.7)
	self.tilt.Goal = -1
	self.tilt:Kick(-14)
	self.bend.Goal = 0
	self.bend:Kick(-9)
end

function Board:Rest()
	self.tilt.Speed, self.tilt.Damping = 1.5, 0.42
	self.tilt.Goal = 1
	self.bend.Goal = 0
	self:Glow(0)
end

function Board:Glow(share: number)
	self.light = math.clamp(share, 0, 1)
end

function Board:Step(dt: number)
	-- All day long it stands there; now and then the wood speaks.
	self.idle -= dt
	if self.idle <= 0 then
		self.idle = 9 + 7 * math.abs(math.noise(self.studs, os.clock() * 0.37))
		if self.bend.Goal == 0 and self.tilt.Goal == 1 then
			self:Jolt(0.16)
		end
	end
	local moving = self.dirty or not self.tilt:Asleep() or not self.bend:Asleep() or self.lit ~= self.light
	if not moving then
		return
	end
	self.dirty = false
	self.tilt:Step(dt)
	self.bend:Step(dt)
	if self.tilt:Asleep() then
		self.tilt:Set(self.tilt.Goal)
	end
	if self.bend:Asleep() then
		self.bend:Set(self.bend.Goal)
	end
	local tilt, bend = self.tilt.Position, math.clamp(self.bend.Position, -0.6, 1.1)
	if tilt > 1.12 then
		tilt = 1.12
	end
	local wide = 2 * self.half / BOARDS
	local s = self:Scale()
	for index = 1, BOARDS do
		local at = self:_on((index - (BOARDS + 1) / 2) * wide, tilt, bend)
		self.boards[index]:PivotTo(at)
		if self.light > 0 or self.lit > 0 then
			self.glows[index].CFrame = at * CFrame.new(0, -0.27 * s, 0)
		end
	end
	if self.lit ~= self.light then
		self.lit += math.clamp(self.light - self.lit, -4 * dt, 6 * dt)
		if math.abs(self.lit - self.light) < 0.01 then
			self.lit = self.light
		end
		local colour = WARM:Lerp(HOT, self.lit)
		for _, glow in self.glows do
			glow.Color = colour
			glow.Transparency = 1 - math.min(1, self.lit * 1.5)
		end
	end
end

return Board
