--!native
--[[
	Flyer: the player in the air. A doll that is posed by code, with a scarf that streams and small friends on the back.

		local flyer = Flyer.new({ character, critters, parent, reduced, kg = fn(line)? })
		flyer:Place(cframe)            feet; looks along -Z. Every frame by whoever holds it
		flyer:Pose(name, share?)       stand run hop ready brace fly dive tuck fall carry open land cheer; blends by itself
		flyer:Crew({ line })           as small as kittens, scarves on, on the back
		flyer:Hold(egg?)               in the arms: anything with :Place(cframe)
		flyer:Seen(boolean)            the whole flyer is there, or not
		flyer.Middle() .Back() .Arms() -> CFrame
		flyer.Rim .Lamp                the white outline (a Highlight) and the soft light on the back

	For the flight itself:
		flyer:Pass(dt)                 so much time went by; the next Place uses it up
		flyer:Wind(direction, vx, vy, right, up)   where the air streams to, and how fast the body moves in the window:
		                               the body leans and turns into it, legs and scarf come after
		flyer:Kick(roll)               a throw out of balance: springs back (a hit)
		flyer.Friends[slot]            { critter, line, lent }: a trick borrows her with lent = true
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Packages = ReplicatedStorage.Packages

local Bin = require(Packages.Bin)
local Doll = require(script.Parent.Doll)

local Flyer = {}
Flyer.__index = Flyer

local KITTEN = 1.55 -- studs: what a friend on the back measures, whatever she weighs
-- On the shoulders and the lower back: the head of the flyer stays free, or nobody sees that it is a child.
local SEATS = {
	CFrame.new(0.78, 0.35, 0.72) * CFrame.Angles(0, 0, math.rad(-16)),
	CFrame.new(-0.78, 0.35, 0.72) * CFrame.Angles(0, 0, math.rad(16)),
	CFrame.new(0, -0.75, 0.75),
}
local LYING = CFrame.Angles(math.rad(82), 0, 0) -- a pet on a back: belly down, nose where the head goes
local CLOTH = 8 -- pieces of the scarf
local LINK = 0.82 -- studs of each
local RED, CREAM = Color3.fromRGB(255, 92, 88), Color3.fromRGB(255, 250, 236)
local AWAY = CFrame.new(0, -5000, 0)

local sin, cos, exp, clamp, min = math.sin, math.cos, math.exp, math.clamp, math.min

-- Degrees. x: a limb forward (+) or back, the head up; z: right (+) or left. `tilt` turns the whole body.
local function v(x: number, y: number?, z: number?): Vector3
	return Vector3.new(x, y or 0, z or 0)
end

local function both(name: string, x: number, z: number?, out: any)
	out["left" .. name], out["right" .. name] = v(x, 0, -(z or 0)), v(x, 0, z or 0)
end

local function pose(row: any): any
	local out =
		{ tilt = row.tilt or 0, waist = v(row.waist or 0), neck = v(row.neck or 0), wave = row.wave or 0 }
	both("shoulder", row.arm[1], row.arm[2], out)
	both("elbow", row.elbow or 6, 0, out)
	both("hip", row.leg[1], row.leg[2] or 2, out)
	both("knee", -(row.knee or 0), 0, out)
	both("ankle", row.foot or 0, 0, out)
	for name, turn in row.more or {} do
		out[name] = turn
	end
	return out
end

local POSES = {
	stand = pose({ arm = { 0, 7 }, leg = { 0, 3 } }),
	ready = pose({
		arm = { 20, 34 },
		elbow = 62,
		leg = { 26, 8 },
		knee = 46,
		waist = -12,
		neck = 24,
		foot = 18,
	}),
	hop = pose({ arm = { 150, 34 }, elbow = 14, leg = { 34, 6 }, knee = 78, neck = 12 }),
	brace = pose({
		arm = { 46, 58 },
		elbow = 40,
		leg = { 74, 12 },
		knee = 104,
		waist = -30,
		neck = 48,
		foot = 28,
	}),
	run = pose({ arm = { 0, 10 }, elbow = 84, leg = { 0, 2 }, waist = -8, neck = 6 }),
	-- Up: a child that plays aeroplane: arms out like wings, legs apart, back hollow, feet stretched, eyes on the way.
	fly = pose({
		arm = { -14, 76 },
		elbow = 10,
		leg = { -8, 15 },
		knee = 14,
		waist = 9,
		neck = 30,
		foot = -42,
		wave = 1,
	}),
	-- Down: on the belly, everything spread.
	fall = pose({
		arm = { 24, 112 },
		elbow = 34,
		leg = { -16, 24 },
		knee = 44,
		waist = 14,
		neck = 38,
		foot = -30,
		wave = 1,
	}),
	tuck = pose({ arm = { 66, 10 }, elbow = 82, leg = { 118, 8 }, knee = 128, waist = -38, neck = -24 }),
	-- On top of an egg, arms and legs around it.
	carry = pose({
		arm = { 78, 38 },
		elbow = 40,
		leg = { 52, 40 },
		knee = 74,
		waist = -14,
		neck = 44,
		wave = 0.6,
	}),
	open = pose({
		arm = { 158, 22 },
		elbow = 10,
		leg = { 18, 8 },
		knee = 32,
		neck = 16,
		foot = -24,
		wave = 0.8,
	}),
	land = pose({
		arm = { 30, 70 },
		elbow = 24,
		leg = { 82, 14 },
		knee = 112,
		waist = -24,
		neck = 32,
		foot = 30,
	}),
	cheer = pose({
		arm = { 164, 28 },
		elbow = 12,
		leg = { 4, 14 },
		knee = 8,
		waist = 10,
		neck = 18,
		wave = 1.4,
	}),
	-- An egg floats down from above: both arms up to it, then held tight.
	reach = pose({
		arm = { 128, 26 },
		elbow = 22,
		leg = { 14, 10 },
		knee = 34,
		waist = 4,
		neck = 34,
		foot = -30,
		wave = 0.5,
	}),
	hug = pose({
		arm = { 74, -6 },
		elbow = 66,
		leg = { 34, 8 },
		knee = 62,
		waist = -8,
		neck = -14,
		foot = -20,
		wave = 0.4,
	}),
	-- Six ways through a floor (Smash).
	fist = pose({
		arm = { -10, 14 },
		elbow = 30,
		leg = { -10, 4 },
		knee = 10,
		neck = 26,
		foot = -50,
		more = { rightshoulder = v(176, 0, 4), rightelbow = v(4), lefthip = v(20, 0, -4), leftknee = v(-70) },
	}),
	arrow = pose({ arm = { 174, 4 }, elbow = 4, leg = { -4, 1 }, knee = 2, neck = 8, foot = -60 }),
	stuck = pose({
		arm = { 60, 96 },
		elbow = 58,
		leg = { 10, 30 },
		knee = 40,
		waist = 16,
		neck = 30,
		wave = 5,
	}),
	knock = pose({
		arm = { 6, 10 },
		elbow = 20,
		leg = { 4, 3 },
		knee = 8,
		neck = 10,
		more = { rightshoulder = v(120, 0, 8), rightelbow = v(76) },
	}),
	wave = pose({
		arm = { 4, 12 },
		elbow = 12,
		leg = { 6, 6 },
		knee = 14,
		neck = 14,
		wave = 1,
		more = { rightshoulder = v(166, 0, 40), rightelbow = v(24) },
	}),
	hide = pose({
		arm = { 132, -14 },
		elbow = 118,
		leg = { 84, 6 },
		knee = 110,
		waist = -30,
		neck = -18,
		foot = 20,
	}),
	-- Turned to the view, floating, arms open.
	float = pose({
		arm = { 34, 74 },
		elbow = 26,
		leg = { 12, 9 },
		knee = 30,
		waist = 6,
		neck = 6,
		foot = -30,
		wave = 0.7,
	}),
}
Flyer.POSES = POSES

local BENDS = {
	"waist",
	"neck",
	"leftshoulder",
	"rightshoulder",
	"leftelbow",
	"rightelbow",
	"lefthip",
	"righthip",
	"leftknee",
	"rightknee",
	"leftankle",
	"rightankle",
}

function Flyer.new(options: any)
	local bin = Bin.new()
	local folder = bin:Add(Instance.new("Folder"))
	folder.Name = "Flyer"
	folder.Parent = options.parent or Workspace
	local doll = Doll.new(options.character, folder)
	local self = setmetatable({
		Friends = {} :: { any },
		Folder = folder,
		Doll = doll,
		Up = doll.Height / 5, -- how big this body is beside the usual one
		_bin = bin,
		_critters = options.critters,
		_kg = options.kg,
		_calm = options.reduced and 0.35 or 1,
		_angles = {},
		_pose = POSES.stand,
		_tilt = 0,
		_place = CFrame.new(),
		_time = 0,
		_dt = 0,
		_wind = nil,
		_lean = { 0, 0, 0, 0 }, -- roll, its speed, nod, its speed
		_legs = { 0, 0 },
		_kick = 0,
		_kickSpeed = 0,
		_blend = 12,
		_seen = true,
		_parts = table.clone(doll.Parts),
		_cframes = table.clone(doll.CFrames),
		_cloth = {},
		_lag = {},
		Middle = nil :: any,
		Back = nil :: any,
		Arms = nil :: any,
	}, Flyer)
	for _, name in BENDS do
		self._angles[name] = POSES.stand[name]
	end
	for index = 1, CLOTH + 1 do
		local part = Instance.new("Part")
		part.Name = "Scarf"
		part.Material = Enum.Material.SmoothPlastic
		part.Color = if index % 3 == 0 then CREAM else RED
		local wide = 0.42 + 0.07 * index
		part.Size = if index == CLOTH + 1
			then Vector3.new(1.1, 0.42, 1.1) * self.Up
			else Vector3.new(wide, 0.13, LINK * 1.12) * self.Up
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
		part.CastShadow = false
		part.Parent = folder
		self._cloth[index] = part
		self._lag[index] = { 0, 0 }
		table.insert(self._parts, part)
		table.insert(self._cframes, AWAY)
	end
	-- A white rim, like every sticker of this game: in front of any sky the flyer is the first thing one sees.
	local rim = Instance.new("Highlight")
	rim.Name = "Rim"
	rim.FillTransparency = 1
	rim.OutlineColor = Color3.new(1, 1, 1)
	rim.OutlineTransparency = 0.1
	rim.DepthMode = Enum.HighlightDepthMode.Occluded
	rim.Adornee = doll.Model
	rim.Parent = folder
	self.Rim = rim
	-- Its own soft light, from where the camera is: a back is never a dark block.
	local glow = Instance.new("Part")
	glow.Name = "Glow"
	glow.Size, glow.Transparency = Vector3.one * 0.05, 1
	glow.Anchored, glow.CanCollide, glow.CanTouch, glow.CanQuery = true, false, false, false
	glow.CastShadow = false
	local lamp = Instance.new("PointLight")
	lamp.Color, lamp.Range, lamp.Brightness = Color3.fromRGB(255, 246, 228), 13 * self.Up, 1.1
	lamp.Shadows = false
	lamp.Parent = glow
	glow.Parent = folder
	self.Lamp = lamp
	table.insert(self._parts, glow)
	table.insert(self._cframes, AWAY)
	local count = #doll.Parts
	local waist = doll.Index.waist or 1
	local size = self.Up
	function self.Middle(): CFrame
		return self._cframes[waist]
	end
	function self.Back(): CFrame
		return self._cframes[waist] * CFrame.new(0, 0, 0.6 * size)
	end
	function self.Arms(): CFrame
		return self._cframes[waist] * CFrame.new(0, 0, -1.5 * size)
	end
	self._first = count -- the cloth comes after the body
	if self._critters and self._critters.Watch then -- every pet around looks up at who flies
		self._critters.Watch(self, function()
			return self._place
		end)
	end
	return self
end

-- ─── What others say ─────────────────────────────────────────────────────────────────

function Flyer:Pose(name: string, share: number?)
	self._pose = POSES[name] or POSES.stand
	self._running = name == "run"
	self._share = share or 1
	self._blend = if name == "fly" or name == "fall" or name == "carry" then 9 else 16
end

function Flyer:Pass(dt: number)
	self._dt += dt
end

function Flyer:Wind(direction: Vector3?, vx: number?, vy: number?, right: Vector3?, up: Vector3?)
	self._wind = direction
	self._vx, self._vy = vx or 0, vy or 0
	self._right, self._over = right or Vector3.xAxis, up or Vector3.yAxis
end

function Flyer:Kick(roll: number)
	self._kickSpeed += roll
end

function Flyer:Crew(lines: { string })
	for _, friend in self.Friends do
		friend.critter:Destroy()
	end
	self.Friends = {}
	if not self._critters then
		return
	end
	for slot, line in lines do
		local critter = self._critters.New({
			line = line,
			kg = self._kg and self._kg(line), -- her form; without a weight a baby
			size = KITTEN * self.Up,
			still = true,
			quiet = true,
			own = true,
			detail = "light",
			outfit = { scarf = true },
			parent = self.Folder,
		})
		critter:Do("fly")
		self.Friends[slot] = { critter = critter, line = line, lent = false, slot = slot }
	end
	self:_friends()
end

function Flyer:Kitten(): number
	return KITTEN * self.Up
end

function Flyer:Hold(egg: any)
	self._egg = egg
end

-- Where a friend sits now.
function Flyer:Seat(slot: number): CFrame
	local seat = SEATS[(slot - 1) % #SEATS + 1]
	return self.Middle() * (seat.Rotation + seat.Position * self.Up) * LYING
end

function Flyer:Seen(on: boolean)
	if self._seen ~= on then
		self._seen = on
		self.Folder.Parent = if on then Workspace else nil
	end
end

-- ─── Every frame ────────────────────────────────────────────────────────────────────

function Flyer:_friends()
	for slot, friend in self.Friends do
		if not friend.lent then
			friend.critter:Place(self:Seat(slot))
		end
	end
end

local function spring(
	x: number,
	speed: number,
	goal: number,
	quick: number,
	damp: number,
	dt: number
): (number, number)
	speed += ((goal - x) * quick * quick - 2 * damp * quick * speed) * dt
	return x + speed * dt, speed
end

function Flyer:_scarf(dt: number)
	local size = self.Up
	local neck = self._cframes[self.Doll.Index.neck or 1]
	local place = self._place
	local from = neck * CFrame.new(0, -0.66 * size, 0.1 * size)
	local wind, right, over = self._wind, self._right, self._over
	local calm = self._calm
	local speed = 1
	if not wind then -- standing or running: it hangs down the back
		wind, right, over =
			(place.LookVector * -0.45 - Vector3.yAxis).Unit, place.RightVector, -place.LookVector
		speed = 0.35
	end
	local at = from.Position
	local cframes, first = self._cframes, self._first
	cframes[first + CLOTH + 1] = from
	at += (from.ZVector * 0.5) * size
	local vx, vy = self._vx or 0, self._vy or 0
	local time = self._time
	local aside = if self._wind then -0.42 else 0 -- past the legs, not over them
	local quick = 1 - exp(-dt * 22)
	for index = 1, CLOTH do
		-- Each piece does a moment later what the one before it did.
		local lag = self._lag[index]
		lag[1] += (vx - lag[1]) * quick
		lag[2] += (vy - lag[2]) * quick
		vx, vy = lag[1], lag[2]
		local loose = (0.08 + 0.035 * index) * speed * calm
		local wx = sin(time * 13 - index * 0.95) * loose - vx * 0.02
		local wy = cos(time * 10 - index * 0.8) * loose * 1.1 - vy * 0.02 + 0.1 * speed
		local way = (wind + right * (wx + aside) + over * wy).Unit
		local next = at + way * LINK * size
		local side = right - way * way:Dot(right)
		side = side.Unit
		local twist = sin(time * 7 - index * 0.7) * 0.5 * speed * calm
		cframes[first + index] = CFrame.fromMatrix((at + next) / 2, side, way:Cross(side) * -1, -way)
			* CFrame.Angles(0, 0, twist)
		at = next
	end
end

function Flyer:Place(cframe: CFrame)
	local dt = min(self._dt, 0.1)
	self._dt = 0
	self._time += dt
	local time, calm = self._time, self._calm
	local goal, angles = self._pose, self._angles
	local k = 1 - exp(-dt * self._blend)

	-- Leaning into a movement, a little too far, and back.
	local lean, legs = self._lean, self._legs
	local vx, vy = if self._wind then self._vx else 0, if self._wind then self._vy else 0
	local steps = if dt > 0.02 then 2 else 1
	for _ = 1, steps do
		local h = dt / steps
		lean[1], lean[2] = spring(lean[1], lean[2], clamp(vx * 1.05, -52, 52), 15, 0.42, h)
		lean[3], lean[4] = spring(lean[3], lean[4], clamp(vy * 0.8, -34, 34), 14, 0.5, h)
		self._kick, self._kickSpeed = spring(self._kick, self._kickSpeed, 0, 11, 0.16, h)
	end
	local late = 1 - exp(-dt * 8)
	legs[1] += (lean[1] - legs[1]) * late
	legs[2] += (lean[3] - legs[2]) * late

	local wave = goal.wave * calm
	local flutter = sin(time * 11) * 5 * wave
	local roll, drag = lean[1], lean[1] - legs[1]
	for index = 1, #BENDS do
		local name = BENDS[index]
		local want = goal[name] or Vector3.zero
		if wave > 0 then
			if name == "lefthip" then
				want += v(flutter * 1.8 + legs[2] * 0.5, 0, drag * 0.5)
			elseif name == "righthip" then
				want += v(-flutter * 1.8 + legs[2] * 0.5, 0, drag * 0.5)
			elseif name == "leftshoulder" then -- the outer arm opens, the inner one folds in
				want += v(
					-flutter * 0.7,
					0,
					-clamp(roll, 0, 52) * 0.8 + clamp(-roll, 0, 52) * 0.25 - flutter * 0.6
				)
			elseif name == "rightshoulder" then
				want += v(
					flutter * 0.7,
					0,
					clamp(-roll, 0, 52) * 0.8 - clamp(roll, 0, 52) * 0.25 - flutter * 0.6
				)
			elseif name == "neck" then
				want += v(lean[3] * 0.4, -roll * 0.5, 0)
			elseif name == "waist" then
				want += v(lean[3] * 0.25, 0, -drag * 0.3)
			end
		end
		if self._running then
			local step = sin(time * 17)
			if name == "lefthip" then
				want += v(step * 52)
			elseif name == "righthip" then
				want += v(-step * 52)
			elseif name == "leftknee" then
				want += v(-34 + 34 * cos(time * 17))
			elseif name == "rightknee" then
				want += v(-34 - 34 * cos(time * 17))
			elseif name == "leftshoulder" then
				want += v(-step * 46)
			elseif name == "rightshoulder" then
				want += v(step * 46)
			end
		end
		local now = angles[name]
		angles[name] = now + (want - now) * k
	end

	self._place = cframe
	local doll = self.Doll
	local kick = self._kick
	local turn = CFrame.Angles(math.rad(lean[3] * 0.5), math.rad(-roll * 0.45), math.rad(-roll * 0.75 + kick))
	doll:Solve(cframe * CFrame.new(0, doll.Foot, 0) * turn, angles)
	table.move(doll.CFrames, 1, #doll.CFrames, 1, self._cframes)
	self:_scarf(dt)
	self._cframes[self._first + CLOTH + 2] = self.Middle() * CFrame.new(0, -2.4 * self.Up, 6.5 * self.Up)
	if self._seen then
		Workspace:BulkMoveTo(self._parts, self._cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
	self:_friends()
	if self._egg then
		local ok, why = pcall(self._egg.Place, self._egg, self.Arms())
		if not ok then -- somebody else's thing: without it the flight goes on
			self._egg = nil
			warn("[Flight] the egg in the arms failed: " .. tostring(why))
		end
	end
end

function Flyer:Destroy()
	if self._critters and self._critters.Watch then
		self._critters.Watch(self, nil)
	end
	self:Crew({})
	self._egg = nil
	self.Doll:Destroy()
	self._bin:Destroy()
end

return Flyer
