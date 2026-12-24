--[[
	Fits: what would fill the one dark hole on the ladder soonest (NUMBERS.md 22.7). Which steps, pages and champions give a
	light stands in content/Big (GRANTS) and is read there.

		Fits.what({ grants, pages, step, wins, egg }) -> "egg" | "book" | "flame" | "crown" | nil
			grants   profile.Big.grants: what she already has
			pages    of her book      step   of her home      wins   over champions      egg   she has one that will hatch
		an egg = one page short and an egg to open; the book; the flame = a lamp of the giant (his next step at home);
		the crown = a champion's sash. nil: nothing of these is left.
]]

local Big = require(game:GetService("ReplicatedStorage").Content.Big) :: any

-- The picture of each kind, and about how many of its steps one takes in a day (NUMBERS.md 17, design/wild/SIM.md).
local KINDS: { [string]: { icon: string, pace: number } } = {
	pages = { icon = "book", pace = 3.5 },
	step = { icon = "flame", pace = 0.7 },
	champions = { icon = "crown", pace = 1 },
}

local Fits = {}

function Fits.what(state: any): string?
	local has: { [string]: number } = { pages = state.pages, step = state.step, champions = state.wins }
	local best: string?, soonest = nil, math.huge
	for reason in Big.GRANTS do
		local kind, at = string.match(reason, "^(%a+)_(%d+)$")
		local row = kind and KINDS[kind]
		if row and not (state.grants or {})[reason] then
			local left = math.max(tonumber(at) :: number - has[kind :: string], 1)
			local icon, days = row.icon, left / row.pace
			if kind == "pages" and left == 1 and state.egg then
				icon, days = "egg", 0
			end
			if days < soonest or days == soonest and best and icon < best then
				best, soonest = icon, days
			end
		end
	end
	return best
end

return Fits
