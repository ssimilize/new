--[[
	Folk: the children of the village who fly theirs while few are here: which monster, and how they fly it. They are good at it, not perfect: now and
	then one looks at a butterfly instead of the trees, and its rope tears.

	  Folk.LINES[hill] = { line, line }      Folk.size(live, t, gusts) -> 0..2
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Kites.Config)
local Wind = require(ReplicatedStorage.Systems.Kites.Wind)

local LOOKS = 0.5 -- seconds a child needs

local Folk = {
	LINES = {
		toon = { "budling", "staticat" },
		plush = { "mochibun", "pengling" },
	},
}

function Folk.size(live: any, t: number, gusts: { any }): number
	local want = 1
	local gust = Wind.next(gusts, t)
	local told = gust ~= nil and t > gust.at - Config.TELLS
	for n = live.at, #live.items do
		local item = live.items[n]
		if item.at > t - 0.2 then
			want = 3 - item.lane
			break
		end
	end
	if live.flight.sheep then
		want = if live.flight.y > 21 then 1 else 2
	end
	if told and math.floor((gust :: any).at * 7) % 5 ~= 0 then
		want = math.max(want, (gust :: any).need)
	end
	if want ~= live.wish then
		live.wish, live.wished = want, t
	end
	return if t - live.wished > LOOKS then live.wish else live.size
end

return Folk
