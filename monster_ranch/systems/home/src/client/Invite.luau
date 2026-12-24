--[[
	Invite: who may build at my home. Somebody stands on my ranch: a hammer over her head, and one question with her face, for it holds
	until I say otherwise; the same question walks her out. At my gate: who may come in, as three pictures, and the faces of all who build
	here. A touch greys one, and whichever picture is touched takes those off.

		local invite = Invite.new(ctx, gate)      gate = fn() -> Vector3 | nil: where the gate of my ranch is now
		invite:Look(at | nil)                     four times a second; nil: I am not at home
]]

local Players = game:GetService("Players")
local replicated = game:GetService("ReplicatedStorage")
local Live = require(replicated.Packages.Live)

local Invite = {}
Invite.__index = Invite

local NEAR, GATE = 14, 11
local GATES = {
	{ id = "all", text = "Everybody", icon = "home" },
	{ id = "friends", text = "Friends", icon = "heart" },
	{ id = "none", text = "Nobody", icon = "lock" },
}
local FACE = "rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"

function Invite.new(ctx: any, gate: () -> Vector3?): any
	return setmetatable({ ctx = ctx, gate = gate, key = nil, stop = nil, list = nil, asks = false }, Invite)
end

function Invite:_send(user: number, on: boolean): boolean
	local ctx = self.ctx
	local ok, why = ctx.Net:Request("Invite", { user = user, on = on })
	if not ok then
		ctx.UI.Toast({ Text = tostring(why), Icon = "friends", Kind = "bad" })
	elseif (why.back or 0) > 0 then -- what she did in the last ten minutes
		ctx.Stage.Sound:Play("rewind", {})
		ctx.UI.Toast({ Text = "Everything is back in its place.", Icon = "turn", Kind = "good" })
	end
	return ok
end

local function face(UI: any, user: number, props: any): any
	props.Image = string.format(FACE, user)
	props.BackgroundColor3, props.BackgroundTransparency = Color3.fromRGB(255, 241, 214), 0
	props.Children = { UI.Make("UICorner", { CornerRadius = UDim.new(1, 0) }) }
	return props
end

function Invite:Ask(player: any)
	local ctx = self.ctx
	if self.asks then
		return
	end
	self.asks = true
	local answer = ctx.UI.Ask({
		Title = "Build here together?",
		Text = "You both can move, shrink and pocket what stands here. At the gate you can change your mind.",
		Icon = "hammer",
		Choices = {
			{ id = "yes", text = "Together", icon = "friends" },
			{ id = "out", text = "To the gate", icon = "flag" },
			{ id = "no", text = "Not now" },
		},
		Children = ctx.UI.Make(
			"ImageLabel",
			face(ctx.UI, player.UserId, {
				Name = "Face",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -18, 0, 12),
				Size = UDim2.fromOffset(52, 52),
				ZIndex = 5,
			})
		),
	})
	self.asks = false
	if answer == "out" then
		local ok, why = ctx.Net:Request("Out", { user = player.UserId })
		if not ok then
			ctx.UI.Toast({ Text = tostring(why), Icon = "friends", Kind = "bad" })
		end
		return
	end
	if answer ~= "yes" or not self:_send(player.UserId, true) then
		return
	end
	local character = player.Character
	local root = character and character.PrimaryPart
	if root then
		ctx.Stage.Fx:Burst("hearts", root.Position + Vector3.new(0, 3, 0), { size = 1.4 })
	end
	ctx.Stage.Sound:Play("unlock", {})
	ctx.Stage.Buzz("medium")
end

function Invite:_users(): { number }
	local list = {}
	for name, yes in self.ctx.Store:Get("profile.Home.invited") or {} do
		local user = yes == true and tonumber(string.sub(name, 2))
		if user then
			table.insert(list, user)
		end
	end
	table.sort(list)
	return list
end

function Invite:List()
	local ctx, users, off = self.ctx, self:_users(), {}
	if self.asks then
		return
	end
	self.asks = true
	local cells = {}
	for index, user in users do
		local gone = Live.Value(false)
		off[user] = gone
		cells[index] = ctx.UI.Make(
			"ImageButton",
			face(ctx.UI, user, {
				Name = "Friend" .. user,
				Size = UDim2.fromOffset(46, 46),
				Position = UDim2.fromOffset((index - 1) * 52, 0),
				ZIndex = 5,
				ImageTransparency = function()
					return if gone() then 0.75 else 0
				end,
				On = {
					Activated = function()
						gone(not Live.Untrack(gone))
					end,
				},
			})
		)
	end
	local now = ctx.Store:Get("profile.Home.gate") or "all"
	local choices = {}
	for _, one in GATES do
		table.insert(
			choices,
			{ id = one.id, text = one.text, icon = one.icon, kind = if one.id == now then "main" else nil }
		)
	end
	local answer = ctx.UI.Ask({
		Title = "Who may come in?",
		Text = if #users > 0 then "They build here with you:" else nil,
		Icon = "friends",
		Choices = choices,
		Children = #users > 0 and ctx.UI.Make("ScrollingFrame", {
			Name = "Friends",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(30, 74),
			Size = UDim2.new(1, -60, 0, 54),
			CanvasSize = UDim2.fromOffset(#users * 52, 0),
			ScrollingDirection = Enum.ScrollingDirection.X,
			ScrollBarThickness = 3,
			ZIndex = 5,
			Children = cells,
		}) or nil,
	})
	self.asks = false
	if not answer then
		return
	end
	for user, gone in off do
		if Live.Untrack(gone) then
			self:_send(user, false)
		end
	end
	if answer ~= now then
		local ok, why = ctx.Net:Request("Gate", { who = answer })
		if ok then
			ctx.Stage.Sound:Play("unlock", {})
		else
			ctx.UI.Toast({ Text = tostring(why), Icon = "friends", Kind = "bad" })
		end
	end
end

function Invite:Look(at: Vector3?)
	local Hud = self.ctx:Get("Hud")
	local best, found = NEAR, nil
	if at and Hud then
		local invited = self.ctx.Store:Get("profile.Home.invited") or {}
		for _, player in Players:GetPlayers() do
			local root = player ~= self.ctx.Player and player.Character and player.Character.PrimaryPart
			if root and invited["u" .. player.UserId] ~= true then
				local far = ((root.Position - at) * Vector3.new(1, 0, 1)).Magnitude
				if far < best then
					best, found = far, player
				end
			end
		end
	end
	self:_gate(at, Hud)
	local key = found and found.UserId
	if key == self.key then
		return
	end
	if self.stop then
		self.stop()
	end
	self.stop, self.key = nil, key
	if found then
		local player = found
		local root = player.Character.PrimaryPart
		self.stop = Hud:Offer("home.invite", {
			icon = "hammer",
			at = function()
				return if root.Parent then root.Position + Vector3.new(0, 5, 0) else nil
			end,
			x = root.Position.X,
			z = root.Position.Z,
			reach = NEAR,
			order = 2, -- after the step and the visitor: those are why one is here
			fn = function()
				task.spawn(function()
					self:Ask(player)
				end)
			end,
		})
	end
end

function Invite:_gate(at: Vector3?, Hud: any)
	local gate = at and Hud and self.gate()
	local near = gate and ((gate - at) * Vector3.new(1, 0, 1)).Magnitude < GATE + 4
	if near and not self.list then
		self.list = Hud:Offer("home.friends", {
			icon = "friends",
			at = function()
				local now = self.gate()
				return now and now + Vector3.new(0, 6, 0)
			end,
			x = gate.X,
			z = gate.Z,
			reach = GATE,
			order = 1,
			fn = function()
				task.spawn(function()
					self:List()
				end)
			end,
		})
	elseif not near and self.list then
		self.list()
		self.list = nil
	end
end

function Invite:Destroy()
	for _, name in { "stop", "list" } do
		if self[name] then
			self[name]()
			self[name] = nil
		end
	end
	self.key = nil
end

return Invite
