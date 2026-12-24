--[[
	Pals, server: who is in the arms of the bear, hangs on the mobile or sits on the needle of the tower, and who has just been shaken off the sheep
	(rules: shared/Pals).

		local pals = Pals.new(shelf)         shelf = { ctx, Mount, Land, size(player), tell(fact), has(player, cord) }
		pals:Step(dt, folk)                  folk = { [player] = { moves } }          pals:Gone(player)
	Facts     lift | hug | needle { user, size }
	Topic     Carried { by = "bear" | "mobile" | "needle" }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Plush.Config)
local Rules = require(ReplicatedStorage.Systems.Plush.Pals)
local LIFT, HUG, NEEDLE = Config.LIFT, Config.HUG, Config.NEEDLE
local BY = { hug = "bear", lift = "mobile", needle = "needle" }

local Pals = {}
Pals.__index = Pals

function Pals.new(shelf: any): any
	return setmetatable({ shelf = shelf, rides = {}, still = {}, rest = {} }, Pals)
end

function Pals:_take(player: any, what: string, row: any)
	local shelf = self.shelf
	if shelf.Mount:Take(player, what) then
		shelf.has(player, what)
		self.rides[player] = { what = what, row = row, till = shelf.ctx:Exact() + row.seconds }
		shelf.tell({ what = what, user = player.UserId, size = shelf.size(player) })
	end
end

function Pals:_down()
	local shelf = self.shelf
	local now = shelf.ctx:Exact()
	for player, ride in self.rides do
		if now >= ride.till then
			local to = ride.row.to
			local x, z = Config.at(to.x, to.z)
			self.rides[player] = nil
			self.rest[player] = now + HUG.rest
			shelf.Mount:Put(player, x, shelf.Land:Floor(x, z) + ride.row.up, z, ride.what)
			shelf.Mount:Give(player, ride.what)
			shelf.has(player, false)
			shelf.ctx.Bus:Publish("Carried", player, { by = BY[ride.what] })
		end
	end
end

function Pals:Step(dt: number, folk: any)
	local shelf = self.shelf
	local ctx, Mount, Land = shelf.ctx, shelf.Mount, shelf.Land
	local now = ctx:Exact()
	self:_down()
	local turns, shakes = ctx:Global().turns > now, Rules.sheep(now) == "shakes"
	for player, one in folk do
		local at = Mount:Where(player)
		local x, z = at.x - Config.LAND.x, at.z - Config.LAND.z
		if
			shakes
			and Rules.on(x, at.y, z, Land:Floor(Config.at(Config.SHEEP.x, Config.SHEEP.z)))
			and Mount:Stuff(player) ~= "plush"
		then
			Mount:Lend(player, { studs = 90 }, 2)
		end
		local size, up = shelf.size(player), math.abs(at.y - Land:Floor(at.x, at.z))
		local free = size <= 2
			and Mount:Lead(player) ~= nil
			and not Mount:Busy(player)
			and not Mount:Behind(player)
			and not ctx:Session(player).cord
			and (self.rest[player] or 0) < now
		if
			free
			and turns
			and up < 12
			and (x - LIFT.x) ^ 2 + (z - LIFT.z) ^ 2 < (LIFT.reach + Config.WIDE[size + 1]) ^ 2
		then
			self:_take(player, "lift", LIFT)
			continue
		end
		-- Two take whoever sits still: the bear, and up there the needle.
		local what, row = nil, nil
		if free and not one.moves then
			if up < HUG.lap and (x - HUG.x) ^ 2 + (z - HUG.z) ^ 2 < HUG.reach ^ 2 then
				what, row = "hug", HUG
			elseif Rules.top(x, at.y - Land:Floor(Config.at(NEEDLE.x, NEEDLE.z)), z) then
				what, row = "needle", NEEDLE
			end
		end
		local still = if what then (self.still[player] or 0) + dt else nil
		if what and still >= row.still then
			still = nil
			self:_take(player, what, row)
		end
		self.still[player] = still
	end
end

function Pals:Gone(player: any)
	self.rides[player], self.still[player], self.rest[player] = nil, nil, nil
end

return Pals
