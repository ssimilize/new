--[[
	Lamp, client: way 14. One thing more stands in my yard than I have put there. It does whatever the others do; only when the ground shakes and
	they all hop, two arms come out from under it and hold on.

	Store     profile.Odd.lamp        Told   shake, mine (src/server/Lamp.luau)
	Asks      Home: Yard, and of it Fresh and Forget, as for a piece the server does not know yet; so nobody builds on it either
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Config = require(ReplicatedStorage.Systems.Odd.Config)

local LAMP = Config.LAMP
local V3, UP = Vector3.new, Vector3.yAxis

local Lamp = {}
Lamp.__index = Lamp

function Lamp.new(shelf: any): any
	local self =
		setmetatable({ shelf = shelf, row = false, clings = 0, quiver = 0, out = 0, time = 0 }, Lamp) :: any
	shelf.ctx.Store:Watch("profile.Odd.lamp", function(now)
		local old = self.row
		self.row = now or false
		if
			not (old and now and old.recipe == now.recipe and old.x == now.x and old.z == now.z)
			and not self.show
		then
			self:_drop()
		end
	end)
	return self
end

function Lamp:_yard(): any
	local Home = self.shelf.ctx:Get("Home")
	return Home and Home:Yard()
end

function Lamp:_drop()
	local piece, yard = self.piece, self.yard
	self.piece, self.yard, self.clings = nil, nil, 0
	if piece and yard and not piece.gone and yard == self:_yard() then
		yard:Forget(piece)
	end
	self:_let()
end

-- Hands and button away.
function Lamp:_let()
	for _, name in { "hands", "peep" } do
		if self[name] then
			self[name]:Destroy()
			self[name] = nil
		end
	end
	if self.offer then
		self.offer()
		self.offer = nil
	end
	self.out = 0
end

function Lamp:_holds(dt: number)
	local shelf, piece, row = self.shelf, self.piece, self.row
	local tall = Big.SIZES[row.size + 1].studs
	self.clings -= dt
	if self.clings <= 0 then
		self:_let()
		return
	end
	self.out = math.min(1, self.out + dt * 5)
	local spring = 1 - (1 - self.out) ^ 2 * math.cos(self.out * 6)
	local me = shelf.Mount():Place().Position
	local at = piece.At.Position
	local way = V3(me.X - at.X, 0, me.Z - at.Z)
	local face = if way.Magnitude > 0.2 then way.Unit else Vector3.zAxis
	local shiver = 0.035 * math.sin(self.time * 42) * math.min(1, self.clings)
	local frame = CFrame.lookAlong(at, -face) * CFrame.Angles(0, shiver, 0)
	local wide = math.clamp(math.max(tall * 0.34, (piece.Size or tall) * 0.24), 0.7, 24) * spring
	self.hands = self.hands or shelf.Thing("odd/hands")
	self.hands:At(frame, wide)
	if row.shakes >= LAMP.giggles then
		self.peep = self.peep or shelf.Thing("odd/peep")
		self.peep:At(frame, wide * (1 + 0.05 * math.sin(self.time * 5)))
	end
	self.quiver -= dt
	if self.quiver <= 0 then
		self.quiver = 0.16
		piece:Kick("all", "roll", if math.sin(self.time * 40) > 0 then 9 else -9)
	end
	local Hud = shelf.Hud()
	if not self.offer and Hud then
		self.offer = Hud:Offer("oddLamp", {
			icon = "hand",
			at = function(): Vector3?
				return piece.At.Position
			end,
			up = 3 + tall * 0.5,
			reach = LAMP.reach + tall / 2,
			order = 6,
			fn = function()
				task.spawn(function()
					shelf.ctx.Net:Request("Tap", {})
				end)
			end,
		})
	end
end

function Lamp:Step(dt: number)
	self.time += dt
	local show = self.show
	if show then
		self:_jumps(show, dt)
	end
	if not self.row then
		return
	end
	local yard = self:_yard()
	if self.piece and (self.yard ~= yard or self.piece.gone) then
		self.piece, self.yard = nil, nil
		self:_let()
	end
	if yard and not self.piece and not show then
		local row = self.row
		self.yard = yard
		self.piece = yard:Fresh(
			row.recipe,
			{ recipe = row.recipe, x = row.x, z = row.z, turn = row.turn, size = row.size }
		)
	end
	if self.piece and self.clings > 0 then
		self:_holds(dt)
	end
end

function Lamp:Told(news: any)
	local shelf, ctx = self.shelf, self.shelf.ctx
	if news.what == "shake" and self.piece then
		self.clings = LAMP.clings
		ctx.Stage.Ground:Jolt(shelf.Mount():Place().Position, 0.8)
		local yard = self.yard
		for _, piece in yard.pieces do
			piece:Kick("all", "up", 1.2 + piece.Size * 0.18)
		end
		if news.shakes >= LAMP.giggles then
			shelf.Sound("giggle", self.piece.At.Position, { pitch = 1.5 })
		end
	elseif news.what == "mine" then
		local size = if self.row then self.row.size else 1
		local at = if self.piece then self.piece.At else shelf.Mount():Place()
		self.show = {
			at = at.Position,
			t = 0,
			tall = math.clamp(Big.SIZES[size + 1].studs * 0.7, 2.5, 16),
			line = news.line,
			stuff = news.stuff,
		}
		self:_drop()
	end
end

-- It lets go of the ground and of being a lamp: up, once around itself, down, and it laughs.
function Lamp:_jumps(show: any, dt: number)
	local shelf = self.shelf
	if not show.guest then
		show.guest = shelf.Guest({ line = show.line, stuff = show.stuff, tall = show.tall, own = true })
		shelf.ctx.Stage.Fx:Burst("poof", show.at + UP * show.tall / 2, { size = 0.8 + show.tall * 0.12 })
		shelf.ctx.Stage.Fx:Burst("confetti", show.at + UP * show.tall, { size = 1.2 })
		shelf.Sound("poof", show.at)
		shelf.Sound("surprised", show.at)
	end
	local before = show.t
	show.t += dt
	local me = shelf.Mount():Place().Position
	local face = math.atan2(-(me.X - show.at.X), -(me.Z - show.at.Z))
	local u = math.clamp(show.t / 0.9, 0, 1)
	local high = math.sin(u * math.pi) * show.tall * 1.1
	show.guest:Place(CFrame.new(show.at + UP * high) * CFrame.Angles(0, face + (1 - u) * 2 * math.pi, 0))
	if before < 0.9 and show.t >= 0.9 then
		show.guest.critter:Squash(0.5)
		show.guest:Do("wave")
		shelf.Sound("giggle", show.at, { pitch = 1.3 })
	end
	if show.t > LAMP.comes + 0.1 then
		show.guest:Destroy()
		self.show = nil
	end
end

function Lamp:Destroy()
	self:_drop()
	if self.show and self.show.guest then
		self.show.guest:Destroy()
	end
	self.show = nil
end

return Lamp
