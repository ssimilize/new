--[[
	Others: whoever else is in the air. A small flyer with a ribbon winds around the tower where `global.Flight.flyers`
	says; the character on the ground is unseen meanwhile. The same way as the player's own, only without items.

		local others = Others.new(ctx, parent, things, body)      body(options, userId) -> flyer: a hero or the doll
		others:Step(dt, busy)       busy: the player flies too; then the others move at half the rate
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ranch = require(ReplicatedStorage.Content.Ranch)
local Sky = require(ReplicatedStorage.Content.Sky)

local Hidden = require(script.Parent.Hidden)
local Tail = require(script.Parent.Tail)

local Others = {}
Others.__index = Others

local LOOPS = 4 -- so many of the others may drop bubbles, hearts and so on
local LOOK = 0.25 -- seconds between looks at who flies
local LYING = CFrame.Angles(-math.pi / 2, 0, 0)
local COLOURS = {
	Color3.fromRGB(255, 122, 172),
	Color3.fromRGB(124, 224, 90),
	Color3.fromRGB(255, 176, 66),
	Color3.fromRGB(96, 200, 255),
	Color3.fromRGB(190, 130, 255),
}

function Others.new(ctx: any, parent: Instance, things: any, body: (any, number) -> any)
	return setmetatable(
		{ _ctx = ctx, _parent = parent, _things = things, _body = body, _all = {}, _look = 0, _wait = 0 },
		Others
	)
end

function Others:_plot(userId: number): number?
	local plots = self._ctx.Store:Get("global.Ranch.plots")
	for key, row in if type(plots) == "table" then plots else {} do
		if row.user == userId then
			return tonumber(string.sub(key, 2)) -- "p3"
		end
	end
	return nil
end

function Others:_start(key: string, row: any)
	local userId = tonumber(string.sub(key, 2)) or 0
	local player = Players:GetPlayerByUserId(userId)
	local character = player and player.Character
	local slot = self:_plot(userId) or userId % Sky.PLOTS + 1
	local plot = Sky.plot(slot)
	local from = (plot * CFrame.new((Ranch.ends(4)))).Position
	local one = {
		way = Sky.way({ from = from, to = (plot * CFrame.new(Ranch.PAD)).Position, top = row.top }),
		flyer = self._body({ character = character, parent = self._parent, reduced = true }, userId),
		hidden = if character then Hidden.new(character) else nil,
		row = row,
	}
	one.flyer:Pose("fly")
	local loops = 0
	for _, other in self._all do
		loops += if other.row.trail then 1 else 0
	end
	one.trail = Tail.new(
		self._ctx.Stage,
		self._things,
		one.flyer.Folder:FindFirstChild("Scarf"),
		row.trail,
		{ colour = COLOURS[userId % #COLOURS + 1], loop = loops < LOOPS }
	)
	self._all[key] = one
end

function Others:_stop(key: string)
	local one = self._all[key]
	self._all[key] = nil
	one.trail:Stop()
	one.flyer:Destroy()
	if one.hidden then
		one.hidden:Destroy()
	end
end

function Others:_who()
	local list = self._ctx.Store:Get("global.Flight.flyers") or {}
	local mine = "u" .. self._ctx.Player.UserId
	for key in self._all do
		if not list[key] then
			self:_stop(key)
		end
	end
	for key, row in list do
		if key ~= mine and type(row) == "table" then
			local one = self._all[key]
			if not one then
				self:_start(key, row)
			elseif one.row ~= row then
				if row.leg == 2 and one.row.leg ~= 2 then
					one.way:Rocket(row.top)
					one.flyer:Pose("fall")
				end
				one.row = row
			end
		end
	end
end

function Others:Step(dt: number, busy: boolean)
	self._look -= dt
	if self._look <= 0 then
		self._look = LOOK
		self:_who()
	end
	self._wait += dt
	if next(self._all) == nil or self._wait < (if busy then 1 / 20 else 1 / 40) then
		return
	end
	local passed = self._wait
	self._wait = 0
	local clock = self._ctx:Now()
	for _, one in self._all do
		local row, way = one.row, one.way
		local share = (clock - row.at) / math.max(row.seconds, 0.1)
		local frame
		if row.leg == 2 then
			frame = way:Down(math.clamp(share, 0, 1) * way.Dive)
		elseif share <= 1 then
			frame = way:Up(math.max(share, 0) * way.Climb)
		else -- at the top, choosing a nest
			local top = way:Up(way.Climb)
			frame = top + Vector3.new(0, math.sin(clock * 2) * 1.5, 0)
		end
		-- Nobody sees the thumb of another: a gentle swing instead.
		local x, y = math.sin(clock * 1.7 + row.at) * 7, math.cos(clock * 1.3) * 3
		local flyer = one.flyer
		flyer:Pass(passed)
		flyer:Wind(-frame.LookVector, math.cos(clock * 1.7 + row.at) * 12, 0, frame.XVector, frame.YVector)
		local body = frame * CFrame.new(x, y, 0) * (if row.leg == 2 then CFrame.identity else LYING)
		flyer:Place(body * CFrame.new(0, -flyer.Doll.Height * 0.5, 0))
		one.trail:Step(passed, frame, body.Position)
		if one.hidden then
			one.hidden:Step(passed)
		end
	end
	if not busy then
		self._things:Flush()
	end
end

return Others
