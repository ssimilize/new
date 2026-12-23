--[[
	Rider: the player's own body on a head, as the driver of their own pet or beside a friend.

		local rider = Rider.new(world)
		rider:Drive(line)      rider:With(user, mount)      rider:Trick(kind)      rider:End(quick)
		rider:Step(dt)
		rider.On    Live: nil | "drive" | "with"             rider.Mount    whom I sit on
		rider.Line  my own pet that carries me

	My phone moves my body; the server only hears who sits on whom, the others where she walks.
]]

local replicated = game:GetService("ReplicatedStorage")
local Live = require(replicated.Packages.Live)
local shared = replicated.Systems.Rides
local Config = require(shared.Config)
local Rules = require(shared.Rules)
local Spots = require(shared.Spots)

local Ask = require(script.Parent.Ask)
local Mount = require(script.Parent.Mount)

local Rider = {}
Rider.__index = Rider

local HIP = 1.1 -- from the seat to the middle of the body
local LEAP = 0.75

local function peek(value: any): any
	return Live.Untrack(function()
		return value()
	end)
end

function Rider.new(world: any)
	return setmetatable({
		world = world,
		On = Live.Value(nil :: string?),
		Asleep = Live.Value(false),
		Mount = nil :: any,
		Line = nil :: string?,
		moves = {} :: { [any]: boolean }, -- leaps down that are still in the air
	}, Rider)
end

function Rider:_human(): any
	local character = self.world.ctx.Player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

function Rider:_sit(on: boolean)
	local human = self:_human()
	if human then
		human.Sit = on
	end
end

function Rider:_up(mode: string, mount: any): boolean
	local ctx = self.world.ctx
	local root = self.world.root()
	if not root then
		return false
	end
	self.down = nil
	self.Mount, self.root = mount, root
	self.up = { from = root.CFrame, t = 0 }
	root.Anchored = true
	self.On(mode)
	self.Asleep(false)
	ctx.UI.Hud:Only("rides_ride", { "rides_ride", "Pets.Stars", "rides_cheer" })
	ctx.Stage.Sound:Play("jump")
	-- Room for her in the picture.
	local tall = mount.Body.height
	local player = ctx.Player
	self.zoom = { player.CameraMinZoomDistance, player.CameraMaxZoomDistance }
	player.CameraMaxZoomDistance = math.max(self.zoom[2], tall * 1.4 + 20)
	player.CameraMinZoomDistance = tall * 0.9 + 9
	return true
end

function Rider:Drive(line: string)
	local ctx = self.world.ctx
	local Pets = ctx:Get("Pets")
	if peek(self.On) or self.world.busy() or not Pets then
		return
	end
	local body = Pets:Borrow(line, "Rides")
	if not body then
		return
	end
	local mount = Mount.new(self.world, { body = body })
	if not self:_up("drive", mount) then
		Pets:GiveBack(line)
		return
	end
	self.Line, self.sent, self.told = line, 0, false
	body:Mood("happy")
	local mine = self.up
	task.spawn(function()
		local ok, answer = Ask(ctx, "Mount", { line = line }, 4)
		if not ok and self.Line == line and (self.up == mine or self.up == nil) then
			self:End()
			ctx.UI.Toast({ Text = answer or "Connection problem. Try again.", Icon = "paw", Kind = "bad" })
		end
	end)
end

function Rider:With(user: number, mount: any)
	if peek(self.On) or self.world.busy() then
		return
	end
	local ctx = self.world.ctx
	if not self:_up("with", mount) then
		return
	end
	self.host = user
	task.spawn(function()
		local ok, answer = Ask(ctx, "Climb", { user = user }, 4)
		if not ok and self.host == user then
			self:End()
			ctx.UI.Toast({ Text = answer or "Connection problem. Try again.", Icon = "paw", Kind = "bad" })
		end
	end)
end

function Rider:Trick(kind: string)
	if peek(self.On) ~= "drive" or self.up then
		return
	end
	self.Mount:Do(kind, if kind == "hop" then self.wish else nil)
	self.Asleep(kind == "nap")
	local ctx = self.world.ctx
	task.spawn(function()
		ctx.Net:Request("Trick", { kind = kind })
	end)
end

-- Down beside her. quick: at once, somebody else needs the body or the pet.
function Rider:End(quick: boolean?)
	local mode = peek(self.On)
	if not mode then
		return
	end
	local world, mount, root = self.world, self.Mount, self.root
	local ctx = world.ctx
	self.On(nil)
	self.Asleep(false)
	ctx.UI.Hud:Only("rides_ride", nil)
	ctx.Player.CameraMinZoomDistance = self.zoom[1]
	ctx.Player.CameraMaxZoomDistance = self.zoom[2]
	local place = mount.Body.place
	local to = Spots.free((place * CFrame.new(mount.Body.height * 0.4 + 3, 0, -1)).Position, Config.REACH)
	to = Vector3.new(to.X, place.Y, to.Z)
	if mode == "drive" then
		mount:Duck(false)
		mount:Stand()
		mount.Body:LookAt(nil)
		if mount.asleep then
			mount:Do("wake")
		end
		local Pets = ctx:Get("Pets")
		if Pets then
			Pets:GiveBack(self.Line)
		end
	end
	self.Mount, self.Line, self.host, self.up = nil, nil, nil, nil
	task.spawn(function()
		Ask(ctx, "Off", {}, 4)
	end)
	if not root.Parent then
		return
	end
	self:_sit(false)
	local _, yaw = place:ToOrientation()
	self.down = {
		root = root,
		from = root.CFrame,
		to = CFrame.new(to + Vector3.new(0, 3, 0)) * CFrame.Angles(0, yaw, 0),
		t = 0,
	}
	if quick then
		self:_land()
	end
end

function Rider:_land()
	local down = self.down
	self.down = nil
	if down and down.root.Parent then
		if not self.world.busy() then
			down.root.CFrame = down.to
		end
		down.root.AssemblyLinearVelocity = Vector3.zero
		down.root.Anchored = false
	end
end

local function steer(self: any, dt: number)
	local ctx, mount = self.world.ctx, self.Mount
	local body = mount.Body
	local way = self.world.wish()
	way = Vector3.new(way.X, 0, way.Z)
	local moves = way.Magnitude > 0.15
	self.wish = if moves then way.Unit else nil
	local at = body.place.Position
	local free = Spots.free(at, Config.REACH)
	if (free - at).Magnitude > 0.05 and body:Doing() ~= "jump" then
		body:Place(body.place - at + free)
		at = free
	end
	if moves then
		if mount.asleep then
			self:Trick("wake")
		end
		local tall = body.height
		local to = Spots.free(at + way.Unit * tall * 2.2, Config.REACH)
		mount:Go(Vector3.new(to.X, at.Y, to.Z), Rules.speed(tall) * math.min(1, way.Magnitude))
	else
		mount:Stand()
		if mount.idle > Config.NAP and not mount.asleep then
			self:Trick("nap")
		end
	end
	-- The others hear it four times a second, and once more when she stands.
	self.sent -= dt
	local still = not moves and body:Doing() ~= "jump" and body.speed < 0.5
	if (not still or not self.told) and self.sent <= 0 then
		self.sent, self.told = Config.WALK_EVERY, still
		local _, yaw = body.place:ToOrientation()
		local args = {
			x = math.clamp(math.floor(at.X * 10 + 0.5), -5000, 5000),
			z = math.clamp(math.floor(at.Z * 10 + 0.5), -5000, 5000),
			r = math.clamp(math.floor(yaw * 100 + 0.5), -400, 400),
			still = still or nil,
		}
		task.spawn(function()
			ctx.Net:Request("Walk", args)
		end)
	end
end

-- share 0 to 1 of a leap from one place to another
local function arc(from: CFrame, to: CFrame, share: number, high: number): CFrame
	local s = share * share * (3 - 2 * share)
	return from:Lerp(to, s) + Vector3.new(0, high * 4 * share * (1 - share), 0)
end

function Rider:Seat(place: number, count: number, mount: any): CFrame
	return mount:Seat(place, count) * CFrame.new(0, HIP, 0) * CFrame.Angles(mount.Lean * 1.25, 0, 0)
end

function Rider:Step(dt: number)
	local down = self.down
	if down then
		down.t += dt
		local share = down.t / LEAP
		if share >= 1 or not down.root.Parent or self.world.busy() then
			self:_land()
			self.world.ctx.Stage.Fx:Burst("land", self.world.feet(), { size = 0.7 })
		else
			down.root.CFrame = arc(down.from, down.to, share, 3)
		end
	end
	local mode = peek(self.On)
	if not mode then
		return
	end
	local mount, root = self.Mount, self.root
	if not root.Parent or mount.Body.gone or self.world.busy() then
		self:End(true)
		return
	end
	if mode == "drive" then
		if not self.up then
			steer(self, dt)
		end
		mount:Step(dt)
	end
	local seat = self:Seat(if mode == "drive" then 1 else 2, self.world.count(self), mount)
	local up = self.up
	if up then
		up.t += dt
		local share = up.t / LEAP
		if share >= 1 then
			self.up = nil
			self:_sit(true)
			mount.Body:Squash(0.12)
			local Stage = self.world.ctx.Stage
			Stage.Sound:Play("bounce", { at = seat.Position })
			Stage.Fx:Burst("hearts", seat.Position + Vector3.yAxis * 2, { size = 1, count = 2 })
			Stage.Buzz("light")
		else
			seat = arc(up.from, seat, share, 4)
		end
	end
	root.CFrame = seat
	root.AssemblyLinearVelocity = Vector3.zero
end

return Rider
