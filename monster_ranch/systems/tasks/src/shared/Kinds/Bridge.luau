--!strict
--[[
	Living bridge: a gap, travellers on one side who look down into it, and somebody who lies down across.
	Everything about one evening of it comes from its seed, so the server and every phone see the same queue.

		Bridge.make(seed, wide) -> plan
			plan = { who, many, wide, needs, giggles, total, gap }
			who = "ants" "wedding" "snail" "ducks" "sheep" "geese"     many = how many walk over
			gap = seconds between two of them     giggles, total: see shared/Lie.luau
		Bridge.at(plan, n, walked) -> share      where traveller n is: < 0 still waits, 0 the first edge, 1 the other edge
]]
local Shared = script.Parent.Parent
local Fit = require(Shared.Fit)
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Bridge = {}

-- step = seconds one of them needs to walk across; tickle = seconds between two giggles, least and most
Bridge.WHO = {
	ants = { many = 9, gap = 0.7, step = 7, tickle = { 2.2, 3.2 } },
	wedding = { many = 6, gap = 1.6, step = 7, tickle = { 3, 4.6 } },
	snail = { many = 3, gap = 3.2, step = 11, tickle = { 3.6, 5.2 } },
	ducks = { many = 6, gap = 1.1, step = 7, tickle = { 2.6, 4 } },
	sheep = { many = 6, gap = 1.4, step = 6.5, tickle = { 2.8, 4.2 } },
	geese = { many = 4, gap = 1.8, step = 7.5, tickle = { 2, 4.8 } },
} :: { [string]: { many: number, gap: number, step: number, tickle: { number } } }
Bridge.ORDER = { "ants", "wedding", "snail", "ducks", "sheep", "geese" }

Bridge.FIRST = 1.6 -- nobody tickles before one has understood how to hold
Bridge.LAST = 1.2 -- and none so late that the end comes in the middle of a laugh

export type Plan = {
	who: string,
	many: number,
	gap: number,
	step: number,
	wide: number,
	needs: number,
	giggles: { number },
	total: number,
}

function Bridge.make(seed: number, wide: number, who: string?): Plan
	local rng = Rng.new(seed)
	local id = who or rng:Pick(Bridge.ORDER)
	local row = Bridge.WHO[id]
	local total = (row.many - 1) * row.gap + row.step
	local giggles = {}
	local when = Bridge.FIRST + rng:Float(0, 1)
	while when <= total - Bridge.LAST do
		table.insert(giggles, when)
		when += rng:Float(row.tickle[1], row.tickle[2])
	end
	return {
		who = id,
		many = row.many,
		gap = row.gap,
		step = row.step,
		wide = wide,
		needs = Fit.needs(wide),
		giggles = giggles,
		total = total,
	}
end

function Bridge.at(plan: Plan, n: number, walked: number): number
	return (walked - (n - 1) * plan.gap) / plan.step
end

return Bridge
