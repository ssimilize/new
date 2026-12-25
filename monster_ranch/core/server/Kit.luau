--[[
	Kit: bakes the recipes of all systems, and keeps what is in use. A client gets only what it asks for
	(system things): a copy in its own PlayerGui, which no other client receives. What somebody waits for is baked first.
	Unasked it bakes AHEAD megabytes, Toon Meadows and the ranch and then upward; everything else when the first of them asks.
	Above KEEP it lets go what no client has any more, the longest unused first (all there is would be 150 MB in December 2026,
	and the engine ends at 200). Of the dreams (content/Dreams) only today's: another one, met in the
	Deep Sky or after midnight, a client bakes for itself. What players put up one by one (ASKED: decor, toys) is baked when
	the first of them asks for it: there is far more of it than ever stands on one server.

		Kit.Start(ahead?) -> { Line, Memory, Folder, Lands() } or nil   nil where there is no engine (specs in Lune); ahead: megabytes baked
		                                                    unasked (AHEAD). The old game takes them all: one flies through every
		                                                    land there faster than anything is baked, so it also keeps them all
		Kit.Give(player, names, near) -> { name }, done     puts them there; the answer: those that will never come,
		                                                    and whether everything is baked. near: they stand before her
		                                                    eyes already, so they pass all that is only wished ahead
		Kit.Take(player, names)                             away with those again
		Kit.Gone(player)                                    she has left (it hears that by itself)

	Folder: one MeshPart or Model per recipe, named like it, not in the world and not in the DataModel: nothing of it is
	sent. Its attribute Done says that everything is baked that does not wait for a question. The box in PlayerGui is a ScreenGui, because that is what
	Roblox leaves alone when a character comes back.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Dreams = require(ReplicatedStorage.Content.Dreams)

local Kit = {}

local SLICE, SOON = 0.004, 0.01 -- seconds of work a frame; and while somebody looks at a thing that is not there
local AT_ONCE = 5
local MEGABYTES = 150 -- the engine ends at 200 for a server
local AHEAD, KEEP = 64, 120 -- of those: baked unasked; and above that whatever nobody has goes again
local ASKED: { [string]: boolean } = { Decor = true, Toys = true } -- systems whose things wait for a first question
local HOPELESS = 4 -- so many failures in a row, and nothing at all worked: baking is not allowed here

local ready: { [string]: any } = {} -- [name] = template
local coming: { [string]: any } = {} -- [name] = its recipe, not baked yet
local wishes: { [string]: { any } } = {} -- [name] = players who wait for it
local oven: any = nil -- the line that bakes; it stands still when there is nothing to do
local left = 0 -- how many of `coming` bake without being asked
local has: { [string]: { [any]: boolean } } = {} -- [name] = players who have it
local idle: { any } = {} -- templates nobody has (any more), the longest unused first
local first: { any } = {} -- recipes that somebody waits for, in the order they were asked for
local seen: { any } = {} -- and those of them that stand in somebody's picture

local function box(player: any): any
	local gui = player:FindFirstChildOfClass("PlayerGui")
	if not gui then
		return nil
	end
	local mine = gui:FindFirstChild("Kit")
	if not mine then
		mine = Instance.new("ScreenGui")
		mine.Name = "Kit"
		mine.ResetOnSpawn = false
		mine.Enabled = false
		mine.Parent = gui
	end
	return mine
end

local function send(player: any, template: any)
	local mine = player.Parent and box(player)
	if mine then
		local at = table.find(idle, template)
		if at then
			table.remove(idle, at)
		end
		local list = has[template.Name] or {}
		has[template.Name] = list
		list[player] = true
		if not mine:FindFirstChild(template.Name) then
			template:Clone().Parent = mine
		end
	end
end

local function back(player: any, name: string)
	local list, template = has[name], ready[name]
	if list and list[player] then
		list[player] = nil
		if not next(list) then
			has[name] = nil
			if template then
				table.insert(idle, template)
			end
		end
	end
end

function Kit.Give(player: any, names: { string }, near: boolean?): ({ string }, boolean)
	local never = {}
	for _, name in names do
		local template, entry = ready[name], coming[name]
		if template then
			send(player, template)
		elseif entry then
			local list = wishes[name]
			if not list then
				list = {}
				wishes[name] = list
				table.insert(if near then seen else first, entry)
				entry.near = near and not entry.started
				if oven then
					oven:Go()
				end
			elseif near and not entry.near and not entry.started then -- it waited among the others: now somebody looks at it
				entry.near = true
				table.insert(seen, entry)
			end
			if not table.find(list, player) then
				table.insert(list, player)
			end
		else
			table.insert(never, name)
		end
	end
	return never, left == 0
end

function Kit.Take(player: any, names: { string })
	local mine = next(ready) ~= nil and box(player)
	for _, name in names do
		local list = wishes[name]
		local at = list and table.find(list, player)
		if at then
			table.remove(list, at)
		end
		local thing = mine and mine:FindFirstChild(name)
		if thing then
			thing:Destroy()
		end
		back(player, name)
	end
end

-- She has left, and her box with her.
function Kit.Gone(player: any)
	local names = {}
	for name, list in has do
		if list[player] then
			table.insert(names, name)
		end
	end
	for _, name in names do
		back(player, name)
	end
	for _, list in wishes do
		local at = table.find(list, player)
		if at then
			table.remove(list, at)
		end
	end
end

function Kit.Start(ahead: number?): any
	if not pcall(function()
		return game:GetService("AssetService")
	end) then
		return nil
	end
	local Craft = ReplicatedStorage.Packages.Craft
	local Bake = require(Craft.Bake)
	local Recipes = require(Craft.Recipes)

	local list, problems = Recipes.collect(ReplicatedStorage.Systems)
	for _, problem in problems do
		warn("[Kit] " .. problem)
	end
	local today = Dreams.of(os.time() // 86400)
	for index = #list, 1, -1 do
		for _, dream in Dreams.All do
			if dream.id == list[index].world and dream ~= today then
				table.remove(list, index)
				break
			end
		end
	end
	for index = #list, 1, -1 do
		local entry = list[index]
		coming[entry.name] = entry
		if ASKED[entry.system] then
			table.remove(list, index)
		end
	end
	left = #list
	local folder = Instance.new("Folder")
	folder.Name = "Kit"

	local memory = Bake.memory(MEGABYTES)
	local at, open, made, failed = 0, 0, 0, 0
	local looked = 0 -- of the open ones, how many somebody looks at
	local hopeless, unasked, keep = false, ahead or AHEAD, if ahead then math.huge else KEEP
	local entries: { [any]: any } = {} -- [template] = its recipe
	-- Which lands hold the memory, the heaviest first: "toon 41, plush 30".
	local function lands(): string
		local sums, order = {}, {}
		for template, entry in entries do
			if not sums[entry.world] then
				sums[entry.world] = 0
				table.insert(order, entry.world)
			end
			sums[entry.world] += Bake.megabytes(template:GetAttribute("Triangles"))
		end
		table.sort(order, function(a, b)
			return sums[a] > sums[b]
		end)
		for i, world in order do
			order[i] = string.format("%s %.0f", world, sums[world])
		end
		return table.concat(order, ", ", 1, math.min(#order, 6))
	end
	local told = false
	-- Room for the next one: what nobody has goes, until as much is there as may stay.
	local function tidy()
		while #idle > 0 and memory.Megabytes() > keep do
			local template = table.remove(idle, 1)
			local entry = entries[template]
			entries[template], ready[entry.name] = nil, nil
			entry.started, entry.near = nil, nil
			coming[entry.name] = entry
			memory.Add(-template:GetAttribute("Triangles"))
			template:Destroy()
		end
		if not told and memory.Megabytes() > MEGABYTES then
			told = true
			warn(
				string.format(
					"[Kit] %.0f MB and all of it in somebody's hands: %s",
					memory.Megabytes(),
					lands()
				)
			)
		end
	end
	local function finish()
		if open == 0 and left == 0 then
			folder:SetAttribute("Done", true)
		end
	end
	local line = Bake.new({
		slice = function()
			return if #seen > 0 or looked > 0 then SOON else SLICE
		end,
		atOnce = AT_ONCE,
		next = function()
			local entry
			repeat
				entry = table.remove(seen, 1) or table.remove(first, 1)
				if not entry and at < #list then
					if memory.Megabytes() > unasked then
						at, left = #list, 0 -- enough for a beginning; the rest waits for a question like decor
						finish()
						break
					end
					at += 1
					entry = list[at]
				end
			until not entry or (coming[entry.name] and not entry.started)
			if entry then
				entry.started = true
				open += 1
				looked += if entry.near then 1 else 0
			end
			return entry
		end,
		done = function(entry, template, problem)
			open -= 1
			looked -= if entry.near then 1 else 0
			left = math.max(0, left - if ASKED[entry.system] then 0 else 1)
			coming[entry.name] = nil
			local waiting = wishes[entry.name]
			wishes[entry.name] = nil
			if template then
				made += 1
				memory.Add(template:GetAttribute("Triangles"))
				template.Parent = folder
				ready[entry.name] = template
				entries[template] = entry
				table.insert(idle, template)
				for _, player in waiting or {} do
					send(player, template)
				end
				tidy()
			else
				failed += 1
				warn(string.format("[Kit] %s was not baked: %s", entry.name, tostring(problem)))
				if made == 0 and failed >= HOPELESS and not hopeless then
					hopeless = true
					left = 0
					table.clear(coming)
					table.clear(wishes)
				end
			end
			finish()
		end,
	})
	finish()
	oven = line
	line:Go()
	game:GetService("Players").PlayerRemoving:Connect(Kit.Gone)
	return { Line = line, Memory = memory.Budget, Folder = folder, Lands = lands }
end

return Kit
