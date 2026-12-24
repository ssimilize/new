--[[
	Big, server: the ledger of all lights. The only system that writes a size (design/wild/CONTRACTS.md 3 and 4).

	Save      grants = { [reason] = true }      what made the pool grow (content/Big, GRANTS)
	Session   pool, free, loans = { { key, n, back } }      n > 0 borrowed from key, n < 0 lent to it; back = unix
	Global    sizes = { [key] = size }          only of keys that differ from their natural size

	API
	  Big:Size(key) -> 0..3                     Big:Look(key) -> what its owner says, or nil
	  Big:May(player, key, size, wish?) -> boolean, why?        Big:SetSize(player, key, size, wish?) -> boolean, why?
	  Big:Free(player, purse?) -> lights        Big:Pool(player) -> lights        Big:Grant(player, reason) -> pool
	  Big:Shake({ player }, key) -> lights      one body smaller; they get them for 90 s, shared out one by one
	  Big:GiveBack(player, key) -> lights       Big:Lend(player, friend, n) -> boolean, why?
	  Big:Forget(key)                           it left the world; its lights run out by themselves
	  Big:RegisterKind(letter, { Look = fn(key, player?) -> nil | { natural, cap, owner = userId | false, purse, may, x?, z? } })
	  Big:RegisterPurse(name, fn(player) -> lights)             "home"; "hand" is the pool
	  Big:RegisterBlock(name, fn(player, key, wish) -> boolean) true = not now. wish: the player asked, not a system
	  Big:RegisterLimit(name, fn(player) -> lights | nil)       not more than this just now

	A body with an owner is paid from his purse as long as it is big. Everything else is a loan: it ends after 90 seconds.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Content.Big)
local Providers = require(ReplicatedStorage.Packages.Providers)

local Big = {
	Name = "Big",
	Profile = {
		Version = 1,
		Default = function()
			return { grants = {} }
		end,
	},
}

local ctx
local kinds: { [string]: any } = {}
local purses: { [string]: any } = {}
local blocks, limits = Providers.new("Big.Block"), Providers.new("Big.Limit")
local moved: { [string]: number } = {} -- lights more or fewer than a body has by nature
local owned: { [string]: any } = {} -- [key] = { user, purse, size } of own bodies that hold lights
local loans: { any } = {} -- { user, key = false when it is gone, n, back }

function Big:RegisterKind(letter: string, kind)
	assert(kinds[letter] == nil, "kind registered twice: " .. letter)
	kinds[letter] = kind
end
function Big:RegisterPurse(name: string, fn)
	purses[name] = fn
end
function Big:RegisterBlock(name: string, fn)
	return blocks:Register(name, fn)
end
function Big:RegisterLimit(name: string, fn)
	return limits:Register(name, fn)
end

function Big:Look(key: string, player: any?): any
	local kind = kinds[string.match(key, "^(%a)_") or ""]
	return kind and kind.Look(key, player)
end

local function held(key: string, look: any): number
	return Rules.cost(look.natural) + (moved[key] or 0)
end

function Big:Size(key: string): number
	if owned[key] then
		return owned[key].size
	end
	local look = Big:Look(key)
	return if look then Rules.sizeOf(held(key, look)) else 0
end

-- ─── Purses ──────────────────────────────────────────────────────────────────────────

function Big:Pool(player: any): number
	return Rules.pool(ctx:Section(player).grants)
end

local function borrowed(player: any): number
	local sum = 0
	for _, loan in loans do
		if loan.user == player.UserId and loan.n > 0 then
			sum += loan.n
		end
	end
	return sum
end

function Big:Free(player: any, purse: string?): number
	local lights
	if purse and purse ~= "hand" then
		lights = if purses[purse] then purses[purse](player) else 0
	else
		lights = Big:Pool(player)
		for _, loan in loans do
			if loan.user == player.UserId then
				lights += loan.n
			end
		end
		for _, most in limits:List(player) do
			lights = math.min(lights, most)
		end
	end
	for _, body in owned do
		if body.user == player.UserId and body.purse == (purse or "hand") then
			lights -= Rules.cost(body.size)
		end
	end
	return lights
end

-- ─── Telling everybody ───────────────────────────────────────────────────────────────

local function show(player: any)
	local session = ctx:Session(player)
	if session then
		local list = {}
		for _, loan in loans do
			if loan.user == player.UserId then
				table.insert(list, { key = loan.key, n = loan.n, back = loan.back })
			end
		end
		session.pool, session.free, session.loans = Big:Pool(player), Big:Free(player), list
		ctx:DirtySession(player)
	end
end

local function sized(player: any?, key: string, was: number)
	local size, look = Big:Size(key), Big:Look(key)
	local sizes = ctx:Global().sizes
	local now = if look and size ~= look.natural then size else nil
	if sizes[key] ~= now then
		sizes[key] = now
		ctx:DirtyGlobal("sizes", key)
	end
	if size ~= was then
		ctx.Bus:Publish("Sized", player, { key = key, size = size, was = was })
	end
end

local function resize(player: any, key: string, look: any, size: number)
	local was = Big:Size(key)
	owned[key] = if size > 0 then { user = look.owner, purse = look.purse or "hand", size = size } else nil
	sized(player, key, was)
end

local settle: ((any) -> boolean) -> ()

-- Too few lights for what is standing there: the largest own body pops one smaller, until it fits. When that is not
-- enough, what the player has lent comes home before its time.
local function fit(player: any)
	while Big:Free(player) < 0 do
		local largest
		for key, body in owned do
			if body.user == player.UserId and body.purse == "hand" then
				if largest == nil or body.size > owned[largest].size then
					largest = key
				end
			end
		end
		if not largest then
			local me = player.UserId
			settle(function(loan)
				return loan.n < 0 and loan.user == me or loan.n > 0 and loan.key == "u" .. me
			end)
			break
		end
		resize(player, largest, { owner = player.UserId }, owned[largest].size - 1)
	end
	show(player)
end

-- ─── Loans ───────────────────────────────────────────────────────────────────────────

local function lend(user: number | false, key: string, n: number)
	for index, loan in loans do
		if loan.user == user and loan.key == key then
			loan.n += n -- the older clock goes on, so nobody keeps lights by passing them to and fro
			if loan.n == 0 then
				table.remove(loans, index)
			end
			return
		end
	end
	table.insert(loans, { user = user, key = key, n = n, back = ctx:Exact() + Rules.BACK })
end

-- Ends the loans that `over` names: the lights fly home.
function settle(over: (any) -> boolean)
	local users = {}
	for index = #loans, 1, -1 do
		local loan = loans[index]
		if over(loan) then
			table.remove(loans, index)
			if loan.key and not string.match(loan.key, "^u") then
				local was = Big:Size(loan.key)
				moved[loan.key] = (moved[loan.key] or 0) + loan.n
				if moved[loan.key] == 0 then
					moved[loan.key] = nil
				end
				sized(nil, loan.key, was)
			end
			users[loan.user] = true
		end
	end
	for user in users do
		local player = user and ctx:PlayerByUserId(user)
		if player then
			fit(player)
		end
	end
end

-- ─── Changing a size ─────────────────────────────────────────────────────────────────

local function payer(look: any, player: any): any
	return if look.owner == player.UserId then player else ctx:PlayerByUserId(look.owner)
end

function Big:May(player: any, key: string, size: number, wish: boolean?): (boolean, string?)
	local look = Big:Look(key, player)
	if not look or not look.may then
		return false, "This one says no."
	elseif size > look.cap then
		return false, "It cannot be that big yet."
	end
	for _, no in blocks:List(player, key, wish == true) do
		if no then
			return false, "Not just now."
		end
	end
	if look.owner then
		local who, purse = payer(look, player), look.purse or "hand"
		if not who then
			return false, "Not just now."
		elseif Big:Free(who, purse) < Rules.cost(size) - Rules.cost(Big:Size(key)) then
			return false, "You need more Big for that."
		elseif size == 3 and purse == "hand" then
			for other, body in owned do
				if other ~= key and body.user == look.owner and body.purse == purse and body.size == 3 then
					return false, "One hill at a time."
				end
			end
		end
		return true
	end
	local mine = 0
	for _, loan in loans do
		if loan.key == key then
			if loan.user ~= player.UserId then
				return false, "Somebody else is busy with it."
			end
			mine = loan.n
		end
	end
	local need = Rules.cost(size) - held(key, look)
	if need > 0 and Big:Free(player) < need then
		return false, "You need more Big for that."
	elseif borrowed(player) - math.max(mine, 0) + math.max(mine - need, 0) > Rules.BORROW then
		return false, "Your hands are full of light."
	end
	return true
end

function Big:SetSize(player: any, key: string, size: number, wish: boolean?): (boolean, string?)
	local may, why = Big:May(player, key, size, wish)
	if not may then
		return false, why
	end
	local look = Big:Look(key, player)
	if look.owner then
		resize(player, key, look, size)
		show(payer(look, player))
		return true
	end
	local was, need = Big:Size(key), Rules.cost(size) - held(key, look)
	if need ~= 0 then
		moved[key] = (moved[key] or 0) + need
		lend(player.UserId, key, -need)
		if moved[key] == 0 then
			moved[key] = nil
		end
		sized(player, key, was)
		fit(player)
	end
	return true
end

function Big:Shake(players: { any }, key: string): number
	local look, was = Big:Look(key), Big:Size(key)
	if not look or look.owner or was == 0 then
		return 0
	end
	local loose = held(key, look) - Rules.cost(was - 1)
	moved[key] = (moved[key] or 0) - loose
	local turn, passed = 0, 0
	for _ = 1, loose do
		-- The next one with room in the hand; what nobody can hold stays in the air and flies home as well.
		local to = false
		while passed < #players and not to do
			turn = turn % #players + 1
			if borrowed(players[turn]) < Rules.BORROW then
				to, passed = players[turn].UserId, 0
			else
				passed += 1
			end
		end
		lend(to, key, 1)
	end
	sized(players[1], key, was)
	for _, player in players do
		show(player)
	end
	return loose
end

function Big:GiveBack(player: any, key: string): number
	local n = 0
	settle(function(loan)
		local his = loan.user == player.UserId and loan.key == key and loan.n > 0
		n += if his then loan.n else 0
		return his
	end)
	return n
end

function Big:Lend(player: any, friend: any, n: number): (boolean, string?)
	if player == friend or n < 1 or Big:Free(player) < n then
		return false, "You need more Big for that."
	elseif borrowed(friend) + n > Rules.BORROW then
		return false, "Your friend's hands are full of light."
	end
	lend(player.UserId, "u" .. friend.UserId, -n)
	lend(friend.UserId, "u" .. player.UserId, n)
	show(player)
	show(friend)
	return true
end

function Big:Forget(key: string)
	moved[key], owned[key] = nil, nil
	for _, loan in loans do
		if loan.key == key then
			loan.key = false
		end
	end
	if ctx:Global().sizes[key] then
		ctx:Global().sizes[key] = nil
		ctx:DirtyGlobal("sizes", key)
	end
end

function Big:Grant(player: any, reason: string): number
	assert(Rules.GRANTS[reason], "content/Big has no grant " .. reason)
	local grants = ctx:Section(player).grants
	if not grants[reason] then
		grants[reason] = true
		show(player)
		ctx.Bus:Publish("Pool", player, { pool = Big:Pool(player), why = reason })
		ctx:RequestSave(player)
	end
	return Big:Pool(player)
end

function Big.Init(context)
	ctx = context
	ctx:Global().sizes = {}
	ctx.Net:Handle("Size", function(player, args)
		local ok, why = Big:SetSize(player, args.key, args.size, true)
		if not ok then
			ctx:Fail(why)
		end
		return { size = Big:Size(args.key), free = Big:Free(player) }
	end)
	ctx.Net:Handle("Lend", function(player, args)
		local friend = ctx:PlayerByUserId(args.user)
		local ok, why = false, "Not just now."
		if friend then
			ok, why = Big:Lend(player, friend, args.n)
		end
		if not ok then
			ctx:Fail(why)
		end
		return { free = Big:Free(player) }
	end)
	ctx:Every(1, function()
		local now = ctx:Exact()
		settle(function(loan)
			return loan.back <= now
		end)
		for _, player in ctx:Players() do -- a limit may have come down, a purse may have shrunk
			if ctx:Session(player).free ~= Big:Free(player) then
				fit(player)
			end
		end
	end)
end

function Big.PlayerAdded(player)
	show(player)
end

function Big.PlayerRemoving(player)
	settle(function(loan)
		return loan.user == player.UserId or loan.key == "u" .. player.UserId
	end)
	for key, body in owned do
		if body.user == player.UserId then
			Big:Forget(key)
		end
	end
end

return Big
