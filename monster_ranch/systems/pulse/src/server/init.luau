--[[
	Pulse, server: where players stop, told to Roblox's analytics. It listens to the topics of content/Pulse and changes
	nothing in the game.

	Save      done = { [funnel step] = true }: reported, never again;  days = real days on which she has played;  day = the last one
	Session   none: per player only what she did last, when she came and the stars seen in her purse
	Hears     Kernel.PlayerReady, Kernel.PlayerLeaving and every topic of content/Pulse
	Reads     Mount (land, what she rides), Big (its size), Bag (stars), each only if it is there
	Actions, events, topics   none

	Analytics Onboarding  the first evening, content/Pulse Funnel
	          Custom      Leave, Stopped, Step, Back, First, Friend, Play
	          Economy     "stars": sources by why; what is gone from the purse without a topic is one sink, "spent"

	Nothing here yields, and nothing here throws into whoever publishes. Names, ids and free text never leave: a field is a
	fixed word of content/Pulse or a word of letters (shared/Rules.word).
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Config = require(ReplicatedStorage.Content.Pulse)
local Rules = require(ReplicatedStorage.Systems.Pulse.Rules)

local READY, LEAVING = "Kernel.PlayerReady", "Kernel.PlayerLeaving"

local Pulse = {
	Name = "Pulse",
	OptionalDependencies = { "Bag", "Big", "Mount" },
	Profile = {
		Version = 1,
		Default = function()
			return { done = {}, days = 0, day = 0 }
		end,
	},
}

local ctx: any
local states: { [any]: any } = {} -- [player] = { joined?, doing, at, returning, stars? }
local gone: { [any]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local box: any, purse: any
local rows: { [string]: { any } } = {} -- [topic] = rows of content/Pulse
local steps: { [string]: { number } } = {} -- [topic] = places in the funnel
local sizes: { string } = {}
local warned = false

for _, size in Big.SIZES do
	table.insert(sizes, size.id)
end

local function safe(fn: (...any) -> ()): (...any) -> ()
	return function(...)
		local ok, err = pcall(fn, ...)
		if not ok and not warned then
			warned = true
			warn("[Pulse] " .. tostring(err))
		end
	end
end

-- Her state and save, or nothing for nobody: many topics have no player, and some speak of one who has gone.
local function of(player: any): (any, any)
	if player == nil or gone[player] then
		return nil, nil
	end
	local save = ctx:Section(player)
	if not save then
		return nil, nil
	end
	local state = states[player]
	if not state then
		state = { doing = "quiet", at = 0, returning = false }
		states[player] = state
	end
	return state, save
end

local function stars(player: any): number?
	local Bag = ctx:GetSystem("Bag")
	return if Bag then Bag:Count(player, "star", "all") else nil
end

local function here(player: any): (string?, string?)
	local Mount, Bigs = ctx:GetSystem("Mount"), ctx:GetSystem("Big")
	local at = Mount and Mount:Where(player)
	local body = Mount and Mount:Lead(player)
	return at and at.land, if body and Bigs then sizes[Bigs:Size(body) + 1] else nil
end

local function queue(player: any, name: string, item: any)
	local about = Config.Events[name]
	item.player, item.name, item.rank = player, name, about.rank
	item.due = ctx:Exact() + about.wait
	item.value = item.value or 1
	Rules.put(box, item, Config.Purse.most)
end

local function event(player: any, name: string, fields: { string }, value: number?)
	local key = `{player.UserId}|{name}|{table.concat(fields, "|")}`
	queue(player, name, { key = key, fields = fields, value = value })
end

local function money(player: any, source: boolean, why: string, amount: number)
	queue(
		player,
		"Money",
		{ key = `{player.UserId}|Money|{source}|{why}`, source = source, why = why, value = amount }
	)
end

-- What has left her purse since the last look, and no topic said so.
local function settle(player: any, state: any)
	local now = state.stars and stars(player)
	if now then
		if state.stars > now then
			money(player, false, "spent", state.stars - now)
		end
		state.stars = now
	end
end

local function send(item: any)
	local player, analytics = item.player, ctx.Analytics
	if item.name == "Funnel" then
		analytics.Onboarding(player, item.step, item.label)
	elseif item.name == "Money" then
		local balance = stars(player) or 0
		analytics.Economy(player, item.source, Config.Currency, item.value, balance, "Gameplay", item.why)
	else
		local f = item.fields
		analytics.Custom(player, item.name, item.value, {
			CustomField01 = f[1],
			CustomField02 = f[2],
			CustomField03 = f[3],
		})
	end
end

local function flush(leaving: any?)
	local now, players = ctx:Exact(), #ctx:Players()
	for _, item in Rules.due(box, now, leaving) do
		if Rules.take(purse, now, Rules.limit(Config.Purse, players, item.rank)) then
			Rules.remove(box, item)
			send(item)
		elseif leaving then -- there is no later for her
			Rules.remove(box, item)
			box.dropped += 1
		end
	end
end

local function reach(player: any, state: any, save: any, index: number)
	local step = Config.Funnel[index]
	if save.done[step.id] then
		return
	end
	save.done[step.id] = true
	queue(player, "Funnel", { step = index, label = step.id })
	local played = (ctx:Meta(player).playSeconds or 0) + ctx:Exact() - (state.joined or ctx:Exact())
	event(player, "Step", { step.id }, math.floor(played / 60))
end

local function heard(topic: string, player: any, payload: any)
	local state, save = of(player)
	if not state then
		return
	end
	payload = if type(payload) == "table" then payload else {}
	for _, index in steps[topic] or {} do
		if Rules.matches(Config.Funnel[index].when, payload) then
			reach(player, state, save, index)
		end
	end
	for _, row in rows[topic] or {} do
		if not Rules.matches(row.when, payload) then
			continue
		end
		if row.money then
			local n = payload.n
			if type(n) == "number" and n > 0 and n % 1 == 0 then
				if not state.stars then
					local now = stars(player)
					state.stars = now and now - n
				end
				state.stars = state.stars and state.stars + n
				money(player, true, Rules.word(payload.why), n)
			end
		end
		if row.doing then
			state.doing, state.at = row.doing, ctx:Exact()
			if state.returning and row.doing ~= "story" then
				state.returning = false
				event(player, "First", { row.doing, Rules.span(Config.Days, save.days) })
			end
		end
		if row.event then
			local land = here(player)
			local private = { player.Name, player.DisplayName }
			event(
				player,
				row.event,
				Rules.fields(row.fields, payload, { land = land, sizes = sizes, private = private })
			)
		end
	end
end

local function arrived(player: any, info: any)
	local state, save = of(player)
	if not state then
		return
	end
	state.joined = ctx:Exact()
	state.stars = state.stars or stars(player)
	local today = ctx:Day()
	if save.day ~= today then
		save.day = today
		save.days += 1
		if save.days > 1 then
			state.returning = true
			local hours = (info and info.awaySeconds or 0) / 3600
			event(
				player,
				"Back",
				{ Rules.span(Config.Days, save.days), Rules.span(Config.Away, hours) },
				save.days
			)
		end
	end
	heard(READY, player, info)
end

local function left(player: any)
	local state, save = of(player)
	if state and state.joined then
		settle(player, state)
		local now = ctx:Exact()
		local minutes = (now - state.joined) / 60
		local span = Rules.span(Config.Minutes, minutes)
		local land, size = here(player)
		local doing = if now - state.at <= Config.Quiet then state.doing else "quiet"
		local body = `{Rules.word(land)} {Rules.word(size)}`
		event(player, "Leave", { span, doing, body }, math.floor(minutes))
		if save.days <= 1 then
			for _, step in Config.Funnel do
				if not save.done[step.id] then
					event(player, "Stopped", { step.id, span })
					break
				end
			end
		end
		flush(player)
	end
	states[player] = nil
	if player ~= nil then
		gone[player] = true
	end
end

function Pulse.Init(context: any)
	ctx = context
	warned = false
	table.clear(states)
	table.clear(rows)
	table.clear(steps)
	box, purse = Rules.box(), Rules.purse()
	if not Config.On or ctx.Services.IsStudio then
		return
	end
	local topics: { [string]: boolean } = {}
	for _, row in Config.Rows do
		rows[row.topic] = rows[row.topic] or {}
		table.insert(rows[row.topic], row)
		topics[row.topic] = true
	end
	for index, step in Config.Funnel do
		steps[step.topic] = steps[step.topic] or {}
		table.insert(steps[step.topic], index)
		topics[step.topic] = true
	end
	topics[READY], topics[LEAVING] = nil, nil
	for topic in topics do
		ctx.Bus:Subscribe(
			topic,
			safe(function(player, payload)
				heard(topic, player, payload)
			end)
		)
	end
	ctx.Bus:Subscribe(READY, safe(arrived))
	ctx.Bus:Subscribe(LEAVING, safe(left))
	ctx:Every(
		Config.Purse.every,
		safe(function()
			for player, state in states do
				settle(player, state)
			end
			flush()
		end)
	)
end

return Pulse
