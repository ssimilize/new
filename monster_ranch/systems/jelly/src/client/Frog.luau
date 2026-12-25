--[[
	Frog: the piano in the jar he sits on (Jar). A gumdrop throws a kitten up onto the keys, and what she plays there he hums for
	everybody until somebody plays something else (global.Jelly.tune).

		local frog = Frog.new(ctx)
		frog:Step(at, beat, was)               every frame near the lagoon
		frog:Landed()                          I have come down on something
		frog:Under(x, z, top) -> y, recipe | nil       what lies there inside; nil: I am not in there
		frog:Aim(recipe, x, z) -> { x, y, z, high } | nil         where the gumdrop throws me
		frog:In() -> boolean                   frog:Clear()
]]

local Shared = game:GetService("ReplicatedStorage").Systems.Jelly
local Jar = require(script.Parent.Jar)
local Piano = require(Shared.Piano)
local Place = require(Shared.Place)

local Frog = {}
Frog.__index = Frog

local V, CF = Vector3.new, CFrame.new
local KEYS = { y = 22.8, z = 17, half = 4 } -- the top of the keys, over the plate; the row of recipes says the same (land, Rows/jelly)
local GUM = { z = 30, r = 6, high = 3.2, scale = 0.32 }
local HEAR = 190
local COLOURS = {
	Color3.fromRGB(255, 92, 122),
	Color3.fromRGB(255, 160, 72),
	Color3.fromRGB(255, 222, 84),
	Color3.fromRGB(140, 236, 110),
	Color3.fromRGB(84, 226, 224),
	Color3.fromRGB(120, 150, 255),
	Color3.fromRGB(214, 120, 255),
}

local function within(x: number, z: number): (number?, string?)
	if math.abs(z - KEYS.z) <= KEYS.half and Piano.key(x) then
		return KEYS.y, "jelly/keys"
	end
	local r2 = (x * x + (z - GUM.z) ^ 2) / (GUM.r * GUM.r)
	if r2 < 1 then
		return Jar.FLOOR + GUM.high * math.sqrt(1 - r2 * 0.8), "jelly/gum"
	end
	return nil, nil
end

-- The black wood behind the keys.
local function wall(x: number, z: number, r: number, low: number): (number, number)
	return x, if low > KEYS.y - 4 then math.max(z, KEYS.z - KEYS.half + r) else z
end

function Frog.new(ctx: any): any
	local self = setmetatable({ ctx = ctx, run = Piano.new(), stood = nil }, Frog)
	self.jar = Jar.new(ctx, Place.FROG, {
		id = "jelly_frog",
		within = within,
		wall = wall,
		went = function()
			self.stood, self.run = nil, Piano.new()
		end,
	})
	return self
end

function Frog:_frame(): CFrame?
	return self.jar:Frame()
end

function Frog:In(): boolean
	return self.jar.inside
end

function Frog:Under(x: number, z: number, top: number): (number?, string?)
	return self.jar:Under(x, z, top)
end

function Frog:Aim(recipe: string, x: number, z: number): any
	if not self:In() or recipe ~= "jelly/gum" then
		return nil
	end
	local frame = self:_frame() :: CFrame
	-- Further left, further left: the whole keyboard is as wide as this one drop.
	local at = frame:PointToObjectSpace(V(x, frame.Y, z))
	local key = math.clamp(math.floor(4.5 + at.X / GUM.r * 3.4), 1, Piano.KEYS)
	local to = frame * V(Piano.x(key), KEYS.y, KEYS.z)
	return { x = to.X, y = to.Y, z = to.Z, high = KEYS.y + 5 }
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
	self.things = {
		Jar.door(Kit, frame),
		Kit:Put(
			"jelly/gum",
			frame * CF(0, Jar.FLOOR + GUM.high - 19 * GUM.scale, GUM.z),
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
		task.spawn(function() -- the frame of the whole lagoon does not wait for the server
			self.ctx.Net:Request("Tune", { notes = tune })
		end)
	end
end

function Frog:Landed()
	self.stood = nil -- the same key once more
end

function Frog:Step(at: Vector3, beat: number, was: number)
	self.at = at
	local mine, far = self.jar:Step(at)
	if not mine then
		self:Clear()
		return
	end
	local frame = self:_frame() :: CFrame
	if not self.parts then
		self:_build(frame)
	end
	if self:In() then
		self:_mine(mine, beat)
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
	self.jar:Leave()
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
