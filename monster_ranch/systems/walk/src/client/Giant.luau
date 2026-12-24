--[[
	Giant: the body of the one underneath, while he is up. Pieces of the Kit, moved together from his row and the time (shared/Walk); no bones.

		Giant.new(ctx, ground) -> giant                 ground(x, z) -> studs
		giant:Step(dt, now, row, far)                   far = studs from the eye: beyond FAR only what makes his outline
		giant.tip = Vector3 | nil                      the end of his tail on the ground, while he is near
		giant:Flick(now)                               it bends, and throws: Walk.CURL seconds later whoever stands there is in the air
		giant:Destroy()

	The ranch on him never sways: it is his deck and stands exactly where shared/Walk says, or things would slide about on it. What lives is
	everything around it: neck, head, ears, eyes, legs, tail.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Lands = require(ReplicatedStorage.Content.Lands)
local Walk = require(ReplicatedStorage.Systems.Walk.Walk)

local Giant = {}
Giant.__index = Giant

local V, sin, rad = Vector3.new, math.sin, math.rad
local FAR = 900
local LEG = 43 -- from hip to ankle
local LIFT = 13 -- so high he picks up a foot
local HIP = -19
local SIDES = { -1, 1, 1, -1 } -- of the feet, as Walk.feet has them
local TAIL = { { 36, -24 }, { 34, -44 }, { 30, 0 } } -- how long each piece is, how steep it hangs; the last one finds the ground itself
local OUTLINE = { "body", "neck", "head", "leg1", "leg2", "leg3", "leg4" }
local PARTS: { [string]: string } = {
	body = "body",
	moss = "moss",
	neck = "neck",
	head = "head",
	ear_l = "ear_l",
	ear_r = "ear_r",
	tail1 = "tail_1",
	tail2 = "tail_2",
	tail3 = "tail_3",
}
for i = 1, 4 do
	PARTS["leg" .. i], PARTS["foot" .. i] = "leg", "foot"
end

function Giant.Names(): { string }
	local names, seen = { "toon/umble_eyes", "toon/umble_eyes_shut", "toon/umble_eyes_wide" }, {}
	for _, part in PARTS do
		if not seen[part] then
			seen[part] = true
			table.insert(names, "toon/umble_" .. part)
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
		blink = 0,
		breath = 0,
	}, Giant)
end

function Giant:_thing(id: string, recipe: string?): any
	local has = self.things[id]
	if has and has.recipe == recipe then
		return has.thing
	end
	if has then
		self.ctx.World.Kit:Drop(has.thing)
		self.things[id] = nil
	end
	if recipe then
		local thing = self.ctx.World.Kit:Put("toon/umble_" .. recipe, self.deck or CFrame.new())
		self.things[id] = { thing = thing, recipe = recipe }
		return thing
	end
	return nil
end

function Giant:_wear(far: boolean)
	if self.far == far then
		return
	end
	self.far = far
	for id, recipe in PARTS do
		self:_thing(id, if far and not table.find(OUTLINE, id) then nil else recipe)
	end
	if far then
		self.tip = nil
		self:_thing("eyes", nil)
	end
end

-- The lands he has slept in, on both flanks between the moss.
function Giant:_sewn(row: any, far: boolean)
	local list = if far then {} else row.sewn or {}
	for i, land in Lands.List do
		local on = table.find(list, land.id) ~= nil
		if on and not self.patches[i] then
			local side = if i % 2 == 0 then 1 else -1
			local a = rad(if side == 1 then 0 else 180) + rad((((i + 1) // 2) - 3) * 17)
			local c, s = math.cos(a), math.sin(a)
			local at = V(c * Walk.SIDE, -13, s * (if s > 0 then Walk.FRONT else Walk.BEHIND))
				* V(1.09, 1, 1.09)
			self.patches[i] = {
				thing = self.ctx.World.Kit:Put("toon/umble_patch", CFrame.new(at), {
					colour = Worlds.ById[land.id].colours.accent,
				}),
				at = CFrame.lookAt(at, at - V(c, -0.25, s)) * CFrame.Angles(0, 0, rad(i * 37 % 19 - 9)),
			}
		elseif not on and self.patches[i] then
			self.ctx.World.Kit:Drop(self.patches[i].thing)
			self.patches[i] = nil
		end
	end
end

function Giant:_eyes(now: number, act: string, dt: number)
	-- He opens them wide when he gets up, then he strolls with half of them, and blinks slowly.
	self.blink -= dt
	if self.blink < -0.22 then
		self.blink = 3 + 3 * math.abs(sin(now * 1.7))
	end
	return if self.blink < 0 then "eyes_shut" elseif act == "rise" then "eyes_wide" else "eyes"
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
	self:_wear(far > FAR)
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
		local axis = (hip - sole).Unit
		local right = way:Cross(axis).Unit
		local ankle = sole + V(0, 2, 0)
		place(
			"leg" .. i,
			CFrame.fromMatrix(ankle + axis * LEG, right, axis, right:Cross(axis))
				* CFrame.Angles(0, math.pi, 0)
		)
		place("foot" .. i, CFrame.lookAt(sole, sole - way) * CFrame.Angles(rad(foot[4] * 22), 0, 0))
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
		* CFrame.new(0, 17, 35)
		* CFrame.Angles(0, self.turn * 0.7 + rad(5) * sin(now * 0.41 + 1), 0)
		* CFrame.Angles(rad(5 + 2.5 * sin(now * 0.9 - 0.7) + 5 * self.dip), 0, rad(2.5 * sin(now * 0.53)))
	place("head", head)
	self.head = head
	if not self.far then
		self:_thing("eyes", self:_eyes(now, when.act, dt))
		place("eyes", head)
		local flap = 5 * sin(now * 1.3) + 16 * self.dip
		for _, side in { -1, 1 } do
			place(
				if side == 1 then "ear_l" else "ear_r",
				head * CFrame.new(side * 19, 17, 9) * CFrame.Angles(0, 0, rad(side * (flap - 14 * stretch)))
			)
		end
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
