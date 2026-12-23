--[[
	Catch: bubble tag. A big soap bubble with a star in it floats over whoever has it; a touch gives it on; when it pops, hearts
	rain on the one below. Nobody wants to be rid of it, nobody is out.

		local catch = Catch.new(world)
		catch.Playing    Live: I play            catch.Mine   Live: the bubble is over me
		catch.News       Live: a text about the last pop, for some seconds
		catch.Holder     Live: name of who has it, or nil          catch.Left    Live: seconds
		catch:Join(on)   catch:Sync(state)   catch:Popped(who)   catch:Step(dt)   catch:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Live = require(ReplicatedStorage.Packages.Live)
local shared = ReplicatedStorage.Systems.Together
local Config = require(shared.Config)
local Rules = require(shared.Play)
local Spots = require(shared.Spots)

local Ask = require(script.Parent.Ask)

local UP = 5.6 -- from the middle of a body to the middle of the bubble
local QUICK = 1.22 -- times: whoever has it runs a little faster

local Catch = {}
Catch.__index = Catch

local function peek(value: any): any
	return Live.Untrack(function()
		return value()
	end)
end

local function put(value: any, now: any)
	if peek(value) ~= now then
		value(now)
	end
end

function Catch.new(world: any)
	return setmetatable({
		world = world,
		middle = (Spots.PLAZA * CFrame.new(0, 0, 10)).Position,
		Playing = Live.Value(false),
		Waiting = Live.Value(false),
		Mine = Live.Value(false),
		Holder = Live.Value(nil :: string?),
		Left = Live.Value(0),
		News = Live.Value(nil :: any),
		newsFor = 0,
		state = false :: any,
		t = 0,
		askIn = 0,
	}, Catch)
end

-- The character of a player. A field, so that a scene can put figures there.
function Catch.Who(user: number): any
	local player = Players:GetPlayerByUserId(user)
	local character = player and player.Character
	return character and character.PrimaryPart
end

function Catch:Join(on: boolean)
	local ctx = self.world.ctx
	if on == peek(self.Playing) or (on and self.world.busy()) then
		return
	end
	self.Playing(on)
	self.asked = os.clock()
	task.spawn(function()
		local ok, answer = Ask(ctx, "Tag", { on = on }, 4)
		if on and not ok then
			self.Playing(false)
			ctx.UI.Toast({ Text = answer or "Connection problem. Try again.", Icon = "bubble" })
		end
	end)
	ctx.Stage.Sound:Play("bubble")
end

function Catch:_quick(on: boolean)
	local character = self.world.ctx.Player.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	if on and human and not self.fast then
		self.fast = { human = human, was = human.WalkSpeed }
		human.WalkSpeed *= QUICK
	elseif not on and self.fast then
		local fast = self.fast
		self.fast = nil
		if fast.human.Parent then
			fast.human.WalkSpeed = fast.was
		end
	end
end

function Catch:Sync(state: any)
	self.state = state or false
	local me = self.world.ctx.Player.UserId
	local who = state and state.players["u" .. me]
	-- The server's word, a moment after mine.
	if os.clock() - (self.asked or 0) > 2 then
		put(self.Playing, who ~= nil and who ~= false)
	end
	local count = 0
	for _ in state and state.players or {} do
		count += 1
	end
	put(self.Waiting, count == 1)
	local it = state and state.it or nil
	local row = it and state.players["u" .. it]
	put(self.Holder, row and row.name or nil)
	put(self.Mine, it == me)
	self:_quick(it == me)
	-- The store changes its tables in place: what it was before has to be written down.
	local was = self.it
	self.it = it
	if it and (it ~= was or not self.ball) then
		self:_fly(it)
	elseif not it then
		self:_away()
	end
end

function Catch:_away()
	if self.ball then
		self.ball:Destroy()
		self.ball = nil
		self.world.ctx.World.Kit:Drop(self.heart)
		self.heart = nil
	end
end

function Catch:_fly(it: number)
	local world = self.world
	local Stage = world.ctx.Stage
	local root = Catch.Who(it)
	if not self.ball then
		local ball = Instance.new("Part")
		ball.Name = "TagBubble"
		ball.Shape = Enum.PartType.Ball
		ball.Size = Vector3.one * 4.6
		ball.Material = Enum.Material.Glass
		ball.Color = Color3.fromRGB(255, 190, 236)
		ball.Transparency, ball.Reflectance = 0.62, 0.1
		ball.Anchored, ball.CanCollide, ball.CanTouch, ball.CanQuery, ball.CastShadow =
			true, false, false, false, false
		ball.CFrame = CFrame.new((root and root.Position or self.middle) + Vector3.yAxis * 14)
		local light = Instance.new("PointLight") -- seen at night too
		light.Color, light.Range, light.Brightness = Color3.fromRGB(255, 120, 200), 16, 2.2
		light.Shadows = false
		light.Parent = ball
		ball.Parent = world.folder
		self.ball = ball
		self.heart = world.ctx.World.Kit:Put(
			"toon/plaza_heart",
			ball.CFrame,
			{ parent = world.folder, shadow = false, scale = 1.5 }
		)
	end
	self.from, self.u = self.ball.Position, 0
	if world.near(self.ball.Position, 120) then
		Stage.Sound:Play("bounce", { at = self.ball.Position, pitch = 1.2 })
		Stage.Fx:Burst("bubbles", self.ball.Position, { size = 1.2 })
	end
	if it == world.ctx.Player.UserId then
		Stage.Buzz("medium")
		Stage.Sound:Play("surprised")
	end
end

function Catch:Popped(who: any)
	local world, root = self.world, Catch.Who(who.user)
	local Stage = world.ctx.Stage
	local at = root and root.Position + Vector3.yAxis * UP
	self:_away()
	if not at or not world.near(at, 150) then
		return
	end
	local mine = who.user == world.ctx.Player.UserId
	Stage.Sound:Play("pop", { at = at, pitch = 0.7 })
	Stage.Sound:Play("cheer", { at = at, volume = if mine then 1 else 0.6 })
	Stage.Fx:Burst("bubbles", at, { size = 2.4 })
	for index = 0, 3 do
		task.delay(index * 0.18, function()
			if root.Parent then
				Stage.Fx:Burst(
					"hearts",
					root.Position + Vector3.yAxis * (UP - index),
					{ size = 1.5, count = 8 }
				)
			end
		end)
	end
	self.newsFor = 4.5
	put(
		self.News,
		if mine then "Pop! It rains hearts on you!" else { "Pop! It rains hearts on %s!", who.name }
	)
end

function Catch:_touch(tag: any)
	local world = self.world
	local me = world.ctx.Player.UserId
	local root = Catch.Who(me)
	if not root then
		return
	end
	local best, to = Config.TAG_TOUCH, nil
	for _, row in tag.players do
		if Rules.passes(tag, me, row.user, world.ctx:Now()) then
			local other = Catch.Who(row.user)
			local far = other and (other.Position - root.Position).Magnitude or math.huge
			if far < best then
				best, to = far, row.user
			end
		end
	end
	if to then
		self.askIn = 0.5
		task.spawn(function()
			world.ctx.Net:Request("Pass", { user = to })
		end)
	end
end

function Catch:Step(dt: number)
	local world, tag = self.world, self.state
	if peek(self.Playing) then
		local far = (world.feet() - self.middle).Magnitude
		if world.busy() or far > Config.TAG_FAR then
			self:Join(false)
		end
	end
	if self.newsFor > 0 then
		self.newsFor -= dt
		if self.newsFor <= 0 then
			put(self.News, nil)
		end
	end
	if not tag or not tag.it then
		put(self.Left, 0)
		return
	end
	put(self.Left, math.max(0, math.ceil(tag.ends - world.ctx:Now())))
	self.askIn -= dt
	if tag.it == world.ctx.Player.UserId and self.askIn <= 0 then
		self:_touch(tag)
	end
	local ball, root = self.ball, Catch.Who(tag.it)
	if not ball or not root then
		return
	end
	self.t += dt
	self.u = math.min(1, self.u + dt / 0.4)
	local home = root.Position + Vector3.yAxis * (UP + 0.35 * math.sin(self.t * 2.6))
	local s = 1 - (1 - self.u) ^ 3
	local at = self.from:Lerp(home, s) + Vector3.yAxis * 3 * math.sin(math.pi * s)
	-- It trembles when its time is nearly up.
	local left = tag.ends - world.ctx:Now()
	local wild = math.clamp(1 - left / 8, 0, 1)
	ball.Size = Vector3.one * (4.6 + 1.6 * wild + (0.14 + 0.3 * wild) * math.sin(self.t * (9 + 14 * wild)))
	ball.CFrame = CFrame.new(at)
	-- The heart in it beats, faster and faster.
	self.heart:PivotTo(
		CFrame.new(at + Vector3.yAxis * (0.2 + 0.25 * math.abs(math.sin(self.t * (4 + 9 * wild)))))
			* CFrame.Angles(0, self.t * 1.6, 0)
	)
end

function Catch:Destroy()
	self:_quick(false)
	self:_away()
end

return Catch
