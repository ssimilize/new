--[[
	Big, server: the ledger of all lights. The only system that writes a size (design/wild/CONTRACTS.md 3 and 4).

	Save      grants = { [reason] = true }      what made the pool grow (content/Big, GRANTS)
	          mine = { [key] = size }           story things: how large they are for this player alone
	Session   pool, free, loans = { { key, n, back } }      n > 0 borrowed from key, n < 0 lent to it; back = unix
	          mine = { [key] = size }           the same things now, with the lights that are in or out of them
	          play = false | why                a round with equal lights: pool and free are those of the round
	Global    sizes = { [key] = size }          only of keys that differ from their natural size
	          hands = { [u<id>] = free lights } what circles everybody
	          dizzy = { [key] = unix }          this body sinks back then: it has not lived enough for its size (content/Big, DIZZY)
	          fills = { [key] = { hands = { { user, n } }, has, want? } }      several hands fill one thing: whose lights are in it, who
	                                            came first stands first; has = all that is in it, want = the size somebody would like
	                                            and it has too few lights for. Stays until the last of them has let go

	API
	  Big:Size(key, player?) -> 0..3            Big:Look(key) -> what its owner says, or nil. player: whose story thing
	  Big:May(player, key, size, wish?) -> boolean, why?        Big:SetSize(player, key, size, wish?) -> boolean, why?
	                                            A thing of the land may have lights of many: they add up, and everybody takes out only his
	                                            own. With somebody else's in it a wish that is too large puts in all that this hand has
	                                            (true, and the size stays as it is until there are enough). Topic Together
	  Big:In(key, player?) -> lights            what is in it now: may be more than its size costs
	  Big:Free(player, purse?) -> lights        Big:Pool(player) -> lights        Big:Grant(player, reason) -> pool
	  Big:Over(player) -> lights                what was granted beyond the 12 a hand can hold: home burns them
	  Big:Shake({ player }, key, seconds?) -> lights      one body smaller; they get them for 90 s, shared out one by one
	  Big:Clock(player | false, key, seconds)      the lights he has from key fly home so long from now; false = those in the air
	  Big:GiveBack(player, key) -> lights (his hand lets go of it)       Big:Lend(player, friend, n) -> boolean, why?
	  Big:Pour(player, from, to, size, wish?) -> boolean, why?       lights out of one thing into another, in one step or not at all
	  Big:Sizes(player, { [key] = size }) -> { [key] = size }        many at once: first all that shrink, then the largest first;
	                                            what does not fit any more stays smaller. Answer: what each became
	  Big:Shine(player, n, why, seconds?)       the sky (a weather, two noses) has n lights in her hand: until it says 0, or for so many
	                                            seconds. Not counted as borrowed, not in a round; what stands with them pops at the end.
	                                            In the session a loan with key = why and sky = true, back = false when nobody knows when
	  Big:Leave(player, n, key)                 the other way round: n of her lights burn somewhere without her (a friend's gatepost) until it
	                                            says 0 or she leaves the game. Nobody else has them, no clock ends it; not in a round
	  Big:Givers(player) -> { user id } | nil   the friends whose lights are in her hand just now; nil in a round
	  Big:Play(player, lights | nil, why?)      a round with equal lights: exactly this many in her hand, every monster may be
	                                            anything; her own wait outside. nil = over, everything as before; nil, "stay" = over,
	                                            and every body stays as large as it is now, as far as her own lights carry it
	  Big:Forget(key)                           it left the world: what hands have put into it flies home at once, what was borrowed from it runs out by itself
	  Big:RegisterKind(letter, { Look = fn(key, player?) -> nil | { natural, cap, owner = userId | false, purse, may, x?, z?, mine?, hand?, holds? } })
	                                            mine = true: a story thing, everybody has a size of it for himself
	                                            hand = 0..3: by a wish the hand of this player may fill it up to this size, when its
	                                            purse cannot (a thing at a home); with may = false all of it comes from the hand
	                                            holds = 0..3: a body with an owner can be larger, but sinks back to this size after 12
	                                            seconds (topic Dizzy). Not in a round (Play)
	  Big:RegisterPurse(name, fn(player) -> lights)             "home"; "hand" is the pool
	  Big:RegisterBlock(name, fn(player, key, wish) -> boolean) true = not now. key "u<user id>": into this friend's hand; wish: the player asked, not a system
	  Big:RegisterLimit(name, fn(player) -> lights | nil)       not more than this just now
	  Big:RegisterSteady(name, fn(player) -> boolean)           true = nobody of hers gets dizzy now, the clock waits (mount: a fight)
	  Big:RegisterHelp(name, fn(player, key, look) -> boolean)  true = a friend of hers stands there: she may begin to fill a thing for
	                                            which her own lights are too few (mount). Without one it is a no

	A body with an owner is paid from his purse as long as it is bigger than by nature. Everything else is a loan: it ends after
	90 seconds. A hand in somebody's home is a loan as well: then the home pays, or the thing sinks back. When a system (not the player's wish) sets a story thing, no light moves: it stays so, and is saved.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Content.Big)
local Providers = require(ReplicatedStorage.Packages.Providers)

local Big = {
	Name = "Big",
	Profile = {
		Version = 1,
		Default = function()
			return { grants = {}, mine = {} }
		end,
	},
}

local ctx
local kinds: { [string]: any } = {}
local purses: { [string]: any } = {}
local blocks, limits, steadies =
	Providers.new("Big.Block"), Providers.new("Big.Limit"), Providers.new("Big.Steady")
local helpers = Providers.new("Big.Help")
local moved: { [string]: number } = {} -- [slot] = lights more or fewer than a body has by nature
local owned: { [string]: any } = {} -- [key] = { user, purse, size, natural } of own bodies that are not as by nature
-- { user, key = false when it is gone, slot, n, back = false: until somebody says so, play = made in a round, sky = Shine }
local loans: { any } = {}
local plays: { [number]: any } = {} -- [user] = { lights, why, was = { [key] = size } }
local dizzy: { [string]: number } = {} -- [key] = when it sinks back
local wants: { [string]: number } = {} -- [key] = the size that hands together are filling it up to
-- while several changes are tried as one: { sizes = { [slot] = .. }, players = {}, fills = {} }, told afterwards
local hush: any = nil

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
function Big:RegisterSteady(name: string, fn)
	return steadies:Register(name, fn)
end
function Big:RegisterHelp(name: string, fn)
	return helpers:Register(name, fn)
end
function Big:RegisterLimit(name: string, fn)
	return limits:Register(name, fn)
end

function Big:Look(key: string, player: any?): any
	local kind = kinds[string.match(key, "^(%a)_") or ""]
	return kind and kind.Look(key, player)
end

-- Where its lights are written: a story thing has a place for each player.
local function slotOf(key: string, look: any, player: any?): string
	return if look and look.mine and player then key .. "@" .. player.UserId else key
end

local function held(key: string, look: any, player: any?): number
	local natural = look.natural
	if look.mine and player then
		natural = ctx:Section(player).mine[key] or natural
	end
	return Rules.cost(natural) + (moved[slotOf(key, look, player)] or 0)
end

function Big:Size(key: string, player: any?): number
	if owned[key] then
		return owned[key].size
	end
	local look = Big:Look(key, player)
	return if look then Rules.sizeOf(held(key, look, player)) else 0
end

function Big:In(key: string, player: any?): number
	local look = Big:Look(key, player)
	return if owned[key] then Rules.cost(owned[key].size) elseif look then held(key, look, player) else 0
end

-- What an own body costs its purse: a toy that is a horse by nature costs nothing as a horse.
local function price(size: number, natural: number): number
	return math.max(0, Rules.cost(size) - Rules.cost(natural))
end

-- What hands have put into a thing that has a purse of its own: so much less the purse pays.
local function filled(key: string): number
	local sum = 0
	for _, loan in loans do
		if loan.key == key and loan.n < 0 then
			sum -= loan.n
		end
	end
	return sum
end

-- ─── Purses ──────────────────────────────────────────────────────────────────────────

function Big:Pool(player: any): number
	return Rules.pool(ctx:Section(player).grants)
end

function Big:Over(player: any): number
	return Rules.over(ctx:Section(player).grants)
end

-- A round has its own loans: those from before wait outside, with their clocks running.
local function counts(loan: any, user: number): boolean
	return loan.user == user and loan.play == (plays[user] ~= nil)
end

local function borrowed(player: any): number
	local sum = 0
	for _, loan in loans do
		if counts(loan, player.UserId) and loan.n > 0 and not loan.sky then
			sum += loan.n
		end
	end
	return sum
end

-- What friends have put into her hand and she has not used: it makes way when she needs the hand herself, or anybody could
-- fill it to the brim and she could take nothing for 90 seconds.
local function gifts(player: any): number
	local sum = 0
	for _, loan in loans do
		if
			loan.n > 0
			and not loan.sky
			and loan.key
			and string.match(loan.key, "^u")
			and counts(loan, player.UserId)
		then
			sum += loan.n
		end
	end
	return math.min(sum, math.max(Big:Free(player), 0))
end

function Big:Free(player: any, purse: string?): number
	local lights
	if purse and purse ~= "hand" then
		lights = if purses[purse] then purses[purse](player) else 0
	else
		local play = plays[player.UserId]
		lights = if play then play.lights else Big:Pool(player)
		for _, loan in loans do
			if counts(loan, player.UserId) then
				lights += loan.n
			end
		end
		if not play then
			for _, most in limits:List(player) do
				lights = math.min(lights, most)
			end
		end
	end
	for key, body in owned do
		if body.user == player.UserId and body.purse == (purse or "hand") then
			lights -= price(body.size, body.natural)
			if body.purse ~= "hand" then
				lights += filled(key)
			end
		end
	end
	return lights
end

-- ─── Telling everybody ───────────────────────────────────────────────────────────────

local function show(player: any)
	if hush then
		hush.players[player] = true
		return
	end
	local session = ctx:Session(player)
	if session then
		local list = {}
		for _, loan in loans do
			if counts(loan, player.UserId) then
				table.insert(list, { key = loan.key, n = loan.n, back = loan.back, sky = loan.sky })
			end
		end
		local play = plays[player.UserId]
		session.pool, session.free, session.loans =
			if play then play.lights else Big:Pool(player), Big:Free(player), list
		session.play = if play then play.why else false
		ctx:DirtySession(player)
		local hands, name = ctx:Global().hands, "u" .. player.UserId
		if hands[name] ~= session.free then
			hands[name] = session.free -- everybody sees how many lights circle her
			ctx:DirtyGlobal("hands", name)
		end
	end
end

local function sized(player: any?, key: string, was: number)
	local size, look = Big:Size(key, player), Big:Look(key, player)
	if hush then
		local slot = slotOf(key, look, player)
		hush.sizes[slot] = hush.sizes[slot] or { player = player, key = key, was = was }
		return
	end
	local sizes = ctx:Global().sizes
	local now = if look and size ~= look.natural then size else nil
	if look and look.mine then
		if player and ctx:Session(player) then
			ctx:Session(player).mine[key] = now
			ctx:DirtySession(player)
		end
	elseif sizes[key] ~= now then
		sizes[key] = now
		ctx:DirtyGlobal("sizes", key)
	end
	if size ~= was then
		ctx.Bus:Publish("Sized", player, { key = key, size = size, was = was })
	end
end

-- Whose lights are in a thing that several hands have filled.
local function share(key: string)
	if hush then
		hush.fills[key] = true
		return
	end
	local hands, of = {}, {}
	for _, loan in loans do
		if loan.key == key and loan.slot == key and loan.n < 0 and loan.user and not owned[key] then
			local hand = of[loan.user]
			if not hand then
				hand = { user = loan.user, n = 0 }
				of[loan.user] = hand
				table.insert(hands, hand)
			end
			hand.n -= loan.n
		end
	end
	local fills = ctx:Global().fills
	if #hands > 1 or (fills[key] or wants[key]) and #hands > 0 then
		local has = Big:In(key)
		if (wants[key] or 0) <= Rules.sizeOf(has) then
			wants[key] = nil
		end
		fills[key] = { hands = hands, has = has, want = wants[key] }
	elseif fills[key] then
		fills[key], wants[key] = nil, nil
	else
		wants[key] = nil
		return
	end
	ctx:DirtyGlobal("fills", key)
end

-- Somebody needs her body as it is (a fight: a hiccup in the middle would be a wrong story). The clock begins when it is over.
local function steady(user: number): boolean
	local owner = ctx:PlayerByUserId(user)
	for _, yes in if owner then steadies:List(owner) else {} do
		if yes then
			return true
		end
	end
	return false
end

local faints: { [string]: boolean } = {} -- can bodies of this kind be too large for themselves? Who says no is not asked every second

-- Larger than it has lived for: twelve seconds, then it hiccups and the light is back in the hand. The first clock counts, whatever
-- it becomes meanwhile; a memory won in time and it stays.
local function swoons(key: string)
	local body = owned[key]
	local look = body and not plays[body.user] and not steady(body.user) and Big:Look(key) or nil
	if look then
		local kind = string.sub(key, 1, 1)
		faints[kind] = faints[kind] or look.holds ~= nil
	end
	local faint = look ~= nil and look.holds ~= nil and body.size > look.holds
	if faint == (dizzy[key] ~= nil) then
		return
	end
	dizzy[key] = if faint then ctx:Exact() + Rules.DIZZY else nil
	ctx:Global().dizzy[key] = dizzy[key]
	ctx:DirtyGlobal("dizzy", key)
	local owner = faint and ctx:PlayerByUserId(body.user)
	if owner then
		ctx.Bus:Publish("Dizzy", owner, { key = key, left = Rules.DIZZY })
	end
end

local function resize(player: any, key: string, look: any, size: number)
	local was, natural = Big:Size(key), look.natural or 0
	owned[key] = if size ~= natural
		then { user = look.owner, purse = look.purse or "hand", size = size, natural = natural }
		else nil
	sized(player, key, was)
	if not hush then
		swoons(key)
	end
end

-- So many of them fly home now, the oldest first.
local function yield(player: any, n: number)
	n = math.min(n, gifts(player))
	local me = "u" .. player.UserId
	for index = 1, #loans do
		local loan = loans[index]
		local giver = loan.n > 0
			and not loan.sky
			and loan.key
			and tonumber(string.match(loan.key, "^u(%-?%d+)$"))
		if n > 0 and giver and counts(loan, player.UserId) then
			local back = math.min(n, loan.n)
			n -= back
			loan.n -= back
			for _, other in loans do
				if other.user == giver and other.key == me and other.play == loan.play and other.n < 0 then
					other.n += back
					break
				end
			end
			local friend = ctx:PlayerByUserId(giver)
			if friend then
				show(friend)
			end
		end
	end
	for index = #loans, 1, -1 do
		if loans[index].n == 0 then
			table.remove(loans, index)
		end
	end
end

local settle: ((any) -> boolean) -> ()
local sink: (string) -> ()

-- Only so many lights from hands stay in a thing at a home: the others go back to them, the last first.
local function drain(key: string, stay: number)
	local over = filled(key) - math.max(stay, 0)
	for index = #loans, 1, -1 do
		local loan = loans[index]
		if over <= 0 then
			break
		elseif loan.key == key and loan.n < 0 then
			local back = math.min(over, -loan.n)
			over -= back
			loan.n += back
			if loan.n == 0 then
				table.remove(loans, index)
			end
			local giver = loan.user and ctx:PlayerByUserId(loan.user)
			if giver then
				show(giver)
			end
		end
	end
end

-- Too few lights for what is standing there: the largest own body pops one smaller, until it fits. When that is not
-- enough, what the player has lent comes home before its time.
local function fit(player: any)
	while Big:Free(player) < 0 do
		local largest
		for key, body in owned do
			if body.user == player.UserId and body.purse == "hand" and price(body.size, body.natural) > 0 then
				if largest == nil or body.size > owned[largest].size then
					largest = key
				end
			end
		end
		if not largest then
			local me = player.UserId
			settle(function(loan)
				return loan.n < 0 and not loan.sky and counts(loan, me)
					or loan.n > 0 and not loan.sky and loan.key == "u" .. me and not loan.play
			end)
			if Big:Free(player) < 0 then -- what she has left burning somewhere comes last: only when it was never hers
				settle(function(loan)
					return loan.n < 0 and counts(loan, me)
				end)
			end
			break
		end
		local body = owned[largest]
		resize(player, largest, { owner = player.UserId, natural = body.natural }, body.size - 1)
	end
	show(player)
end

-- ─── Loans ───────────────────────────────────────────────────────────────────────────

local function lend(user: number | false, key: string, n: number, slot: string?, seconds: number?)
	local play = user ~= false and plays[user] ~= nil
	for index, loan in loans do
		if loan.user == user and loan.key == key and loan.play == play then
			loan.n += n -- the older clock goes on, so nobody keeps lights by passing them to and fro
			if loan.n == 0 then
				table.remove(loans, index)
			end
			return
		end
	end
	table.insert(loans, {
		user = user,
		key = key,
		slot = slot or key,
		n = n,
		back = ctx:Exact() + (seconds or Rules.BACK),
		play = play,
	})
end

-- The hand has let go: its purse holds the thing now, or it sinks as far as the purse can hold it.
function sink(key: string)
	local body = owned[key]
	local owner = ctx:PlayerByUserId(body.user)
	if not owner then
		return
	end
	while owned[key] and Big:Free(owner, body.purse) < 0 and price(owned[key].size, body.natural) > 0 do
		local size = owned[key].size - 1
		drain(key, math.min(filled(key), price(size, body.natural)))
		resize(owner, key, { owner = body.user, purse = body.purse, natural = body.natural }, size)
	end
	show(owner)
end

-- Ends the loans that `over` names: the lights fly home.
function settle(over: (any) -> boolean)
	local users = {}
	for index = #loans, 1, -1 do
		local loan = loans[index]
		if loan and over(loan) then
			table.remove(loans, index)
			if loan.key and not loan.sky and not string.match(loan.key, "^u") then
				if owned[loan.key] then
					sink(loan.key) -- a hand let go of a thing at a home
				else
					local whose = if loan.slot ~= loan.key then ctx:PlayerByUserId(loan.user) else nil
					local was = Big:Size(loan.key, whose)
					local left = (moved[loan.slot] or 0) + loan.n
					moved[loan.slot] = if left ~= 0 then left else nil
					sized(whose, loan.key, was)
					share(loan.key)
				end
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

-- A thing with a purse of its own grows: so much the purse pays, so much the hand of whoever asks. nil = nobody can.
-- A hand is opened by a player's wish alone, never by a system.
local function split(
	who: any,
	look: any,
	player: any,
	size: number,
	was: number,
	wish: boolean?
): (number?, number)
	local need = price(size, look.natural) - price(was, look.natural)
	local purse = look.purse or "hand"
	local own = math.max(Big:Free(who, purse), 0)
	if need <= 0 then
		return need, 0
	elseif look.may and need <= own then
		return need, 0
	elseif not wish or purse == "hand" or (look.hand or 0) < size or plays[player.UserId] then
		return nil, 0
	end
	-- who is not invited may give, but not take: all of it is out of the own hand
	own = if look.may then own else 0
	if need - own > Big:Free(player) then
		return nil, 0
	end
	return own, need - own
end

-- So many lights go from this hand into a thing nobody owns (less than 0: out of it), or nil and why not. What hands have put in
-- adds up. Who has taken some out of it has it for himself until they are back.
local function turn(player: any, key: string, look: any, size: number, wish: boolean?): (number?, any)
	local slot = slotOf(key, look, player)
	local mine, others = 0, 0
	for _, loan in loans do
		if loan.key and loan.slot == slot then
			if counts(loan, player.UserId) then
				mine = loan.n
			elseif loan.n > 0 then
				return nil, "Somebody else is busy with it."
			else
				others -= loan.n
			end
		end
	end
	local need = Rules.cost(size) - held(key, look, player)
	if others > 0 and need < 0 then
		if mine >= 0 then
			return nil, "Somebody else is busy with it."
		end
		need = math.max(need, mine) -- only the own ones
	end
	local free = Big:Free(player)
	if need > 0 and free < need then
		local alone = others == 0 -- somebody has to begin: she may when a friend stands there
		if alone and wish and free > 0 and not look.mine and not hush then
			for _, help in helpers:List(player, key, look) do
				alone = alone and not help
			end
		end
		if alone or not wish or free <= 0 then
			return nil, "You need more lights for that."
		end
		need = free -- all this hand has; the rest is for the others
	elseif borrowed(player) - math.max(mine, 0) + math.max(mine - need, 0) - gifts(player) > Rules.BORROW then
		return nil, "Your hands are full of light."
	end
	return need, others
end

function Big:May(player: any, key: string, size: number, wish: boolean?): (boolean, string?)
	local look = Big:Look(key, player)
	local play = look
		and look.owner == player.UserId
		and (look.purse or "hand") == "hand"
		and plays[player.UserId]
	-- A system may always set somebody's own body down: that only gives lights back.
	local down = look and not wish and look.owner == player.UserId and size < Big:Size(key)
	-- And a hand may make a wish at somebody's gate come true: only bigger, and only as big as it was wished.
	local gift = wish and look and look.hand and look.owner and size > Big:Size(key) and size <= look.hand
	if not look or not (look.may or down or gift) then
		return false, "This one says no."
	elseif size > look.cap and not play then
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
		elseif split(who, look, player, size, Big:Size(key), wish) == nil then
			return false, "You need more lights for that."
		elseif size == 3 and purse == "hand" then
			for other, body in owned do
				if other ~= key and body.user == look.owner and body.purse == purse and body.size == 3 then
					return false, "One hill at a time."
				end
			end
		end
		return true
	end
	local need, no = turn(player, key, look, size, wish)
	return need ~= nil, if need == nil then no else nil
end

function Big:SetSize(player: any, key: string, size: number, wish: boolean?): (boolean, string?)
	local story = if wish then nil else Big:Look(key, player)
	if story and story.mine then
		local was, mine = Big:Size(key, player), ctx:Section(player).mine
		mine[key] = if size ~= story.natural then size else nil
		ctx:RequestSave(player) -- the client reads it in the session
		sized(player, key, was)
		return true
	end
	local may, why = Big:May(player, key, size, wish)
	if not may then
		return false, why
	end
	local look = Big:Look(key, player)
	if look.owner then
		local who = payer(look, player)
		local need = price(size, look.natural) - price(Big:Size(key), look.natural)
		local _, given = split(who, look, player, size, Big:Size(key), wish)
		if given > 0 then
			lend(player.UserId, key, -given)
			show(player)
		elseif need < 0 and look.purse and look.purse ~= "hand" then
			drain(key, filled(key) + need) -- what came from hands goes home first
		end
		resize(player, key, look, size)
		show(who)
		return true
	end
	local was = Big:Size(key, player)
	local need = turn(player, key, look, size, wish)
	if need and need ~= 0 then
		local slot = slotOf(key, look, player)
		local left = (moved[slot] or 0) + need
		moved[slot] = if left ~= 0 then left else nil
		if need < 0 then
			yield(player, borrowed(player) - need - Rules.BORROW)
		end
		lend(player.UserId, key, -need, slot)
		if wish and not look.mine and Rules.cost(size) > Big:In(key) then
			wants[key] = math.max(wants[key] or 0, size)
		end
		sized(player, key, was)
		share(key)
		fit(player)
		local fill = ctx:Global().fills[key]
		if fill and #fill.hands > 1 and Big:Size(key) > was and not hush then
			local users = {}
			for _, hand in fill.hands do
				table.insert(users, hand.user)
			end
			ctx.Bus:Publish("Together", player, { key = key, size = Big:Size(key), users = users })
		end
	end
	return true
end

-- Several changes as one: all of it happens and is told once, or nothing has happened.
local function whole(fn: () -> (boolean, string?)): (boolean, string?)
	assert(not hush, "Big: one inside the other")
	local ownedWas, movedWas, loansWas = table.clone(owned), table.clone(moved), {}
	for i, loan in loans do
		loansWas[i] = table.clone(loan)
	end
	local news = { sizes = {}, players = {}, fills = {} }
	hush = news
	local fine, ok, why = pcall(fn)
	hush = nil
	if not fine or not ok then
		owned, moved, loans = ownedWas, movedWas, loansWas
		if not fine then
			error(ok, 0)
		end
		return false, why
	end
	for _, one in news.sizes do
		sized(one.player, one.key, one.was)
		swoons(one.key)
	end
	for key in news.fills do
		share(key)
	end
	for player in news.players do
		show(player)
	end
	return true
end

function Big:Pour(player: any, from: string, to: string, size: number, wish: boolean?): (boolean, string?)
	local source, goal = Big:Look(from, player), Big:Look(to, player)
	if not source or not goal or from == to then
		return false, "Not just now."
	end
	-- What a story thing holds counts only when the player pours it: else a system would make lights out of nothing.
	wish = wish or source.mine or goal.mine or false
	local why: string? = "You need more lights for that."
	-- As little as is enough: it goes down step by step until the other one can be so big.
	for less = Big:Size(from, player) - 1, 0, -1 do
		local ok, no = whole(function()
			local may, because = Big:SetSize(player, from, less, wish)
			if may then
				may, because = Big:SetSize(player, to, size, wish)
			end
			return may, because
		end)
		if ok then
			return true
		end
		why = no
	end
	return false, why
end

function Big:Sizes(player: any, wanted: { [string]: number }): { [string]: number }
	local ups, became = {}, {}
	whole(function()
		for key, size in wanted do
			if size < Big:Size(key, player) then
				Big:SetSize(player, key, size)
			elseif size > Big:Size(key, player) then
				table.insert(ups, key)
			end
		end
		table.sort(ups, function(a, b)
			return if wanted[a] ~= wanted[b] then wanted[a] > wanted[b] else a < b
		end)
		for _, key in ups do
			for size = wanted[key], Big:Size(key, player) + 1, -1 do
				if Big:SetSize(player, key, size) then
					break
				end
			end
		end
		return true
	end)
	for key in wanted do
		became[key] = Big:Size(key, player)
	end
	return became
end

function Big:Shake(players: { any }, key: string, seconds: number?): number
	local look, was = Big:Look(key), Big:Size(key)
	if not look or look.owner or look.mine or was == 0 then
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
		lend(to, key, 1, nil, seconds)
	end
	sized(players[1], key, was)
	share(key)
	for _, player in players do
		show(player)
	end
	return loose
end

-- The lights she has from `key` fly home so many seconds from now, whatever their clock said: a fight holds them while it lasts.
-- player = false: those that found no room in a hand and stay in the air.
function Big:Clock(player: any, key: string, seconds: number)
	local user = if player then player.UserId else false
	for _, loan in loans do
		if loan.user == user and loan.key == key and loan.n > 0 then
			loan.back = ctx:Exact() + seconds
		end
	end
	if player then
		show(player)
	end
end

function Big:GiveBack(player: any, key: string): number
	local n = 0
	settle(function(loan)
		-- what he took out of it, and what his hand has put into a thing at somebody's home
		local his = counts(loan, player.UserId)
			and loan.key == key
			and (loan.n > 0 or loan.n < 0 and owned[key] ~= nil)
		n += if his then math.abs(loan.n) else 0
		return his
	end)
	return n
end

function Big:Lend(player: any, friend: any, n: number): (boolean, string?)
	if plays[player.UserId] or plays[friend.UserId] then
		return false, "Not just now."
	elseif player == friend or n < 1 or Big:Free(player) < n then
		return false, "You need more lights for that."
	elseif borrowed(friend) + n - gifts(friend) > Rules.BORROW then
		return false, "Your friend's hands are full of light."
	end
	yield(friend, borrowed(friend) + n - Rules.BORROW)
	lend(player.UserId, "u" .. friend.UserId, -n)
	lend(friend.UserId, "u" .. player.UserId, n)
	show(player)
	show(friend)
	return true
end

-- A place in the sky: n > 0 shines into her hand, n < 0 burns somewhere without her. 0 = over.
local function sky(player: any, count: number, why: string, seconds: number?)
	local mine
	for index, loan in loans do
		if loan.sky and loan.user == player.UserId and loan.key == why then
			mine = index
			break
		end
	end
	if count == 0 then
		if mine then
			table.remove(loans, mine)
		end
	else
		local loan = if mine
			then loans[mine]
			else { user = player.UserId, key = why, slot = why, play = false, sky = true }
		loan.n, loan.back = count, if seconds then ctx:Exact() + seconds else false
		if not mine then
			table.insert(loans, loan)
		end
	end
	fit(player)
end

function Big:Shine(player: any, n: number?, why: string, seconds: number?)
	sky(player, math.max(n or 0, 0), why, seconds)
end

function Big:Leave(player: any, n: number, key: string)
	sky(player, -math.max(n, 0), "left_" .. key)
end

function Big:Givers(player: any): { number }?
	if plays[player.UserId] then
		return nil
	end
	local list = {}
	for _, loan in loans do
		local giver = loan.n > 0 and not loan.sky and loan.key and string.match(loan.key, "^u(%-?%d+)$")
		if giver and counts(loan, player.UserId) then
			table.insert(list, tonumber(giver) :: number)
		end
	end
	return list
end

function Big:Play(player: any, lights: number?, why: string?)
	local user = player.UserId
	local play = plays[user]
	if lights and play then
		play.lights, play.why = lights, why or play.why
		fit(player)
	elseif lights then
		local was = {}
		for key, body in owned do
			if body.user == user and body.purse == "hand" then
				was[key] = body.size
			end
		end
		plays[user] = { lights = lights, why = why or "play", was = was }
		for key in was do
			swoons(key) -- in a round only the lights decide
		end
		fit(player)
	elseif play then
		settle(function(loan)
			return loan.user == user and loan.play
		end)
		plays[user] = nil
		if why == "stay" then
			play.was = {}
		end
		for key, body in table.clone(owned) do
			if body.user == user and body.purse == "hand" then
				if why == "stay" then
					play.was[key] = body.size
				end
				resize(player, key, { owner = user, natural = body.natural }, body.natural)
			end
		end
		fit(player) -- what she had borrowed may have flown home during the round, while what she had lent has not
		for key, size in play.was do
			while why == "stay" and size > 0 and not Big:May(player, key, size) do
				size -= 1 -- as large as her own lights carry her
			end
			Big:SetSize(player, key, size) -- the lights it took may have flown home meanwhile: then it stays small
		end
		show(player)
	end
end

function Big:Forget(key: string)
	moved[key], owned[key], wants[key] = nil, nil, nil
	swoons(key)
	local givers = {}
	for index = #loans, 1, -1 do
		local loan = loans[index]
		if loan.key == key then
			if loan.n < 0 then -- what a hand has put into it does not go away with it
				table.remove(loans, index)
				givers[loan.user] = true
			else
				loan.key = false
			end
		end
	end
	share(key)
	for user in givers do
		local player = ctx:PlayerByUserId(user)
		if player then
			show(player)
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
	ctx:Global().sizes, ctx:Global().hands, ctx:Global().dizzy, ctx:Global().fills = {}, {}, {}, {}
	ctx.Net:Handle("Size", function(player, args)
		local ok, why = Big:SetSize(player, args.key, args.size, true)
		if not ok then
			ctx:Fail(why)
		end
		return { size = Big:Size(args.key, player), free = Big:Free(player) }
	end)
	ctx.Net:Handle("Lend", function(player, args)
		local friend = ctx:PlayerByUserId(args.user)
		local ok, why = false, "Not just now."
		local far = false
		if friend then
			for _, no in blocks:List(player, "u" .. friend.UserId, true) do -- too far away, for instance (mount)
				far = far or no
			end
		end
		if friend and not far then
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
			return loan.back and loan.back <= now
		end)
		for key, body in owned do
			if body.size > 0 and faints[string.sub(key, 1, 1)] ~= false then
				swoons(key) -- a fight has begun or is over, it has won a memory
			end
		end
		for key, till in table.clone(dizzy) do
			local body, look = owned[key], Big:Look(key)
			local owner = body and ctx:PlayerByUserId(body.user)
			if not owner or not look or body.size <= (look.holds or 3) then
				swoons(key)
			elseif till <= now then -- whoever has it just now: a body that gets smaller is never in the way
				drain(key, math.max(filled(key) - Rules.cost(body.size) + Rules.cost(look.holds), 0))
				resize(owner, key, look, math.max(look.holds, look.natural))
				show(owner)
			end
		end
		for _, player in ctx:Players() do -- a limit may have come down, a purse may have shrunk
			if ctx:Session(player).free ~= Big:Free(player) then
				fit(player)
			end
		end
	end)
end

function Big.PlayerAdded(player)
	ctx:Session(player).mine = table.clone(ctx:Section(player).mine)
	show(player)
end

function Big.PlayerRemoving(player)
	settle(function(loan)
		return loan.user == player.UserId and loan.play
	end)
	plays[player.UserId] = nil
	settle(function(loan)
		return loan.user == player.UserId or loan.key == "u" .. player.UserId
	end)
	for key, body in owned do
		if body.user == player.UserId then
			Big:Forget(key)
		end
	end
	ctx:Global().hands["u" .. player.UserId] = nil -- last: what comes home on the way out writes it again
	ctx:DirtyGlobal("hands", "u" .. player.UserId)
end

return Big
