--[[
	Dough: the piece of a floor that is in the way, seen from below. Whoever comes pushes it up like dough: it goes along, and
	at a floor nobody has seen yet, where the picture holds its breath, it is pushed up three times more, on the beat, until
	the face in its roof opens its eyes. Then the pack breaks it.

		local dough = Dough.new(place, "jelly/dough", "jelly/dough_wide", cframe, options)
		dough:Step(beat)        from FloorStep
		dough:Break()           from Burst: it is gone

	The two recipes are open below, their rim at y = 0 and their roof at y = TALL, faces inwards, the top of the face to +z, the roof 24 towards -z,
	where the flyer is in the picture;
	the first sleeps, the second is wide awake. All pieces unturned: they are stretched.
]]

type Any = any

local TALL = 100 -- studs, the roof of a recipe
local REST = 0.09 -- of that, while nobody is there
local FAR, NEAR = 190, 55 -- studs under the floor between which it goes up to the first of STEPS
local STEPS = { 0.26, 0.37, 0.49, 0.62 } -- higher, and it would reach what the world has over its floor
local PUSH = 0.62 -- beats from one push to the next
local HERE = 24 -- studs under the floor: the lens is this near when the flyer is at it
local ROOM = 46 -- studs the roof stays ahead of the lens, whatever happens

local Dough = {}
Dough.__index = Dough
Dough.TALL = TALL

function Dough.new(place: Any, asleep: string, awake: string, cframe: CFrame, options: Any?): Any
	local dress = table.clone(options or {})
	dress.shadow, dress.live = false, { far = 1500 }
	local thing, life = place:Put(asleep, cframe, dress)
	local self = setmetatable({
		Thing = thing,
		_place = place,
		_life = life,
		_awake = awake,
		_from = nil :: number?, -- the beat of the first push
		_told = 0,
	}, Dough)
	if life then
		life:Stretch(Vector3.new(1, REST, 1))
	end
	return self
end

function Dough:Step(beat: number)
	local place, life = self._place, self._life
	local eye = place:Eye()
	if not life or not eye then
		return
	end
	local under = place.Floor - eye.Y
	local x = math.clamp((FAR - under) / (FAR - NEAR), 0, 1)
	local tall = REST + (STEPS[1] - REST) * x * x * (3 - 2 * x)
	if under < HERE then
		self._from = self._from or beat
		local since = beat - self._from
		for index = 2, #STEPS do
			local u = since - (index - 2) * PUSH
			if u > 0 then
				-- Gives way at once, swings back a little: that is what makes it dough.
				tall += (STEPS[index] - STEPS[index - 1]) * (1 - math.exp(-6 * u) * math.cos(10 * u))
			end
			if u > 0.12 and self._told < index - 1 then
				self._told = index - 1
				self:_push(self._told)
				life = self._life
			end
		end
	end
	tall = math.max(tall, (ROOM - under) / TALL)
	life:Stretch(Vector3.new(1, tall, 1))
end

function Dough:_push(count: number)
	local sound = self._place.Stage.Sound
	sound:Play("bend", { pitch = 0.7 + 0.22 * count, volume = 0.5 + 0.15 * count })
	if count == #STEPS - 1 then
		sound:Play("surprised", { pitch = 0.6 })
		self.Thing = self._place:Swap(self.Thing, self._awake)
		self._life = self._place:Moves(self.Thing) or self._life
	end
end

function Dough:Break()
	self._place:Drop(self.Thing)
end

return Dough
