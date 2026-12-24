--[[
	Swings: a rope to swing on hangs where a story has ended (client/Swing). To move is the client's; the server only knows that nobody can
	be so fast without a rope: whoever has told that story, and stands below it, may be for half a minute.

		Swings.lend(shelf, player, land) -> boolean
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Swing = require(ReplicatedStorage.Systems.Story.Swing) :: any

local FAST, SECONDS = 150, 30

local Swings = {}

function Swings.lend(shelf: any, player: any, land: string): boolean
	local row, at = Config.SWINGS[land], shelf.Mount:Where(player)
	if not row or not at or shelf.Story:Land(player, land).step < row.step then
		return false
	end
	local key = shelf.Mount:Lead(player)
	-- She may be on it already, so not only right below it: as far as it swings.
	local wide = { x = row.x, z = row.z, r = row.r + row.long }
	if not key or shelf.Big:Size(key) > 1 or not Swing.near(wide, at.x, at.z) then
		return false
	end
	if shelf.Mount.Lend then
		shelf.Mount:Lend(player, { studs = FAST }, SECONDS)
	end
	return true
end

return Swings
