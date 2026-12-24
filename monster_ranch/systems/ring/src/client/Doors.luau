--[[
	Doors: how a fight begins on the screen. One prompt over the wild one that has bowed to me, one over a fight of somebody else
	near me (I walk in and am in), one over a friend who asks me. The prompt itself is Hud's: E, Y or a finger.

		Doors.new(ctx, Config) -> doors
		doors:Fights(fights, uid)      the rows of the world        doors:Asked(ask | nil)      { user, cup, till }
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BigRows = require(ReplicatedStorage.Content.Big)

local Doors = {}
Doors.__index = Doors

function Doors.new(ctx, Config)
	local self = setmetatable({
		ctx = ctx,
		Config = Config,
		open = {}, -- [name] = stop
		busy = false, -- I am in a fight myself
		bowed = nil :: any,
	}, Doors) :: any
	ctx.Cue:Subscribe("Wild.Bowed", function(row)
		self.bowed = row
		self:_bow()
	end)
	ctx.Cue:Subscribe("Wild.Rested", function(row)
		if self.bowed and self.bowed.key == row.key then
			self.bowed = nil
			self:_bow()
		end
	end)
	return self
end

function Doors:_set(name: string, offer: any?)
	local Hud = self.ctx:Get("Hud")
	if self.open[name] then
		self.open[name]()
		self.open[name] = nil
	end
	if offer and Hud and Hud.Offer then
		self.open[name] = Hud:Offer(name, offer)
	end
end

-- The thumb is answered at once, by ear and hand; the fight itself comes with the word of the server.
function Doors:_go(action: string, args: any)
	local ctx = self.ctx
	ctx.Stage.Sound:Play("ring.pick", { body = 0 })
	ctx.Stage.Buzz("medium")
	if self.going then
		return
	end
	self.going = true
	task.spawn(function()
		local ok, why = ctx.Net:Request(action, args)
		self.going = false
		local Hud = ctx:Get("Hud")
		if not ok and Hud and type(why) == "string" then
			Hud:Toast({ Text = why, Icon = "ring" })
		end
	end)
end

function Doors:_bow()
	local row = if self.busy then nil else self.bowed
	local Wild = self.ctx:Get("Wild")
	local studs = row and BigRows.SIZES[row.size + 1].studs or 0
	-- The first one of the day is wet with dew.
	local Dew = self.ctx:Get("Dew")
	if self.dry then
		self.dry()
		self.dry = nil
	end
	if row and Wild and Dew then
		self.dry = Dew:Drops(function()
			local at = Wild:At(row.key)
			return at and at.Position
		end, "ring", studs * 0.4)
	end

	self:_set("ring_bow", row and {
		icon = "ring",
		x = 0,
		z = 0,
		at = function()
			local at = Wild and Wild:At(row.key)
			return at and at.Position
		end,
		up = studs * 1.1 + 1,
		reach = self.Config.REACH + studs / 2,
		order = 40,
		fn = function()
			self:_go("Challenge", { key = row.key })
		end,
	} or nil)
end

function Doors:Fights(fights: any, uid: string)
	local busy = false
	for _, row in fights do
		busy = busy or row.sides[uid] ~= nil
	end
	local seen = {}
	for id, row in fights do
		local n = 0
		for _ in row.sides do
			n += 1
		end
		if row.kind == "wild" and not row.over and not row.endless and not busy and n < self.Config.MOST then
			seen["ring_" .. id] = true
			if not self.open["ring_" .. id] then
				self:_set("ring_" .. id, {
					icon = "friends",
					x = row.x,
					z = row.z,
					up = BigRows.SIZES[row.foe.body + 1].studs + 1,
					reach = self.Config.REACH * 2 - 6,
					order = 35,
					fn = function()
						self:_go("Join", { fight = id })
					end,
				})
			end
		end
	end
	for name in table.clone(self.open) do
		if string.sub(name, 1, 6) == "ring_f" and not seen[name] then
			self:_set(name, nil)
		end
	end
	if busy ~= self.busy then
		self.busy = busy
		self:_bow()
	end
end

function Doors:Asked(ask: any)
	local friend = ask and Players:GetPlayerByUserId(ask.user)
	self:_set("ring_ask", friend and {
		icon = "ring",
		x = 0,
		z = 0,
		at = function()
			local figure = friend.Character
			return figure and figure:GetPivot().Position
		end,
		up = 4,
		reach = self.Config.REACH * 2,
		order = 45,
		fn = function()
			self:_go("Accept", { user = ask.user })
		end,
	} or nil)
	if friend then
		self.ctx.Stage.Sound:Play("asks", {})
	end
end

return Doors
