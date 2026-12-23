--!strict
--[[
	Rules of the shop, for server and client.
	  Rules.row(id)     Rules.product(number) -> row     Rules.sold() -> rows that can be bought, in order
	  Rules.missing(row, has) -> what somebody does not have yet; has(id) -> boolean
	A purchase is written down once: its receipt goes into `receipts` in the same save as what was bought.
]]

local replicated = game:GetService("ReplicatedStorage")
local Shop = require(replicated.Content.Shop)

local Rules = {
	RECEIPTS = 200, -- how many are remembered; the platform asks again within days, not after 200 purchases
}

export type Waiting = { receipt: string, id: string, to: number, name: string }
export type Save = {
	receipts: { string },
	plans: { [string]: { to: number, name: string } },
	waiting: { Waiting },
	got: { string },
}

function Rules.row(id: string): any
	return Shop.ById[id]
end

function Rules.product(number: any): any
	if type(number) ~= "number" or number <= 0 then
		return nil
	end
	for _, row in Shop.List do
		if row.product == number then
			return row
		end
	end
	return nil
end

function Rules.sold(): { any }
	local out = {}
	for _, row in Shop.List do
		if row.product > 0 then
			table.insert(out, row)
		end
	end
	return out
end

function Rules.missing(row: any, has: (string) -> boolean): { string }
	local out = {}
	for _, id in row.gives do
		if not has(id) then
			table.insert(out, id)
		end
	end
	return out
end

-- Adds to a list that forgets its oldest.
function Rules.remember(list: { string }, receipt: string)
	table.insert(list, receipt)
	while #list > Rules.RECEIPTS do
		table.remove(list, 1)
	end
end

return Rules
