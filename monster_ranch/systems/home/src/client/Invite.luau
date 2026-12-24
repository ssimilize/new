--[[
	Invite: somebody stands on my ranch: a hammer over her head, one touch, and from now on she builds here too. The same place
	takes it back (a cross, only from quite near).

		local invite = Invite.new(ctx)        invite:Look(at | nil)   four times a second; nil: I am not at home
]]

local Players = game:GetService("Players")

local Invite = {}
Invite.__index = Invite

local NEAR, CLOSE = 14, 6

function Invite.new(ctx: any): any
	return setmetatable({ ctx = ctx, key = nil, stop = nil }, Invite)
end

function Invite:_ask(player: any, on: boolean)
	local ctx = self.ctx
	local ok, why = ctx.Net:Request("Invite", { user = player.UserId, on = on })
	if not ok then
		ctx.UI.Toast({ Text = tostring(why), Icon = "friends", Kind = "bad" })
	elseif on then
		local character = player.Character
		local root = character and character.PrimaryPart
		if root then
			ctx.Stage.Fx:Burst("hearts", root.Position + Vector3.new(0, 3, 0), { size = 1.4 })
		end
		ctx.Stage.Sound:Play("unlock", {})
		ctx.Stage.Buzz("medium")
	end
end

function Invite:Look(at: Vector3?)
	local Hud = self.ctx:Get("Hud")
	local best, found, on = NEAR, nil, false
	if at and Hud then
		local invited = self.ctx.Store:Get("profile.Home.invited") or {}
		for _, player in Players:GetPlayers() do
			local root = player ~= self.ctx.Player and player.Character and player.Character.PrimaryPart
			if root then
				local far = ((root.Position - at) * Vector3.new(1, 0, 1)).Magnitude
				local is = invited["u" .. player.UserId] == true
				if far < best and (not is or far < CLOSE) then
					best, found, on = far, player, not is
				end
			end
		end
	end
	local key = found and found.UserId .. tostring(on)
	if key == self.key then
		return
	end
	self:Destroy()
	self.key = key
	if found then
		local player, want = found, on
		local root = player.Character.PrimaryPart
		self.stop = Hud:Offer("home.invite", {
			icon = if want then "hammer" else "cross",
			at = function()
				return if root.Parent then root.Position + Vector3.new(0, 5, 0) else nil
			end,
			x = root.Position.X,
			z = root.Position.Z,
			reach = if want then NEAR else CLOSE,
			order = if want then 5 else 9,
			fn = function()
				task.spawn(function()
					self:_ask(player, want)
				end)
			end,
		})
	end
end

function Invite:Destroy()
	if self.stop then
		self.stop()
	end
	self.stop, self.key = nil, nil
end

return Invite
