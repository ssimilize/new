--[[
	Frog: the glass jar he sits on, from inside. A kitten goes in at the mouse door, a gumdrop throws her up onto the keys, and what she
	plays there he hums for everybody until somebody plays something else (global.Jelly.tune).

		local frog = Frog.new(ctx)
		frog:Step(at, beat, was)               every frame near the lagoon
		frog:Landed()                          I have come down on something
		frog:Under(x, z, top) -> y, recipe | nil       what lies there inside; nil: I am not in there
		frog:Aim(recipe, x, z) -> { x, y, z, high } | nil         where the gumdrop throws me
		frog:In() -> boolean                   frog:Clear()

	Inside is no other place: the same spot of the land with a floor and walls of its own (Mount:World).
]]

local Shared = game:GetService("ReplicatedStorage").Systems.Jelly
local Piano = require(Shared.Piano)
local Place = require(Shared.Place)

local Frog = {}
Frog.__index = Frog

local V, CF = Vector3.new, CFrame.new
local JAR = 44 -- studs from the middle to the glass, inside
local DOOR = { angle = math.rad(50), wide = 3, shut = 64, out = 67, rim = 58 } -- seen from the front
local KEYS = { y = 22.8, z = 17, half = 4 } -- the top of the keys, over the plate; the row of recipes says the same (land, Rows/jelly)
local GUM = { z = 30, r = 6, high = 3.2, scale = 0.32 }
local FLOOR = 0.3
local HEAR, SEE = 190, 260
local COLOURS = {
	Color3.fromRGB(255, 92, 122),
	Color3.fromRGB(255, 160, 72),
	Color3.fromRGB(255, 222, 84),
	Color3.fromRGB(140, 236, 110),
	Color3.fromRGB(84, 226, 224),
	Color3.fromRGB(120, 150, 255),
	Color3.fromRGB(214, 120, 255),
}

function Frog.new(ctx: any): any
	return setmetatable({ ctx = ctx, run = Piano.new(), stood = nil, inside = false }, Frog)
end

-- Where the land has put his plate, his front +z.
function Frog:_frame(): CFrame?
	if self.frame == nil then
		self.frame = false
		local Land = self.ctx:Get("Land")
		for _, row in Land:Rows("jelly") do
			if
				row.recipe == "jelly/plate" and (row.x - Place.FROG.x) ^ 2 + (row.z - Place.FROG.z) ^ 2 < 400
			then
				self.frame = Land:Place(row, 1)
			end
		end
	end
	return self.frame or nil
end

function Frog:In(): boolean
	return self.inside
end

-- u: into the door, v: across it.
local function door(x: number, z: number): (number, number)
	local s, c = math.sin(DOOR.angle), math.cos(DOOR.angle)
	return x * s + z * c, x * c - z * s
end

local function within(x: number, z: number): (number?, string?)
	if math.abs(z - KEYS.z) <= KEYS.half and Piano.key(x) then
		return KEYS.y, "jelly/keys"
	end
	local r2 = (x * x + (z - GUM.z) ^ 2) / (GUM.r * GUM.r)
	if r2 < 1 then
		return FLOOR + GUM.high * math.sqrt(1 - r2 * 0.8), "jelly/gum"
	end
	return nil, nil
end

function Frog:Under(x: number, z: number, top: number): (number?, string?)
	if not self.inside then
		return nil, nil
	end
	local frame = self:_frame() :: CFrame
	local at = frame:PointToObjectSpace(V(x, frame.Y, z))
	local y, recipe = within(at.X, at.Z)
	if y and frame.Y + y <= top then
		return frame.Y + y, recipe
	end
	return frame.Y + FLOOR, "jelly/plate"
end

function Frog:Aim(recipe: string, x: number, z: number): any
	if not self.inside or recipe ~= "jelly/gum" then
		return nil
	end
	local frame = self:_frame() :: CFrame
	-- Further left, further left: the whole keyboard is as wide as this one drop.
	local at = frame:PointToObjectSpace(V(x, frame.Y, z))
	local key = math.clamp(math.floor(4.5 + at.X / GUM.r * 3.4), 1, Piano.KEYS)
	local to = frame * V(Piano.x(key), KEYS.y, KEYS.z)
	return { x = to.X, y = to.Y, z = to.Z, high = KEYS.y + 5 }
end

function Frog:_world(): any
	local frame = self:_frame() :: CFrame
	local base = frame.Y
	return {
		ground = function(): number
			return base + FLOOR
		end,
		floor = function(x: number, z: number, top: number): (number?, any)
			local at = frame:PointToObjectSpace(V(x, base, z))
			local y, recipe = within(at.X, at.Z)
			if y and base + y <= top then
				return base + y, { id = "jelly_frog", recipe = recipe }
			end
			return nil, nil
		end,
		push = function(x: number, z: number, r: number, low: number): (number, number, any, number)
			local at = frame:PointToObjectSpace(V(x, base, z))
			local nx, nz = at.X, at.Z
			local u, v = door(nx, nz)
			if u > JAR - 6 and math.abs(v) < DOOR.wide then
				return x, z, nil, 0 -- in the doorway
			end
			local far = math.sqrt(nx * nx + nz * nz)
			local most = JAR - r
			if far > most then
				nx, nz = nx / far * most, nz / far * most
			end
			if low - base > KEYS.y - 4 and nz < KEYS.z - KEYS.half + r then
				nz = KEYS.z - KEYS.half + r -- the black wood behind the keys
			end
			local moved = math.sqrt((nx - at.X) ^ 2 + (nz - at.Z) ^ 2)
			if moved < 1e-3 then
				return x, z, nil, 0
			end
			local to = frame * V(nx, 0, nz)
			return to.X, to.Z, { id = "jelly_jar", recipe = "jelly/mould" }, moved
		end,
		roof = function(): (number, any)
			return math.huge, nil
		end,
	}
end

function Frog:_go(inside: boolean)
	if self.inside ~= inside then
		self.inside, self.stood = inside, nil
		self.run = Piano.new()
		self.ctx:Get("Mount"):World(if inside then self:_world() else nil)
	end
end

-- The keys are colours as soon as somebody looks at them, and go down when they sound.
function Frog:_build(frame: CFrame)
	local Kit = self.ctx.World.Kit
	self.parts, self.down = {}, table.create(Piano.KEYS, -10)
	for key = 1, Piano.KEYS do
		local part = Instance.new("Part")
		part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch =
			"FrogKey", true, false, false, false
		part.CastShadow, part.Material, part.Color = false, Enum.Material.SmoothPlastic, COLOURS[key]
		part.Size = V(3.3, 0.5, 8.1)
		part.Parent = workspace
		self.parts[key] = part
	end
	local s, c = math.sin(DOOR.angle), math.cos(DOOR.angle)
	self.things = {
		Kit:Put(
			"jelly/mouse_door",
			frame * CF(s * DOOR.rim, 0, c * DOOR.rim) * CFrame.Angles(0, DOOR.angle, 0)
		),
		Kit:Put(
			"jelly/gum",
			frame * CF(0, FLOOR + GUM.high - 19 * GUM.scale, GUM.z),
			{ scale = GUM.scale, shadow = false }
		),
	}
end

function Frog:_sound(key: number, beat: number, mine: boolean)
	local frame, Stage = self:_frame() :: CFrame, self.ctx.Stage
	self.down[key] = beat
	if mine then
		Stage.Sound:Note(key)
		Stage.Buzz("light")
	else
		local far = (self.at - frame.Position).Magnitude
		Stage.Sound:Note(key, { volume = 0.55 * math.max(0, 1 - far / HEAR) })
		Stage.Fx:Burst("bubbles", frame * V((key - 4) * 3, 118, 34), { size = 3, colour = COLOURS[key] })
	end
	Stage.Fx:Burst(
		"ring",
		frame * V(Piano.x(key), KEYS.y + 0.6, KEYS.z),
		{ size = 1.6, colour = COLOURS[key] }
	)
end

function Frog:_mine(at: Vector3, beat: number)
	-- On which key do I stand? Walking onto the next one plays it too.
	local top = KEYS.y
	local key = if math.abs(at.Y - top) < 0.5 and math.abs(at.Z - KEYS.z) <= KEYS.half
		then Piano.key(at.X)
		else nil
	if key and key ~= self.stood then
		Piano.press(self.run, key, beat)
		self:_sound(key, beat, true)
	end
	self.stood = key
	local tune = Piano.done(self.run, beat)
	if tune then
		self.ctx.Net:Request("Tune", { notes = tune })
	end
end

function Frog:Landed()
	self.stood = nil -- the same key once more
end

function Frog:Step(at: Vector3, beat: number, was: number)
	local frame = self:_frame()
	if not frame then
		return
	end
	self.at = at
	local mine = frame:PointToObjectSpace(at)
	local far = math.sqrt(mine.X ^ 2 + mine.Z ^ 2)
	if far > SEE then
		self:Clear()
		return
	end
	if not self.parts then
		self:_build(frame)
	end
	local Mount = self.ctx:Get("Mount")
	local u, v = door(mine.X, mine.Z)
	if self.inside then
		if u > DOOR.out or far > DOOR.out + 6 or Mount:Size() > 0 or Mount:Busy() then
			self:_go(false)
		else
			self:_mine(mine, beat)
		end
	elseif
		Mount:Size() == 0
		and not Mount:Busy()
		and u < DOOR.shut
		and u > JAR
		and math.abs(v) < DOOR.wide
		and mine.Y < 8
	then
		self:_go(true)
	end
	if #self.run.notes == 0 and far < HEAR then
		local tune = self.ctx.Store:Get("global.Jelly.tune") or Piano.FIRST
		for _, key in Piano.due(tune, was, beat) do
			self:_sound(key, beat, false)
		end
	end
	for key, part in self.parts do
		local since = beat - self.down[key]
		local low = if since < 1 then 0.35 * (1 - since) else 0
		part.CFrame = frame * CF(Piano.x(key), KEYS.y - 0.2 - low, KEYS.z)
		part.Material = if since < 0.5 then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
end

function Frog:Clear()
	self:_go(false)
	if self.parts then
		for _, part in self.parts do
			part:Destroy()
		end
		for _, thing in self.things do
			self.ctx.World.Kit:Drop(thing)
		end
		self.parts, self.things = nil, nil
	end
end

return Frog
