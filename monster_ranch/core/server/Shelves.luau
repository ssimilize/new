--[[
	Shelves: the server's half of packages/Shelf. Start takes every module of the list out of what a player gets at joining, before
	anything else of the server runs and before anybody is there; Give puts one into the PlayerGui of a player who asks, with
	everything it requires that she does not have yet, those first. Nobody else receives it.

		Shelves.Start() -> Shelves | nil        nil: this place was not built with a list (ShelfIndex, scripts/shelves): all stays where it is
		Shelves.new(index, roots) -> self       index = { [key] = { needs = { key }, read, soon } }, roots = { ["" | "~"] = where such keys begin }
		self:Take(key) -> instance | nil        for the server's own use; what the list marks with `read` has been required already
		self:Ask(player, keys)                  what a client says; anything at all may come here
		self:Came(player)                       from now on she also gets what is marked `soon`, without asking: after QUIET seconds
		                                        one every GAP, and only while she waits for nothing else
		self:Step()                             hands out what is waiting, STEP for each player
		self:Gone(player)

	A cheat: asking for everything. Each player gets each module once, so that is the size of the shelves, once, STEP modules a
	frame; a key that is not in the list is nothing, and of more than CALLS questions a second the rest is not read.
]]

type Any = any

local Shelves = {}
Shelves.__index = Shelves

local STEP = 12 -- modules for one player in a frame
local CALLS = 30 -- questions a second
local QUIET, GAP = 5, 0.05
local AT_ONCE = 100 -- names of one question

local function find(root: Any, key: string): Any
	local at = root
	for _, word in string.split(key, ".") do
		at = at and at:FindFirstChild(word)
	end
	return at
end

function Shelves.new(index: Any, roots: { [string]: Any }): Any
	local self =
		setmetatable({ index = index, on = {}, players = {}, folder = nil, missing = {} }, Shelves) :: Any
	local marks: { [Any]: { string } } = {}
	-- What the server uses itself is read first; everything else goes at once, so that nobody who is early gets it.
	local read = {}
	local function off(key: string, thing: Any)
		local parent = thing.Parent
		marks[parent] = marks[parent] or {}
		table.insert(marks[parent], thing.Name)
		thing.Parent = nil
		self.on[key] = thing
	end
	local keys = {}
	for key in index do
		table.insert(keys, key)
	end
	table.sort(keys)
	for _, key in keys do
		local own = string.sub(key, 1, 1) == "~"
		local thing = find(roots[if own then "~" else ""], if own then string.sub(key, 2) else key)
		if not thing then
			table.insert(self.missing, key)
		elseif index[key].read then
			table.insert(read, { key, thing })
		else
			off(key, thing)
		end
	end
	for _, one in read do
		local thing: Any = one[2]
		if thing:IsA("ModuleScript") then
			local ok, problem = pcall(require, thing)
			if not ok then
				warn(string.format("[Shelves] %s does not load: %s", one[1], tostring(problem)))
			end
		end
	end
	for _, one in read do
		off(one[1], one[2])
	end
	self.soon = {}
	for _, key in keys do
		if self.on[key] and index[key].soon then
			table.insert(self.soon, key)
		end
	end
	for parent, names in marks do
		parent:SetAttribute("Shelved", table.concat(names, " "))
	end
	return self
end

function Shelves:Take(key: string): Any
	return self.on[key]
end

function Shelves:_of(player: Any): Any
	local one = self.players[player]
	if not one then
		one = { had = {}, line = {}, calls = 0, since = 0, next = 1, at = math.huge }
		self.players[player] = one
	end
	return one
end

-- Puts one in her line, behind everything it needs.
function Shelves:_add(one: Any, key: string)
	if self.on[key] and not one.had[key] then
		one.had[key] = true -- before its needs: two that need each other end here
		for _, need in self.index[key].needs do
			self:_add(one, need)
		end
		table.insert(one.line, key)
	end
end

function Shelves:Came(player: Any)
	self:_of(player).at = os.clock() + QUIET
end

function Shelves:Ask(player: Any, keys: any)
	local one = self:_of(player)
	local now = os.clock()
	if now - one.since >= 1 then
		one.calls, one.since = 0, now
	end
	one.calls += 1
	if one.calls > CALLS or type(keys) ~= "table" then
		return
	end
	for i = 1, AT_ONCE do
		local key = rawget(keys, i)
		if type(key) ~= "string" then
			break
		end
		self:_add(one, key)
	end
end

local function boxOf(player: Any): Any
	local gui = player:FindFirstChildOfClass("PlayerGui")
	local box = gui and gui:FindFirstChild("Shelf")
	if gui and not box then
		box = Instance.new("ScreenGui") -- the one thing Roblox leaves alone when a character comes back
		box.Name = "Shelf"
		box.ResetOnSpawn = false
		box.Enabled = false
		box.Parent = gui
	end
	return box
end

function Shelves:Step()
	for player, one in self.players do
		if not player.Parent then -- a last question from somebody who has left
			self.players[player] = nil
			continue
		end
		if #one.line == 0 and self.soon[one.next] and os.clock() >= one.at then
			one.at = os.clock() + GAP
			while self.soon[one.next] and #one.line == 0 do -- not those she has asked for herself
				self:_add(one, self.soon[one.next])
				one.next += 1
			end
		end
		local box = if #one.line > 0 then boxOf(player) else nil
		if box then
			local count = math.min(STEP, #one.line)
			for i = 1, count do
				local key = one.line[i]
				local thing = self.on[key]:Clone()
				thing.Name = key
				thing:SetAttribute("Count", #thing:GetDescendants())
				thing:SetAttribute("Needs", table.concat(self.index[key].needs, " "))
				thing.Parent = box
			end
			one.line = table.move(one.line, count + 1, #one.line, 1, {})
		end
	end
end

function Shelves:Gone(player: Any)
	self.players[player] = nil
end

function Shelves.Start(): Any
	local list = script.Parent:FindFirstChild("ShelfIndex")
	if not list then
		return nil
	end
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Players = game:GetService("Players")
	local self = Shelves.new((require :: any)(list), {
		[""] = ReplicatedStorage,
		["~"] = game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts"),
	})
	if #self.missing > 0 then
		warn("[Shelves] not in this place: " .. table.concat(self.missing, ", "))
	end
	require(ReplicatedStorage.Packages.Shelf).Take = function(key: string): Any
		return self:Take(key)
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = "ShelfAsk"
	remote.OnServerEvent:Connect(function(player: Player, keys: any)
		self:Ask(player, keys)
	end)
	remote.Parent = ReplicatedStorage
	Players.PlayerAdded:Connect(function(player)
		self:Came(player)
	end)
	for _, player in Players:GetPlayers() do
		self:Came(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		self:Gone(player)
	end)
	game:GetService("RunService").Heartbeat:Connect(function()
		self:Step()
	end)
	return self
end

return Shelves
