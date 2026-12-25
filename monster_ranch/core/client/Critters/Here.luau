--[[
	Here: is all that a line needs on this machine? A built place sends the bodies and moves of the first lands at joining and those
	of the other lines when somebody of that line is first seen (packages/Shelf). Until then she has the bones of STAND and shows the
	curled up blob every body begins with (Wear.egg), so nobody who asks her for a place on her body has to know of it.

		Here.of(line) -> boolean      false: it has been sent for; ask again
		Here.want(line)               somebody sees her, or she is somebody's own: she is sent for even in the first seconds
		Here.begin()                  the world of monsters is there: for QUIET seconds only who is wanted is sent for

	The first seconds belong to what stands before her: activities all over the land put their monsters in place at once, of any line,
	and each would fetch 60 to 400 KB for a blob on the horizon. The server begins to send the rest by itself after as long (Shelves).

	Where nothing lies on a shelf (specs, scenes, rojo serve) this is always true.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shelf = require(ReplicatedStorage.Packages.Shelf)

local Here = {}

Here.STAND = "staticat" -- her files are always sent (core/server/ShelfList)

local QUIET = 5

local known: { [string]: boolean } = {}
local wanted: { [string]: boolean } = {}
local began = -math.huge

function Here.begin()
	began = os.clock()
end

function Here.want(line: string)
	wanted[line] = true
end

function Here.of(line: string): boolean
	if known[line] then
		return true
	end
	local content = ReplicatedStorage:FindFirstChild("Content")
	local pets = content and content:FindFirstChild("pets")
	local hero = script.Parent.Parent:FindFirstChild("Hero")
	local fur = hero and hero:FindFirstChild("Fur")
	local all = true
	local send = wanted[line] or os.clock() - began >= QUIET
	for _, folder: any in
		{
			pets and pets:FindFirstChild(line) or false,
			script.Parent.Kit.lines:FindFirstChild(line) or false,
		}
	do
		if folder then
			if send then
				Shelf.soon(folder)
			end
			for _, name in Shelf.names(folder) do
				all = all and folder:FindFirstChild(name) ~= nil
			end
		end
	end
	if fur then -- where a rider sits on her
		if send then
			Shelf.soon(fur, { line })
		end
		all = all and (fur:FindFirstChild(line) ~= nil or not Shelf.has(fur, line))
	end
	if all then
		known[line] = true
	end
	return all
end

return Here
