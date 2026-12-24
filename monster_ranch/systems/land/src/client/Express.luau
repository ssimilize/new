--[[
	Express: the train on the dog's back as one sees it (when and where: shared/Express). Four sheep ride in it, a duck drives; one
	sheep sits the wrong way round and does not mind. A bell before it leaves, a cloud on every beat. pose: how far the dog is from
	where he lies (Hound.Pose): when he gets up, the train goes on driving.

		Express.new(ctx) -> express      express:Step(now, beat, eye, pose)      express:Car(index) -> Model      express:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Dog = require(ReplicatedStorage.Systems.Land.Dog)
local Way = require(ReplicatedStorage.Systems.Land.Express)

local SEEN, HEARD = 1100, 260 -- studs from the dog's middle, from the engine
local TINTS = {
	Color3.fromRGB(92, 198, 255),
	Color3.fromRGB(255, 210, 63),
	Color3.fromRGB(255, 143, 194),
	Color3.fromRGB(139, 227, 106),
}
local STRANGE = 3 -- the sheep that looks the other way
local S = Way.SCALE

local Express = {}
Express.__index = Express

function Express.new(ctx: any)
	local Kit = ctx.World.Kit
	local self =
		setmetatable({ _ctx = ctx, _kit = Kit, _cars = {}, _sheep = {}, _puffed = 0, _rang = false }, Express)
	self._cars[0] = Kit:Put("toon/engine", Way.car(0, 0), { scale = S, shadow = true })
	for i = 1, Way.CARS do
		self._cars[i] = Kit:Put("toon/wagon", Way.car(0, i), { scale = S, colour = TINTS[i], shadow = true })
		self._sheep[i] = Kit:Put("toon/sheep", Way.car(0, i), { scale = 0.8 })
	end
	self._duck = Kit:Put("toon/duck", Way.car(0, 0), { scale = 0.62 })
	return self
end

function Express:Car(index: number): any
	return self._cars[index]
end

function Express:Step(now: number, beat: number, eye: Vector3, pose: CFrame)
	if (eye - Vector3.new(Dog.X, 50, Dog.Z)).Magnitude > SEEN then
		return
	end
	local _, forward, waits = Way.now(now)
	local drives = waits == 0
	local first = pose * Way.car(now, 0)
	local near = (eye - first.Position).Magnitude < HEARD
	for i, car in self._cars do
		local at = pose * Way.car(now, i)
		-- On every beat the whole train goes chuff, one wagon after the other.
		local bounce = if drives then 0.22 * math.abs(math.sin((beat - i * 0.25) * math.pi)) else 0
		at *= CFrame.new(0, bounce, 0)
		car:PivotTo(at)
		local sheep = self._sheep[i]
		if sheep then
			-- At the end they hop round, to look where it goes.
			local turn = if forward then 0 else math.pi
			local hop = if drives then 1.1 * math.abs(math.sin((beat - i * 0.25) * math.pi)) else 0
			if not drives then
				local k = math.clamp((waits - 1.5 - i * 0.35) / 0.5, 0, 1) -- 1: not yet, 0: done
				hop = 9 * k * (1 - k)
				turn += math.pi * k
			end
			if i == STRANGE then
				turn += math.pi
			end
			sheep:PivotTo(
				at
					* CFrame.new(0, 3.3 * S + 0.6 + hop, 0)
					* CFrame.Angles(0, turn + 0.25 * math.sin(beat * 0.7 + i), 0)
			)
		elseif i == 0 then
			self._duck:PivotTo(
				at
					* CFrame.new(0, 15.4 * S + 0.4, -6 * S)
					* CFrame.Angles(0, (if forward then 0 else math.pi) + 0.4 * math.sin(beat * 0.4), 0)
			)
		end
	end
	if near and drives and math.floor(beat) ~= self._puffed then
		self._ctx.Stage.Fx:Burst("step", first * CFrame.new(0, 20 * S, 5 * S), { size = 1.7 })
		if math.floor(beat) % 2 == 0 then
			self._ctx.Stage.Sound:Play("whoosh", { at = first.Position, volume = 0.12, pitch = 1.7 })
		end
	end
	self._puffed = math.floor(beat)
	local rings = not drives and waits < 1.2
	if near and rings and not self._rang then
		self._ctx.Stage.Sound:Play("bell", { at = first.Position, volume = 0.5 })
	end
	self._rang = rings
end

function Express:Destroy()
	for _, car in self._cars do
		self._kit:Drop(car)
	end
	for _, sheep in self._sheep do
		self._kit:Drop(sheep)
	end
	self._kit:Drop(self._duck)
end

return Express
