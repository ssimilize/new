--[[
	Shop, server: a purchase is given exactly once, to the player or to a friend.
	Save      { receipts, got = { receipt }, plans = { [id] = { to, name } }, waiting = { { receipt, id, to, name } } }
	Actions   Plan, Send     Events   Bought, Sent, Present, Waits     Topic    Bought

	Why exactly once: the platform sends a receipt again until the server says it is done, also after a crash and on another
	server. What was bought and its receipt lie in the same save, and "done" is said only after that save was written.
	A friend's present waits in the buyer's save until the friend's own save says it arrived (`got`).
]]

local replicated = game:GetService("ReplicatedStorage")
local Rules = require(replicated.Systems.Shop.Rules)

local LOOK = 20 -- seconds between two looks whether a friend came in

local Server = {
	Name = "Shop",
	Dependencies = { "Toys" },
	OptionalDependencies = { "Season" },
	Profile = {
		Version = 1,
		Default = function()
			return { receipts = {}, got = {}, plans = {}, waiting = {} }
		end,
	},
}

local ctx, Toys
local busy: { [string]: boolean } = {} -- receipts on their way to a friend

local function has(player): (string) -> boolean
	return function(id)
		return Toys:Has(player, id)
	end
end

-- Whether there is anything in it this player lacks.
local function wants(player, row): boolean
	if row.season then
		return ctx:HasSystem("Season") and not ctx:GetSystem("Season"):Opened(player, row.season)
	end
	return #Rules.missing(row, has(player)) > 0
end

local function give(player, row, why: string)
	if row.season then
		ctx:GetSystem("Season"):Unlock(player, row.season, why)
		return
	end
	for _, id in Rules.missing(row, has(player)) do
		Toys:Give(player, id, why)
	end
end

local function name(player): string
	return player.DisplayName or player.Name
end

local function wait(player, receipt: string, id: string, to: number, who: string)
	local save = ctx:Section(player)
	table.insert(save.waiting, { receipt = receipt, id = id, to = to, name = who })
	ctx:Dirty(player, "waiting")
end

local function find(player, receipt: string): (number?, any)
	for index, one in ctx:Section(player).waiting do
		if one.receipt == receipt then
			return index, one
		end
	end
	return nil, nil
end

-- One present to a friend who is here. The friend's save says first that it came, then it leaves the buyer's.
local function hand(player, one)
	local friend = if one.to > 0 then ctx:PlayerByUserId(one.to) else nil
	if not friend or friend == player or not ctx:IsReady(friend) or busy[one.receipt] then
		return
	end
	local row, mine = Rules.row(one.id), ctx:Section(friend)
	if not row then
		return -- no longer in the list: it waits here until the list has it again
	end
	if not table.find(mine.got, one.receipt) then
		if not wants(friend, row) then
			one.to, one.name = 0, "" -- has it all by now: it waits for another name
			ctx:Dirty(player, "waiting")
			ctx.Net:Fire(player, "Waits", { id = one.id, name = "" })
			return
		end
		Rules.remember(mine.got, one.receipt)
		give(friend, row, "friend")
		ctx.Net:Fire(friend, "Present", { id = one.id, from = name(player) })
	end
	busy[one.receipt] = true
	local saved = ctx:SaveNow(friend)
	busy[one.receipt] = nil
	if not saved or not ctx:IsReady(player) then
		return -- `got` keeps it from coming twice
	end
	local index = find(player, one.receipt)
	if index then
		table.remove(ctx:Section(player).waiting, index)
		ctx:Dirty(player, "waiting")
		ctx.Net:Fire(player, "Sent", { id = one.id, name = one.name })
		ctx:RequestSave(player)
	end
end

local function round()
	for _, player in ctx:Players() do
		for _, one in table.clone(ctx:Section(player).waiting) do
			hand(player, one)
		end
	end
end

-- ─── What the player asks ────────────────────────────────────────────────────────────

local function target(player, to: number, row)
	local friend = if to == 0 or to == player.UserId then player else ctx:PlayerByUserId(to)
	if not friend or not ctx:IsReady(friend) then
		ctx:Fail("Your friend is not here right now.")
	end
	if not wants(friend, row) then
		ctx:Fail(
			if friend == player
				then "You have all of this already."
				else "Your friend has all of this already."
		)
	end
	return friend
end

local function plan(player, args)
	local row = Rules.row(args.id)
	if row.product <= 0 then
		ctx:Fail("That is not for sale yet.")
	end
	if row.season and not (ctx:HasSystem("Season") and ctx:GetSystem("Season"):Begun(row.season)) then
		ctx:Fail("That is not for sale yet.")
	end
	local friend = target(player, args.to, row)
	ctx:Section(player).plans[args.id] = if friend == player
		then nil
		else { to = friend.UserId, name = name(friend) }
	ctx:Dirty(player, "plans")
	return { product = row.product }
end

local function send(player, args)
	local index, one = find(player, args.receipt)
	if not index then
		return { kept = true } -- went already, the answer got lost
	end
	if busy[args.receipt] then
		ctx:Fail("It is on its way.")
	end
	local row = Rules.row(one.id)
	if not row then
		ctx:Fail("That is not for sale yet.")
	end
	local friend = target(player, args.to, row)
	if friend == player then
		table.remove(ctx:Section(player).waiting, index)
		ctx:Dirty(player, "waiting")
		give(player, row, "shop")
		ctx.Net:Fire(player, "Bought", { id = one.id })
		ctx:RequestSave(player)
		return { kept = true }
	end
	one.to, one.name = friend.UserId, name(friend)
	ctx:Dirty(player, "waiting")
	ctx.Services.Spawn(hand, player, one)
	return { kept = false }
end

-- ─── What the platform says ──────────────────────────────────────────────────────────

local function book(player, row, receipt: string)
	local save = ctx:Section(player)
	Rules.remember(save.receipts, receipt)
	ctx:Dirty(player, "receipts")
	local friend = save.plans[row.id]
	save.plans[row.id] = nil
	ctx:Dirty(player, "plans")
	if friend then
		wait(player, receipt, row.id, friend.to, friend.name)
	elseif wants(player, row) then
		give(player, row, "shop")
		ctx.Net:Fire(player, "Bought", { id = row.id })
	else
		wait(player, receipt, row.id, 0, "") -- paid twice for the same: one to give away
		ctx.Net:Fire(player, "Waits", { id = row.id, name = "" })
	end
	ctx.Bus:Publish("Bought", player, { id = row.id, gift = friend ~= nil })
end

local function receipt(info): any
	local market = ctx.Services.Marketplace
	local row = Rules.product(info.ProductId)
	local player = ctx:PlayerByUserId(info.PlayerId)
	if not row or not player or not ctx:IsReady(player) then
		return market.NotProcessedYet
	end
	if row.season and not ctx:HasSystem("Season") then
		return market.NotProcessedYet
	end
	local id = tostring(info.PurchaseId)
	if not table.find(ctx:Section(player).receipts, id) then
		book(player, row, id)
	end
	if not ctx:SaveNow(player) then
		return market.NotProcessedYet
	end
	local _, one = find(player, id)
	if one and one.to > 0 then
		ctx.Services.Spawn(hand, player, one)
	end
	return market.PurchaseGranted
end

function Server.Init(context)
	ctx = context
	Toys = ctx:GetSystem("Toys")
	ctx.Net:Handle("Plan", plan)
	ctx.Net:Handle("Send", send)
	ctx:Every(LOOK, round)
end

function Server.Start()
	ctx.Services.Marketplace.SetProcessReceipt(receipt)
end

function Server.PlayerAdded(player)
	local save = ctx:Section(player)
	for id in table.clone(save.plans) do
		if not Rules.row(id) then
			save.plans[id] = nil
		end
	end
end

return Server
