--[[
	Sledges, server: the quilt is a slope (rules: shared/Slope). Whoever stands on it is pulled up and sledges down to Toon; as often as she likes.

		local sledges = Sledges.new(shelf)    shelf = { ctx, Mount, Land, size(player), tell(fact), has(player, cord) }
		sledges:Step(dt, folk)                folk = { [player] = ... } who is in the land
		sledges:Tap(player, at) -> n | nil    a finger just before a seam: how many she has hit so far
		sledges:Gone(player)
	Global    sledges = { [u<id>] = run }     Facts   sledged { user, hops }     Topic   Sledged { size, hops }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Plush.Config)
local Slope = require(ReplicatedStorage.Systems.Plush.Slope)
local SLOPE = Config.SLOPE

local Sledges = {}
Sledges.__index = Sledges

function Sledges.new(shelf: any): any
	shelf.ctx:Global().sledges = {}
	return setmetatable({ shelf = shelf, runs = {}, still = {}, rest = {}, count = 0 }, Sledges)
end

local function user(player: any): string
	return "u" .. player.UserId
end

function Sledges:_begin(player: any, x: number, z: number)
	local shelf = self.shelf
	if not shelf.Mount:Take(player, "sledge") then
		return
	end
	self.count += 1
	local run = {
		began = shelf.ctx:Exact(),
		size = shelf.size(player),
		from = math.clamp(x, SLOPE.top.x, SLOPE.foot.x),
		lane = Slope.lane(z, self.runs),
		kind = self.count % 3 + 1,
		hops = {},
	}
	self.runs[player] = run
	shelf.has(player, "sledge")
	shelf.ctx:Global().sledges[user(player)] = run
	shelf.ctx:DirtyGlobal("sledges", user(player))
end

function Sledges:_drop(player: any)
	self.runs[player] = nil
	self.shelf.ctx:Global().sledges[user(player)] = nil
	self.shelf.ctx:DirtyGlobal("sledges", user(player))
end

function Sledges:_end(player: any, run: any)
	local shelf, hops = self.shelf, 0
	for _ in run.hops do
		hops += 1
	end
	self:_drop(player)
	self.rest[player] = shelf.ctx:Exact() + SLOPE.rest
	local x, z = Config.at(SLOPE.foot.x + SLOPE.out, SLOPE.lanes[run.lane])
	shelf.Mount:Put(player, x, shelf.Land:Height(x, z), z, "sledge", math.rad(-90))
	shelf.Mount:Give(player, "sledge")
	shelf.has(player, false)
	shelf.tell({ what = "sledged", user = player.UserId, hops = hops })
	shelf.ctx.Bus:Publish("Sledged", player, { size = run.size, hops = hops })
end

function Sledges:Step(dt: number, folk: any)
	local shelf = self.shelf
	local ctx, Mount = shelf.ctx, shelf.Mount
	local now = ctx:Exact()
	for player, run in table.clone(self.runs) do
		local _, all = Slope.long(run)
		if now - run.began >= all then
			self:_end(player, run)
		end
	end
	if not Slope.open(ctx:Global().seek, now) then
		table.clear(self.still)
		return
	end
	for player in folk do
		local at = Mount:Where(player)
		local x, z = at.x - Config.LAND.x, at.z - Config.LAND.z
		local top = Slope.top(1, x, z, shelf.Land:Floor(at.x, at.z))
		local on = top
			and math.abs(at.y - top) < SLOPE.reach
			and shelf.size(player) <= 2
			and Mount:Lead(player) ~= nil
			and not Mount:Busy(player)
			and not Mount:Behind(player)
			and not ctx:Session(player).cord
			and (self.rest[player] or 0) < now
		self.still[player] = if on then (self.still[player] or 0) + dt else nil
		if on and self.still[player] >= SLOPE.still then
			self.still[player] = nil
			self:_begin(player, x, z)
		end
	end
end

function Sledges:Tap(player: any, at: number): (number?, boolean)
	local run = self.runs[player]
	if not run then
		return nil, false
	end
	local n = Slope.tap(run, at - run.began)
	if n and not run.hops["k" .. n] then
		run.hops["k" .. n] = true
		self.shelf.ctx:DirtyGlobal("sledges", user(player))
	end
	local hops = 0
	for _ in run.hops do
		hops += 1
	end
	return hops, n ~= nil
end

function Sledges:Gone(player: any)
	if self.runs[player] then
		self:_drop(player)
	end
	self.still[player], self.rest[player] = nil, nil
end

return Sledges
