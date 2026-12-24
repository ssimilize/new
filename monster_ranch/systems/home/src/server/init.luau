--[[
	Home, server: a player's ranch: where it is, what stands there, who may touch it. Messages: shared/Contract.luau.

	Save      step = 1..10, pieces = { [p<n>] = { recipe, x, z, turn, size, by? } }, next, invited = { [u<id>] = true }
	          by = user id of a guest who gave it; whoever puts it away while she is here gets her own things back
	Session   site = id | false, lights, free
	Global    sites = { [s<n>] = false | { user, name, step, rev } }        rev grows with every change of pieces
	Hears     Big.Sized, Friends.Joined

	API
	  Home:Site(player) -> { id, x, z } | nil        Home:Owner(x, z) -> player | nil     whose ranch is here
	  Home:Step(player) -> 1..10                     Home:Pieces(player) -> { [slot] = piece }
	  Home:May(player, owner) -> boolean             may change things there: the owner and who is invited
	  Home:Lights(player) -> number                  Big of the home: friends + 2 a step + RegisterLights (purse "home")
	  Home:RegisterLights(name, fn(player) -> more)  a light somebody left burning
	  Home:Spot(player, x, z) -> X, Z                from the frame of the ranch into the world
	  Home:Add(player, recipe, x, z, turn?) -> slot | nil     a present: stands on the free place nearest to there
	  Home:Find(player, recipe) -> slot, piece       the first one of this kind

	The laziest cheats: placing what one has not (Bag:Take first), placing at somebody's home (only when invited, and it stays a thing
	of the giver), pocketing from afar (Mount says where she is). Gain: nothing.
]]

local replicated = game:GetService("ReplicatedStorage")
local Lands = require(replicated.Content.Lands)
local Providers = require(replicated.Packages.Providers)
local Config = require(replicated.Systems.Home.Config)
local Rules = require(replicated.Systems.Home.Rules)
local Things = require(replicated.Systems.Home.Things)

local Home = {
	Name = "Home",
	Dependencies = { "Big", "Land", "Mount", "Friends", "Bag" },
	Profile = {
		Version = 1,
		Default = function()
			return { step = 1, pieces = {}, next = 1, invited = {} }
		end,
	},
}

local ctx, Big, Land, Mount, Friends, Bag
local more = Providers.new("Home.Lights")
local places: { [string]: any } = {} -- [site id] = row of Lands.SITES
local owners: { [number]: any } = {} -- user id -> player; the kernel knows her only when PlayerAdded is over, Big asks before
local visited: { [string]: number } = {} -- "guest_owner" = day

-- ─── Where ───────────────────────────────────────────────────────────────────────────

function Home:Site(player: any): any
	local session = ctx:Session(player)
	return session and session.site and places[session.site] or nil
end

function Home:Owner(x: number, z: number): any
	for id, row in ctx:Global().sites do
		local site = places[id]
		if row and (site.x - x) ^ 2 + (site.z - z) ^ 2 < Config.FENCE ^ 2 then
			return ctx:PlayerByUserId(row.user)
		end
	end
	return nil
end

function Home:Spot(player: any, x: number, z: number): (number?, number?)
	local site = Home:Site(player)
	if not site then
		return nil, nil
	end
	local at = (Rules.frame(site) * CFrame.new(x, 0, z)).Position
	return at.X, at.Z
end

local function claim(): string | false
	local sites = ctx:Global().sites
	for _, id in Config.FIRST do
		if places[id] and not sites[id] then
			return id
		end
	end
	for _, site in Lands.SITES do
		if not sites[site.id] then
			return site.id
		end
	end
	return false
end

-- Everybody's picture of this ranch is out of date.
local function changed(player: any)
	local session = ctx:Session(player)
	local row = session and session.site and ctx:Global().sites[session.site]
	if row then
		row.rev += 1
		row.step = Home:Step(player)
		ctx:DirtyGlobal("sites", session.site)
	end
end

-- ─── What it has ─────────────────────────────────────────────────────────────────────

function Home:Step(player: any): number
	return ctx:Section(player).step
end

function Home:Pieces(player: any): { [string]: any }
	return ctx:Section(player).pieces
end

function Home:RegisterLights(name: string, fn)
	return more:Register(name, fn)
end

function Home:Lights(player: any): number
	return #Friends:List(player) + 2 * Home:Step(player) + more:Sum(player)
end

function Home:May(player: any, owner: any): boolean
	return player == owner or ctx:Section(owner).invited["u" .. player.UserId] == true
end

function Home:Find(player: any, recipe: string): (string?, any)
	for slot, piece in Home:Pieces(player) do
		if piece.recipe == recipe then
			return slot, piece
		end
	end
	return nil, nil
end

local function lights(player: any)
	local session = ctx:Session(player)
	if not session then
		return
	end
	local all, free = Home:Lights(player), Big:Free(player, "home")
	if session.lights ~= all or session.free ~= free then
		session.lights, session.free = all, free
		ctx:DirtySession(player)
	end
end

-- ─── Building ────────────────────────────────────────────────────────────────────────

-- The ranch she stands on when she may build there; else her own.
local function here(player: any): any
	local at = Mount:Where(player)
	local owner = at and Home:Owner(at.x, at.z)
	if owner and owner ~= player then
		if not Home:May(player, owner) then
			ctx:Fail("This is somebody's home. Ask for an invitation.")
		end
		return owner
	end
	return player
end

local function put(owner: any, recipe: string, x: number, z: number, turn: number, by: number?): string
	local save, thing = ctx:Section(owner), Things.get(recipe) :: any
	local slot = "p" .. save.next
	save.next += 1
	save.pieces[slot] = { recipe = recipe, x = x, z = z, turn = turn, size = thing.natural, by = by }
	ctx:Dirty(owner, "next")
	ctx:Dirty(owner, "pieces", slot)
	changed(owner)
	return slot
end

function Home:Add(player: any, recipe: string, x: number, z: number, turn: number?): string?
	local thing, save = Things.get(recipe), ctx:Section(player)
	if not thing then
		return nil
	end
	local toX, toZ = Rules.near(save.pieces, save.step, recipe, x, z, thing.natural)
	if not toX or not toZ then
		return nil
	end
	local slot = put(player, recipe, toX, toZ, turn or 0)
	ctx.Bus:Publish("Placed", player, { slot = slot, recipe = recipe, owner = player.UserId })
	return slot
end

local function place(player: any, args: any)
	local owner = here(player)
	local save, thing = ctx:Section(owner), Things.get(args.recipe)
	if not thing or thing.kind == "work" or Bag:Count(player, "thing", args.recipe) < 1 then
		ctx:Fail("It is not in your bag.")
	elseif Rules.count(save.pieces) >= Config.STEPS[save.step].pieces then
		ctx:Fail("The hill is full. Put something away first.")
	elseif not Rules.fits(save.pieces, save.step, args.recipe, args.x, args.z, thing.natural) then
		ctx:Fail("Something stands there.")
	end
	Bag:Take(player, "thing", args.recipe, 1, "home")
	local by = if owner ~= player then player.UserId else nil
	local slot = put(owner, args.recipe, args.x, args.z, args.turn, by)
	ctx.Bus:Publish("Placed", player, { slot = slot, recipe = args.recipe, owner = owner.UserId })
	return { slot = slot }
end

local function move(player: any, args: any)
	local owner = here(player)
	local save = ctx:Section(owner)
	local piece = save.pieces[args.slot]
	if not piece then
		ctx:Fail("It is not there any more.")
	elseif not Rules.fits(save.pieces, save.step, piece.recipe, args.x, args.z, piece.size, args.slot) then
		ctx:Fail("Something stands there.")
	end
	piece.x, piece.z, piece.turn = args.x, args.z, args.turn
	ctx:Dirty(owner, "pieces", args.slot)
	changed(owner)
	return { slot = args.slot }
end

local function away(player: any, args: any)
	local owner = here(player)
	local save = ctx:Section(owner)
	local piece = save.pieces[args.slot]
	if not piece then
		return { slot = args.slot } -- it is away already
	end
	local thing = Things.get(piece.recipe)
	if thing and thing.kind == "work" then
		ctx:Fail("A workplace stays. You can move it.")
	end
	local to = if piece.by == player.UserId then player else owner
	if Bag:Add(to, "thing", piece.recipe, 1, "home") < 1 then
		ctx:Fail("The bag is full.")
	end
	Big:Forget(Rules.key(owner.UserId, args.slot))
	save.pieces[args.slot] = nil
	ctx:Dirty(owner, "pieces", args.slot)
	changed(owner)
	lights(owner)
	return { slot = args.slot }
end

local function pocket(player: any, args: any)
	local thing = Land:Thing(args.key)
	if not thing or not Things.get(thing.recipe) then
		ctx:Fail("This one stays here.")
	elseif not Mount:Near(player, thing.x, thing.z, Config.NEAR) then
		ctx:Fail("It is too far away.")
	elseif Bag:Room(player, "thing") < 1 then
		ctx:Fail("The bag is full.")
	end
	local recipe, why = Land:Pocket(args.key)
	if not recipe then
		ctx:Fail(why)
	end
	Bag:Add(player, "thing", recipe, 1, "pocket")
	return { recipe = recipe }
end

local function make(player: any, args: any)
	local count = Bag:Count(player, "thing", args.id)
	if count > args.have then
		return { count = count } -- made already, the answer got lost
	end
	local stars, stuff, n = Rules.price(args.id)
	if not stars then
		ctx:Fail("This one can only be found.")
	elseif Bag:Room(player, "thing") < 1 then
		ctx:Fail("The bag is full.")
	elseif Bag:Count(player, "star", "all") < stars or Bag:Count(player, "stuff", stuff) < (n :: number) then
		ctx:Fail("Not enough for that yet.")
	end
	Bag:Take(player, "star", "all", stars, "toy")
	Bag:Take(player, "stuff", stuff, n, "toy")
	Bag:Add(player, "thing", args.id, 1, "made")
	return { count = count + 1 }
end

local function step(player: any, args: any)
	local save = ctx:Section(player)
	if args.to <= save.step then
		return { step = save.step }
	elseif args.to > save.step + 1 then
		ctx:Fail("One step after the other.")
	end
	local stuffs = {}
	for _, land in Lands.List do
		stuffs[land.stuff] = Bag:Count(player, "stuff", land.stuff)
	end
	local cost = Rules.cost(args.to, stuffs)
	if not cost or Bag:Count(player, "star", "all") < cost.stars then
		ctx:Fail("Not enough for that yet.")
	end
	Bag:Take(player, "star", "all", (cost :: any).stars, "step")
	for id, n in (cost :: any).stuffs do
		Bag:Take(player, "stuff", id, n, "step")
	end
	save.step = args.to
	ctx:Dirty(player, "step")
	changed(player)
	lights(player)
	ctx.Bus:Publish("Stepped", player, { step = save.step })
	ctx:RequestSave(player)
	return { step = save.step }
end

-- ─── Others ──────────────────────────────────────────────────────────────────────────

local function look(_player: any, args: any)
	local row = ctx:Global().sites[args.site]
	local owner = row and ctx:PlayerByUserId(row.user)
	if not owner then
		return { rev = 0, pieces = {} }
	elseif row.rev == args.rev then
		return { rev = row.rev }
	end
	local list = {}
	for slot, piece in Home:Pieces(owner) do
		table.insert(list, { slot, piece.recipe, piece.x, piece.z, piece.turn })
	end
	return { rev = row.rev, pieces = list }
end

local function invite(player: any, args: any)
	local invited, name = ctx:Section(player).invited, "u" .. args.user
	if args.on and not invited[name] then
		if args.user == player.UserId or not ctx:PlayerByUserId(args.user) then
			ctx:Fail("She is not here just now.")
		elseif Rules.count(invited) >= Config.INVITED then
			ctx:Fail("So many friends! Take one off the list first.")
		end
	end
	invited[name] = if args.on then true else nil
	ctx:Dirty(player, "invited", name)
	return { on = args.on }
end

local function visit(player: any, args: any)
	local site, row = places[args.site], ctx:Global().sites[args.site]
	if not site or not row then
		ctx:Fail("Nobody lives there.")
	elseif Mount:Busy(player) then
		ctx:Fail("Not just now.")
	end
	local at = Rules.frame(site) * CFrame.new(0, 0, Config.GATE.z - 10) * CFrame.Angles(0, math.pi, 0)
	local x, z = at.Position.X, at.Position.Z
	Mount:Put(player, x, Land:Height(x, z), z, "home")
	return { x = x, z = z }
end

-- Who walked in somewhere: told once a day for each ranch.
local function guests()
	for _, player in ctx:Players() do
		local at = Mount:Where(player)
		local owner = at and Home:Owner(at.x, at.z)
		if owner and owner ~= player then
			local pair = player.UserId .. "_" .. owner.UserId
			if visited[pair] ~= ctx:Day() then
				visited[pair] = ctx:Day()
				ctx.Bus:Publish("Visited", player, { owner = owner.UserId })
			end
		end
	end
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Home.Init(context)
	ctx = context
	Big, Land = ctx:GetSystem("Big"), ctx:GetSystem("Land")
	Mount, Friends, Bag = ctx:GetSystem("Mount"), ctx:GetSystem("Friends"), ctx:GetSystem("Bag")
	local sites = {}
	for _, site in Lands.SITES do
		places[site.id], sites[site.id] = site, false
	end
	ctx:Global().sites = sites

	Big:RegisterPurse("home", function(player)
		return Home:Lights(player)
	end)
	Big:RegisterKind("h", {
		Look = function(key, player)
			local user, slot = Rules.of(key)
			local owner = user and owners[user]
			local piece = owner and ctx:Section(owner).pieces[slot]
			local thing = piece and Things.get(piece.recipe)
			if not thing then
				return nil
			end
			local x, z = Home:Spot(owner, piece.x, piece.z)
			return {
				natural = thing.natural,
				cap = thing.cap,
				owner = user,
				purse = "home",
				may = player == nil or Home:May(player, owner),
				x = x,
				z = z,
			}
		end,
	})
	Bag:RegisterRoom("Home", function(player, kind)
		return if kind == "thing" then Config.POCKET[Home:Step(player)] - Config.POCKET[1] else 0
	end)

	ctx.Net:Handle("Pocket", pocket)
	ctx.Net:Handle("Place", place)
	ctx.Net:Handle("Move", move)
	ctx.Net:Handle("Away", away)
	ctx.Net:Handle("Make", make)
	ctx.Net:Handle("Step", step)
	ctx.Net:Handle("Look", look)
	ctx.Net:Handle("Invite", invite)
	ctx.Net:Handle("Visit", visit)

	ctx.Bus:Subscribe("Big.Sized", function(_, news)
		local user, slot = Rules.of(news.key)
		local owner = user and owners[user]
		local piece = owner and ctx:Section(owner).pieces[slot]
		if piece and piece.size ~= news.size then
			piece.size = news.size
			ctx:Dirty(owner, "pieces", slot, "size")
		end
	end)
	ctx:Every(1, function()
		for _, player in ctx:Players() do
			lights(player) -- also workers and new friends count
		end
	end)
	ctx:Every(3, guests)
end

function Home.PlayerAdded(player)
	local save, session = ctx:Section(player), ctx:Session(player)
	owners[player.UserId] = player
	session.site = claim()
	if session.site then
		ctx:Global().sites[session.site] =
			{ user = player.UserId, name = player.DisplayName, step = save.step, rev = 1 }
		ctx:DirtyGlobal("sites", session.site)
	end
	if save.next == 1 then
		for _, row in Config.START do
			put(player, row[1], row[2], row[3], row[4])
		end
	end
	-- What was big is big again, the largest first; what the lights do not reach any more stays small.
	local order = {}
	for slot, piece in save.pieces do
		local thing = Things.get(piece.recipe)
		if thing then -- a recipe the game does not know just now stays in the save and is not seen
			table.insert(order, { slot = slot, size = piece.size, natural = thing.natural })
		end
	end
	table.sort(order, function(a, b)
		return if a.size ~= b.size then a.size > b.size else a.slot < b.slot
	end)
	for _, row in order do
		if row.size ~= row.natural then
			if not Big:SetSize(player, Rules.key(player.UserId, row.slot), row.size) then
				save.pieces[row.slot].size = row.natural
			end
		end
	end
	ctx:Dirty(player)
	lights(player)
	ctx:DirtySession(player)
end

function Home.PlayerRemoving(player)
	for slot in Home:Pieces(player) do
		Big:Forget(Rules.key(player.UserId, slot)) -- the save keeps how large it was
	end
	owners[player.UserId] = nil
	local site = Home:Site(player)
	if site then
		ctx:Global().sites[site.id] = false
		ctx:DirtyGlobal("sites", site.id)
	end
end

return Home
