--[[
	Shelf: modules that a player does not get at joining. A built place has a list of them (scripts/shelves, from
	core/server/ShelfList); the server takes them out of the tree at its first line (core/server/Shelves) and gives one to a
	player who asks, for her alone. It comes back to exactly its old place, after everything it requires itself, so whatever it
	requires is found as ever. Where nothing was taken away (specs, scenes, rojo serve) all is there and none of these waits.

		Shelf.need(folder, name) -> instance | nil      waits until it is here. nil: there is none, it did not come in SECONDS (said
		                                                once), or this caller may not wait; then it is on its way all the same
		Shelf.load(folder, name) -> value | nil         the same, required; a name nobody has is said once, loudly
		Shelf.has(folder, name) -> boolean              is there one, here or on a shelf?
		Shelf.names(folder) -> { name }                 all of them, here or on a shelf, in the order of the alphabet
		Shelf.settle()                                  puts in its place what has come by itself (ShelfList, soon); now and then
		Shelf.soon(folder, names?)                      asks for them (or all) and waits for nothing
]]

type Any = any

local Shelf = {}

Shelf.MARK = "Shelved" -- attribute of a folder: the names that were taken out of it, with a blank between them
Shelf.SECONDS = 12 -- longer than this nobody waits
Shelf.AGAIN = 4 -- seconds after which it is asked for once more
Shelf.REST = 30 -- seconds in which nobody waits again for what did not come
Shelf.AT_ONCE = 100 -- names in one question, and what the server reads of one

Shelf.Ask = nil :: (({ string }) -> ())? -- how the question goes to the server; nil: the RemoteEvent. Specs have a way of their own
Shelf.Take = nil :: ((string) -> Instance?)? -- on the server: what lies on the shelf

local asked: { [string]: number } = {} -- [key] = when
local missed: { [string]: number } = {}
local box: Any = nil -- where the answers arrive

local ROOTS = { ReplicatedStorage = "", PlayerScripts = "~", StarterPlayerScripts = "~" }

-- What it is called on the way: "Systems.HeroWear.Wear.hat.crown", "~Core.Stage.Sky.Painters.deep" for what lies in the scripts of a player.
function Shelf.key(folder: Any, name: string): string
	local key, at = name, folder
	while at and not ROOTS[at.Name] do
		key, at = at.Name .. "." .. key, at.Parent
	end
	return (if at then ROOTS[at.Name] else "") .. key
end

local function marks(folder: Any): string
	-- The light tree of the server's specs has no attributes, and nothing is ever taken out of it.
	local text = if typeof(folder) == "Instance" then folder:GetAttribute(Shelf.MARK) else nil
	return if type(text) == "string" then text else ""
end

local function marked(folder: Any, name: string): boolean
	return string.find(" " .. marks(folder) .. " ", " " .. name .. " ", 1, true) ~= nil
end

function Shelf.has(folder: Any, name: string): boolean
	return folder ~= nil and (folder:FindFirstChild(name) ~= nil or marked(folder, name))
end

function Shelf.names(folder: Any): { string }
	local list, seen = {}, {}
	for _, child in folder:GetChildren() do
		if not seen[child.Name] then
			seen[child.Name] = true
			table.insert(list, child.Name)
		end
	end
	for name in string.gmatch(marks(folder), "%S+") do
		if not seen[name] then
			table.insert(list, name)
		end
	end
	table.sort(list)
	return list
end

-- The place a key speaks of: the folder on this machine, and the name in it.
local function placeOf(key: string): (Any, string)
	local own = string.sub(key, 1, 1) == "~"
	local words = string.split(if own then string.sub(key, 2) else key, ".")
	local at: Any = if own
		then (game:GetService("Players") :: any).LocalPlayer:FindFirstChildOfClass("PlayerScripts")
		else game:GetService("ReplicatedStorage")
	for i = 1, #words - 1 do
		at = at and at:FindFirstChild(words[i])
	end
	return at, words[#words]
end

-- Puts everything in its place that is here with all that belongs to it: an instance may come before what is in it, and a
-- module before the one it requires.
function Shelf.settle()
	local player = (game:GetService("Players") :: any).LocalPlayer
	local gui = player and player:FindFirstChildOfClass("PlayerGui")
	box = if box and box.Parent then box else gui and gui:FindFirstChild("Shelf")
	if not box then
		return
	end
	local again = true
	while again do
		again = false
		for _, thing in box:GetChildren() do
			local ready = #thing:GetDescendants() >= (thing:GetAttribute("Count") or math.huge)
			for key in string.gmatch(if ready then thing:GetAttribute("Needs") or "" else "", "%S+") do
				local folder, name = placeOf(key)
				ready = ready and folder ~= nil and folder:FindFirstChild(name) ~= nil
			end
			if ready then
				local folder, name = placeOf(thing.Name)
				if folder and not folder:FindFirstChild(name) then
					thing.Name = name
					thing.Parent = folder
					again = true
				end
			end
		end
	end
end

-- What is wanted in one frame goes in one question, and no more than 20 of them a second: the server reads 30 (Shelves, CALLS).
local wanted: { string } = {}
local sent, sending = -1, false
local function send()
	sending, sent = false, os.clock()
	local list = wanted
	wanted = {}
	local remote: Any = not Shelf.Ask and game:GetService("ReplicatedStorage"):FindFirstChild("ShelfAsk")
	for from = 1, #list, Shelf.AT_ONCE do
		local some = table.move(list, from, math.min(from + Shelf.AT_ONCE - 1, #list), 1, {})
		if Shelf.Ask then
			Shelf.Ask(some)
		else
			remote:FireServer(some)
		end
	end
end

local function ask(keys: { string })
	if not Shelf.Ask and not game:GetService("ReplicatedStorage"):FindFirstChild("ShelfAsk") then
		return -- the server has not come that far: whoever waits asks again in the next frame
	end
	local now = os.clock()
	for _, key in keys do
		if not asked[key] or now - asked[key] >= Shelf.AGAIN then
			asked[key] = now
			table.insert(wanted, key)
		end
	end
	if #wanted > 0 and not sending then
		sending = true
		if now - sent >= 0.05 then
			task.defer(send)
		else
			task.delay(0.05 - (now - sent), send)
		end
	end
end

function Shelf.soon(folder: Any, names: { string }?)
	if not folder or Shelf.Take then
		return
	end
	local list = {}
	for _, name in names or string.split(marks(folder), " ") do
		if name ~= "" and not folder:FindFirstChild(name) and marked(folder, name) then
			table.insert(list, Shelf.key(folder, name))
		end
	end
	if #list > 0 then
		ask(list)
		Shelf.settle() -- some of them may have come since
	end
end

function Shelf.need(folder: Any, name: string): Any
	if not folder then
		return nil
	end
	local child = folder:FindFirstChild(name)
	if child or not marked(folder, name) then
		return child
	end
	local key = Shelf.key(folder, name)
	if Shelf.Take then
		return Shelf.Take(key)
	end
	Shelf.settle()
	child = folder:FindFirstChild(name)
	if child then
		return child
	end
	ask({ key })
	local began = os.clock()
	if not coroutine.isyieldable() or (missed[key] and began - missed[key] < Shelf.REST) then
		return nil
	end
	while os.clock() - began < Shelf.SECONDS do
		task.wait()
		Shelf.settle()
		child = folder:FindFirstChild(name)
		if child then
			missed[key] = nil
			return child
		end
		ask({ key })
	end
	if not missed[key] then
		warn(string.format("[Shelf] %s did not come in %d seconds", key, Shelf.SECONDS))
	end
	missed[key] = os.clock()
	return nil
end

-- A name that is neither here nor on a shelf was left out of this place (scripts/closed), or it is a mistake: nobody stands before
-- an empty spot without a word about it.
local told: { [string]: boolean } = {}

function Shelf.load(folder: Any, name: string): Any
	local module = Shelf.need(folder, name)
	if not module and folder and not marked(folder, name) then
		local key = Shelf.key(folder, name)
		if not told[key] then
			told[key] = true
			warn(string.format("[Shelf] this place has no %s, and somebody asked for it", key))
		end
	end
	return if module then (require :: any)(module) else nil
end

return Shelf
