--[[
	Shore, server: today's five islets. What one does there everybody does together: the steps of all count, and whoever has done one of them is
	paid when it is done, once a game day. It stays so for a while and can be done again.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Shared = ReplicatedStorage.Systems.Raft
local Body = require(Shared.Body)
local Config = require(Shared.Config)
local Isles = require(Shared.Isles)

local Shore = {}

local BEAT = 0.12 -- seconds between two steps of the same one
local REACH = Config.WIDE + 4

local shelf: any
local rows: { any } = {}
local hands: { { [any]: boolean } } = {} -- who has helped at each
local last: { [any]: any } = {} -- [player] = { t, key, n }

local function fresh()
	local out = {}
	for n = 1, #Config.PLACES do
		out[n] = { p = 0, at = false }
		hands[n] = {}
	end
	return out
end

local function out(player: any)
	-- the door leads to his belly, wherever that is just now
	local at = shelf.swim:Where(shelf.ctx:Exact() + 0.1) * CFrame.new(9, (Body.top(9, 14) or 14) + 2.5, 14)
	shelf.Mount:Put(player, at.X, at.Y, at.Z, "raft")
end

local function act(player: any, args: any): any
	local ctx = shelf.ctx
	local now, n = ctx:Exact(), args.n
	local row, state = rows[n], ctx:Global().isles.list[n]
	if not row or not state then -- he has not come yet
		return { ok = false }
	end
	local at = Isles.place(n)
	if
		shelf.Mount:Busy(player)
		or shelf.Mount:Behind(player)
		or not shelf.Mount:Near(player, at.X, at.Z, REACH)
	then
		return { ok = false }
	end
	local was = last[player]
	if was and was.n == n and (now - was.t < (if row.does == "stay" then 0.8 else BEAT)) then
		return { ok = false }
	end
	last[player] = { t = now, key = args.key, n = n }
	-- on the piano every step is another key than the one before
	local same = row.does == "step" and (args.key == 0 or was ~= nil and was.n == n and was.key == args.key)
	if state.at or same then -- it is done; a key still rings
		shelf.Tell({ what = "isle", n = n, user = player.UserId, key = args.key, p = state.p, done = false })
		if row.id == "door" then
			out(player)
		end
		return { ok = true }
	end
	hands[n][player] = true
	for _, other in ctx:Players() do -- and whoever sits on her back
		if shelf.Mount:Behind(other) == player then
			hands[n][other] = true
		end
	end
	state.p = math.min(state.p + 1, row.need)
	local done = state.p >= row.need
	if done then
		state.at = now
		for one in hands[n] do
			if ctx:PlayerByUserId(one.UserId) then
				shelf.Pay(one, "isle" .. n, "isle")
				ctx.Bus:Publish("Isle", one, { id = row.id })
			end
		end
		hands[n] = {}
		if row.id == "swing" or row.id == "drum" then
			shelf.Mount:Lend(player, { studs = 75 }, 5)
		end
	end
	ctx:DirtyGlobal("isles")
	shelf.Tell({ what = "isle", n = n, user = player.UserId, key = args.key, p = state.p, done = done })
	if done and row.id == "door" then
		out(player)
	end
	return { ok = true }
end

function Shore.Look(now: number)
	local global = shelf.ctx:Global()
	local day = Calendar.day(now)
	if global.isles.day ~= day then
		rows = Isles.today(day)
		global.isles = { day = day, list = fresh() }
		shelf.ctx:DirtyGlobal("isles")
		return
	end
	for _, state in global.isles.list do
		if state.at and now - state.at > Config.STAYS then
			state.p, state.at = 0, false
			shelf.ctx:DirtyGlobal("isles")
		end
	end
	for player in last do
		if not shelf.ctx:PlayerByUserId(player.UserId) then
			last[player] = nil
		end
	end
end

function Shore.Open()
	local day = Calendar.day(shelf.ctx:Now())
	rows = Isles.today(day)
	shelf.ctx:Global().isles = { day = day, list = fresh() }
	shelf.ctx:DirtyGlobal("isles")
end

function Shore.Init(given: any)
	shelf, rows = given, {}
	local ctx = shelf.ctx
	table.clear(last)
	ctx:Global().isles = { day = false, list = {} }
	ctx.Net:Handle("Isle", act)
end

return Shore
