--[[
	Sleep, server: who of the shelf is still asleep for this player (content/Firsts, system caps). Nothing is locked, it sleeps: whoever
	cannot wait stands beside it as a house and stamps, or joins somebody who plays there already. What she does for others in a place
	that sleeps for her counts all the same: Done wakes it.

		Sleep.still(player, kind) -> boolean
		Sleep.ask(player, place) -> nil | answer      nil: it is awake now, go on; else what Begin answers: it only snores
		Sleep.two(state, place)                       a game for two (Config two) wakes by itself when two stand at it
		Sleep.quiet(state, place) -> boolean          everybody who stands near still lets it sleep: it does not move
]]
local Config = require(game:GetService("ReplicatedStorage").Systems.Tasks.Config)

local Sleep = {}

local ctx, shelf

function Sleep.Init(context: any, theShelf: any)
	ctx, shelf = context, theShelf
end

function Sleep.still(player: any, kind: string): boolean
	local Caps = ctx:GetSystem("Caps")
	return Caps ~= nil and not Caps:Awake(player, kind)
end

function Sleep.ask(player: any, place: any): any
	if not Sleep.still(player, place.kind) then
		return nil
	end
	local joins = next(shelf.In(place.id)) ~= nil
	if joins or shelf.Size(player) >= Config.STAMP then
		ctx:GetSystem("Caps"):Wake(player, place.kind)
		-- Whoever has stamped sees it wake first; the next touch begins.
		return if joins then nil else { fit = "woke" }
	end
	shelf.Oops(player, place.id, "asleep")
	return { fit = "asleep" }
end

-- around(x, z, reach) -> { player }, as they stand in this step.
function Sleep.two(state: any, place: any, around: (number, number, number) -> { any })
	if not Config.KINDS[place.kind].two or not ctx:GetSystem("Caps") then
		return
	end
	local here = around(state.x, state.z, Config.TWO)
	for _, player in if #here > 1 then here else {} do
		if Sleep.still(player, place.kind) then
			ctx:GetSystem("Caps"):Wake(player, place.kind)
		end
	end
end

function Sleep.quiet(place: any, near: { any }): boolean
	if not ctx:GetSystem("Caps") then
		return false
	end
	for _, player in near do
		if not Sleep.still(player, place.kind) then
			return false
		end
	end
	return true
end

return Sleep
