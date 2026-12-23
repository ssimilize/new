--[[
	Hello: waving, dancing, a heart, and the high five. Two big gloves hang over two heads until they meet.

		local hello = Hello.new(world)
		hello:Wave()                       hello, then a dance, then a heart, and again
		hello:Five(user)                   my hand is up for five seconds
		hello:Waved(user, kind)  hello:Hand(user, to)  hello:Clap(a, b)     what the server told
		hello.Asks()                       Live: who holds a hand up to me
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Live = require(ReplicatedStorage.Packages.Live)
local Config = require(ReplicatedStorage.Systems.Together.Config)

local KINDS = { "hello", "dance", "heart" }
local ICONS = { hello = "hand", dance = "music", heart = "heart" }
local EMOTES = { hello = "wave", dance = "dance", heart = "cheer" }
local ACTS = { hello = "wave", dance = "dance", heart = "proud" }
local STAY = 2.4
local CLAP = 0.32

local Hello = {}
Hello.__index = Hello

function Hello.new(world: any)
	return setmetatable({
		world = world,
		signs = {}, -- [user] = { stop, left }
		gloves = {}, -- [user] = { thing, left }
		claps = {},
		turn = 0,
		Asks = Live.Value(nil :: number?),
	}, Hello)
end

-- The character of a player. A field, so that a scene can put figures there.
function Hello.Who(user: number): any
	local player = Players:GetPlayerByUserId(user)
	return player and player.Character
end

local function head(user: number): Vector3?
	local character = Hello.Who(user)
	local root = character and character.PrimaryPart
	return root and root.Position + Vector3.new(0, 3, 0)
end

function Hello:Waved(user: number, kind: string)
	local world = self.world
	local ctx = world.ctx
	local character = Hello.Who(user)
	local at = head(user)
	if not at or not ICONS[kind] then
		return
	end
	self:_quiet(user)
	local UI = ctx.UI
	local stop = UI.Mount(world.folder, function()
		return UI.Bubble({
			At = character.PrimaryPart,
			Up = 5.5,
			Size = Vector2.new(58, 54),
			Kind = "card",
			Children = UI.Icon(ICONS[kind], {
				Size = 40,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
			}),
		})
	end)
	self.signs[user] = { stop = stop, left = STAY }
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	pcall(function()
		humanoid:PlayEmote(EMOTES[kind])
	end)
	ctx.Stage.Sound:Play("pop", { at = at, pitch = 1.2 })
	if kind == "heart" then
		ctx.Stage.Fx:Burst("hearts", at, { size = 1, count = 6 })
	end
	self:_answer(at, kind)
end

-- The nearest small pets of mine that have nothing to do say hello too.
function Hello:_answer(at: Vector3, kind: string)
	local Pets = self.world.ctx:Get("Pets")
	if not Pets then
		return
	end
	local team = Live.Untrack(function()
		return Pets:Team()
	end)
	local count = 0
	for line in self.world.ctx.Store:Get("profile.Pets.pets") or {} do
		local body = Pets:Body(line)
		if
			count < 3
			and body
			and body.place
			and (body.place.Position - at).Magnitude < 34
			and not table.find(team.jump, line)
			and not table.find(team.fly, line)
			and Pets:Borrow(line, "Together")
		then
			count += 1
			body:Face(at)
			body:Do(ACTS[kind], { seconds = STAY })
			task.delay(STAY, function()
				if not body.gone then
					body:Stop()
				end
				Pets:GiveBack(line)
			end)
		end
	end
end

function Hello:Wave()
	self.turn = self.turn % #KINDS + 1
	local kind = KINDS[self.turn]
	local ctx = self.world.ctx
	self:Waved(ctx.Player.UserId, kind)
	task.spawn(function()
		ctx.Net:Request("Wave", { kind = kind })
	end)
end

function Hello:Five(user: number)
	local ctx = self.world.ctx
	self:Hand(ctx.Player.UserId, user)
	task.spawn(function()
		ctx.Net:Request("Five", { user = user })
	end)
end

function Hello:Hand(user: number, to: number)
	local world = self.world
	local at = head(user)
	if not at then
		return
	end
	self:_drop(user)
	local thing =
		world.ctx.World.Kit:Put("toon/five_glove", CFrame.new(at), { parent = world.folder, shadow = false })
	self.gloves[user] = { thing = thing, left = Config.FIVE_WITHIN, age = 0, to = to }
	world.ctx.Stage.Sound:Play("pop", { at = at })
	if to == world.ctx.Player.UserId then
		self.Asks(user)
	end
end

function Hello:Clap(a: number, b: number)
	local world = self.world
	local from, to = head(a), head(b)
	if not from or not to then
		return
	end
	for _, user in { a, b } do
		if not self.gloves[user] then
			self:Hand(user, if user == a then b else a)
		end
	end
	local one, two = self.gloves[a], self.gloves[b]
	self.gloves[a], self.gloves[b] = nil, nil
	self.Asks(nil)
	table.insert(self.claps, { one = one.thing, two = two.thing, from = from, to = to, t = 0 })
	world.ctx.Cue:Publish("Clapped", { a = a, b = b })
end

function Hello:_drop(user: number)
	local glove = self.gloves[user]
	if glove then
		self.gloves[user] = nil
		self.world.ctx.World.Kit:Drop(glove.thing)
		if Live.Untrack(function()
			return self.Asks()
		end) == user then
			self.Asks(nil)
		end
	end
end

function Hello:_quiet(user: number)
	local sign = self.signs[user]
	if sign then
		self.signs[user] = nil
		sign.stop()
	end
end

function Hello:Step(dt: number)
	for user, sign in self.signs do
		sign.left -= dt
		if sign.left <= 0 then
			self:_quiet(user)
			break
		end
	end
	for user, glove in self.gloves do
		glove.left -= dt
		glove.age += dt
		local at, to = head(user), head(glove.to)
		if glove.left <= 0 or not at then
			self:_drop(user)
			break
		end
		-- Palm to the other one, waving with impatience.
		local look = to and (to - at) * Vector3.new(1, 0, 1)
		local turn = if look and look.Magnitude > 0.1
			then CFrame.lookAlong(Vector3.zero, -look)
			else CFrame.identity
		local grow = math.min(1, glove.age * 6)
		glove.thing:PivotTo(
			CFrame.new(at + Vector3.new(0, 0.6 + 0.5 * grow, 0))
				* turn
				* CFrame.Angles(0, 0, 0.3 * math.sin(glove.age * 9))
		)
	end
	for index, clap in self.claps do
		clap.t += dt
		local middle = (clap.from + clap.to) / 2 + Vector3.new(0, 3, 0)
		local way = (clap.to - clap.from) * Vector3.new(1, 0, 1)
		way = if way.Magnitude > 0.1 then way.Unit else Vector3.xAxis
		local u = math.min(1, clap.t / CLAP)
		local apart = 0.5 + 4 * (1 - u) * (1 + 1.4 * u)
		local after = math.max(0, clap.t - CLAP)
		apart += 1.6 * math.sin(math.min(1, after * 3) * math.pi / 2)
		for side, thing in { clap.one, clap.two } do
			local s = if side == 1 then -1 else 1
			thing:PivotTo(
				CFrame.lookAlong(middle + way * s * apart, way * s)
					* CFrame.new(0, -1.5 + after * 2, 0)
					* CFrame.Angles(0, 0, 0.2 * math.sin(after * 20))
			)
		end
		if u >= 1 and not clap.hit then
			clap.hit = true
			local Stage = self.world.ctx.Stage
			Stage.Fx:Burst("stars", middle, { size = 2.2 })
			Stage.Fx:Burst("ring", middle, { size = 1.4, normal = Vector3.zAxis })
			Stage.Sound:Play("perfect", { at = middle })
			Stage.Sound:Play("wood", { at = middle, pitch = 1.6 })
			Stage.Buzz("medium")
		end
		if after > 0.7 then
			table.remove(self.claps, index)
			self.world.ctx.World.Kit:Drop(clap.one)
			self.world.ctx.World.Kit:Drop(clap.two)
			break
		end
	end
end

function Hello:Destroy()
	for user in table.clone(self.signs) do
		self:_quiet(user)
	end
	for user in table.clone(self.gloves) do
		self:_drop(user)
	end
	for _, clap in self.claps do
		self.world.ctx.World.Kit:Drop(clap.one)
		self.world.ctx.World.Kit:Drop(clap.two)
	end
	table.clear(self.claps)
end

return Hello
