--[[
	Swing, client: a rope with a loop at its end that hangs where a story has ended: from the washing line in Toon, from the needle in Plush.
	One bites into the loop, pumps with the thumb, and lets go with jump: she flies as fast as she was. The rules: shared/Swing; the server
	only lends her the speed (server/Swings).

		local swing = Swing.new(ctx, parent, { land, recipe, colour, scale? })
		swing:Step(dt, on, feet)        on = it hangs there now
		swing:On() -> boolean           she is on it          swing:Off()   she lets go
		swing:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Rules = require(ReplicatedStorage.Systems.Story.Swing) :: any
local Bits = require(script.Parent.Bits)
local Hands = require(script.Parent.Hands)

local V = Vector3.new
local PIECES = 7
local GRASPS = 0.25 -- seconds until she hangs in it
local HOLDS = 0.35 -- the press that brought her here is not the one that lets go
local AGAIN = 20 -- seconds after which the server is asked again for the speed
local BITE = 0.8 -- her mouth, share of her height

local Swing = {}
Swing.__index = Swing

function Swing.new(ctx: any, parent: Instance, look: any): any
	local row = Config.SWINGS[look.land]
	local ground = ctx:Get("Land"):Height(row.x, row.z)
	local self = setmetatable({
		ctx = ctx,
		parent = parent,
		look = look,
		row = row,
		top = V(row.x + (row.dx or 0), ground + row.up, row.z + (row.dz or 0)),
		rope = Rules.new(row.long),
		hands = Hands.new(ctx),
		things = Bits.things(ctx.World.Kit, parent),
		time = 0,
	}, Swing) :: any
	self.press = UserInputService.JumpRequest:Connect(function()
		if self.rides and self.rides.t > HOLDS then
			self:Off()
		end
	end)
	return self
end

function Swing:On(): boolean
	return self.rides ~= nil
end

function Swing:_thumb(): (number, number)
	local character = self.ctx.Player.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	local way = human and human.MoveDirection
	return if way then way.X else 0, if way then way.Z else 0
end

function Swing:_bites()
	local Mount = self.ctx:Get("Mount")
	local seen = Mount and Mount:Seen(self.ctx.Player.UserId)
	local row = self.row
	local far = seen and V(seen.at.X - row.x, 0, seen.at.Z - row.z).Magnitude
	-- The answer took a moment: she may be a house by now, somebody else may have her, or she has walked on.
	if not seen or self.rides or not self.shows or far > row.r + 8 or Mount:Size() > 1 or Mount:Busy() then
		return
	end
	local mouth = seen.at + V(0, seen.tall * BITE, 0) - self.top
	local v = seen.velocity
	if V(v.X, 0, v.Z).Magnitude < 24 then -- from standing she gets a push, the way she looks
		local look = Mount:Place().LookVector
		v = V(look.X, 0, look.Z) * 38
	end
	self.rope:Set(mouth.X, mouth.Y, mouth.Z, v.X, 0, v.Z)
	self.rides = { t = 0, from = seen.at, asked = 0, side = 1, high = 0 }
	self.ctx.Stage.Sound:Play("flick", {})
	self.ctx.Stage.Sound:Play("creak", { at = self.top })
end

function Swing:Off()
	if not self.rides then
		return
	end
	self.rides = nil
	local Mount, Stage = self.ctx:Get("Mount"), self.ctx.Stage
	local seen = Mount and Mount:Seen(self.ctx.Player.UserId)
	if seen then
		local vx, vy, vz = self.rope:Off()
		Mount:Fling(vy, vx - seen.velocity.X, vz - seen.velocity.Z)
		Stage.Sound:Play("whoosh", { at = seen.at })
		Stage.Fx:Burst("stars", seen.at, { size = 2 })
	end
end

function Swing:_ride(dt: number)
	local rides, rope = self.rides, self.rope
	local Mount, Stage = self.ctx:Get("Mount"), self.ctx.Stage
	local seen = Mount and Mount:Seen(self.ctx.Player.UserId)
	if not seen or Mount:Busy() then
		self.rides = nil
		return
	elseif Mount:Size() > 1 then -- a house: the rope lets go of her
		self:Off()
		return
	end
	rides.t += dt
	if rides.t - rides.asked > AGAIN then
		rides.asked = rides.t
		task.spawn(function()
			self.ctx.Net:Request("Do", { id = "swing" })
		end)
	end
	local wx, wz = self:_thumb()
	rope:Step(dt, wx, wz)
	-- Each time through the lowest point it groans, higher the faster she is.
	local side = if rope.vy > 0 then 1 else -1
	if side ~= rides.side then
		rides.side = side
		if side > 0 then
			local fast = V(rope.vx, 0, rope.vz).Magnitude
			Stage.Sound:Play("creak", { at = self.top, pitch = 0.8 + fast / 160, volume = 0.7 })
			if fast > 70 then
				Stage.Sound:Play("whoosh", { at = seen.at, pitch = 0.8 + fast / 200 })
			end
		elseif rope:Lean() > 48 and rope:Lean() > rides.high + 4 then
			rides.high = rope:Lean()
			Stage.Sound:Play("giggle", { at = seen.at })
			Stage.Fx:Burst("sparkle", seen.at, { size = 3 })
		end
	end
	if dt > 0 then
		local hangs = self.top + V(rope.x, rope.y - seen.tall * BITE, rope.z)
		local to = rides.from:Lerp(hangs, math.min(1, rides.t / GRASPS))
		local v = (to - seen.at) / math.max(dt, 1 / 120)
		Mount:Fling(math.clamp(v.Y, -260, 170), v.X - seen.velocity.X, v.Z - seen.velocity.Z)
	end
end

function Swing:Step(dt: number, on: boolean)
	self.time += dt
	if not on then
		if self.shows then
			self:_clear()
		end
		return
	end
	self.shows = true
	local rope, row = self.rope, self.row
	if self.rides then
		self:_ride(dt)
	else
		rope:Step(dt, 0.12 * math.sin(self.time * 1.1), 0.05 * math.sin(self.time * 0.7)) -- there is always a little wind
		local calm = math.exp(-dt * 0.5)
		rope.vx, rope.vy, rope.vz = rope.vx * calm, rope.vy * calm, rope.vz * calm
	end
	local foot = self.top + V(rope.x, rope.y, rope.z)
	local down = (foot - self.top).Unit
	local scale = self.look.scale or 1
	if not self.line then
		self.line = Bits.rope(self.parent, self.look.colour, PIECES)
	end
	self.line:At(self.top, foot, { wide = 0.9 * scale, sag = 0 })
	-- The knot of the loop is its origin: turned over, it hangs.
	local side = down:Cross(V(0, 0, 1)).Unit
	self.things
		:Put("loop", self.look.recipe)
		:At(CFrame.fromMatrix(foot, side, down, side:Cross(down)), 0.62 * scale)
	local Mount = self.ctx:Get("Mount")
	local may = Mount ~= nil and not self.rides and Mount:Size() <= 1
	self.hands:Offer("swing_" .. self.look.land, may, function()
		return {
			icon = "hand",
			x = row.x,
			z = row.z,
			up = row.up - row.long + 3,
			reach = row.r - 4,
			order = 4,
			fn = function()
				self.hands:Do("swing", nil, function(ok)
					if ok then
						self:_bites()
					end
				end)
			end,
		}
	end)
end

function Swing:_clear()
	self.rides, self.shows = nil, false
	self.things:Clear()
	self.hands:Clear()
	if self.line then
		self.line:Destroy()
		self.line = nil
	end
end

function Swing:Destroy()
	self:_clear()
	self.press:Disconnect()
end

return Swing
