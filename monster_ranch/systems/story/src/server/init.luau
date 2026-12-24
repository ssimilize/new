--[[
	Story, server: a STUB. The first minute, nine footprints, the hearts of the lands, Baron Most. Every function is there and answers with nothing; the lane that owns
	Story fills them in. Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau.

	Save      step = id, twelfths = { [land] = 0..120 }, prints = { [land] = true }, seen = { [step] = true }
	Hears     Friends.Joined, Mount.Crossed

	API
	  Story:Step(player) -> string
	  Story:Hearts(player, land) -> number
	      0 to 10
	  Story:AddHeart(player, land, twelfths, why) -> number
	      -> hearts of this land
]]

local Story = {
	Name = "Story",
	Dependencies = { "Big", "Mount", "Land", "Friends", "Bag" },
	Profile = {
		Version = 1,
		Default = function()
			return { step = "mama", twelfths = {}, prints = {}, seen = {} }
		end,
	},
}

function Story:Step(_player: any): string
	return "mama"
end

function Story:Hearts(_player: any, _land: string): number
	return 0
end

function Story:AddHeart(_player: any, _land: string, _twelfths: number, _why: string): number
	return 0
end

function Story.Init(_ctx) end

return Story
