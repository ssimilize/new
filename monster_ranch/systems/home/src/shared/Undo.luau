--!strict
--[[
	Undo: what a guest with a hammer has changed at somebody's home in the last ten minutes, so that taking the invitation back sets it back
	(design/wild/home/TOGETHER.md 7). Pure: it only remembers and says in which order; server/init does it. Lives as long as the server.

		local book = Undo.new()
		book:Note(owner, guest, entry, now)        entry = { how = "move" | "put" | "away" | "size", slot, ... }; the oldest go first
		book:Take(owner, guest, now) -> { entry }  those of the last ten minutes, the newest first; forgets them
		book:Forget(owner)
]]

export type Entry = { how: string, slot: string, at: number?, [string]: any }

local Undo = { SECONDS = 600, MOST = 200 }
local Book = {}
Book.__index = Book

function Undo.new()
	return setmetatable({ all = {} :: { [number]: { [number]: { Entry } } } }, Book)
end

function Book:Note(owner: number, guest: number, entry: Entry, now: number)
	local mine = self.all[owner] or {}
	self.all[owner] = mine
	local list = mine[guest] or {}
	mine[guest] = list
	entry.at = now
	table.insert(list, entry)
	while #list > Undo.MOST or #list > 0 and now - list[1].at > Undo.SECONDS do
		table.remove(list, 1)
	end
end

function Book:Take(owner: number, guest: number, now: number): { Entry }
	local mine = self.all[owner]
	local list, out = mine and mine[guest] or {}, {}
	for index = #list, 1, -1 do
		if now - list[index].at <= Undo.SECONDS then
			table.insert(out, list[index])
		end
	end
	if mine then
		mine[guest] = nil
	end
	return out
end

function Book:Forget(owner: number)
	self.all[owner] = nil
end

return Undo
