--[[
	Visit: the ranches of the others. A bubble carries me to a gate; there I can send my giant to help with the next jump,
	stick something nice on the board, or fly along. The boards and the pets that wait beside a ramp stand here too.

		local visit = Visit.new(world, bubble)
		visit:Go(user)   visit:Home()   visit:Help(user, on)   visit:Along(user, on)   visit:Stick(user, sticker)
		visit.At()       Live: the neighbour whose ranch I stand on, { user, name, plot }, or nil
		visit.Picking    Live: the box of stickers is open
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ranch = require(ReplicatedStorage.Content.Ranch)
local Sky = require(ReplicatedStorage.Content.Sky)
local Live = require(ReplicatedStorage.Packages.Live)
local Config = require(ReplicatedStorage.Systems.Together.Config)
local Spots = require(ReplicatedStorage.Systems.Together.Spots)

local Ask = require(script.Parent.Ask)

local NEAR = 170 -- stickers are put up from here
local HALF = 64
local COME = 1.4
local WAITS = 3 -- pets one sees beside a ramp
local STICKERS = {}
for index, name in Config.STICKERS do
	STICKERS[index] = "toon/sticker_" .. name
end

local Visit = {}
Visit.__index = Visit

function Visit.new(world: any, bubble: any)
	return setmetatable({
		world = world,
		bubble = bubble,
		boards = {}, -- [plot] = { board, stickers, count, said }
		mine = {}, -- [user] = { s, till }: what I just stuck, until the server shows it to everybody
		guests = {}, -- [helper's key] = { critter, owner, mine?, line, from? }
		look = 0,
		At = Live.Value(nil :: any),
		Picking = Live.Value(false),
	}, Visit)
end

function Visit:_plots(): any
	return self.world.ctx.Store:Get("global.Ranch.plots") or {}
end

function Visit:PlotOf(user: number): (number?, any)
	for index = 1, Sky.PLOTS do
		local row = self:_plots()["p" .. index]
		if row and row.user == user then
			return index, row
		end
	end
	return nil, nil
end

-- ─── There and back ──────────────────────────────────────────────────────────────────

function Visit:Go(user: number)
	local index = self:PlotOf(user)
	if not index then
		self.world.ctx.UI.Toast({ Text = "They just left.", Icon = "home" })
		return
	end
	local plot = Sky.plot(index)
	self.bubble:Ride(CFrame.lookAlong(plot * Spots.VISIT, -plot.LookVector))
end

function Visit:Home()
	local plot = self.world.plot
	self.bubble:Ride(CFrame.lookAt(plot * Vector3.new(47, 0, 10), plot * Vector3.new(6, 0, -36)))
end

function Visit:_tell(action: string, args: any, done: (any) -> ())
	local ctx = self.world.ctx
	task.spawn(function()
		local ok, answer = Ask(ctx, action, args)
		if ok then
			done(answer)
		else
			ctx.UI.Toast({ Text = answer or "Connection problem. Try again.", Icon = "paw", Kind = "bad" })
		end
	end)
end

function Visit:Help(user: number, on: boolean)
	self:_tell("Help", { user = if on then user else nil }, function()
		if on then
			self.world.ctx.UI.Toast({ Text = "Your pet jumps last in their next launch!", Icon = "jump" })
		end
	end)
end

function Visit:Along(user: number, on: boolean)
	self:_tell("Along", { user = if on then user else nil }, function()
		if on then
			self.world.ctx.UI.Toast({ Text = "You fly along on their next jump!", Icon = "feather" })
		end
	end)
end

function Visit:Decline(user: number)
	self:_tell("Decline", { user = user }, function() end)
end

function Visit:Stick(user: number, sticker: string)
	self.Picking(false)
	self:_tell("Sticker", { user = user, sticker = sticker }, function()
		self.mine[user] = { s = sticker, till = self.world.ctx:Now() + 60 }
		self.look = 0
		local index = self:PlotOf(user)
		if index then
			local at = Sky.plot(index) * (Spots.BOARD + Vector3.new(0, 4.4, 0))
			local Stage = self.world.ctx.Stage
			Stage.Sound:Play("sticker", { at = at })
			Stage.Fx:Burst("hearts", at, { size = 1.6 })
			Stage.Buzz("light")
		end
	end)
end

-- ─── Boards ──────────────────────────────────────────────────────────────────────────

function Visit:_clear(index: number)
	local entry = self.boards[index]
	if entry then
		self.boards[index] = nil
		local Kit = self.world.ctx.World.Kit
		Kit:Drop(entry.board)
		for _, thing in entry.stickers do
			Kit:Drop(thing)
		end
	end
end

-- What the board shows: the list of the server, and mine at its end when it is not there yet.
function Visit:_list(row: any): { any }
	local list = row.together and row.together.stickers or {}
	local mine = self.mine[row.user]
	if not mine then
		return list
	end
	local name, last = self.world.ctx.Player.DisplayName, list[#list]
	if self.world.ctx:Now() > mine.till or last and last.s == mine.s and last.n == name then
		self.mine[row.user] = nil
		return list
	end
	local out = table.move(list, math.max(1, #list - Config.STICKERS_SHOWN + 2), #list, 1, {})
	table.insert(out, { s = mine.s, n = name })
	return out
end

local function said(row: any, list: { any }, near: boolean): string
	local words = { tostring(row.user) }
	if near then
		for _, one in list do
			table.insert(words, one.s)
		end
	end
	return table.concat(words, " ")
end

function Visit:_board(index: number, row: any)
	local world = self.world
	local plot = Sky.plot(index)
	local near = world.near(plot.Position, NEAR)
	local list = self:_list(row)
	local now = said(row, list, near)
	local entry = self.boards[index]
	if entry and entry.said == now then
		return
	end
	self:_clear(index)
	local Kit = world.ctx.World.Kit
	-- Its face to whoever stands on the grass and comes from the gate.
	local at = plot * CFrame.new(Spots.BOARD) * CFrame.Angles(0, math.rad(-14), 0)
	local put = { parent = world.folder, shadow = false }
	local stickers = {}
	if near then
		for place, one in list do
			local across, down = (place - 1) % 4, (place - 1) // 4
			local wild = math.sin(place * 12.9 + index)
			stickers[place] = Kit:Put(
				"toon/sticker_" .. one.s,
				at
					* CFrame.new(-2.3 + 1.53 * across + 0.12 * wild, 5.7 - 1.3 * down, 0.42)
					* CFrame.Angles(0, 0, 0.28 * wild),
				put
			)
		end
	end
	self.boards[index] = { board = Kit:Put("toon/sticker_board", at, put), stickers = stickers, said = now }
end

-- ─── Who waits to help ───────────────────────────────────────────────────────────────

function Visit:_send(key: string)
	local entry = self.guests[key]
	if not entry then
		return
	end
	self.guests[key] = nil
	local critter = entry.critter
	if critter.gone then
		return
	end
	self.world.ctx.Stage.Sound:Play("poof", { at = critter.place.Position })
	self.world.ctx.Stage.Fx:Burst(
		"smoke",
		critter.place.Position,
		{ size = math.clamp(critter.height / 5, 0.6, 3) }
	)
	if entry.mine then
		critter:Stop()
		critter:LookAt(nil)
		critter:Place(entry.from)
		self.world.ctx:Get("Pets"):GiveBack(entry.line)
	else
		critter:Destroy()
	end
end

function Visit:_wait(owner: number, place: number, offer: any)
	local world = self.world
	local ctx, key = world.ctx, "u" .. offer.user
	local index = self:PlotOf(owner)
	if not index then
		return
	end
	local plot = Sky.plot(index)
	local mine = offer.user == ctx.Player.UserId
	local critter, from = nil, nil
	if mine then
		local Pets = ctx:Get("Pets")
		critter = Pets and Pets:Borrow(offer.line, "Together")
		if not critter then
			return
		end
		from = critter.place
	else
		critter = ctx.Critters.New({ line = offer.line, form = 2 })
		critter:Place(plot * CFrame.new(-90, 0, -60))
	end
	local spot = plot * CFrame.new(Spots.GUEST + Vector3.new(-12 * (place - 1), 0, 4 * (place - 1)))
	spot = CFrame.lookAt(spot.Position, plot * Ranch.SEESAW)
	critter:Stop()
	critter:Do("jump", { seconds = COME, to = spot.Position, height = 24 + critter.height, crouch = 0.25 })
	self.guests[key] = {
		critter = critter,
		owner = owner,
		line = offer.line,
		mine = mine,
		from = from,
		land = COME,
		spot = spot,
		next = 2,
	}
end

function Visit:_guests()
	local offers = self.world.ctx.Store:Get("global.Together.offers") or {}
	local wanted: { [string]: any } = {}
	for key, rows in offers do
		local owner = tonumber(string.sub(key, 2)) or 0
		local index = self:PlotOf(owner)
		local near = index and self.world.near(Sky.plot(index).Position, NEAR)
		for place, offer in rows do
			local mine = offer.user == self.world.ctx.Player.UserId
			if mine or near and place <= WAITS then
				wanted["u" .. offer.user] = { owner = owner, place = place, offer = offer }
			end
		end
	end
	for key, entry in table.clone(self.guests) do
		local want = wanted[key]
		if not want or want.owner ~= entry.owner or want.offer.line ~= entry.line then
			self:_send(key)
		end
	end
	if self.world.busy() then
		return
	end
	for key, want in wanted do
		if not self.guests[key] then
			self:_wait(want.owner, want.place, want.offer)
		end
	end
end

-- The seesaw takes all bodies it needs now: whoever waits here makes room.
function Visit:Make()
	for key, entry in table.clone(self.guests) do
		if entry.mine or entry.owner == self.world.ctx.Player.UserId then
			self:_send(key)
		end
	end
end

function Visit:Step(dt: number)
	for _, entry in self.guests do
		local critter = entry.critter
		if entry.land then
			entry.land -= dt
			if entry.land <= 0 then
				entry.land = nil
				self.world.ctx.Stage.Moment(
					if critter.height > 14 then "land.giant" else "land.heavy",
					entry.spot.Position,
					{ size = math.clamp(critter.height / 12, 0.4, 2) }
				)
				critter:Do("cheer")
			end
		else
			entry.next -= dt
			if entry.next <= 0 then
				entry.next = 5
				critter:Do("wave")
			end
		end
	end
	self.look -= dt
	if self.look > 0 then
		return
	end
	self.look = 0.25
	local plots = self:_plots()
	local feet = self.world.feet()
	local at = nil
	for index = 1, Sky.PLOTS do
		local row = plots["p" .. index]
		if row and row.user then
			self:_board(index, row)
			local spot = Sky.plot(index):PointToObjectSpace(feet)
			if
				row.user ~= self.world.ctx.Player.UserId
				and math.abs(spot.X) < HALF
				and math.abs(spot.Z) < HALF
				and spot.Y < 60
				and not self.world.busy()
			then
				at = { user = row.user, name = row.name, plot = index }
			end
		else
			self:_clear(index)
		end
	end
	local before = Live.Untrack(function()
		return self.At()
	end)
	if (before and before.user) ~= (at and at.user) then
		self.At(at)
		self.Picking(false)
	end
	if at then
		self.world.ctx.World.Kit:Expect(STICKERS) -- one of them I may put up
	end
	self:_guests()
end

function Visit:Destroy()
	for index in table.clone(self.boards) do
		self:_clear(index)
	end
	for key in table.clone(self.guests) do
		self:_send(key)
	end
end

return Visit
