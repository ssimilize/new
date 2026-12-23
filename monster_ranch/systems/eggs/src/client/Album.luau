--[[
	Album: what the book has to stick in. A newborn's sticker flies into the button; the next time the book is open on her
	page it is slapped onto it. Nothing of this is saved: after a join everything found sticks already.

		Album.add(shell)          a sticker has landed in the button
		Album.waiting(place?)     how many wait, for one world or for all        Live
		Album.has(line)           waits she?                                     Live
		Album.stick(line)         she is on her page now
		Album.Page                Live: the page the book shows, 1 to 9, and 10 for the odds
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lines = require(ReplicatedStorage.Content.Lines)
local Live = require(ReplicatedStorage.Packages.Live)
local Worlds = require(ReplicatedStorage.Content.Worlds)

type Any = any

local Album = { Page = Live.Value(0), ODDS = #Worlds.List + 1 }

local fresh: Any = Live.Value({} :: { [string]: boolean })
Album.Hops = Live.Value(0) -- goes up with every sticker that lands, also a twin's

local function peek(value: Any): Any
	return Live.Untrack(function()
		return value()
	end)
end

local function placeOf(line: string): number
	return table.find(Worlds.List, Worlds.ById[Lines.ById[line].world]) or 1
end

function Album.add(shell: Any)
	Album.Hops(peek(Album.Hops) + 1)
	if not shell.new then
		return
	end
	local now = table.clone(peek(fresh))
	now[shell.line] = true
	fresh(now)
	Album.Page(placeOf(shell.line))
end

function Album.waiting(place: number?): number
	local count = 0
	for line in fresh() do
		count += if not place or placeOf(line) == place then 1 else 0
	end
	return count
end

function Album.has(line: string): boolean
	return fresh()[line] == true
end

function Album.stick(line: string)
	local now = table.clone(peek(fresh))
	now[line] = nil
	fresh(now)
end

return Album
