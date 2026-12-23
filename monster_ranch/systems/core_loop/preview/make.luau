--!strict
--[[
	Core Loop preview. From the game root: lune run systems/core_loop/preview/make
	Runs Core headlessly for 30 minutes under two buying strategies and writes, next to this file:
	  preview.json        the index (title, summary, items)
	  income.json         series: coins/s over time, cheapest-first vs best-value (and uncapped)
	  upgrade_costs.json  table: each upgrade's rate and price at a few levels
]]

local DateTime = require("@lune/datetime")
local fs = require("@lune/fs")

local Json = require("@lib/json")
local Core = require("../src/shared/Core")
local Upgrades = require("../../../content/Upgrades")

local OUT = "systems/core_loop/preview"
assert(fs.isDir(OUT), "run from the game root: lune run systems/core_loop/preview/make")

local MINUTES = 30

type Pick = (state: Core.State) -> Core.Upgrade?

local function nextCost(state: Core.State, up: Core.Upgrade): number
	return Core.cost(up, state.levels[up.id] or 0)
end

local function cheapest(state: Core.State): Core.Upgrade?
	local best: Core.Upgrade? = nil
	for _, up in Upgrades.upgrades do
		if best == nil or nextCost(state, up) < nextCost(state, best) then
			best = up
		end
	end
	return best
end

local function bestValue(state: Core.State): Core.Upgrade?
	local best: Core.Upgrade? = nil
	for _, up in Upgrades.upgrades do
		if best == nil or up.rate / nextCost(state, up) > best.rate / nextCost(state, best) then
			best = up
		end
	end
	return best
end

-- simulate(pick): one point per minute of [minute, coins/s] and of [minute, uncapped coins/s].
local function simulate(pick: Pick): ({ { number } }, { { number } }, Core.State)
	local state = Core.newState()
	local points, raw =
		{ { 0, Core.rate(Upgrades, state.levels) } }, { { 0, Core.rawRate(Upgrades, state.levels) } }
	for second = 1, MINUTES * 60 do
		Core.tick(state, Upgrades, 1)
		while true do
			local up = pick(state)
			if up == nil or not Core.buy(state, Upgrades, up.id) then
				break
			end
		end
		if second % 60 == 0 then
			table.insert(points, { second / 60, Core.rate(Upgrades, state.levels) })
			table.insert(raw, { second / 60, Core.rawRate(Upgrades, state.levels) })
		end
	end
	return points, raw, state
end

local cheapPoints, _, cheapState = simulate(cheapest)
local valuePoints, valueRaw, valueState = simulate(bestValue)

local function write(name: string, data: any)
	fs.writeFile(OUT .. "/" .. name, Json.encode(data) .. "\n")
end

write(
	"income.json",
	Json.object({
		x_label = "minutes played",
		y_label = "coins per second",
		series = {
			Json.object({ name = "cheapest first", points = cheapPoints }, { "name", "points" }),
			Json.object({ name = "best value", points = valuePoints }, { "name", "points" }),
			Json.object({ name = "best value, no soft cap", points = valueRaw }, { "name", "points" }),
		},
	}, { "x_label", "y_label", "series" })
)

local rows = {}
for _, up in Upgrades.upgrades do
	table.insert(
		rows,
		{ up.name, up.rate, Core.cost(up, 0), Core.cost(up, 10), Core.cost(up, 25), Core.cost(up, 50) }
	)
end
write(
	"upgrade_costs.json",
	Json.object({
		columns = { "upgrade", "+coins/s per level", "level 1", "level 11", "level 26", "level 51" },
		rows = rows,
	}, { "columns", "rows" })
)

local function item(file: string, kind: string, caption: string)
	return Json.object({ file = file, kind = kind, caption = caption }, { "file", "kind", "caption" })
end

write(
	"preview.json",
	Json.object({
		title = "Core Loop",
		summary = string.format(
			"%d minutes headless: cheapest-first earns %d coins (%.1f/s at the end), best-value earns %d (%.1f/s). Soft cap at %d coins/s.",
			MINUTES,
			math.floor(cheapState.earned),
			Core.rate(Upgrades, cheapState.levels),
			math.floor(valueState.earned),
			Core.rate(Upgrades, valueState.levels),
			Upgrades.softCap.at
		),
		generated_at = DateTime.now():toIsoDate(),
		generator = "preview/make.luau",
		items = {
			item("income.json", "series", "Income over time for two buying strategies"),
			item("upgrade_costs.json", "table", "Upgrade prices from content/Upgrades.luau"),
		},
	}, { "title", "summary", "generated_at", "generator", "items" })
)

print("wrote " .. OUT .. "/preview.json, income.json, upgrade_costs.json")
