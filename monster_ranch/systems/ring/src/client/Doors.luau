--[[
	Doors: how a fight begins on the screen. One prompt over the wild one that has bowed to me, one over a fight of somebody else
			near me: a friend of Roblox walks in, everybody else while the owner holds up the paw. The prompt itself is Hud's: E, Y or a finger. Whoever wants to play against me is folk's prompt.


		Doors.new(ctx, Config) -> doors
				doors:Fights(fights, uid)      the rows of the world
				doors:Again(key, size, now)    lost, and it still stands there: once more, at once or for AGAIN seconds with one press

]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BigRows = require(ReplicatedStorage.Content.Big)
local Stand = require(script.Parent.Stand)

local Doors = {}
Doors.__index = Doors

function Doors.new(ctx, Config)
	local self = setmetatable({
		ctx = ctx,
		Config = Config,
		open = {}, -- [name] = stop
		busy = false, -- I am in a fight myself
		bowed = nil :: any, -- the last one of these that still waits
		bows = {}, -- those that have bowed to her, in this order
		friends = {}, -- [user id] = is she a friend of Roblox, asked once
	}, Doors) :: any

	ctx.Cue:Subscribe("Wild.Bowed", function(row)
		self:_out(row.key)
		table.insert(self.bows, row)
		self.bowed = row
		self:_bow()
	end)
	ctx.Cue:Subscribe("Wild.Rested", function(row)
		self:_out(row.key)
		if self.bowed and self.bowed.key == row.key then
			self.bowed = self.bows[#self.bows]
			self:_bow()
		end
	end)
	return self
end

function Doors:_out(key: string)
	for index = #self.bows, 1, -1 do
		if self.bows[index].key == key then
			table.remove(self.bows, index)
		end
	end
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
	local place = row and Wild and Wild:At(row.key)
	if place then
		Stand.Expect(self.ctx, place.Position.X, place.Position.Z)
	end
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

local AGAIN = 25

function Doors:Again(key: string, size: number, now: boolean?)
	if now then
		self:_go("Challenge", { key = key })
		return
	end
	local Wild = self.ctx:Get("Wild")
	if not Wild then
		return
	end
	local studs = BigRows.SIZES[size + 1].studs
	self:_set("ring_again", {
		icon = "ring",
		x = 0,
		z = 0,
		at = function()
			local at = Wild:At(key)
			return at and at.Position
		end,
		up = studs * 1.1 + 1,
		reach = self.Config.REACH + studs / 2,
		order = 39,
		fn = function()
			self:_set("ring_again", nil)
			self:_go("Challenge", { key = key })
		end,
	})
	local mine = self.open.ring_again
	task.delay(AGAIN, function()
		if mine and self.open.ring_again == mine then
			self:_set("ring_again", nil)
		end
	end)
end

-- May I walk in? Roblox takes a moment to say who is a friend; then the doors are looked at again.
function Doors:_welcome(row: any): boolean
	local side = row.owner and row.sides[row.owner]
	local Hud = self.ctx:Get("Hud")
	local owner = side and Players:GetPlayerByUserId(side.user)
	if not side or owner and Hud and Hud.Hidden and Hud:Hidden(self.ctx.Player, owner) then
		return false
	elseif row.help then
		return true
	elseif self.friends[side.user] == nil then
		self.friends[side.user] = false
		task.spawn(function()
			local ok, friend = pcall(function()
				return self.ctx.Player:IsFriendsWith(side.user)
			end)
			if not (ok and friend) then
				-- Roblox did not answer, or they become friends while they play: it is asked again.
				task.wait(if ok then 60 else 4)
				self.friends[side.user] = nil
				return
			end
			self.friends[side.user] = true
			self:Fights(self.fights, self.uid)
		end)
	end
	return self.friends[side.user]
end

function Doors:Fights(fights: any, uid: string)
	self.fights, self.uid = fights, uid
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
		if
			row.kind == "wild"
			and not row.over
			and not row.alone
			and not busy
			and n < self.Config.MOST
			and self:_welcome(row)
		then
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

return Doors
