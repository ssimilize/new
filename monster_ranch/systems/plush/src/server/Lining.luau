--[[
	Lining, server: who is under the quilt. One falls in where the zip stands open and comes up at her chin, or back at the zip. Whoever grows down there
	bursts out through a seam. Rules: shared/Lining.

		local lining = Lining.new(shelf)     shelf = { ctx, Bag, Mount, Land, size(player), tell(fact), out(cord), lead(player) }
		lining:Step(folk)
		lining:Pocket(n, { player })         it is turned out: each is paid once a game day
		lining:Knot(n)                       one end is pulled all the way
		lining:Left(player)                  she is in another land now
		lining:Gone(player)

	Global    knot = { seed, loose = 0..3 }     a new one is tied when the last has left
	Session   lining = boolean
	Save      pocket = { day, got = { [p<n>] = true } }, through = game day
	Facts     pocket { n, users }     knot { n, good }     in | burst | chin { user }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Plush.Config)
local Rules = require(ReplicatedStorage.Systems.Plush.Lining)
local LINING = Config.LINING

local Lining = {}
Lining.__index = Lining

function Lining.new(shelf: any): any
	shelf.ctx:Global().knot = { seed = 1, loose = 0 }
	return setmetatable({ shelf = shelf, who = {} }, Lining)
end

local function day(ctx: any): number
	return ctx:Now() // Lands.DAY
end

function Lining:_set(player: any, on: boolean)
	local ctx = self.shelf.ctx
	self.who[player] = if on then ctx:Exact() else nil
	local session = ctx:Session(player)
	if session and session.lining ~= on then
		session.lining = on
		ctx:DirtySession(player, "lining")
	end
end

function Lining:_up(player: any, x: number, z: number, what: string)
	local shelf = self.shelf
	local wx, wz = Config.at(x, z)
	self:_set(player, false)
	shelf.Mount:Put(player, wx, shelf.Land:Height(wx, wz), wz, "lining")
	shelf.tell({ what = what, user = player.UserId })
end

function Lining:_in(player: any)
	local shelf = self.shelf
	self:_set(player, true)
	local x, z = Config.at(LINING.east - 14, 0)
	shelf.Mount:Put(player, x, LINING.y + 26, z, "lining", math.pi / 2)
	shelf.tell({ what = "in", user = player.UserId })
end

-- Taken out of the land from down there: by the way home, into a dream.
function Lining:Left(player: any)
	if self.who[player] then
		self:_set(player, false)
	end
end

function Lining:Step(folk: any)
	local shelf = self.shelf
	local ctx, Mount = shelf.ctx, shelf.Mount
	local out, knot = shelf.out("zip"), ctx:Global().knot
	for player in folk do
		local at, since = Mount:Where(player), self.who[player]
		local x, z = at.x - Config.LAND.x, at.z - Config.LAND.z
		if not since then
			if
				out >= LINING.open
				and Rules.enters(shelf.size(player), x, z, out)
				and at.y > LINING.y + 100
				and at.y < shelf.Land:Floor(at.x, at.z) + 34 -- from the padding beside it as well
				and Mount:Lead(player)
				and not Mount:Busy(player)
				and not Mount:Behind(player)
				and not ctx:Session(player).cord
			then
				self:_in(player)
				for other in folk do
					if other ~= player and Mount:Behind(other) == player then
						self:_in(other) -- who sits behind her falls too, and stands on her own feet down there
					end
				end
			end
		elseif at.y > LINING.y + 100 then
			self:_set(player, false) -- somebody else has put her elsewhere
		elseif ctx:Exact() - since > 1 and not Mount:Busy(player) then
			local way = Rules.way(x, z, knot.loose)
			if shelf.size(player) > 1 then
				self:_up(player, x, z, "burst")
			elseif way == "zip" then
				self:_up(player, Config.ById.zip.x + 8, Config.ById.zip.z, "zip")
			elseif way == "chin" then
				self:_up(player, LINING.chin.x, LINING.chin.z, "chin")
				local save = ctx:Section(player)
				if save.through ~= day(ctx) then
					save.through = day(ctx)
					ctx:Dirty(player, "through")
					shelf.Bag:Add(player, "star", "all", LINING.stars.through, "lining")
				end
				ctx.Bus:Publish("Lining", player, { land = "plush" })
			end
		end
	end
	if next(self.who) == nil and knot.loose > 0 then
		knot.seed, knot.loose = math.floor(ctx:Exact()) % 100000, 0
		ctx:DirtyGlobal("knot")
	end
end

function Lining:Pocket(n: number, who: { any })
	local shelf, users = self.shelf, {}
	local ctx = shelf.ctx
	for _, player in who do
		local save, today = ctx:Section(player), day(ctx)
		table.insert(users, player.UserId)
		if save.pocket.day ~= today then
			save.pocket = { day = today, got = {} }
		end
		if not save.pocket.got["p" .. n] then
			save.pocket.got["p" .. n] = true
			ctx:Dirty(player, "pocket")
			shelf.Bag:Add(player, "star", "all", LINING.stars.pocket, "pocket")
		end
	end
	shelf.tell({ what = "pocket", n = n, users = users })
end

function Lining:Knot(n: number)
	local ctx = self.shelf.ctx
	local knot = ctx:Global().knot
	if knot.loose >= 3 then
		return
	end
	local good = Rules.order(knot.seed)[knot.loose + 1] == n
	-- The wrong end draws it tight again, by one turn.
	knot.loose = if good then knot.loose + 1 else math.max(0, knot.loose - 1)
	ctx:DirtyGlobal("knot")
	self.shelf.tell({ what = "knot", n = n, good = good })
end

function Lining:Gone(player: any)
	self.who[player] = nil
end

return Lining
