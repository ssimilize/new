--[[
	Baron: Baron Most stands beside what he has done to a land and is proud of it. One part of him is far too large, because he wears
	what he took (design/wild/NUMBERS.md 21.14): the hat in Toon, the slippers in Plush, the nose in Jelly. When his problem there is
	put right (Story:Sewn(land, "baron")), it goes pop, and he is as small as he is. Rows: shared/Cast.Barons.

		local baron = Baron.new(ctx, land)       baron:Small(on)     is it put right?     baron:Step(dt, feet)     baron:Destroy()
		Baron.at(land) -> x, z                   baron.Host          for sounds and bubbles
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Cast = require(ReplicatedStorage.Systems.Folk.Cast)

local Person = require(script.Parent.Person)

type Any = any

local Baron = {}
Baron.__index = Baron

local POP = 1.1 -- seconds in which it becomes small

function Baron.at(land: string): (number, number)
	local row, home = Cast.Barons[land], Lands.ById[land]
	return home.x + row.x, home.z + row.z
end

function Baron.new(ctx: Any, land: string): Any
	local row = Cast.Barons[land]
	local self = setmetatable({
		_ctx = ctx,
		_row = row,
		_small = nil, -- not known yet
		_time = 0,
		_k = row.large,
		_told = -1e9,
	}, Baron) :: Any
	self._person = Person.new(ctx, "baron", { say = row.say })
	local x, z = Baron.at(land)
	-- He looks at what he has done.
	local a = math.rad(row.turn)
	self._person:Goal(x, z, -math.sin(a), -math.cos(a))
	self.Host = self._person.Host
	return self
end

function Baron:Small(on: boolean)
	local was = self._small
	if was == on then
		return
	end
	self._small = on
	if was == nil or not on then
		self._k = if on then 1 else self._row.large
	else
		self._pop = 0
	end
end

function Baron:Step(dt: number, feet: Vector3)
	local ctx, person, row = self._ctx, self._person, self._row
	self._time += dt
	if self._pop then
		local was = self._pop
		self._pop += dt
		local u = math.min(1, self._pop / POP)
		-- It trembles, swells once more, and is small.
		self._k = if u < 0.45
			then row.large * (1 + 0.06 * math.sin(self._pop * 60) + u * 0.3)
			else 1 + (row.large - 1) * math.exp(-(u - 0.45) * 14) * math.cos((u - 0.45) * 17)
		if was < POP * 0.45 and self._pop >= POP * 0.45 then
			ctx.Stage.Sound:Play("pop", { at = self.Host })
			ctx.Stage.Fx:Burst("poof", self.Host, { size = 1.6 })
			person._body:Hop(2)
		end
		if u >= 1 then
			self._pop, self._k = nil, 1
			person:_feel("sulk", 6)
			person:Say(row.say.after)
			self._told = self._time
		end
	end
	person._body:Grow(row.part, math.max(0.5, self._k))
	-- A hand at the brim of a hat that will not stay up; else he puffs himself up, or he sulks.
	if not person._mood and not self._pop then
		local turn = self._time % 9
		local mood = if self._small
			then (if turn < 4 then "sulk" else "calm")
			else (if turn < 5 then (if row.part == "hat" then "brim" else "puff") else "calm")
		person:_feel(mood, 0.5)
	end
	local far = ((feet - person:At()) * Vector3.new(1, 0, 1)).Magnitude
	if far < 22 and self._time - self._told > 25 and not self._pop then
		self._told = self._time
		person:Say(if self._small then row.say.after else row.say.hello)
		ctx.Stage.Sound:Play("giggle", { at = self.Host, pitch = 0.7 })
	end
	person:Step(dt, feet)
end

function Baron:Destroy()
	self._person:Destroy()
end

return Baron
