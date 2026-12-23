--[[
	Vista: what one sees of the other worlds from the ranch. The real ones are hidden behind the ceiling of the first, so
	eight small ones stand in the sky far behind the tower, one above the other, each smaller and paler than the one
	below, up to the Moon: that is where the way leads. At the bang they rush up and are gone.

		local vista = Vista.new(ctx)    vista:At(plot)   vista:Come()   vista:Leave()   vista:Step(dt)   vista:Destroy()
]]

local replicated = game:GetService("ReplicatedStorage")
local WorldList = require(replicated.Content.Worlds).List

type Any = any

local FAR = 900 -- studs from the plot
local AWAY = 1.1 -- seconds until they are gone

local Vista = {}
Vista.__index = Vista

function Vista.new(ctx: Any): Any
	return setmetatable({ _ctx = ctx, _plot = nil, _things = {}, _leaving = nil }, Vista)
end

function Vista:At(plot: CFrame)
	self._plot = plot
end

-- Where the world with this number stands, seen from the plot: a curl to the right of the tower.
local function spot(index: number): (CFrame, number)
	local share = (index - 2) / 7
	local turn = -math.rad(27 + 9 * math.sin(share * math.pi * 2))
	local rise = math.rad(9 + 38 * share ^ 0.85)
	local far = FAR
	local at = CFrame.Angles(0, turn, 0) * CFrame.Angles(rise, 0, 0) * CFrame.new(0, 0, -far)
	return CFrame.new(at.Position) * CFrame.Angles(0, math.pi + turn + index, 0),
		if index == #WorldList then 4.4 else 4.2 - 1.9 * share
end

function Vista:Come()
	if not self._plot or #self._things > 0 and not self._leaving then
		return
	end
	self:_clear()
	local Kit, Life = self._ctx.World.Kit, self._ctx.World.Life
	local haze = WorldList[1].sky.haze
	for index = 2, #WorldList do
		local id = WorldList[index].id
		if Kit:Has(id .. "/plain_isle") then
			local at, scale = spot(index)
			local cframe = self._plot * at
			local colour = Color3.new(1, 1, 1):Lerp(haze, 0.25)
			for k, piece in { "/plain_isle", "/plain_thing", "/plain_thing" } do
				local offset = if k == 1
					then CFrame.identity
					else CFrame.new((k - 2.6) * 9 * scale, 0.8 * scale, (k - 2.4) * 5 * scale)
				local size = scale * (if k == 1 then 1 elseif k == 2 then 1.25 else 0.8)
				local thing =
					Kit:Put(id .. piece, cframe * offset, { scale = size, shadow = false, colour = colour })
				table.insert(self._things, {
					thing = thing,
					home = cframe * offset,
					life = Life:Add(thing, { bob = 5, period = 14, phase = index * 0.13, far = 2000 }),
				})
			end
		end
	end
end

function Vista:Leave()
	if #self._things > 0 and not self._leaving then
		self._leaving = 0
		for _, one in self._things do
			one.life:Stop()
		end
	end
end

function Vista:_clear()
	for _, one in self._things do
		one.life:Stop()
		self._ctx.World.Kit:Drop(one.thing)
	end
	self._things = {}
	self._leaving = nil
end

function Vista:Step(dt: number)
	local time = self._leaving
	if not time then
		return
	end
	time += dt
	self._leaving = time
	if time >= AWAY then
		self:_clear()
		return
	end
	local share = time / AWAY
	for _, one in self._things do
		one.thing:PivotTo(one.home + Vector3.new(0, 1400 * share * share, 0))
	end
end

function Vista:Destroy()
	self:_clear()
end

return Vista
