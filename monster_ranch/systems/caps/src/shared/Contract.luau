--[[
	Caps: every sunrise wakes somebody (design/wild/NUMBERS.md 21.1, content/Firsts). No action: she only goes there, or not.
]]
return function()
	return {
		Topics = {
			"Rose", -- player, { id, land, x, z }: this cap has just flown up for her
			"Woke", -- player, { id, n }: done for the first time; n = how many now
		},
		-- woken = { [id] = own day }, been = { [id] = true }, up = false | { id, land, x, z }, sun, day
		State = { profile = true },
	}
end
