--[[
	Caps: every sunrise wakes somebody (design/wild/NUMBERS.md 21.1, content/Firsts). No action: she only goes there, or not.
]]
return function()
	return {
		Topics = {
			"Rose", -- player, { id, land, x, z, cap?, key?, near? }: this cap has just flown up for her; id = a row of Firsts or "news kind what"
			"Woke", -- player, { id, n }: done for the first time; n = how many now
			"Called", -- player, { id, day, x?, z? }: this large thing (content/Opening) calls her from today on
		},
		-- woken = { [id] = own day }, last = { [id] = own day }, been = { [id] = true }, up = false | { id, land, x, z, cap?, key?, near? }, sun, day, shown, stood, knows, stripes,
		-- calls = { [id] = own day }, call = false | { id, day, x?, z? }, asked, cups
		State = { profile = true },
	}
end
