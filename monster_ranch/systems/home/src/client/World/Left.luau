--[[
	Left: lights that friends have left burning at the gate, each a lantern with a face. A guest who has a free light may leave one: it shines
	till the game's next morning, and that long the home has one light more. A touch on her own takes it home. The owner finds it: a treat for both.

		local left = Left.new(ctx, yard)      an Extra of every yard; reads sites[..].left = { { user, till, found? } }
		left:Light(on)                        mine, at this gate        left:Find(user)      at my own gate
]]

local replicated = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Config = require(replicated.Systems.Home.Config)
local Face = require(script.Parent.Face)
local Prompt = require(script.Parent.Prompt)

local Left = {}
Left.__index = Left

local LOOK, SEEN, REACH = 0.4, 140, 11
local BIG = 2 -- times home_lantern
local GLOW = Vector3.new(1, 2.6, 0) * BIG
local V = Vector3.new

function Left.new(ctx: any, yard: any): any
	return setmetatable({ ctx = ctx, yard = yard, all = {}, look = 0, clock = 0 }, Left)
end

function Left:_frame(n: number): CFrame
	local gate = Config.GATE
	local flat = self.yard.plot * CFrame.new(gate.x - 6.4, 0, gate.z + 4 + 4.4 * n) -- along the way, his cheek is further left
	local Land = self.ctx:Get("Land")
	return flat.Rotation + V(flat.X, if Land then Land:Height(flat.X, flat.Z) else flat.Y, flat.Z)
end

function Left:_list(): { any }
	local site = self.yard.site
	return site and self.ctx.Store:Get("global.Home.sites." .. site.id .. ".left") or {}
end

function Left:_put(user: number, n: number)
	local ctx = self.ctx
	local one: any = { user = user, n = n, frame = self:_frame(n), born = self.clock }
	one.thing = ctx.World.Kit:Put("toon/home_lantern", one.frame, { parent = self.yard.folder, scale = BIG })
	one.face = Face(self.yard.folder, user, 1.9, true)
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = Color3.fromRGB(255, 214, 120), 16, 1.2
	light.Parent = one.face
	one.stop = user == ctx.Player.UserId
		and Prompt(ctx, {
			At = function()
				return one.frame * GLOW
			end,
			Size = 3,
			Near = 10,
			Far = 50,
			Icon = "hand",
			Name = "HomeLeft",
			On = function()
				return not self.yard.quiet and self.clock > one.born + 2 -- not with the same tap that lit it
			end,
			Do = function()
				task.spawn(function()
					self:Light(false)
				end)
			end,
		})
	self.all[user] = one
	if self.settled then
		ctx.Stage.Fx:Burst("sparkle", one.frame * GLOW, { size = 2 })
		ctx.Stage.Sound:Play("heart", { at = one.frame.Position })
	end
end

function Left:_drop(user: number)
	local one = self.all[user]
	self.all[user] = nil
	if one.stop then
		one.stop()
	end
	self.ctx.World.Kit:Drop(one.thing)
	one.face:Destroy()
end

function Left:Light(on: boolean): boolean
	local ctx, yard = self.ctx, self.yard
	if self.busy then
		return false
	end
	self.busy = true
	local ok, why = ctx.Net:Request("Light", { user = yard.user, on = on })
	self.busy = false
	if not ok then
		ctx.UI.Toast({ Text = tostring(why), Icon = "flame", Kind = "bad" })
		return false
	end
	local me, gate = yard.me(), self:_frame(1) * GLOW
	if me then
		ctx.Stage.Fx:Fly({
			from = if on then me else gate,
			to = if on then gate else me,
			count = 1,
			kind = "crumb",
			seconds = 0.6,
		})
	end
	ctx.Stage.Buzz("medium")
	return true
end

function Left:Find(user: number)
	local ctx, one = self.ctx, self.all[user]
	if self.busy or not one then
		return
	end
	self.busy = true
	local ok, news = ctx.Net:Request("Found", { user = user })
	self.busy = false
	if not ok then
		ctx.UI.Toast({ Text = tostring(news), Icon = "flame", Kind = "bad" })
		return
	end
	local at, me = one.frame * GLOW, self.yard.me()
	ctx.Stage.Fx:Burst("hearts", at, { size = 2 })
	ctx.Stage.Sound:Play("unwrap", { at = at })
	ctx.Stage.Buzz("medium")
	if news.n > 0 and me then
		ctx.Stage.Fx:Fly({ from = at, to = me, count = 3, kind = "crumb", seconds = 0.6 })
	end
	local friend = Players:GetPlayerByUserId(user)
	if friend then
		ctx.UI.Toast({ Text = { "From %s", friend.DisplayName }, Icon = "heart", Kind = "good" })
	end
end

function Left:_offer(what: string?, at: Vector3?, icon: string?, fn: (() -> ())?)
	local Hud = self.ctx:Get("Hud")
	if not Hud or self.what == what then
		return
	end
	if self.ends then
		self.ends()
		self.ends = nil
	end
	self.what = what
	if what and at then
		self.ends = Hud:Offer("home.left", {
			icon = icon,
			at = function()
				return at + V(0, 3, 0)
			end,
			x = at.X,
			z = at.Z,
			reach = REACH,
			order = 3,
			new = self.yard.own,
			fn = function()
				task.spawn(fn)
			end,
		})
	end
end

function Left:_sync()
	local ctx, yard = self.ctx, self.yard
	local me = yard.me()
	local far = me and ((self:_frame(1).Position - me) * V(1, 0, 1)).Magnitude or math.huge
	local list = if yard.walks or far > SEEN then {} else self:_list()
	local want = {}
	for n, row in list do
		want[row.user] = n
	end
	for user, one in table.clone(self.all) do
		if want[user] ~= one.n then
			self:_drop(user)
		end
	end
	local unfound
	for _, row in list do
		if not self.all[row.user] then
			self:_put(row.user, want[row.user])
		end
		unfound = unfound or not row.found and row.user
	end
	self.settled = far <= SEEN
	-- One thing at a time: what is to be found, or a place for mine.
	if yard.quiet or yard.walks or far > REACH + 6 then
		self:_offer(nil)
	elseif yard.own then
		local one = unfound and self.all[unfound]
		if one then
			self:_offer("find" .. unfound, one.frame * GLOW, "heart", function()
				self:Find(unfound)
			end)
		else
			self:_offer(nil)
		end
	else
		local free = ctx.Store:Get("session.Big.free") or 0
		if free >= 1 and #list < Config.LIGHT.most and not want[ctx.Player.UserId] then
			self:_offer("light", self:_frame(#list + 1) * GLOW, "flame", function()
				self:Light(true)
			end)
		else
			self:_offer(nil)
		end
	end
end

function Left:Step(dt: number)
	self.clock += dt
	self.look -= dt
	if self.look <= 0 then
		self.look = LOOK
		self:_sync()
	end
	for _, one in self.all do -- the face hangs below the lamp and turns a little
		local sway = math.sin(self.clock * 1.6 + one.n) * 0.12
		one.face.CFrame = one.frame * CFrame.new(GLOW - V(0, 2.4, 0)) * CFrame.Angles(0, sway, sway * 0.4)
	end
end

function Left:Moved()
	self.look = 0
	for user in table.clone(self.all) do
		self:_drop(user)
	end
	self:_offer(nil)
end

function Left:Destroy()
	self:Moved()
end

return Left
