--[[
	Guest: whoever plays with a piece, a pet or the player, with the same few verbs, so an act is written once.

		guest.Kind  "player" | "pet"      guest.Studs  height       guest.Body  the critter, or nil
		guest:At() -> Vector3  feet       guest:Near(piece) -> on or beside it. A finger may touch a piece from afar:
		                                  then the verbs below do nothing and the piece plays alone
		guest:Fling(studs)                up into the air and down again where it was
		guest:Leap(to, height, seconds, done)      lands there
		guest:Ride(fn, seconds, { act, out, done })  fn(share, t) -> CFrame of the feet, every frame; out = where it gets
		                                  off. The player gets off by walking away
		guest:Do(act, seconds)            acts of Critters; the player's body has a few of them (Pose)
		guest:Turn(target)                looks there
		guest:Hat(recipe, seconds)        wears it for a while
		guest:Free()                      ends what it is in the middle of

	All of these are in the size the piece was made in (Piece, at the end of its header): so is Studs.
]]

local Guest = {}
-- `tall` is how large it is in the world, Studs how large it is for the piece it plays with.
function Guest.__index(self: any, key: string): any
	if key == "Studs" then
		local piece = rawget(self, "piece")
		return rawget(self, "tall") / (if piece then piece.Scale else 1)
	end
	return Guest[key]
end

local GRAVITY = 196.2
-- Only the player has these; a pet simply is on her feet.
local FEET = { stand = true, run = true }

function Guest.pet(stage: any, body: any): any
	return setmetatable({ Kind = "pet", tall = body.height, Body = body, stage = stage, close = true }, Guest)
end

function Guest.player(stage: any): any
	return setmetatable({ Kind = "player", tall = 5, stage = stage, close = nil }, Guest)
end

local function parts(self: any): (any, any)
	local character = self.stage.ctx.Player.Character
	local root = character and character.PrimaryPart
	return root, character and character:FindFirstChildOfClass("Humanoid")
end

local function up(root: any, humanoid: any): number
	return (if humanoid then humanoid.HipHeight else 2) + root.Size.Y / 2
end

function Guest:_feet(): Vector3
	if self.Body then
		return self.Body.place.Position
	end
	local root, humanoid = parts(self)
	return if root then root.Position - Vector3.new(0, up(root, humanoid), 0) else Vector3.zero
end

function Guest:At(): Vector3
	return if self.piece then self.piece:In(self:_feet()) else self:_feet()
end

local function out(self: any, where: any): any
	return if self.piece then self.piece:Out(where) else where
end

function Guest:Near(piece: any): boolean
	if self.Body then
		return not self.Body.gone
	end
	local root = parts(self)
	if not root or self.stage.away() then
		return false
	end
	local way = (self:_feet() - piece.At.Position) * Vector3.new(1, 0, 1)
	return way.Magnitude < piece.Size * piece.Scale + 3.5
end

function Guest:Turn(target: any)
	if self.Body then
		self.Body:Face(if typeof(target) == "Vector3" and self.piece then self.piece:Out(target) else target)
	end
end

function Guest:Do(act: string, seconds: number?): any
	if self.Body then
		if not self.Body.gone and not FEET[act] then
			return self.Body:Do(act, { seconds = seconds })
		end
	elseif self.piece and self:Near(self.piece) then
		self.stage.pose(act, seconds)
	end
	return nil
end

function Guest:Fling(studs: number)
	studs *= if self.piece then self.piece.Scale else 1
	if self.Body then
		local body = self.Body
		if not body.gone then
			local high = studs * math.clamp(4 / math.max(1, body.height), 0.4, 1.5)
			body:Do("jump", {
				to = body.place.Position,
				height = high,
				seconds = 0.35 + 0.18 * math.sqrt(high),
				crouch = 0.05,
			})
		end
		return
	end
	local root = parts(self)
	if root and self.piece and self:Near(self.piece) then
		local v = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(v.X, math.sqrt(2 * GRAVITY * studs), v.Z)
	end
end

-- Off the ride, wherever it is just now.
local function getOff(self: any, cut: boolean)
	local ride = self.ride
	if not ride then
		return
	end
	self.ride = nil
	ride.stop()
	if self.Body then
		if not self.Body.gone then
			self.Body:Stop()
			local at = self.Body.place
			local ground = ride.piece.At.Y
			if ride.out or at.Y > ground + 0.5 then
				local to = ride.out or Vector3.new(at.X, ground, at.Z)
				if cut then
					self.Body:Place(CFrame.new(at.X, ground, at.Z) * at.Rotation)
				else
					self.Body:Do("jump", { to = to, height = 2, seconds = 0.6, crouch = 0 })
				end
			end
		end
	else
		self.stage.pose(nil)
		local root, humanoid = parts(self)
		if humanoid then
			humanoid.PlatformStand = false
		end
		if root then
			root.AssemblyAngularVelocity = Vector3.zero
			root.AssemblyLinearVelocity = if cut then Vector3.zero else Vector3.new(0, 30, 0)
			local _, yaw = root.CFrame:ToOrientation()
			local to = if ride.out and not cut
				then ride.out + Vector3.new(0, up(root, humanoid) + 1, 0)
				else root.Position
			root.CFrame = CFrame.new(to) * CFrame.Angles(0, yaw, 0)
		end
	end
	if ride.done then
		ride.done(cut)
	end
end

function Guest:Ride(fn: (number, number) -> CFrame, seconds: number, options: any?)
	local o = options or {}
	local piece = self.piece
	if not piece or not self:Near(piece) then
		return
	end
	self:Free()
	if self.Body and self.Studs > 9 then
		self:Do(if o.act and not FEET[o.act] then o.act else "hop", math.min(seconds, 2.5)) -- too big for the seat
		return
	end
	local ride: any = { out = o.out and out(self, o.out), done = o.done, piece = piece }
	self.ride = ride
	local from = self:_feet()
	if self.Body then
		self.Body:Stop()
		if o.act and not FEET[o.act] then
			self.Body:Do(o.act)
		end
	else
		self.stage.pose(o.act or "sit")
	end
	ride.stop = piece:Run(seconds, function(share, t)
		if self.ride ~= ride then
			return
		end
		local cframe = out(self, fn(share, t))
		-- The first moment is a hop onto it, never a jump cut.
		local on = math.min(1, t / 0.25)
		if on < 1 then
			local lift = Vector3.new(0, 4 * on * (1 - on) * 1.5, 0)
			cframe = cframe.Rotation + from:Lerp(cframe.Position, on) + lift
		end
		if self.Body then
			if self.Body.gone then
				self.ride = nil
			else
				self.Body:Place(cframe)
			end
			return
		end
		local root, humanoid = parts(self)
		if not root or self.stage.away() then
			getOff(self, true)
			return
		end
		if humanoid then
			-- Whoever walked into it still holds the stick: that is no wish to leave. Letting go and pushing again is.
			local pushed = humanoid.MoveDirection.Magnitude > 0.5
			ride.free = ride.free or not pushed and t > 0.3
			if pushed and (ride.free or t > 1.6) then
				getOff(self, true)
				return
			end
			humanoid.PlatformStand = true
		end
		root.CFrame = cframe * CFrame.new(0, up(root, humanoid) * (if o.act == "lie" then 0.4 else 0.75), 0)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end, function()
		if self.ride == ride then
			getOff(self, false)
		end
	end)
end

function Guest:Leap(to: Vector3, height: number, seconds: number, done: (() -> ())?)
	if self.Body then
		if self.Body.gone then
			return
		end
		self.Body
			:Do("jump", {
				to = out(self, to),
				height = height * (if self.piece then self.piece.Scale else 1),
				seconds = seconds,
				crouch = math.min(0.2, seconds / 4),
			})
			:Then(function(handle)
				if done and not handle.Cut then
					done()
				end
			end)
		return
	end
	local from = self:At()
	local way = (to - from) * Vector3.new(1, 0, 1)
	local turn = if way.Magnitude > 0.1 then CFrame.lookAt(Vector3.zero, way).Rotation else CFrame.identity
	self:Ride(
		function(share)
			return turn + from:Lerp(to, share) + Vector3.new(0, 4 * height * share * (1 - share), 0)
		end,
		seconds,
		{ act = "fly", out = to, done = done and function(cut)
			if not cut then
				done()
			end
		end }
	)
end

function Guest:Hat(recipe: string, seconds: number)
	if self.Body then
		local body, Kit = self.Body, self.stage.ctx.World.Kit
		if body.gone or not Kit:Has(recipe) then
			return
		end
		local thing = Kit:Put(
			recipe,
			body.place,
			{ parent = self.stage.folder, scale = math.max(0.3, body.height / 5), shadow = false }
		)
		local letGo = body:Attach(thing, "head")
		self.stage.later(seconds, function()
			letGo()
			Kit:Drop(thing)
		end)
	elseif self.piece and self:Near(self.piece) then
		self.stage.wear(recipe, seconds)
	end
end

function Guest:Free()
	getOff(self, true)
end

return Guest
