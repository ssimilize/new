--[[
	Hud, server: who does not want to see whom (design/wild/NUMBERS.md 21.18). It works in both directions at once and nobody is told who
	began: no signs, asks, joining, boarding, gate. Whoever is blocked in Roblox counts as hidden; only her own client knows that list.
	Every system that shows, asks or lets somebody in asks here: OptionalDependencies = { "Hud" }.
	And the other way round: friends on Roblox find each other (Pals.luau).

	API       Hud:Hidden(player, other) -> boolean
	          Hud:Come(player, why?) -> number      "come!" to her friends on Roblox who are far from her, as if she had pressed the button and
	                                                with its limits (Pals, Config.CALL) -> how many were called
	Save      grown = how often she has taken a larger body (three at most: then no finger shows her that any more)
	          hides = { [u<id>] = when }                      Session   hidden = { [u<id>] = true }: everybody here with whom it is so,
	                                                          whichever of the two wanted it.  pals: see Pals
	Actions   Hide { user }    Show {}: everybody again, but not those blocked in Roblox    Blocked { users }: of those who are here
	          Go, Call, Yes: see Pals
]]

local Pals = require(script.Pals)

local Hud = {
	Name = "Hud",
	OptionalDependencies = { "Big", "Home", "Land", "Mount", "Night" }, -- for Pals; asked only while the game runs
	Profile = {
		Version = 1,
		Default = function()
			return { hides = {}, grown = 0 }
		end,
	},
}

local MOST = 100 -- the oldest one goes

local ctx: any
local pals: any
local blocked: { [any]: { [string]: boolean } } = {} -- [player] = whom she has blocked in Roblox

local function uidOf(player: any): string
	return "u" .. player.UserId
end

local function wants(player: any, other: any): boolean
	local save, uid = ctx:Section(player), uidOf(other)
	return save ~= nil and save.hides[uid] ~= nil or blocked[player] ~= nil and blocked[player][uid] == true
end

function Hud:Hidden(player: any, other: any): boolean
	return player ~= other and (wants(player, other) or wants(other, player))
end

function Hud:Come(player: any, why: string?): number
	if not pals or not ctx:IsReady(player) then
		return 0
	end
	return #pals:Call(player, why).users
end

local function tell()
	local all = ctx:Players()
	for _, player in all do
		local now, session = {}, ctx:Session(player)
		local same = true
		for _, other in all do
			if Hud:Hidden(player, other) then
				now[uidOf(other)] = true
				same = same and session.hidden ~= nil and session.hidden[uidOf(other)] == true
			end
		end
		for uid in session.hidden or {} do
			same = same and now[uid] == true
		end
		if not same or not session.hidden then
			session.hidden = now
			ctx:DirtySession(player, "hidden")
		end
	end
end

local function hide(player: any, args: any)
	local other = ctx:PlayerByUserId(args.user)
	if not other or other == player then
		ctx:Fail("Nobody is there.")
	end
	local hides = ctx:Section(player).hides
	local count, oldest, when = 0, nil, math.huge
	for uid, at in hides do
		count += 1
		if at < when then
			oldest, when = uid, at
		end
	end
	if count >= MOST and oldest then
		hides[oldest] = nil
	end
	hides[uidOf(other)] = ctx:Now()
	ctx:Dirty(player, "hides")
	tell()
	return {}
end

-- Her own body and her friends' are keys m_<user>_... (mount). Up from the smallest counts.
local function grew(player: any, what: any)
	local own = player and ctx:Section(player)
	local mine = own and string.match(what.key, "^m_(%d+)_") == tostring(player.UserId)
	if mine and what.was == 0 and what.size > 0 and (own.grown or 0) < 3 then
		own.grown = (own.grown or 0) + 1
		ctx:Dirty(player, "grown")
	end
end

function Hud.Init(context)
	ctx = context
	if ctx:HasSystem("Big") then
		ctx.Bus:Subscribe("Big.Sized", grew)
	end
	ctx.Net:Handle("Hide", hide)
	ctx.Net:Handle("Show", function(player)
		ctx:Section(player).hides = {}
		ctx:Dirty(player, "hides")
		tell()
		return {}
	end)
	ctx.Net:Handle("Blocked", function(player, args)
		local set = {}
		for _, user in args.users do
			set["u" .. user] = true
		end
		blocked[player] = set
		tell()
		return {}
	end)
	pals = Pals.new(ctx, Hud)
	pals:Start()
end

function Hud.PlayerAdded()
	tell()
end

function Hud.PlayerRemoving(player)
	blocked[player] = nil
	pals:Removing(player)
end

return Hud
