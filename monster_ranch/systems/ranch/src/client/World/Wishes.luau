--[[
	Wishes: what the pets think of, in bubbles over their heads. One picture says it; a tap says it in words; when it came true
	the bubble pops, a heart flies and she is proud.

		local wishes = Wishes.new(ctx)
		wishes:Granted({ line, kind, stars, hearts })     told by the server; shown as soon as the player is on the ground
		wishes:Fly(line)                                  the camera goes to her and stays for a moment
		wishes:Step(dt)
		Wishes.ICONS[kind]   Wishes.Text(kind)
]]

local replicated = game:GetService("ReplicatedStorage")
local Live = require(replicated.Packages.Live)
local Config = require(replicated.Systems.Ranch.Config)

local Wishes = {}
Wishes.__index = Wishes

Wishes.ICONS = {
	fly = "feather",
	home = "egg",
	beat = "music",
	chain = "ring",
	fevers = "flame",
	glow = "star",
	bullseye = "flag",
	duet = "twin",
	pat = "hand",
	first = "jump",
	storm = "cloud",
	alone = "rocket",
}

local TEXT = {}
for _, row in Config.Wishes do
	TEXT[row.kind] = row.text
end
function Wishes.Text(kind: string): string
	return TEXT[kind] or ""
end

local LOOK = 0.4 -- seconds between looks at who wishes what
local SAYS = 3.2 -- seconds the words stay
local STAY = 2.6 -- seconds the camera stays with her
local FOV = 52

function Wishes.new(ctx: any)
	return setmetatable({ ctx = ctx, open = {}, news = {}, past = {}, look = 0, time = 0 }, Wishes)
end

-- The bubble of one wish: small with a picture, or wide with the words.
function Wishes:_bubble(one: any, wide: boolean)
	local ctx = self.ctx
	local UI = ctx.UI
	if one.stop then
		one.stop()
	end
	one.wide = wide
	one.till = self.time + SAYS
	local body, kind = one.body, one.kind
	local untouch: any
	local _, unbuild = Live.Scope(function()
		local up = 0.8 + body.height * 0.16
		UI.Bubble({
			At = body:Anchor("head"),
			Up = up,
			Kind = "paper",
			Far = 110,
			Size = if wide then Vector2.new(190, 58) else Vector2.new(54, 50),
			Children = if wide
				then {
					UI.Icon(Wishes.ICONS[kind], { Size = 34, Position = UDim2.fromOffset(6, 12) }),
					UI.Text({
						Text = Wishes.Text(kind),
						Style = "small",
						On = "paper",
						Align = "left",
						Position = UDim2.fromOffset(44, 4),
						Size = UDim2.fromOffset(140, 50),
					}),
				}
				else UI.Icon(Wishes.ICONS[kind], {
					Size = 36,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
				}),
		})
		untouch = UI.Touch({
			Name = "Wish_" .. kind,
			At = function()
				return body:Anchor("head").WorldPosition + Vector3.new(0, up + 1.6, 0)
			end,
			Size = if wide then 5 else 3.4,
			Order = 5,
			Far = 110,
			Near = 0,
			Do = function()
				self:_say(one)
			end,
		})
		return nil
	end)
	one.stop = function()
		one.stop = nil
		untouch()
		unbuild()
	end
end

function Wishes:_say(one: any)
	local Stage = self.ctx.Stage
	Stage.Sound:Play("bubble")
	if not one.wide then
		Stage.Sound:Voice(one.line, "asks", { at = one.body and one.body.place and one.body.place.Position })
	end
	Stage.Buzz("light")
	if one.wide then
		self:_bubble(one, false)
		return
	end
	self:_bubble(one, true)
	local Pets = self.ctx:Get("Pets")
	if Pets and Pets.React then
		Pets:React(one.line)
	end
	self.ctx.Cue:Publish("WishShown", one.line, one.kind)
end

function Wishes:_close(key: string)
	local one = self.open[key]
	self.open[key] = nil
	if one.stop then
		one.stop()
	end
end

function Wishes:_sync()
	local ctx = self.ctx
	local Pets = ctx:Get("Pets")
	local wished = {}
	if Pets and ctx.UI.Hud.Current() == "ranch" then
		for _, wish in ctx.Store:Get("profile.Ranch.wishes") or {} do
			local key = wish.line .. "." .. wish.kind
			local body = Pets:Body(wish.line)
			local past = self.past[key]
			if body and not body.gone and Wishes.ICONS[wish.kind] and not (past and self.time < past) then
				wished[key] = true
				local one = self.open[key]
				if one and one.body ~= body then
					self:_close(key)
					one = nil
				end
				if not one then
					one = { line = wish.line, kind = wish.kind, body = body }
					self.open[key] = one
					self:_bubble(one, false)
				end
			end
		end
	end
	for key in table.clone(self.open) do
		if not wished[key] then
			self:_close(key)
		end
	end
end

-- ─── It came true ────────────────────────────────────────────────────────────────────

function Wishes:Granted(news: any)
	if type(news) ~= "table" or type(news.line) ~= "string" then
		return
	end
	-- From here on the jar waits for the stars to fly in.
	local Pets = self.ctx:Get("Pets")
	table.insert(self.news, { news = news, at = self.time + 0.4, pay = Pets and Pets:Expect() })
end

function Wishes:_celebrate(one: any)
	local ctx, news = self.ctx, one.news
	local Stage = ctx.Stage
	local Pets = ctx:Get("Pets")
	local body = Pets and Pets:Body(news.line)
	local key = news.line .. "." .. tostring(news.kind)
	self.past[key] = self.time + 2 -- the save may tell it a moment later
	if self.open[key] then
		self:_close(key)
	end
	ctx.Cue:Publish("WishGranted", news.line, news.kind)
	if not body or body.gone then
		if one.pay then
			one.pay(Pets:JarTop())
		end
		return
	end
	local head = body:Anchor("head")
	local at = head.WorldPosition + Vector3.new(0, 1.5 + body.height * 0.2, 0)
	Stage.Sound:Play("pop", { at = at })
	Stage.Sound:Play("heart", { at = at })
	Stage.Fx:Burst("bubbles", at, { size = 1.4 })
	Stage.Fx:Burst("hearts", at, { size = 1 + body.height * 0.08 })
	Stage.Buzz("medium")
	body:Do("proud")
	if one.pay then
		one.pay(at)
	end
end

-- ─── To her ──────────────────────────────────────────────────────────────────────────

-- The side she can be seen from: the one the camera is on, or the next one without somebody in the way.
function Wishes:_side(body: any): Vector3
	local feet = body.place.Position
	local way = (workspace.CurrentCamera.CFrame.Position - feet) * Vector3.new(1, 0, 1)
	local first = if way.Magnitude > 1 then way.Unit else Vector3.zAxis
	local reach = body.height * 1.9 + 5
	local others = self.ctx.Critters.Near(feet, reach + 30)
	for try = 0, 7 do
		local turn = math.rad(45) * math.ceil(try / 2) * (if try % 2 == 0 then 1 else -1)
		local side = CFrame.Angles(0, turn, 0):VectorToWorldSpace(first)
		local free = true
		for _, other in others do
			if other ~= body and other.place then
				local off = (other.place.Position - feet) * Vector3.new(1, 0, 1)
				local along = math.clamp(off:Dot(side), 0, reach + 2)
				if along > 0 and (off - side * along).Magnitude < other.height * 0.7 + 1.5 then
					free = false
					break
				end
			end
		end
		if free then
			return side
		end
	end
	return first
end

function Wishes:Fly(line: string)
	local ctx = self.ctx
	local Pets = ctx:Get("Pets")
	local body = Pets and Pets:Body(line)
	local Flight = ctx:Get("Flight")
	if not body or body.gone or Flight and Flight:Busy() then
		return
	end
	self:_land(0.2)
	local side = self:_side(body)
	local part = ctx.Player.Character and ctx.Player.Character.PrimaryPart
	self.flown = {
		till = self.time + STAY,
		from = part and part.Position,
		camera = ctx.Stage.Camera:Take({
			name = "Ranch.Wish",
			priority = 10,
			blend = 0.9,
			step = function()
				local h = body.height
				local feet = body.place.Position
				local from = feet + side * (h * 1.9 + 5) + Vector3.new(0, h * 0.7 + 2, 0)
				return CFrame.lookAt(from, feet + Vector3.new(0, h * 0.75 + 0.8, 0)), FOV
			end,
		}),
	}
	body:Face(body.place.Position + side * 10)
	ctx.Stage.Sound:Play("whoosh", { volume = 0.5 })
	for _, one in self.open do
		if one.line == line and not one.wide then
			self:_say(one)
		end
	end
end

function Wishes:_land(blend: number)
	if self.flown then
		self.flown.camera:Release(blend)
		self.flown = nil
	end
end

function Wishes:Step(dt: number)
	self.time += dt
	self.look -= dt
	if self.look <= 0 then
		self.look = LOOK
		self:_sync()
		for _, one in self.open do
			if one.wide and self.time > one.till then
				self:_bubble(one, false)
			end
		end
	end
	local first = self.news[1]
	if first and self.time >= first.at then
		local Flight = self.ctx:Get("Flight")
		if not (Flight and Flight:Busy()) then
			table.remove(self.news, 1)
			for _, other in self.news do -- one after the other, so that each one is seen
				other.at = math.max(other.at, self.time + 1.1)
			end
			self:_celebrate(first)
		end
	end
	local flown = self.flown
	if flown then
		local part = self.ctx.Player.Character and self.ctx.Player.Character.PrimaryPart
		local walked = part and flown.from and (part.Position - flown.from).Magnitude > 1.5
		if self.time > flown.till or walked or self.ctx.UI.Hud.Current() ~= "ranch" then
			self:_land(0.9)
		end
	end
end

function Wishes:Destroy()
	self:_land(0)
	for key in table.clone(self.open) do
		self:_close(key)
	end
end

return Wishes
