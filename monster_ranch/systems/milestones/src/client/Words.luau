--[[
	Words: a medal in the player's language, and its step as short as it fits on a coin.

		Words.long(UI, ladder, step) -> { "A pet of %s", "1 t" }, for UI.Text        Words.short(UI, ladder, step) -> "1 t"
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Text = require(ReplicatedStorage.Packages.Text)

local Words = {}

local function place(UI: any, index: number): string
	local world = Worlds.List[index]
	return if world then UI.Say(world.name) else UI.Say("Deep Sky %d", index - #Worlds.List)
end

function Words.short(_UI: any, ladder: any, step: number): string
	local value = ladder.steps[step]
	if ladder.format == "weight" then
		return Text.weight(value)
	elseif ladder.format == "place" then
		return Text.height(Laws.floor(value))
	end
	return Text.stars(value)
end

function Words.long(UI: any, ladder: any, step: number): { string }
	local what = if ladder.format == "place"
		then place(UI, ladder.steps[step])
		else Words.short(UI, ladder, step)
	return { ladder.text, what }
end

return Words
