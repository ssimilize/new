--[[
	Giant: the body of the one underneath. Pieces of the Kit, moved together (shared/Walk, Pose, Umble); no bones.

		Giant.new(ctx, ground) -> giant                 ground(x, z) -> studs
		giant:Step(dt, now, row, far)                   on his feet. far = studs from the eye: beyond NEAR six plain pieces instead of thirty
		giant:Rest(dt, now, at, edge, far)              asleep round a ranch: at = its CFrame (y = its ground, +z its gate), edge = its rim in
		                                               studs (home: Config.STEPS). Beyond REST two plain pieces. Call it every frame, or as
		                                               seldom as you like: he only breathes
		giant:Face(name, seconds)                       a face of Umble.FACES for so long, whatever he does: "peek" when somebody touches him,
		                                               "glad", "wow", "yawn". Without it he makes his own: see _mood
		giant.tip = Vector3 | nil                      the end of his tail on the ground, while he is near
		giant.head = CFrame                            his head (its neck at the origin, +z where he looks); giant.nose = Vector3, his breath
		giant:Flick(now)                               it bends, and throws: Walk.CURL seconds later whoever stands there is in the air
		giant:Destroy()

	The ranch on him never sways: it is his deck and stands exactly where shared/Walk says, or things would slide about on it. What lives is
	everything around it: neck, head, jaw, eyes, lids, brows, nose, ears, legs, tail.

	Faces never jump: each number of a face goes to the new one by itself (Umble.blend), the jaw slowest. On top of whatever face he has he
	blinks, his nose twitches, his eyes run ahead of his head, and his ears hang on springs: they come after him. Whoever looks at him from
	in front and near is looked at: he wakes up from his doze, and his ears go up when somebody comes.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Lands = require(ReplicatedStorage.Content.Lands)
local Walk = require(ReplicatedStorage.Systems.Walk.Walk)
local Umble = require(ReplicatedStorage.Systems.Walk.Umble)
local Pose = require(ReplicatedStorage.Systems.Walk.Pose)
local Beast = require(ReplicatedStorage.Systems.Walk.Beast)

local Giant = {}
Giant.__index = Giant

local V, sin, rad = Vector3.new, math.sin, math.rad
local NEAR, REST = 260, 170
local LIFT = 13 -- so high he picks up a foot
local HIP = -19
local SIDES = { -1, 1, 1, -1 } -- of the feet, as Walk.feet has them
local TAIL = { { 36, -24 }, { 34, -44 }, { 30, 0 } } -- how long each piece is, how steep it hangs; the last one finds the ground itself

local HEAD = {
	head = "head",
	crown = "crown",
	jaw = "jaw",
	nose = "nose",
	eye_l = "eye",
	eye_r = "eye",
	lid_l = "lid",
	lid_r = "lid",
	low_l = "low",
	low_r = "low",
	brow_l = "brow_l",
	brow_r = "brow_r",
	ear_l = "ear_l",
	ear_r = "ear_r",
	neck = "neck",
	tail1 = "tail_1",
	tail2 = "tail_2",
	tail3 = "tail_3",
}
local WEAR: { [string]: { [string]: string } } = {
	near = table.clone(HEAD),
	far = { body = "far_body", head = "far_head" },
	rest = table.clone(HEAD),
	sleep = { head = "far_sleep", curl = "far_curl" },
}
WEAR.near.body, WEAR.near.moss = "body", "moss"
for i = 1, 4 do
	WEAR.near["leg" .. i], WEAR.near["shin" .. i], WEAR.near["foot" .. i] = "leg", "shin", "foot"
	WEAR.far["leg" .. i] = "far_leg"
end
for i = 1, 3 do
	WEAR.rest["mound" .. i] = "mound"
end
WEAR.rest.paw1, WEAR.rest.paw2 = "foot", "foot"

-- What he needs to stand, or to sleep: near by and from far away, so that it is baked before one sees him.
function Giant.Names(asleep: boolean?): { string }
	local names, seen = {}, {}
	for _, what in if asleep then { "sleep", "rest" } else { "far", "near" } do
		for _, part in WEAR[what] do
			if not seen[part] then
				seen[part] = true
				table.insert(names, "toon/umble_" .. part)
			end
		end
	end
	return names
end

function Giant.new(ctx: any, ground: (number, number) -> number): any
	return setmetatable({
		ctx = ctx,
		ground = ground,
		things = {},
		patches = {},
		air = {},
		turn = 0,
		blink = 2,
		twitch = 4,
		breath = 0,
		face = Umble.face("asleep"),
		ears = { l = { 0, 0 }, r = { 0, 0 } },
		gaze = { 0, 0, 0 },
	}, Giant)
end

function Giant:_thing(id: string, recipe: string?, scale: number?): any
	local has = self.things[id]
	if has and has.recipe == recipe and has.scale == scale then
		return has.thing
	end
	if has then
		self.ctx.World.Kit:Drop(has.thing)
		self.things[id] = nil
	end
	if recipe then
		local thing =
			self.ctx.World.Kit:Put("toon/umble_" .. recipe, self.deck or CFrame.new(), { scale = scale })
		self.things[id] = { thing = thing, recipe = recipe, scale = scale }
		return thing
	end
	return nil
end

function Giant:_wear(what: string)
	if self.wears == what then
		return
	end
	self.wears = what
	local parts = WEAR[what]
	for id in table.clone(self.things) do
		if not parts[id] then
			self:_thing(id, nil)
		end
	end
	for id, recipe in parts do
		self:_thing(id, recipe)
	end
	self.far = what == "far" or what == "sleep"
	if self.far then
		self.tip = nil
	end
end

-- The lands he has slept in, on both flanks between the moss.
function Giant:_sewn(row: any, far: boolean)
	local list = if far then {} else row.sewn or {}
	for i, land in Lands.List do
		local on = table.find(list, land.id) ~= nil
		if on and not self.patches[i] then
			local side = if i % 2 == 0 then 1 else -1
			-- On his skin below the hem, between shoulder and haunch and on both of them.
			local at, out = Beast.On(side, -21 + i % 3, (((i + 1) // 2) - 3) * 21)
			self.patches[i] = {
				thing = self.ctx.World.Kit:Put("toon/umble_patch", CFrame.new(at), {
					colour = Worlds.ById[land.id].colours.accent,
				}),
				at = CFrame.lookAt(at + out * 0.3, at - out) * CFrame.Angles(0, 0, rad(i * 37 % 19 - 9)),
			}
		elseif not on and self.patches[i] then
			self.ctx.World.Kit:Drop(self.patches[i].thing)
			self.patches[i] = nil
		end
	end
end

function Giant:Face(name: string, seconds: number?)
	self.shown, self.till = name, os.clock() + (seconds or 2)
end

-- What face he makes by himself.
function Giant:_mood(now: number, when: any): string
	if self.shown then
		if os.clock() < self.till then
			return self.shown
		end
		self.shown = nil
	end
	if when.act == "rise" then -- one eye, then the other, a yawn with all of his jaw, and he sees that it is a fine day
		local t = when.share
		return if t < 0.08
			then "asleep"
			elseif t < 0.26 then "peek"
			elseif t < 0.6 then "yawn"
			elseif t < 0.7 then "wow"
			else "glad"
	elseif when.act == "lie" or when.act == "done" then
		return if when.share < 0.45 then "awake" elseif when.share < 0.72 then "yawn" else "asleep"
	elseif now - (self.flick or -9) < 1.7 then
		return "wow" -- what is that on my tail
	elseif when.pace > Walk.PACE + 0.5 then
		return "hum"
	end
	local since = now % 41
	if self.near then -- somebody he knows stands before him
		return if now - self.near < 3 then "glad" else "awake"
	end
	return if since < 3.4
		then "glad"
		elseif since > 12 and since < 18 then "doze"
		elseif since > 23 and since < 29 then "hum"
		else "awake"
end

-- Where his eyes have to go to look at whoever looks at him (-1 to 1 both ways); nil when nobody is there, or behind him.
function Giant:_her(head: CFrame, now: number): Vector3?
	local camera = workspace.CurrentCamera
	local at = if camera then head:PointToObjectSpace(camera.CFrame.Position) - V(0, 14, 26) else nil
	if at and at.Z > 0 and at.Magnitude < (if self.near then 150 else 130) and math.abs(at.X) < 2 * at.Z then
		self.near = self.near or now
		self.gone = nil
		return V(
			math.clamp(math.atan2(at.X, at.Z) * 1.6, -1, 1),
			math.clamp(math.atan2(at.Y, at.Z) * 1.6, -1, 1),
			0
		)
	end
	self.gone = self.gone or now
	if now - self.gone > 12 then -- gone for good: next time he is glad again
		self.near = nil
	end
	return nil
end

local QUICK = { jaw = 3.2, up = 5, ear = 3 }

-- Head and everything on it. turn = degrees a second his head turns, for what lags behind.
function Giant:_look(dt: number, now: number, mood: string, head: CFrame, place: (string, CFrame) -> ())
	local face, to = self.face, Umble.FACES[mood]
	for key, value in to :: any do
		local a = face[key]
		face[key] = a + (value - a) * (1 - math.exp(-dt * (QUICK[key] or 7)))
	end
	-- His breath in the jaw while he hums, and in his sleep.
	local shown = table.clone(face)
	if mood == "hum" then
		shown.jaw += 0.8 * sin(now * 23) + 1.4 * sin(now * 1.9)
	end
	-- Blinks: slow ones, now and then two.
	self.blink -= dt
	if self.blink < -0.26 then
		self.blink = if sin(now * 3.1) > 0.6 then 0.12 else 2.4 + 2.6 * math.abs(sin(now * 1.7))
	end
	if self.blink < 0 then
		local shut = sin(math.clamp(-self.blink / 0.26, 0, 1) * math.pi) ^ 0.6
		shown.lid = math.max(shown.lid, shut)
		shown.low = math.max(shown.low, 0.5 * shut)
	end
	-- He smells something.
	self.twitch -= dt
	if self.twitch < -0.7 then
		self.twitch = 5 + 4 * math.abs(sin(now * 2.3))
	end
	if self.twitch < 0 then
		shown.nose = math.max(0, sin(self.twitch * 27)) * 0.9
	end
	-- His eyes go first, in little jumps, and further than his head.
	local gaze = self.gaze
	gaze[3] -= dt
	if gaze[3] < 0 then
		gaze[3] = 0.8 + 1.7 * math.abs(sin(now * 4.7))
		gaze[1] = 0.5 * sin(now * 7.9) * math.abs(sin(now * 2.9))
		gaze[2] = 0.3 * sin(now * 5.3) - 0.1
	end
	local her = self:_her(head, now)
	if her then
		gaze[1], gaze[2] = gaze[1] * 0.3, gaze[2] * 0.3
		shown.lookX, shown.lookY = her.X, her.Y
	end
	shown.lookX = math.clamp(shown.lookX + gaze[1] * 0.8 + self.turn * 1.6, -1, 1)
	shown.lookY = math.clamp(shown.lookY + gaze[2], -1, 1)
	place("head", head)
	place("crown", head)
	for part, at in Umble.parts(shown) do
		place(part, head * at)
	end
	-- Ears on springs: pulled by how his head turns and nods.
	local _, yaw = head:ToEulerAnglesYXZ()
	local spin = if self.yaw
		then ((yaw - self.yaw + math.pi) % (2 * math.pi) - math.pi) / math.max(dt, 1e-3)
		else 0
	local fall = if self.high then (head.Y - self.high) / math.max(dt, 1e-3) else 0
	self.yaw, self.high = yaw, head.Y
	spin, fall = math.clamp(spin, -1.5, 1.5), math.clamp(fall, -14, 14)
	local step = math.min(dt, 1 / 30)
	for name, side in { l = 1, r = -1 } do
		local ear = self.ears[name]
		local want = shown.ear + 4 * sin(now * 1.3 + side * 0.5) + side * spin * 24 - fall * 1.6
		ear[2] += ((want - ear[1]) * 46 - ear[2] * 5) * step
		ear[1] = math.clamp(ear[1] + ear[2] * step, -14, 58)
		place("ear_" .. name, head * Umble.ear(side, ear[1], 0))
	end
	self.head = head
	self.nose = (head * CFrame.new(0, 3, 54)).Position
end

function Giant:_steps(feet: any, up: number)
	local Stage = self.ctx.Stage
	for i, foot in feet do
		local down = (self.air[i] or 0) > 0.05 and foot[4] <= 0.05
		self.air[i] = foot[4]
		if down and up > 0.98 then
			local at = V(foot[1], foot[2], foot[3])
			Stage.Sound:Play("giant.step", { at = at })
			Stage.Fx:Burst("dust", at, { size = 4, ground = foot[2] })
			Stage.Ground:Jolt(at, 0.55)
			Stage.Camera:Shake(0.12, at)
			self.dip = 1 -- his head nods with every step
		end
	end
end

function Giant:Flick(now: number)
	self.flick = now
end

function Giant:Step(dt: number, now: number, row: any, far: number)
	local ground = self.ground
	local when, pose = Walk.when(row, now), Walk.pose(row, now, ground)
	local deck = pose * CFrame.Angles(0, math.pi, 0)
	self.deck = deck
	self:_wear(if far > (if self.wears == "far" then NEAR * 0.9 else NEAR) then "far" else "near")
	self:_sewn(row, self.far)
	local feet = Walk.feet(row, now, ground)
	local x, z = pose.X, pose.Z
	local up = math.clamp((pose.Y - ground(x, z)) / Walk.DECK, 0, 1)
	if when.act ~= self.act then
		self.act = when.act
		if when.act == "rise" then
			local Stage = self.ctx.Stage
			Stage.Sound:Play("giant.stand", { at = pose.Position })
			Stage.Ground:Jolt(pose.Position, 1)
			Stage.Camera:Shake(0.6, pose.Position)
			Stage.Buzz("heavy")
			self.crumbs = 5
		elseif when.act == "lie" then
			self.ctx.Stage.Sound:Play("giant.breath", { at = pose.Position })
		end
	end
	if self.crumbs and self.crumbs > 0 then -- earth falls from him all round
		self.crumbs -= dt
		self.drop = (self.drop or 0) - dt
		if self.drop <= 0 then
			self.drop = 0.16
			local a = now * 7.3
			local at = deck * V(math.cos(a) * Walk.SIDE, -14, sin(a) * Walk.FRONT)
			self.ctx.Stage.Fx:Burst(
				if now * 6 % 2 < 1 then "dust" else "petals",
				V(at.X, math.max(at.Y, ground(at.X, at.Z)), at.Z),
				{ size = 4, ground = ground(at.X, at.Z) }
			)
		end
	end
	self:_steps(feet, up)

	local put: { [any]: CFrame } = {}
	local function place(id: string, at: CFrame)
		local one = self.things[id]
		if one then
			put[one.thing] = at
		end
	end
	place("body", deck)
	place("moss", deck)
	for _, patch in self.patches do
		put[patch.thing] = deck * patch.at
	end

	-- Legs: a foot stands where it stands; the leg reaches from there up into him. In the ground he keeps them under him.
	local way = pose.LookVector
	local level = pose.Y - Walk.DECK
	for i, foot in feet do
		local hip = pose * V(SIDES[i] * Walk.WIDE, HIP, (if i % 2 == 1 then -1 else 1) * Walk.LONG)
		local sole = V(foot[1], math.min(foot[2], level + 6) + foot[4] * LIFT, foot[3])
		if up < 0.98 then
			sole = V(foot[1], math.min(foot[2], level), foot[3])
		end
		local paw = CFrame.lookAt(sole, sole - way) * CFrame.Angles(rad(foot[4] * 22), 0, 0)
		if self.far then
			local axis = (hip - sole).Unit
			local right = way:Cross(axis).Unit
			place(
				"leg" .. i,
				CFrame.fromMatrix(sole + axis * 45, right, axis, right:Cross(axis))
					* CFrame.Angles(0, math.pi, 0)
			)
		else
			local upper, lower = Pose.leg(hip, paw * V(0, Pose.ANKLE, -3), way, i % 2 == 1)
			place("leg" .. i, upper)
			place("shin" .. i, lower)
			place("foot" .. i, paw)
		end
	end

	-- Neck and head: they look ahead round the corner, nod with the steps and are never quite still.
	local ahead = Walk.pose(row, now + 1.6, ground).LookVector
	local bend = math.clamp(way:Cross(ahead).Y * 1.4, -0.5, 0.5)
	self.turn += (bend - self.turn) * math.min(dt * 1.5, 1)
	self.dip = (self.dip or 0) * math.exp(-dt * 2.6)
	local stretch = if when.act == "rise" then sin(when.share * math.pi) else 0
	local neck = deck
		* CFrame.new(0, -15, 57)
		* CFrame.Angles(0, self.turn * 0.6 + rad(3.5) * sin(now * 0.63), 0)
		* CFrame.Angles(rad(2 * sin(now * 0.9) - 10 * stretch + 3 * self.dip), 0, 0)
	place("neck", neck)
	local head = neck
		* CFrame.new(0, 17 + 1.5 * stretch, 35)
		* CFrame.Angles(0, self.turn * 0.7 + rad(5) * sin(now * 0.41 + 1), 0)
		* CFrame.Angles(rad(5 + 2.5 * sin(now * 0.9 - 0.7) + 5 * self.dip), 0, rad(2.5 * sin(now * 0.53)))
	if self.far then
		place("head", head)
		self.head = head
	else
		self:_look(dt, now, self:_mood(now, when), head, place)
		-- His tail comes after him, each piece a little later than the one before.
		local at = deck * CFrame.new(0, -16, -55)
		local since = now - (self.flick or -9)
		local bend = if since < Walk.CURL
			then 14 * sin(since / Walk.CURL * math.pi / 2) -- the tip comes up round her
			else 14 * math.exp(-(since - Walk.CURL) * 5) + 62 * math.exp(
				-(((since - Walk.CURL - 0.16) / (if since < Walk.CURL + 0.16 then 0.09 else 0.5)) ^ 2)
			)
		for k, one in TAIL do
			local swing = rad(7 + 2 * k) * sin(now * 1.05 - k * 0.8) - self.turn * 0.35
			local hang = rad(one[2]) * up
			if k == 3 then
				local ahead_ = at.Position - deck.LookVector * -one[1]
				local down = at.Y - ground(ahead_.X, ahead_.Z) - 2.2
				hang = -math.asin(math.clamp(down / one[1], -0.5, 0.95))
			end
			hang += rad(if k == 3 then bend elseif since > Walk.CURL then bend * 0.35 else 0)
			at = CFrame.new(at.Position)
				* (deck.Rotation * CFrame.Angles(0, swing, 0))
				* CFrame.Angles(hang, 0, 0)
			place("tail" .. k, at)
			at *= CFrame.new(0, 0, -one[1])
		end
		self.tip = at.Position
	end
	for thing, cframe in put do
		thing:PivotTo(cframe)
	end

	self.breath -= dt
	if self.breath <= 0 then
		self.breath = 8
		self.ctx.Stage.Sound:Play("giant.breath", { at = head.Position })
	end
end

function Giant:Rest(dt: number, now: number, at: CFrame, edge: number, far: number)
	self.deck = at
	self:_wear(if far > (if self.wears == "sleep" then REST * 0.9 else REST) then "sleep" else "rest")
	self:_sewn({}, true)
	local ground = self.ground
	local pose = Pose.rest(edge, now, function(x, z)
		local there = at * V(x, 0, z)
		return ground(there.X, there.Z) - at.Y
	end) :: any
	local put: { [any]: CFrame } = {}
	local function place(id: string, cframe: CFrame)
		local one = self.things[id]
		if one then
			put[one.thing] = cframe
		end
	end
	if self.far then
		place("head", at * pose.head)
		self:_thing("curl", "far_curl", edge / 40)
		place("curl", at)
		self.head = at * pose.head
	else
		self.shown = if self.shown and os.clock() < self.till then self.shown else nil
		self.turn = 0
		self:_look(dt, now, self.shown or "asleep", at * pose.head, place)
		for id in WEAR.rest do
			if
				typeof(pose[id]) == "CFrame"
				and id ~= "head"
				and not (self.shown and string.sub(id, 1, 4) == "ear_")
			then
				place(id, at * pose[id])
			end
		end
		-- His breath, out of both nostrils.
		self.breath -= dt
		if pose.out and self.breath <= 0 then
			self.breath = 2.4
			self.ctx.Stage.Fx:Burst(
				"dust",
				self.nose,
				{ size = 2.4, ground = ground(self.nose.X, self.nose.Z) }
			)
		end
	end
	for thing, cframe in put do
		thing:PivotTo(cframe)
	end
end

function Giant:Destroy()
	for id in table.clone(self.things) do
		self:_thing(id, nil)
	end
	for _, patch in self.patches do
		self.ctx.World.Kit:Drop(patch.thing)
	end
	table.clear(self.patches)
end

return Giant
