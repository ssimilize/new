-- The page of this system in `yard preview`: the funnel, what each event says, and the purse under load. From content/Pulse.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local luau = require("@lune/luau")

local HERE = "systems/pulse/"
local Config = (luau.load(fs.readFile("content/Pulse.luau")) :: any)()

local funnel = {}
for i, step in Config.Funnel do
	local when = {}
	for _, value in step.when or {} do
		table.insert(when, value)
	end
	table.insert(funnel, { i, step.id, step.topic, table.concat(when, " ") })
end

local rows = {}
for _, row in Config.Rows do
	table.insert(rows, {
		row.topic,
		row.doing or "",
		row.event or (row.money and "Economy " .. row.money) or "",
		table.concat(row.fields or {}, ", "),
	})
end

-- The purse against Roblox's own limit, per server minute.
local purse = {}
for _, players in { 1, 5, 10, 20, 50 } do
	local mine = Config.Purse.base + Config.Purse.perPlayer * players
	table.insert(purse, { players, mine, mine - Config.Purse.reserve, 120 + 20 * players })
end

local function write(name: string, columns: { string }, list: { any })
	fs.writeFile(HERE .. "preview/" .. name, serde.encode("json", { columns = columns, rows = list }, true))
end
write("funnel.json", { "step", "name", "topic", "when" }, funnel)
write("rows.json", { "topic", "doing", "event", "fields" }, rows)
write(
	"purse.json",
	{ "players", "Pulse, calls a minute", "of those for rank 3 and lower", "Roblox limit" },
	purse
)

fs.writeFile(
	HERE .. "preview/preview.json",
	serde.encode("json", {
		title = "Pulse",
		summary = "Where players stop: what the server tells Roblox's analytics, and how much of it.",
		items = {
			{
				file = "funnel.json",
				kind = "table",
				caption = "The first evening as a funnel, once per player",
			},
			{
				file = "purse.json",
				kind = "table",
				caption = "Calls in any 60 seconds: ours and Roblox's limit",
			},
			{ file = "rows.json", kind = "table", caption = "Each topic heard, and what it becomes" },
		},
	}, true)
)
print(`pulse: {#funnel} funnel steps, {#rows} rows, preview.json written`)
