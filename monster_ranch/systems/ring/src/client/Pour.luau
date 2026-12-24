--[[
	Pour: my monster has sat down and the fight goes on (NUMBERS.md 22.4). A slide up on a friend's monster is a light out of my hand
	into hers, a loan like every other: she may be a body more at once. A light that climbs up her monster again and again shows how.

		local pour = Pour.new(ctx, show, fn(uid))      fn: one light to her, please
		pour:Take(input, by?) -> boolean               Big asks who takes this finger, key or trigger (Big:Fingers)
		pour:Step(dt)      pour:Destroy()
]]

local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local STEP = 32 -- points of a slide for one light, as in the meadow (big, Touch)
local THUMB = 30 -- points beside the body that still count
local WAIT, CLIMB, REST = 1.4, 0.9, 0.7 -- seconds until the sign comes, that it climbs, and between two

local Pour = {}
Pour.__index = Pour

function Pour.new(ctx, show, give: (string) -> ())
	local self =
		setmetatable({ ctx = ctx, show = show, give = give, t = 0, hold = nil, links = {} }, Pour) :: any
	table.insert(
		self.links,
		UserInputService.InputChanged:Connect(function(input)
			local hold = self.hold
			if
				hold
				and (
					input == hold.input
					or hold.mouse and input.UserInputType == Enum.UserInputType.MouseMovement
				)
			then
				while hold.y - input.Position.Y >= STEP do
					hold.y -= STEP
					self:_give(hold.uid)
				end
				hold.y = math.max(hold.y, input.Position.Y) -- down again costs nothing, and the next one up counts from there
			end
		end)
	)
	table.insert(
		self.links,
		UserInputService.InputEnded:Connect(function(input)
			if self.hold and self.hold.input == input then
				self.hold = nil
			end
		end)
	)
	return self
end

function Pour:_give(uid: string)
	self.done = true
	self.give(uid)
end

-- Whose monster is under this point of the screen, or beside it by less than a thumb?
function Pour:At(x: number, y: number): string?
	local camera, show = Workspace.CurrentCamera, self.show
	local best, near = nil, math.huge
	for _, person in show:Friends() do
		local fighter = person.fighter
		local low = camera:WorldToScreenPoint(show.stand:World(fighter.at))
		local high = camera:WorldToScreenPoint(show.stand:World(fighter.at + Vector3.new(0, fighter.tall, 0)))
		if low.Z > 0 then
			local tall = math.abs(low.Y - high.Y)
			local dx = math.max(0, math.abs(x - low.X) - tall * 0.5)
			local dy = math.max(0, y - math.max(low.Y, high.Y), math.min(low.Y, high.Y) - y)
			local away = math.sqrt(dx * dx + dy * dy)
			if away < THUMB and away < near then
				best, near = person.uid, away
			end
		end
	end
	return best
end

function Pour:Take(input: any, by: number?): boolean
	local friends = self.show:Friends()
	if #friends == 0 then
		return false
	elseif not input then -- a key or a trigger: the first of them, that is whose fight it is
		if (by or 0) > 0 then
			self:_give(friends[1].uid)
		end
		return true
	end
	local uid = self:At(input.Position.X, input.Position.Y)
	if uid then
		self.hold = {
			input = input,
			uid = uid,
			y = input.Position.Y,
			mouse = input.UserInputType == Enum.UserInputType.MouseButton1,
		}
	end
	return uid ~= nil
end

function Pour:_dark()
	if self.light then
		self.light:Stop()
		self.light = nil
	end
end

function Pour:Step(dt: number)
	local Big = self.ctx:Get("Big")
	local friend = self.show:Friends()[1]
	if not friend or self.done or self.hold or Big:Free() < 1 then
		self.t = 0
		self:_dark()
		return
	end
	self.t += dt
	local u = (self.t - WAIT) % (CLIMB + REST) / CLIMB
	if self.t < WAIT or u > 1 then
		self:_dark()
		return
	end
	if not self.light then
		self.light = Big.Glow and Big:Glow(0.1)
		if self.light then
			self.light:Tail(true)
		end
	end
	if self.light then
		local fighter = friend.fighter
		local at = fighter.at
			+ Vector3.new(
				-fighter.tall * 0.3,
				fighter.tall * (0.15 + 0.95 * u * (2 - u)),
				fighter.tall * 0.45
			)
		self.light:Put(self.show.stand:World(at), at.Magnitude * 0.03)
	end
end

function Pour:Destroy()
	for _, link in self.links do
		link:Disconnect()
	end
	self:_dark()
end

return Pour
