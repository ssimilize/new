--[[
	Leap, server: who is thrown, how far, and what may be paid for it. The flight itself is Rules, the same numbers as on the client.

	Session   now = false | Rules.Flight + { at }
	Save      paid = { day, n, real, all }     flights paid on this game day, after FULL of them a tenth; and on this real day, after
	                                           MOST of them nothing
	Hears     nothing. Whoever leaves in the air is given back by Mount.

	API
	  Leap:Now(player) -> flight | nil
	  Leap:Boards(land?) -> { { x, y, z, seam, to, land } }        every seesaw, two at each seam

	A friend on the same board: who leaps within FRIEND seconds after somebody on the same seesaw is thrown as far as the larger of
	the two, and flies the same stars. So the Hill of a friend carries a kitten over two lands.

	Pay       each star she caught, and something for the throw itself (Rules.THROWN), so that one who catches nothing has it too.

	Laziest cheat: 60 stars for each flight at once. A flight has an end before which nobody lands, pays each star once, and no more
	than hung there. Who never lands is put down by the server, without pay. Where she comes down is never the client's word: the way
	is the server's own, and it holds only as long as she is still where it began. Whoever was taken elsewhere meanwhile (home, to a
	friend) stays there, without pay. How well she tapped is the client's word, and no server can see a tap: so the pay has an end.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Rules = require(ReplicatedStorage.Systems.Leap.Rules)

local NEAR = 34 -- studs from the seesaw
local FRIEND = 6
local FULL, LATER = 10, 0.1 -- flights a game day that pay all their stars; after them this share
local MOST = 30 -- flights a real day (Calendar.day: it turns at 05:00 UTC) that pay at all
local EARLY, LATE = 0.8, 6 -- seconds a client may be before the end; after the end the server lands her

local Leap = {
	Name = "Leap",
	Dependencies = { "Big", "Mount", "Land", "Bag" },
	OptionalDependencies = { "Friends" },
	Profile = {
		Version = 1,
		Default = function()
			return { paid = { day = 0, n = 0, real = 0, all = 0 } }
		end,
	},
}

local ctx, Big, Mount, Land, Bag
local boards: { any }? = nil
local count = 0
local last: { [string]: any } = {} -- [seam .. land] = { at, size, seed, user }

function Leap:Now(player: any): any
	local session = ctx:Session(player)
	return session and session.now or nil
end

function Leap:Boards(land: string?): { any }
	if not boards then
		local list = {}
		for _, row in Lands.List do
			for _, spot in Land:Spots(row.id, "seesaw") do
				table.insert(list, {
					x = spot.x,
					y = Land:Height(spot.x, spot.z),
					z = spot.z,
					seam = spot.seam,
					to = spot.to,
					land = row.id,
				})
			end
		end
		boards = list
	end
	if not land then
		return boards :: { any }
	end
	local some = {}
	for _, board in boards :: { any } do
		if board.land == land then
			table.insert(some, board)
		end
	end
	return some
end

local ground = {
	Height = function(x, z)
		return Land:Height(x, z)
	end,
	free = function(x, z)
		return Rules.free(Land, x, z)
	end,
}

-- Is she still where she was thrown from? Who sits behind a friend is carried on meanwhile, so of her it cannot be asked.
local function onway(player: any, flight: any): boolean
	return Mount:Behind(player) ~= nil or Mount:Near(player, flight.fx, flight.fz, NEAR)
end

-- What this flight may still pay.
local function share(player: any, stars: number): number
	local save, now = ctx:Section(player).paid, ctx:Now()
	local day, real = math.floor(now / Lands.DAY), Calendar.day(now)
	if save.day ~= day then
		save.day, save.n = day, 0
	end
	if save.real ~= real then
		save.real, save.all = real, 0
	end
	if save.all >= MOST then
		return 0
	end
	save.n += 1
	save.all += 1
	ctx:Dirty(player, "paid")
	return if save.n > FULL then math.ceil(stars * LATER) else stars
end

local function finish(player: any, stars: number)
	local session = ctx:Session(player)
	local flight = session.now
	session.now = false
	ctx:DirtySession(player, "now")
	if not onway(player, flight) then
		Mount:Give(player, "leap")
		return { stars = 0 }
	end
	local ahead = Rules.heading(flight)
	Mount:Put(player, flight.tx, flight.ty, flight.tz, "leap", math.atan2(-ahead.X, -ahead.Z))
	Mount:Give(player, "leap")
	if stars > 0 then
		stars = share(player, stars)
	end
	local paid = if stars > 0 then Bag:Add(player, "star", "all", stars, "leap") else 0
	ctx.Bus:Publish("Landed", player, { to = flight.land, stars = paid })
	return { stars = paid }
end

function Leap.Init(context)
	ctx = context
	Big, Mount, Land, Bag =
		ctx:GetSystem("Big"), ctx:GetSystem("Mount"), ctx:GetSystem("Land"), ctx:GetSystem("Bag")

	ctx.Net:Handle("Jump", function(player, args)
		local at, lead = Mount:Where(player), Mount:Lead(player)
		if not at or not lead then
			ctx:Fail("Not now.")
		end
		local board
		for _, one in Leap:Boards(Lands.at(at.x, at.z)) do
			if one.seam == args.seam and Mount:Near(player, one.x, one.z, NEAR) then
				board = one
			end
		end
		if not board then
			ctx:Fail("Too far away.")
		end
		if Leap:Now(player) or not Mount:Take(player, "leap") then
			ctx:Fail("Not now.")
		end
		count += 1
		local now, name = ctx:Exact(), board.seam .. " " .. board.land
		local size, seed, with = Big:Size(lead), count * 7919 + math.floor(now) % 100000, false
		local friend = last[name]
		if friend and friend.user ~= player.UserId and now - friend.at <= FRIEND then
			size, seed, with = math.max(size, friend.size), friend.seed, friend.user
		end
		last[name] = { at = now, size = size, seed = seed, user = player.UserId }
		local flight: any = Rules.flight({
			id = count,
			seesaw = board,
			size = size,
			off = args.off,
			aim = args.aim,
			seed = seed,
			ground = ground,
		})
		flight.at = now
		ctx:Session(player).now = flight
		ctx:DirtySession(player, "now")
		local Friends = ctx:GetSystem("Friends")
		if Friends then
			local _, id = Friends:Of(lead) -- the lead is a body, a memory belongs to a monster
			if id then
				Friends:Remember(player, "seesaw", id)
			end
		end
		ctx.Bus:Publish("Leapt", player, { seam = board.seam, to = flight.land, size = size, with = with })
		ctx:After(flight.seconds + LATE, function()
			if ctx:IsReady(player) then
				local mine = Leap:Now(player)
				if mine and mine.id == flight.id then
					finish(player, 0)
				end
			end
		end)
		return { flight = flight }
	end)

	ctx.Net:Handle("Land", function(player, args)
		local flight = Leap:Now(player)
		if not flight or flight.id ~= args.flight then
			ctx:Fail("Not now.")
		end
		if ctx:Exact() < flight.at + flight.seconds - EARLY then
			ctx:Fail("Not now.")
		end
		return finish(
			player,
			Rules.THROWN[flight.quality] + math.min(args.stars, Rules.STARS[flight.quality])
		)
	end)
end

function Leap.PlayerAdded(player)
	ctx:Session(player).now = false
end

return Leap
