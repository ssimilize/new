--[[
	Kitten: the small cold kitten, sixteen pieces that are moved, stretched and coloured. The same body at five studs and at 430.

		Kitten.Names() -> { recipe }
		Kitten.new(ctx, parent?) -> kitten
		kitten:Pose({
			foot = cframe,          the ground she sits on, her nose along +z
			studs = how tall,       now = seconds
			warm = 0..1,            grey, rose, gold (Fur)
			shine = 0..1,           her fur gives light: by night and when she is warm
			mood = "cold" | "calm" | "wonder" | "glad" | "proud" | "yawn" | "sleep",
			look = Vector3 | nil,   what she turns her head to
			head = cframe | nil,    the middle of her head is exactly here (somebody stands on it); glued = 0..1: how far
		cloth = cframe | nil, clothStuds       where her blanket is, when it is not on her
			paws = 0..1,            she lifts them and looks at them        blanket = 0..1: it slips off
			reach = Vector3 | nil,  one paw is held out there               pop = share she is squashed by (positive: long)
		})
		kitten.head -> cframe of the middle of her head, kitten.scale -> studs of one unit
		kitten:Colours(warm) -> fur        kitten:Destroy()
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Form = require(ReplicatedStorage.Systems.Warm.Form) :: any
local Fur = require(ReplicatedStorage.Systems.Warm.Fur) :: any

local C, A, V = CFrame.new, CFrame.Angles, Vector3.new
local sin, cos, clamp, max, min, exp = math.sin, math.cos, math.clamp, math.max, math.min, math.exp
local WHITE = Color3.new(1, 1, 1)
local EYES = { "eyes_sad", "eyes_big", "eyes_glad", "eyes_shut", "eyes_smile" }
local FURRY = { "body", "head", "curl", "tail", "ear1", "ear2", "arm1", "arm2", "paw1", "paw2" }

local Kitten = {}
Kitten.__index = Kitten

function Kitten.Names(): { string }
	local names = {}
	for _, name in
		{
			"body",
			"head",
			"curl",
			"tail",
			"ear",
			"ear_in",
			"arm",
			"paw",
			"beans",
			"face",
			"mouth",
			"meow",
			"blanket",
		}
	do
		table.insert(names, "warm/" .. name)
	end
	for _, name in EYES do
		table.insert(names, "warm/" .. name)
	end
	return names
end

local function read(one: any)
	table.clear(one.parts)
	local instance = one.instance
	local back = instance:GetPivot():Inverse()
	local list = instance:GetDescendants()
	table.insert(list, instance)
	for _, part in list do
		if part:IsA("BasePart") then
			table.insert(one.parts, { part = part, size = part.Size, offset = back * part.CFrame })
		end
	end
	one.colour, one.hid = nil, nil
end

function Kitten.new(ctx: any, parent: any?): any
	local self =
		setmetatable({ ctx = ctx, pieces = {}, scale = 0.05, yaw = 0, pitch = 0, tilt = 0, up = 0 }, Kitten)
	local function put(id: string, name: string, tinted: boolean?)
		local instance = ctx.World.Kit:Put("warm/" .. name, CFrame.identity, {
			colour = if tinted then WHITE else nil,
			parent = parent,
			shadow = true,
		})
		local one: any = { instance = instance, parts = {} }
		read(one)
		one.stop = ctx.World.Kit:Watch(instance, function()
			read(one)
		end)
		self.pieces[id] = one
	end
	for _, name in { "body", "head", "curl", "tail" } do
		put(name, name, true)
	end
	for side = 1, 2 do
		put("ear" .. side, "ear", true)
		put("arm" .. side, "arm", true)
		put("paw" .. side, "paw", true)
		put("in" .. side, "ear_in")
		put("beans" .. side, "beans")
	end
	for _, name in { "face", "mouth", "meow", "blanket" } do
		put(name, name)
	end
	for _, name in EYES do
		put(name, name)
	end
	return self
end

function Kitten:_set(id: string, frame: CFrame, stretch: Vector3?)
	local one = self.pieces[id]
	local scale = if stretch then stretch * self.scale else V(self.scale, self.scale, self.scale)
	one.frame = frame
	if one.instance:IsA("Model") then
		one.instance.WorldPivot = frame
	end
	local big = one.big ~= scale
	one.big = scale
	for _, row in one.parts do
		if big or not row.sized then
			row.part.Size = row.size * scale
			row.sized = true
		end
		row.part.CFrame = frame * (row.offset.Rotation + row.offset.Position * scale)
	end
end

function Kitten:_hide(id: string, hid: boolean)
	local one = self.pieces[id]
	if one.hid ~= hid then
		one.hid = hid
		for _, row in one.parts do
			row.part.Transparency = if hid then 1 else 0
			row.part.CastShadow = not hid
		end
	end
end

function Kitten:_colour(colour: Color3)
	for _, id in FURRY do
		local one = self.pieces[id]
		if one.colour ~= colour then
			one.colour = colour
			for _, row in one.parts do
				row.part.Color = colour
			end
		end
	end
end

-- Which eyes and which mouth, and how her ears stand, for each mood.
local MOODS: { [string]: any } = {
	cold = { eyes = "eyes_sad", ears = 0.55, head = 0.12 },
	calm = { eyes = "eyes_glad", ears = 0.1, head = 0 },
	wonder = { eyes = "eyes_big", ears = -0.06, head = 0, open = true },
	glad = { eyes = "eyes_smile", ears = 0, head = -0.06, open = true },
	proud = { eyes = "eyes_glad", ears = -0.05, head = -0.05 },
	yawn = { eyes = "eyes_shut", ears = 0.3, head = -0.2, open = true },
	sleep = { eyes = "eyes_shut", ears = 0.35, head = 0.42 },
}

function Kitten:Pose(how: any)
	local now, mood = how.now, MOODS[how.mood] or MOODS.calm
	local dt = clamp(now - (self.last or now), 0, 0.1)
	local first = self.last == nil
	self.last = now
	local s = how.studs / 100
	self.scale = s
	local function soft(name: string, want: number, pace: number)
		self[name] = if first then want else self[name] + (want - self[name]) * (1 - exp(-pace * dt))
		return self[name]
	end
	-- The larger, the slower she breathes.
	local slow = clamp((how.studs / 6) ^ -0.32, 0.22, 1)
	local breath = 0.018 * sin(now * 2.6 * slow)
	local pop = how.pop or 0
	local tall, wide = 1 + breath + pop, 1 - breath * 0.4 - pop * 0.45
	local foot: CFrame = how.foot
	local shiver = if how.mood == "cold" then how.shiver or 1 else 0
	-- She does not shiver all the time: in fits, and one sees that she tries to stop.
	local fit = max(0, sin(now * 0.9) + 0.35) / 1.35
	local shake = shiver * fit * sin(now * 47)
	foot *= C(0.35 * s * shake, 0, 0)
	local stretch = V(wide, tall, wide)
	self:_set("body", foot, stretch)
	if how.cloth then -- it flies away, and stays as small as it was
		self:_set("blanket", how.cloth, Vector3.one * (how.clothStuds / how.studs))
	else
		self:_set("blanket", foot, V(wide, tall, wide) * (1 + 0.02 * fit * shiver))
	end

	-- Her head: in front of her chest when she is cold, up to whoever comes.
	local N = Form.NECK
	local neck = foot * C(N[1] * s, (N[2] * tall - 2 * shiver) * s, (N[3] + shiver * 1.5) * s)
	local yaw, pitch = 0.14 * sin(now * 0.55 * slow), mood.head + 0.03 * sin(now * 0.8 * slow)
	if how.look and how.mood ~= "sleep" and how.mood ~= "yawn" then
		local to = neck:PointToObjectSpace(how.look)
		if to.Z > 0 or how.mood == "cold" then
			yaw = clamp(math.atan2(to.X, max(to.Z, 0.01)), -0.95, 0.95)
			pitch = clamp(math.atan2(-to.Y, math.sqrt(to.X ^ 2 + to.Z ^ 2)), -0.62, 0.5)
		end
	end
	local paws = soft("lift", how.paws or 0, 7 * slow + 1)
	if paws > 0.02 then
		yaw += (0.34 * sin(now * 1.9 * max(slow, 0.6)) - yaw) * paws
		pitch += (0.42 - pitch) * paws
	end
	yaw, pitch = soft("yaw", yaw, 5 * slow + 0.8), soft("pitch", pitch, 5 * slow + 0.8)
	local tilt = soft(
		"tilt",
		if how.mood == "sleep"
			then 0.16
			elseif how.mood == "wonder" then 0.12 * sin(now * 0.9)
			else 0.05 * sin(now * 0.7 * slow),
		4
	)
	local head = neck * A(0, yaw + 0.02 * shake, 0) * A(pitch, 0, tilt) * C(0, 0, pitch * 6 * s)
	if how.head then
		head = head:Lerp(how.head, how.glued or 1)
	end
	self.head = head
	self:_set("head", head)
	self:_set("curl", head * C(0, 25.5 * s, 5 * s))
	self:_set("face", head)
	local open = mood.open or how.open or false
	if how.mood == "cold" and now % 9 < 0.55 then
		open = true -- a very small mew
	end
	self:_set("mouth", head)
	self:_set("meow", head)
	self:_hide("mouth", open)
	self:_hide("meow", not open)
	local eyes = mood.eyes
	if eyes ~= "eyes_shut" and eyes ~= "eyes_smile" and (now + 0.7 * sin(now * 0.31)) % 4.3 < 0.14 then
		eyes = "eyes_shut"
	end
	if how.eyes then
		eyes = how.eyes
	end
	for _, name in EYES do
		self:_set(name, head)
		self:_hide(name, name ~= eyes)
	end

	-- Ears: they hang to the sides when she is cold; now and then one of them flicks.
	local E = Form.EAR
	local hang = soft("hang", mood.ears, 6 * slow + 1)
	for side = 1, 2 do
		local k = if side == 1 then -1 else 1
		local flick = max(0, sin(now * 0.83 + side * 2.1) - 0.965) * 9 * sin(now * 38)
		-- a hand on her: the ear on that side turns to it and twitches
		local turn = if how.ear and how.ear > 0 and (yaw >= 0) == (k > 0) then sin(how.ear * math.pi) else 0
		flick += turn * 0.5 * sin(now * 30)
		local ear = head
			* C(k * E.x * s, (E.y - 4 * max(hang, 0)) * s, E.z * s)
			* A(
				-0.12 + hang * 0.25,
				k * (0.3 + 0.25 * hang + 0.8 * turn),
				-k * (0.36 + hang * 0.95 + flick * 0.25)
			)
		self:_set("ear" .. side, ear)
		self:_set("in" .. side, ear)
	end

	-- Arms: they stand between her hind paws; or they are held up before her nose, beans to her face.
	local M = Form.ARM
	for side = 1, 2 do
		local k = if side == 1 then -1 else 1
		local shoulder = foot * C(k * M.x * wide * s, M.y * tall * s, M.z * s)
		local wrist = foot * V(k * (7 - 1.4 * shiver) * s, 4.6 * s, 15.5 * s)
		local turnPaw = foot.Rotation
		if paws > 0.01 then
			local wave = 1.6 * sin(now * 2.2 * max(slow, 0.5) + side * 2.4)
			local up = foot * V(k * 10.5 * s, (34 + wave) * tall * s, 30 * s)
			wrist = wrist:Lerp(up, paws)
			-- its underside looks at her
			local face = foot
				* A(-1.9 + 0.25 * sin(now * 2.6 + side), k * 0.25 + 0.3 * sin(now * 1.7 + side) * paws, 0)
			turnPaw = turnPaw:Lerp(face.Rotation, paws)
		end
		if how.reach and side == how.hand then
			local far = how.reach - shoulder.Position
			local want = shoulder.Position + far.Unit * min(far.Magnitude, (M.long + 14) * s)
			wrist = wrist:Lerp(want, how.held or 1)
		end
		local along = shoulder.Position - wrist
		local y = along.Unit
		local x = y:Cross(foot.LookVector * -1)
		x = if x.Magnitude < 1e-3 then foot.RightVector else x.Unit
		local z = x:Cross(y)
		local long = along.Magnitude / (M.long * s)
		self:_set("arm" .. side, CFrame.fromMatrix(shoulder.Position, x, y, z), V(1, long, 1))
		self:_set("paw" .. side, C(wrist) * turnPaw)
		self:_set("beans" .. side, C(wrist) * turnPaw)
		self:_hide("beans" .. side, paws < 0.05 and not (how.reach and side == how.hand))
	end

	-- Her tail: its tip beats time.
	local T = Form.TAIL
	local wag = if how.mood == "cold" then 0.02 else 0.07
	self:_set(
		"tail",
		foot
			* C(T[1] * s, T[2] * s, T[3] * s)
			* A(0, wag * sin(now * 1.7 * slow), 0.02 * cos(now * 1.7 * slow))
	)

	local off = how.blanket == nil or how.blanket <= 0
	self:_hide("blanket", off)
	self:_colour(Fur.colour(how.warm or 0, how.shine or 0))
end

function Kitten:Destroy()
	for _, one in self.pieces do
		one.stop()
		self.scale = 1
		for _, row in one.parts do
			row.part.Size = row.size
			row.part.Transparency = 0
			row.part.Color = WHITE
			row.part.CastShadow = true
		end
		self.ctx.World.Kit:Drop(one.instance)
	end
	table.clear(self.pieces)
end

return Kitten
