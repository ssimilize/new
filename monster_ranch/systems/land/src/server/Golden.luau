--[[
	Golden, server: may she touch it, and who feels it. It pays nothing: whatever wants to reward it hears the topic Touched. What a thing
	does stands in shared/Golden and each phone does it by itself; here only the speed is lent that its throw needs.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Acts = require(ReplicatedStorage.Systems.Land.Golden)
local Twelve = require(ReplicatedStorage.Systems.Land.Twelve)

local SEEN = 420 -- studs from which one sees it happen
local ROW = 5 -- seconds in which the next touch belongs to the same row
local NEAR = 14 -- studs beyond her own half and its rim

local Golden = {}

function Golden.start(ctx: any, Land: any)
	local last: { [string]: any } = {} -- [key] = { free, n, till }
	ctx:Every(30, function()
		local now = ctx:Exact()
		for key, one in last do
			if one.till < now then
				last[key] = nil
			end
		end
	end)
	ctx.Net:Handle("Touch", function(player, args)
		local row = Land:Thing(args.key)
		local act = row and row.natural and not row.on and Twelve.has(row.recipe) and Acts.of(row.recipe)
		if
			not act
			or not Lands.open(row.land)
			or ctx:Global().gone[args.key]
			or not ctx:HasSystem("Mount")
		then
			return { ok = false }
		end
		local Mount = ctx:GetSystem("Mount")
		local at = Mount:Where(player)
		if not at or Mount:Busy(player) then
			return { ok = false }
		end
		local size = ctx:GetSystem("Big"):Size(args.key, row.natural)
		local factor = Rules.SIZES[size + 1].studs / Rules.SIZES[row.natural + 1].studs
		local half = row.wide * factor / 2
		if not Mount:Near(player, row.x, row.z, half + NEAR) then
			return { ok = false }
		end
		local now = ctx:Exact()
		local was = last[args.key]
		if was and was.free > now then
			return { ok = false }
		end
		local n = if was and was.till > now then was.n + 1 else 1
		local long = Acts.long(act, size)
		last[args.key] = { free = now + long * 0.9, n = n, till = now + long + ROW }

		local fast = 0
		for _, beat in Acts.beats(act, size) do
			for body = 0, 3 do
				local up, out = Acts.throw(beat, act, size, body, n)
				fast = math.max(fast, up, out)
			end
		end
		-- Everybody in its reach may be thrown, and has to come down again before the loan ends.
		for _, near in Mount:Within(row.x, row.z, half + Acts.reach(act, size) + Rules.SIZES[4].studs) do
			Mount:Lend(near, { studs = fast }, long + 3)
		end
		local fact = { key = args.key, user = player.UserId, size = size, n = n, x = at.x, z = at.z }
		for _, near in Mount:Within(row.x, row.z, SEEN) do
			ctx.Net:Fire(near, "Touched", fact)
		end
		ctx.Bus:Publish(
			"Touched",
			player,
			{ key = args.key, recipe = row.recipe, act = act, size = size, n = n }
		)
		return { ok = true, n = n }
	end)
end

return Golden
