--[[
	Hands: her two hands seen from near (packages/Wear/Hands), in the colours of her skin or gloves and her sleeves. For a picture in
	which one looks down at one's own hands: a kitten sits in them, they stroke it, hold out a treat, sew. ctx:Get("Hero"):Hands()

		local hands = Hands.New({ colours = { skin, hand, sleeve, trim? }?, parent = Instance?, now = true? })
		hands:Dress(colours)                       other clothes; until they are made the old ones stay
		hands:Ready() -> boolean                   they are there (made in slices, about a second the first time)
		hands:Pose(side, name, how?)               side: 1 right, -1 left. rest cup stroke scratch tickle offer pinch clap point
		                                           grab open hail. how = { pace, press, wrist = { up, aside } } and
		    how.on = { { CFrame, half size } }     eggs in the world: the fingers close until they lie on them. The more it
		                                           looks like the monster, the more they follow its fur
		hands:Palm(side, place, k?, alpha?)        the middle of the palm is there: +Y up out of the palm, the fingers point to -Z
		hands:Touch(side, place, k?, alpha?)       the pads of two fingers are there: +Y is what they press on, -Z where they point
		hands:Hide(side?)                          not in the picture
		hands:Clap(place, t, k?, loud?) -> 0..1    both, before whoever stands at `place`; 1 = they meet: now it sounds
		hands:Tip(side, finger?) -> Vector3        where that pad is now
		hands:Step(dt)                             every frame, after they have been placed
		hands:Destroy()
		hands:Between(side, palm, touch, share, k?, k2?, alpha?)      on its way from carrying (0: palm, k) to stroking (1: touch, k2)
		Hands.Eggs(critter) -> eggs                its head and its body, for how.on
		Hands.Soon(colours) -> boolean             makes them, a second before somebody needs them; true = they are there

	k: 1 = a palm 1.2 studs wide. alpha: 0 solid .. 1 gone (a pale hand that shows how it is done). Two meshes for each hand; the
	last three pairs of colours are kept, so whoever opens the picture again has them at once.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Wear = require(ReplicatedStorage.Packages.Wear)
local Figure = Wear.Figure
local Model = Wear.Hands
local Fill = require(ReplicatedStorage.Packages.Wear.Fill)
local Slices = require(script.Parent.Slices)

type Any = any

local Hands = {}
Hands.__index = Hands

local AWAY = CFrame.new(0, -4000, 0)
local KEPT = 3
local SKIN = 0xFFD9BE
local ROOT = 1

-- ─── Made once ───────────────────────────────────────────────────────────────────────

local pairs_: { Any } = {} -- the newest first: { key, ready, broken, [side] = { groups, parts } }

local function drop(pair: Any)
	for _, side in { 1, -1 } do
		for _, part in pair[side] and pair[side].parts or {} do
			part:Destroy()
		end
	end
end

local function whole(colours: Any): Any
	local c = colours or {}
	local skin = c.skin or c.hand or SKIN
	return { skin = skin, hand = c.hand or skin, sleeve = c.sleeve or skin, trim = c.trim }
end

local function key_(c: Any): string
	return string.format("%06x %06x %06x %06x", c.skin, c.hand, c.sleeve, c.trim or 0)
end

local function get(c: Any, now: boolean?): Any
	local key = key_(c)
	for i, pair in pairs_ do
		if pair.key == key then
			table.remove(pairs_, i)
			table.insert(pairs_, 1, pair)
			while not pair.ready and not pair.broken do
				task.wait(0)
			end
			return pair
		end
	end
	local pair: Any = { key = key }
	table.insert(pairs_, 1, pair)
	local fine, why = pcall(function()
		local rest = if now then Slices.none else Slices.new()
		local made = Wear.paced(rest, Model.make, c)
		for _, side in { 1, -1 } do
			local parts, groups = {}, made[side].groups
			pair[side] = { groups = groups, parts = parts }
			for i, group in groups do
				parts[i] = Fill.part(group, rest)
				-- The numbers of the mesh are not needed any more.
				for _, name in
					{
						"vertices",
						"normals",
						"colours",
						"uvs",
						"face",
						"faceNormal",
						"faceColour",
						"faceUv",
						"ids",
						"shares",
					}
				do
					group[name] = nil
				end
			end
		end
	end)
	if not fine then
		pair.broken = why
		table.remove(pairs_, table.find(pairs_, pair) or 1)
		drop(pair)
		warn("Hero: her hands could not be made: " .. tostring(why))
		return pair
	end
	pair.ready = true
	while #pairs_ > KEPT and pairs_[#pairs_].ready do
		drop(table.remove(pairs_))
	end
	return pair
end

-- ─── In the picture ──────────────────────────────────────────────────────────────────

function Hands.New(options: Any?): Any
	local o: Any = options or {}
	local model = Instance.new("Model")
	model.Name = "Hands"
	model.Parent = o.parent or Workspace
	local self = setmetatable({ Model = model, sides = {}, _now = o.now, _serial = 0 }, Hands) :: any
	for _, side in { 1, -1 } do
		self.sides[side] = {
			state = Model.new(side),
			name = "rest",
			how = nil,
			place = nil, -- of its palm
			k = 1,
			alpha = 0,
			parts = {},
			shown = false,
		}
	end
	self:Dress(o.colours)
	return self
end

function Hands:_wear(pair: Any)
	for side, hand in self.sides do
		for _, one in hand.parts do
			one.part:Destroy()
		end
		hand.parts, hand.made, hand.seen = {}, 0, nil
		for i, group in pair[side].groups do
			local part = pair[side].parts[i]:Clone()
			local bones = {}
			for n, id in group.bones do
				local bone = part:FindFirstChild("b" .. id)
				bones[n] = {
					bone = bone,
					id = id,
					at = group.at[n],
					rest = if bone then bone.CFrame.Position else Vector3.zero,
				}
			end
			part.CFrame = AWAY
			part.Parent = self.Model
			hand.parts[i] = { part = part, group = group, bones = bones, size = part.Size }
		end
	end
	self._ready = true
end

function Hands:Dress(colours: Any?)
	self._serial += 1
	local serial, c = self._serial, whole(colours)
	local function make()
		local pair = get(c, self._now)
		if pair.ready and serial == self._serial and not self._gone then
			self:_wear(pair)
		end
	end
	if self._now then
		make()
	else
		task.spawn(make)
	end
end

-- Two eggs of a monster, from the places everybody can ask it for: whoever strokes it needs no more.
function Hands.Eggs(critter: Any): { Any }
	local place = critter.place
	local crown, mouth = critter:Local("head").Position, critter:Local("mouth").Position
	local neck, back = critter:Local("neck").Position, critter:Local("back").Position
	local half = math.max((crown.Y - mouth.Y) * 0.56, 0.05)
	local low = math.max(neck.Y, half)
	return {
		{
			place * CFrame.new((crown.X + mouth.X) / 2, (crown.Y + mouth.Y) / 2, mouth.Z + half * 0.95),
			Vector3.new(half * 1.2, half, half),
		},
		{
			place * CFrame.new(neck.X, low * 0.5, (neck.Z + back.Z) / 2),
			Vector3.new(low * 0.42, low * 0.55, low * 0.5),
		},
	}
end

-- They will be needed in a moment. May be asked in every frame.
function Hands.Soon(colours: Any?): boolean
	local c = whole(colours)
	local key = key_(c)
	for _, pair in pairs_ do
		if pair.key == key then
			return pair.ready == true
		end
	end
	task.spawn(get, c)
	return false
end

function Hands:Ready(): boolean
	return self._ready == true
end

function Hands:Pose(side: number, name: string, how: Any?)
	local hand = self.sides[side]
	hand.name, hand.how = name, how
	hand.state:Pose(name, how)
end

function Hands:Palm(side: number, place: CFrame, k: number?, alpha: number?)
	local hand = self.sides[side]
	hand.place, hand.k, hand.alpha = place, k or 1, alpha or 0
end

function Hands:Touch(side: number, place: CFrame, k: number?, alpha: number?)
	local name = self.sides[side].name
	self:Palm(side, place * CFrame.new(-Model.pads(name, side) * (k or 1)), k, alpha)
end

function Hands:Between(
	side: number,
	palm: CFrame,
	touch: CFrame,
	share: number,
	k: number?,
	k2: number?,
	alpha: number?
)
	local small, large = k2 or k or 1, k or 1
	local other = touch * CFrame.new(-Model.pads(self.sides[side].name, side) * small)
	-- It turns over on its way, and swings out a little to its own side.
	local round = CFrame.new(side * 0.5 * math.sin(math.clamp(share, 0, 1) * math.pi) * large, 0, 0)
	self:Palm(side, palm:Lerp(other, share) * round, large + (small - large) * share, alpha)
end

function Hands:Hide(side: number?)
	for one, hand in self.sides do
		if side == nil or side == one then
			hand.place = nil
		end
	end
end

function Hands:Clap(place: CFrame, t: number, k: number?, loud: number?): number
	local shut = 0
	for side in self.sides do
		local at, near = Model.clap(t, side, k or 1, loud)
		if self.sides[side].name ~= "clap" then
			self:Pose(side, "clap")
		end
		self:Palm(side, place * at, k)
		shut = near
	end
	return shut
end

function Hands:Tip(side: number, finger: number?): Vector3
	local hand = self.sides[side]
	return (hand.place or AWAY) * (hand.state:Tip(finger) * hand.k)
end

-- What it lies on, seen from the hand.
local function under(eggs: { Any }, place: CFrame, k: number): (number, number, number) -> number
	local list = {}
	for i, egg in eggs do
		list[i] = Model.egg(egg[1], egg[2], place, k)
	end
	return function(x, y, z)
		local least = math.huge
		for _, egg in list do
			least = math.min(least, egg(x, y, z))
		end
		return least
	end
end

function Hands:Step(dt: number)
	local parts, frames = {}, {}
	for _, hand in self.sides do
		local place, k = hand.place, hand.k
		if not place then
			if hand.shown then
				hand.shown = false
				for _, one in hand.parts do
					one.part.CFrame = AWAY
				end
			end
			continue
		end
		local how = hand.how
		if how and how.on then
			how.skin = under(how.on, place, k)
		end
		-- Out of nowhere it comes as it is to be, and not out of another pose.
		hand.state:Step(dt, not hand.shown)
		hand.shown = true
		local fresh = hand.made ~= k
		hand.made = k
		local warps = hand.state.warps
		for _, one in hand.parts do
			if fresh then
				one.part.Size = one.size * k
			end
			for _, bone in one.bones do
				if not bone.bone then
					continue
				end
				if fresh then
					bone.bone.CFrame = bone.bone.CFrame.Rotation + bone.rest * k
				end
				local move = if bone.id == ROOT then CFrame.identity else warps[bone.id]
				local at = bone.at
				-- = CFrame.new(-at) * move * CFrame.new(at), at this size
				bone.bone.Transform = move.Rotation + (move * at - at) * k
			end
			if hand.seen ~= hand.alpha then
				one.part.LocalTransparencyModifier = hand.alpha
			end
			table.insert(parts, one.part)
			table.insert(frames, place * CFrame.new(one.group.centre * k))
		end
		hand.seen = hand.alpha
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function Hands:Destroy()
	self._gone = true
	self.Model:Destroy()
end

Hands.JOINTS = #Figure.JOINTS

return Hands
