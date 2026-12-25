--[[
	Gift: what lies beside the door after the first house: a present that cannot keep still. A touch, and four bricks with sleepy faces hop
	out and stand in a row, a kitten, a horse, and two small ones that look up. What they do is chain's.

		local gift = Gift.new(ctx, yard)      an Extra of my own yard; reads profile.Home.bricks = false | { x, z } | true
]]

local Gift = {}
Gift.__index = Gift

local SCALE = 1.5
local V = Vector3.new

function Gift.new(ctx: any, yard: any): any
	return setmetatable({ ctx = ctx, yard = yard, clock = 0, look = 0, thing = nil, stop = nil }, Gift)
end

function Gift:_frame(): CFrame
	return self.yard:Frame({ x = self.spot.x, z = self.spot.z, turn = 0 })
end

function Gift:_open()
	local ctx, yard = self.ctx, self.yard
	if self.busy then
		return
	end
	self.busy = true
	local from = self:_frame().Position
	local ok, news = ctx.Net:Request("Unwrap", {})
	self.busy = false
	if not ok then
		ctx.UI.Toast({ Text = tostring(news), Icon = "gift", Kind = "bad" })
		return
	end
	self:_drop()
	ctx.Stage.Fx:Burst("confetti", from + V(0, 3, 0), { size = 2.5 })
	ctx.Stage.Sound:Play("unlock", { at = from })
	ctx.Stage.Buzz("medium")
	for index, slot in news.slots do
		yard.later(0.25 + index * 0.18, function()
			local piece = yard.pieces[slot]
			if piece then
				piece:Kick("all", "up", 3 + piece.Size)
				piece:Sound("pop", 0.8 + index * 0.12)
				piece:Burst("dust", nil, { size = 1 })
			end
		end)
	end
end

function Gift:_drop()
	if self.stop then
		self.stop()
		self.stop = nil
	end
	if self.thing then
		self.ctx.World.Kit:Drop(self.thing)
		self.thing = nil
	end
	self.spot = nil
end

-- Where its button hangs: low over the ribbon, on the side away from her. Nobody unwraps it from inside a house.
function Gift:_beside(): Vector3?
	local yard, camera = self.yard, workspace.CurrentCamera
	if not self.spot or yard.room.here then
		return nil
	end
	local at, me = self:_frame().Position, yard.me()
	local right = if camera then camera.CFrame.RightVector * V(1, 0, 1) else V(1, 0, 0)
	local side = if me and right:Dot(at - me) < 0 then -1 else 1
	return at + V(0, 2.4, 0) + right * side * 2.6
end

function Gift:_sync()
	local spot = self.ctx.Store:Get("profile.Home.bricks")
	if type(spot) ~= "table" or type(spot.x) ~= "number" then
		self:_drop()
		return
	elseif self.thing then
		return
	end
	local ctx = self.ctx
	self.spot = { x = spot.x, z = spot.z }
	self.since = self.clock
	self.thing =
		ctx.World.Kit:Put("toon/home_present", self:_frame(), { parent = self.yard.folder, scale = SCALE })
	ctx.Stage.Sound:Play("pop", { at = self:_frame().Position })
	local Hud = ctx:Get("Hud")
	if Hud then
		self.stop = Hud:Offer("home.bricks", {
			icon = "gift",
			at = function()
				return self:_beside()
			end,
			x = self:_frame().X,
			z = self:_frame().Z,
			reach = 14,
			order = 5,
			new = true,
			fn = function()
				task.spawn(function()
					self:_open()
				end)
			end,
		})
	end
end

function Gift:Step(dt: number)
	self.clock += dt
	self.look -= dt
	if self.look <= 0 then
		self.look = 0.3
		self:_sync()
	end
	if self.thing then
		-- Every two seconds something in there hops.
		local t = (self.clock - self.since) % 2.1
		local up = if t < 0.4 then math.sin(t / 0.4 * math.pi) else 0
		self.thing:PivotTo(
			self:_frame() * CFrame.new(0, up * 1.4, 0) * CFrame.Angles(0, 0, math.sin(t * 24) * 0.09 * up)
		)
	end
end

function Gift:Destroy()
	self:_drop()
end

return Gift
