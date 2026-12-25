--[[
	Hud, server: who does not want to see whom (design/wild/NUMBERS.md 21.18). It works in both directions at once and nobody is told who
	began: no signs, asks, joining, boarding, gate. Whoever is blocked in Roblox counts as hidden; only her own client knows that list.
	Who holds something between two ends it at once: the topic goes out the moment it changes (design/wild/PEOPLE.md 1).
	Every system that shows, asks or lets somebody in asks here: OptionalDependencies = { "Hud" }.
	And the other way round: friends on Roblox find each other (Pals.luau).

	API       Hud:Hidden(player, other) -> boolean
	          Hud:Come(player, why?) -> number      "come!" to her friends on Roblox who are far from her, as if she had pressed the button and
	                                                with its limits (Pals, Config.CALL) -> how many were called
	Topic     Hud.Hid { by, who, on }: by and who are user ids (who may be gone already), on = true hidden, false shown again
	Save      grown = how often she has taken a larger body (three at most: then no finger shows her that any more)
	          hides = { [u<id>] = when }, 300 at most; then "full" Session   hidden = { [u<id>] = true }: everybody here with whom it is so,
	                                                          whichever of the two wanted it.  pals: see Pals
	Actions   Hide { user }    Show { user }: that one again, unless blocked in Roblox      Blocked { users }: of those who are here
	          Go, Call, Yes: see Pals
]]

local Pals = require(script.Pals)

local Hud = {
	Name = "Hud",
	OptionalDependencies = { "Big", "Folk", "Home", "Land", "Mount", "Night" }, -- for Pals; asked only while the game runs
	Profile = {
		Version = 1,
		Default = function()
			return { hides = {}, grown = 0 }
		end,
	},
}

local MOST = 300 -- then the list is full: nobody who was hidden comes back by herself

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

local function hid(by: number, who: number, on: boolean)
	ctx.Bus:Publish("Hid", { by = by, who = who, on = on })
end

local function hide(player: any, args: any)
	local other = ctx:PlayerByUserId(args.user)
	if not other or other == player then
		ctx:Fail("Nobody is there.")
	end
	local hides = ctx:Section(player).hides
	local new = not wants(player, other)
	if not hides[uidOf(other)] then
		local count = 0
		for _ in hides do
			count += 1
		end
		if count >= MOST then
			ctx:Fail("The list is full.")
		end
	end
	hides[uidOf(other)] = ctx:Now()
	ctx:Dirty(player, "hides")
	tell()
	if new then
		hid(player.UserId, other.UserId, true)
	end
	return {}
end

local function show(player: any, args: any)
	local hides, uid = ctx:Section(player).hides, "u" .. args.user
	if not hides[uid] then
		ctx:Fail("Nobody is there.")
	end
	hides[uid] = nil
	ctx:Dirty(player, "hides")
	tell()
	if not (blocked[player] and blocked[player][uid]) then
		hid(player.UserId, args.user, false)
	end
	return {}
end

local function block(player: any, args: any)
	local was, set = blocked[player] or {}, {}
	for _, user in args.users do
		set["u" .. user] = true
	end
	blocked[player] = set
	tell()
	local hides = ctx:Section(player).hides
	for uid in set do
		if not was[uid] and not hides[uid] then
			hid(player.UserId, tonumber(string.sub(uid, 2)) :: number, true)
		end
	end
	for uid in was do
		local user = tonumber(string.sub(uid, 2)) :: number
		-- who has left is missing from her list, too: that is nobody shown
		if not set[uid] and not hides[uid] and ctx:PlayerByUserId(user) then
			hid(player.UserId, user, false)
		end
	end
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
	-- in PlayerAdded she is not one of ctx:Players() yet, and nobody would tell her whom she does not see
	ctx.Bus:Subscribe("Kernel.PlayerReady", tell)
	ctx.Net:Handle("Hide", hide)
	ctx.Net:Handle("Show", show)
	ctx.Net:Handle("Blocked", block)
	pals = Pals.new(ctx, Hud)
	pals:Start()
end

function Hud.PlayerRemoving(player)
	blocked[player] = nil
	pals:Removing(player)
end

return Hud
