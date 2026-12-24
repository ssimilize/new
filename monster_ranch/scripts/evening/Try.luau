--[[
	Try: single tasks by name, from where the first evening has ended. For a look at one kind without an evening before it.

		lune run scripts/evening -- --try big_pan,sheep_bridge [--trace 1]      trace: each hint with its time, where she is, how large

	A step of the plan for each of them, so the report and its shrugs are the same as those of an evening.
]]
return function(bot, t, names: string): { any }
	local steps = {}
	for id in string.gmatch(names, "[%w_]+") do
		table.insert(steps, {
			id = id,
			does = "one task",
			minute = "",
			text = id,
			run = function()
				local row
				for _, land in t.Content("Lands").List do
					for _, one in bot:Sys("Tasks"):Open(land.id) do
						row = if one.id == id then one else row
					end
				end
				bot:Need(row, "tasks", id .. " is not open today")
				bot:Sys("Mount")
					:Put(bot.player, row.x + 40, bot:Sys("Land"):Height(row.x + 40, row.z + 40), row.z + 40)
				bot:Wait(1)
				local began = bot:Now()
				bot.hands.solve(row, 150)
				bot.note = string.format("%s in %.0f s", row.kind, bot:Now() - began)
			end,
		})
	end
	return steps
end
