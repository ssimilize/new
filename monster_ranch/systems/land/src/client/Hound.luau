--[[
	Hound: puts the dog of Toon Meadows together (shared/Dog.luau) and lets him sleep: he breathes, an ear twitches, now and then he
	opens one eye to see whether everybody is still there. His back hardly moves: somebody may be riding on it.

		Hound.new(ctx) -> hound      hound:Step(beat, eye)     hound:Peep(seconds?)  he looks      hound:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Dog = require(ReplicatedStorage.Systems.Land.Dog)

local TAU = 2 * math.pi
local SEEN = 1500 -- studs from which he moves
local EYES = { at = { 38.5, 115.7, 79.3 }, turn = 24.5, tilt = -20 } -- of the head's recipe (world_toon Dog.EYES)
local AWAY = CFrame.new(0, -400, 0)

local Hound = {}
Hound.__index = Hound

local function lying(place: { number }): CFrame
	return CFrame.new(place[1], 0, place[2]) * CFrame.Angles(0, math.rad(place[3]), 0)
end

function Hound.new(ctx: any)
	local self = setmetatable({ _things = {}, _kit = ctx.World.Kit, _peep = 0 }, Hound)
	local middle = CFrame.new(Dog.X, 0, Dog.Z)
	local function put(name: string, at: CFrame, scale: number?): any
		local thing = ctx.World.Kit:Put(name, at, { scale = scale or 1, shadow = true })
		table.insert(self._things, thing)
		return thing
	end
	for i = 1, 3 do
		put("toon/hound_" .. i, middle)
	end
	put("toon/hound_tail", middle)
	put("toon/hound_woods", middle)
	put("toon/express_rails", middle)
	self._scale = Dog.HEAD[4]
	self._home = lying(Dog.HEAD)
	self._head = put("toon/dog_head", self._home, self._scale)
	self._lids = { put("toon/dog_lid", AWAY, self._scale), put("toon/dog_lid", AWAY, self._scale) }
	self._ears = { put("toon/dog_ear", AWAY, self._scale), put("toon/dog_ear", AWAY, self._scale) }
	for _, paw in Dog.PAWS do
		put("toon/dog_paw", lying(paw), paw[4])
	end
	local x, y, z = Dog.skin(0.03, 0.1)
	put(
		"toon/dog_tag",
		CFrame.lookAt(Vector3.new(x, y + 14, z), Vector3.new(0, 20, 20)) * CFrame.Angles(0, math.pi, 0),
		0.6
	)
	self:Step(0, Vector3.zero)
	return self
end

function Hound:Peep(seconds: number?)
	self._peep = os.clock() + (seconds or 2)
end

function Hound:Step(beat: number, eye: Vector3)
	if (eye - self._home.Position).Magnitude > SEEN then
		return
	end
	local s = self._scale
	local head = self._home * CFrame.new(0, 0.8 * math.sin(beat / 8 * TAU), 0)
	self._head:PivotTo(head)
	for index, lid in self._lids do
		local side = index * 2 - 3
		-- Asleep: every 40 beats one eye, never the same twice.
		local round = beat % 80
		local open = (round > (index - 1) * 40 + 30 and round < (index - 1) * 40 + 33)
			or os.clock() < self._peep
		lid:PivotTo(
			if open
				then AWAY
				else head * CFrame.new(side * EYES.at[1] * s, EYES.at[2] * s, EYES.at[3] * s) * CFrame.Angles(
					0,
					math.rad(side * EYES.turn),
					0
				) * CFrame.Angles(math.rad(EYES.tilt), 0, 0)
		)
	end
	for index, ear in self._ears do
		local side = index * 2 - 3
		local twitch = if (beat + index * 11) % 21 < 0.5 then 0.12 * math.sin(beat * 6 * TAU) else 0
		ear:PivotTo(
			head
				* CFrame.new(side * 74 * s, 138 * s, -6 * s)
				* CFrame.Angles(0, side * 1.1, 0)
				* CFrame.Angles(-0.26 - twitch, 0, side * 0.1)
		)
	end
end

function Hound:Destroy()
	for _, thing in self._things do
		self._kit:Drop(thing)
	end
	table.clear(self._things)
end

return Hound
