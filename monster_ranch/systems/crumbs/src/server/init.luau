--[[
	Crumbs, server: sees where she walks, and gives what lies there.

	Nothing is asked of it: a client only says where it is, as always (Mount.Walk), and Mount believes that or not. So the crumbs of an
	evening need no action, and a player who asks for a thousand has nobody to ask.

	Session   none. taken = { [cell] = true } and the purse live here, for as long as she is on this server: whoever leaves and comes back
	          finds them again, but never more than the purse gives in a minute.

	API       Crumbs:Left(player) -> units she may find now
	Cheat     where: Mount. How many: 12 units in any minute, less than what an ordinary way has. Twice the same: `taken`.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Crumbs.Config)
local Rules = require(ReplicatedStorage.Systems.Crumbs.Rules)

local Crumbs = {
	Name = "Crumbs",
	Dependencies = { "Bag", "Big", "Land", "Mount" },
	OptionalDependencies = { "Clouds" },
}

local ctx, Bag, Big, Land, Mount
local walks: { [any]: any } = {} -- [player] = { x, z = where she was, day, taken, purse }

function Crumbs:Left(player: any): number
	local walk = walks[player]
	return if walk then Rules.left(walk.purse, ctx:Exact()) else Config.FULL
end

local function look(player: any, now: number)
	local here, lead = Mount:Where(player), Mount:Lead(player)
	local walk = walks[player]
	if not walk then
		walk = { purse = Rules.purse(now), taken = {}, day = 0 }
		walks[player] = walk
	end
	-- A fight, a task, a hollow, a dream; or she sits behind a friend: there she looks at other things.
	if not here or not lead or Mount:Busy(player) or Mount:Behind(player) then
		walk.x = nil
		return
	end
	local ax, az = walk.x or here.x, walk.z or here.z
	walk.x, walk.z = here.x, here.z
	if (ax - here.x) ^ 2 + (az - here.z) ^ 2 > Config.LEAP * Config.LEAP then
		ax, az = here.x, here.z
	end
	local size = Big:Size(lead)
	local n = Config.N[size + 1]
	if Rules.left(walk.purse, now) < n or here.y - Land:Floor(here.x, here.z) > Config.HIGH[size + 1] then
		return
	end
	local gold = Land:WeatherAt(here.x, here.z) == "golden"
	local day = Rules.day(now)
	if walk.day ~= day then
		walk.day, walk.taken = day, {}
	end
	Rules.around(ax, az, here.x, here.z, size, function(cx, cz)
		local id = Rules.id(cx, cz)
		if walk.taken[id] or Rules.left(walk.purse, now) < n then
			return
		end
		local crumb = Rules.at(cx, cz, day)
		if not crumb or not Rules.meets(crumb, size, ax, az, here.x, here.z, Config.EXTRA, gold) then
			return
		end
		local got = Bag:Add(player, "stuff", crumb.stuff, if gold then n * Config.GOLD.counts else n, "crumb")
		if got > 0 then
			walk.taken[id] = true
			Rules.take(walk.purse, now, n)
			local Clouds = gold and ctx:GetSystem("Clouds")
			if Clouds then
				Clouds:Use(player, "golden")
			end
			ctx.Net:Fire(player, "Found", {
				x = cx,
				z = cz,
				n = got,
				stuff = crumb.stuff,
				left = Rules.left(walk.purse, now),
				at = now,
			})
		end
	end)
end

function Crumbs.Init(context)
	ctx = context
	Bag, Big, Land, Mount =
		ctx:GetSystem("Bag"), ctx:GetSystem("Big"), ctx:GetSystem("Land"), ctx:GetSystem("Mount")
	ctx:Every(Config.TICK, function()
		local now = ctx:Exact()
		for _, player in ctx:Players() do
			look(player, now)
		end
	end)
end

function Crumbs.PlayerRemoving(player)
	walks[player] = nil
end

return Crumbs
