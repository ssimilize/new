-- Look: what a pet has on, and which picture stands for a trick or a star rank. Pure.
local replicated = game:GetService("ReplicatedStorage")
local Lines = require(replicated.Content.Lines)
local Laws = require(replicated.Content.Laws)
local Rules = require(replicated.Systems.Pets.Rules)

local Look = {}

Look.TRICK = {
	bolt = "bolt",
	updraft = "feather",
	copy = "copy",
	comet = "flame",
	bubble = "bubble",
	float = "ring",
	blackhole = "magnet",
	slam = "hammer",
	lasso = "lasso",
	cloud = "cloud",
	bloom = "leaf",
	echo = "twin",
}

local HATS = { "party", "cap", "flower", "sailor", "propeller", "nightcap", "goggles" }

-- Every line has a hat of her own.
function Look.hat(line: string): string
	return HATS[((table.find(Lines.List, Lines.ById[line]) or 1) * 3 + 1) % #HATS + 1]
end

-- gift 1 is the scarf, 2 the hat with it, 3 and 4 are poses. Whoever flies along wears her feather scarf anyway.
function Look.outfit(line: string, gift: number, flies: boolean?): any
	return {
		scarf = (gift >= 1 or flies) and Lines.ById[line].glow or nil,
		hat = if gift >= 2 then Look.hat(line) else nil,
	}
end

-- What she does when the player looks at her.
function Look.pose(gift: number): string
	return if gift >= 4 then "trick" elseif gift >= 3 then "dance" else "proud"
end

-- The name on her tag: her own, else the one of her form.
function Look.name(line: string, pet: any): string
	if pet and pet.name then
		return pet.name
	end
	return Lines.ById[line].names[math.min(3, Laws.form(Rules.kg(pet)))]
end

return Look
