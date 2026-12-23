--[[
	Crew: up to three pets who come to see who is in the egg. They lean in, jump back at every crack and creep in again.

		local crew = Crew.new(ctx, cradle)
		crew:Come()   crew:Without(line)   crew:Startle(level)   crew:Chase(toy)   crew:Step(dt)   crew:Home()
		crew:Fetch(at) -> body?   crew:Calm(body)   crew:Dance()      the nearest runs there; she joins the others again; all dance

	They are borrowed from Pets and always given back; without Pets nobody comes.
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

type Any = any

local Crew = {}
Crew.__index = Crew

local MOST = 3
local TALL = 9 -- bigger ones would stand in the picture
local FAR = 62
-- Where they stand around the cradle: never between it and the camera.
local PLACES = { math.rad(38), math.rad(112), math.rad(172) }

function Crew.new(ctx: Any, cradle: CFrame)
	return setmetatable(
			{ _ctx = ctx, _cradle = cradle, _list = {}, _time = 0, _rng = Rng.new() },
			Crew
		) :: Any
end

function Crew:_spot(one: Any, back: number): Vector3
	local r = 3.7 + 0.45 * one.body.height + back
	return (self._cradle * CFrame.new(math.cos(one.angle) * r, 0, math.sin(one.angle) * r)).Position
end

function Crew:Come()
	local pets = self._ctx:Get("Pets")
	if not pets or not pets.Lines or not pets.Borrow then
		return
	end
	local near = {}
	for _, line in pets:Lines() do
		local body = line ~= self._not and pets:Body(line)
		if body and body.height < TALL then
			local far = (body.place.Position - self._cradle.Position).Magnitude
			if far < FAR then
				table.insert(near, { line = line, far = far })
			end
		end
	end
	table.sort(near, function(a, b)
		return a.far < b.far
	end)
	for _, who in near do
		if #self._list >= MOST then
			break
		end
		local body = pets:Borrow(who.line, "eggs")
		if body then
			local one = { line = who.line, body = body, angle = PLACES[#self._list + 1], calm = 0 }
			table.insert(self._list, one)
			body:LookAt(self._cradle.Position + Vector3.new(0, 2, 0))
			self:_creep(one, 0.4)
		end
	end
end

function Crew:_creep(one: Any, back: number)
	local body = one.body
	one.busy = true
	body:WalkTo(self:_spot(one, back), { speed = "run", face = self._cradle.Position }):Then(function()
		one.busy = false
		if not one.gone and not body.gone then
			body:Do("peek", { seconds = 1.4 })
		end
	end)
end

function Crew:_give(one: Any)
	if not one.gone then
		one.gone = true
		local pets = self._ctx:Get("Pets")
		if pets then
			pets:GiveBack(one.line)
		end
	end
end

-- Her own sister is in there: she belongs to Pets now.
function Crew:Without(line: string)
	self._not = line
	for index, one in table.clone(self._list) do
		if one.line == line then
			table.remove(self._list, index)
			self:_give(one)
		end
	end
end

function Crew:Startle(level: number)
	for index, one in self._list do
		local body = one.body
		if body.gone or one.chase then
			continue
		end
		one.busy = true
		one.calm = 0.75 + 0.2 * index
		if level >= 4 then
			body:Do("cheer")
			one.calm = math.huge
			continue
		end
		body:Do("jump", {
			to = self:_spot(one, 1.2 + 0.7 * level),
			height = 1.2 + 0.5 * level,
			seconds = 0.42,
			face = self._cradle.Position,
		})
	end
end

-- Something rolls away: the first one runs after it.
function Crew:Chase(toy: Any)
	local one = self._list[1]
	if one and not one.body.gone then
		one.chase = toy
		one.next = 0
	end
end

function Crew:Fetch(at: Vector3): Any
	local best, far = nil, math.huge
	for _, one in self._list do
		local away = (one.body.place.Position - at).Magnitude
		if not one.body.gone and not one.chase and away < far then
			best, far = one, away
		end
	end
	if not best then
		return nil
	end
	best.calm = math.huge
	local body = best.body
	-- She stops behind it, so that the push goes home.
	local way = (at - self._cradle.Position) * Vector3.new(1, 0, 1)
	local spot = at + way.Unit * (1.4 + 0.35 * body.height)
	body:WalkTo(Vector3.new(spot.X, self._cradle.Y, spot.Z), { speed = "run", face = self._cradle.Position })
	return body
end

function Crew:Calm(body: Any)
	for _, one in self._list do
		if one.body == body then
			one.calm = 0.7
		end
	end
end

function Crew:Dance()
	for index, one in self._list do
		if not one.body.gone and not one.chase then
			one.calm = 2.4 + 0.2 * index
			one.body:Do("dance", { seconds = 2.2 })
		end
	end
end

function Crew:Step(dt: number)
	self._time += dt
	for _, one in self._list do
		if one.body.gone then
			continue
		end
		if one.chase then
			one.next -= dt
			if one.next <= 0 and not one.caught then
				one.next = 0.35
				local at = one.chase:At()
				local way = (at - one.body.place.Position) * Vector3.new(1, 0, 1)
				if way.Magnitude < 1.8 + one.body.height * 0.4 then
					one.caught = true
					one.body:Do("proud")
					self._ctx.Stage.Fx:Burst("hearts", one.body:Anchor("head"), { size = 0.7 })
				else
					one.body:WalkTo(Vector3.new(at.X, self._cradle.Y, at.Z), { speed = "run" })
				end
			end
		elseif one.calm > 0 and one.calm < math.huge then
			one.calm -= dt
			if one.calm <= 0 then
				self:_creep(one, 0.2)
			end
		end
	end
end

function Crew:Home()
	for _, one in self._list do
		self:_give(one)
	end
	table.clear(self._list)
end

return Crew
