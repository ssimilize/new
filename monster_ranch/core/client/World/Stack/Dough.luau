--[[
	Dough: the piece of a floor that is in the way, seen from below. Whoever comes pushes it up like dough: it goes along, and
	at a floor nobody has seen yet, where the picture holds its breath, it is pushed up three times more, on the beat, until
	the face in its roof opens its eyes. Then the pack breaks it.

		local dough = Dough.new(place, { bag = "jelly/dough", asleep = "jelly/dough_nap", awake = "jelly/dough_wide" }, cframe)
		dough:Step(beat)        from FloorStep
		dough:Break()           from Burst: it is gone

	The bag is open below, its rim at y = 0 and its roof at y = TALL, seen from inside, the roof 24 towards -z, where the flyer
	is in the picture. The two faces are made for the same roof, their top to +z. All pieces unturned: they are stretched.
]]

type Any = any

local TALL = 100 -- studs, the roof of a recipe
local REST = 0.09 -- of that, while nobody is there
local FAR, NEAR = 190, 55 -- studs under the floor between which it goes up to the first of STEPS
local STEPS = { 0.26, 0.36, 0.46, 0.55 } -- higher, and it would reach what the world has over its floor
local PUSH = 0.62 -- beats from one push to the next
local HERE = 24 -- studs under the floor: the lens is this near when the flyer is at it
local ROOM = 36 -- studs the roof stays ahead of the lens, whatever happens

local Dough = {}
Dough.__index = Dough
Dough.TALL = TALL

function Dough.new(place: Any, names: { bag: string, asleep: string, awake: string }, cframe: CFrame): Any
	local bag, stretch = place:Put(names.bag, cframe, { shadow = false, live = { far = 1500 } })
	local face, life = place:Put(names.asleep, cframe, { shadow = false, live = { far = 1500 } })
	local self = setmetatable({
		Bag = bag,
		Face = face,
		_place = place,
		_bag = stretch,
		_life = life,
		_awake = names.awake,
		_from = nil :: number?, -- the beat of the first push
		_told = 0,
	}, Dough)
	self:_stretch(REST)
	return self
end

function Dough:_stretch(tall: number)
	for _, life in { self._bag, self._life } do
		life:Stretch(Vector3.new(1, tall, 1))
	end
end

function Dough:Step(beat: number)
	local place = self._place
	local eye = place:Eye()
	if not eye then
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
			end
		end
	end
	self:_stretch(math.max(tall, (ROOM - under) / TALL))
end

function Dough:_push(count: number)
	local sound = self._place.Stage.Sound
	sound:Play("bend", { pitch = 0.7 + 0.22 * count, volume = 0.5 + 0.15 * count })
	if count == #STEPS - 1 then
		sound:Play("surprised", { pitch = 0.6 })
		self.Face = self._place:Swap(self.Face, self._awake)
		self._life = self._place:Moves(self.Face) or self._life
	end
end

function Dough:Break()
	self._place:Drop(self.Bag)
	self._place:Drop(self.Face)
end

return Dough
