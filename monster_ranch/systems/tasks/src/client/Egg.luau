--[[
	The lost egg of the day: in one of the six mouse holes of each land (Rules.egg) it lies behind the last door, sleeps, and shakes when
	somebody comes. Whoever goes out past it has it behind her from then on: the server gives it (Nests, way lostEgg), and there it hops.

		Egg.new(shelf, place, at) -> egg | nil       nil: it lies somewhere else today, or it has gone with her already
		egg:Step(dt), egg:Destroy()
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Rules = require(ReplicatedStorage.Systems.Tasks.Rules)

local CF, TURN = CFrame.new, CFrame.Angles
local HIGH = 1.5 -- studs from the ground to its middle
local NEAR = 16 -- studs from which it hears her
local BEAT = 1.1 -- seconds from one shake to the next

local Egg = {}
Egg.__index = Egg

function Egg.new(shelf: any, place: any, at: CFrame): any
	local store, now = shelf.ctx.Store, shelf.Now()
	local taken = store:Get("profile.Tasks.eggs." .. place.land)
	if Rules.egg(place.land, now) ~= place.id or taken == Calendar.day(now) then
		return nil
	end
	return setmetatable(
		{ shelf = shelf, at = at, time = 0, model = shelf.Kit:Put("nest/egg", at * CF(0, HIGH, 0)) },
		Egg
	)
end

function Egg:Step(dt: number)
	self.time += dt
	local near = (self.shelf.Mount:Place().Position - self.at.Position).Magnitude < NEAR
	local before, t = self.beat or 0, self.time % BEAT
	self.beat = math.floor(self.time / BEAT)
	local shake = if near then math.exp(-t * 5) else 0
	if near and self.beat ~= before then
		self.shelf.Stage.Sound:Play("squeak", { at = self.at.Position, pitch = 1.5, volume = 0.5 })
	end
	-- asleep it breathes; when it hears her it hops on the spot
	self.model:PivotTo(
		self.at
			* CF(0, HIGH + 1.2 * shake * math.abs(math.sin(t * 9)), 0)
			* TURN(0, self.time * 0.2, 0.05 * math.sin(self.time * 1.7) + 0.3 * shake * math.sin(t * 24))
	)
end

function Egg:Destroy()
	self.shelf.Kit:Drop(self.model)
end

return Egg
