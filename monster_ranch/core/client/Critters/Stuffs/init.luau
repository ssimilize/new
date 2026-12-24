--[[
	Stuffs: what a monster is made of (content/Stuffs). A finished body goes in, the same body made of ink, jelly, clay, plush, foil,
	paint, film, fluff or moon comes out: no new model, no upload, all of it is made on this client.

		Stuffs.dress(line, stuff?) -> dress?         what Meshes and Critter hand about: { key, stuff }; nil = as she was built,
		                                             also when the workshop made this line of that very stuff: nothing is as good as that.
		                                             One table for each stuff, so two can be compared with ==
		Stuffs.make(line, stage, dress, far, rest, slices?) -> template      what Shapes.make gives; yields
		Stuffs.Manner                                how each stuff moves
		Stuffs.Bath                                  the second in which she changes from one to another

	Order: her own picture, the stuff, then the coat's colours over the finished picture (Skins: one body for all coats, and a coat
	changes at once). The coat's light and sparks and Big's gold come on top (Looks, system big).
	Recipes: how each stuff looks; Form: what a recipe needs to know about a body.
]]

local Content = game:GetService("ReplicatedStorage").Content
local Rows = require(Content.Stuffs)

local Lines = require(script.Parent.Kit.Lines)
local Recipes = require(script.Recipes)
local Shapes = require(script.Parent.Shapes)

local Stuffs = {
	Draft = false, -- headless specs: the plain light body with the stuff's name on it, not a picture painted dot by dot in one frame
	Always = false, -- labs/stuffsheet: also the lines that were born in it, to compare the two
}

Stuffs.Bath = require(script.Bath)
Stuffs.Manner = require(script.Manner)

export type Dress = { key: string, stuff: string }

local known: { [string]: Dress } = {}

-- What the workshop's looks are made of.
local MADE = {
	toon = "ink",
	jelly = "jelly",
	clay = "clay",
	plush = "plush",
	foil = "foil",
	painted = "paint",
	film = "film",
	fluff = "fluff",
}

function Stuffs.dress(line: string, stuff: string?): Dress?
	local kind = stuff and Lines.get(line)
	if not stuff or kind and MADE[kind.look] == stuff and not Stuffs.Always then
		return nil
	end
	local dress = known[stuff]
	if not dress then
		assert(Rows.ById[stuff], "Critters: there is no stuff called " .. tostring(stuff))
		dress = { key = stuff, stuff = stuff }
		known[stuff] = dress
	end
	return dress
end

function Stuffs.make(
	line: string,
	stage: string,
	dress: Dress,
	far: boolean,
	rest: () -> (),
	slices: number?
): any
	if Stuffs.Draft then
		local template = Shapes.make(line, stage, true, rest, slices)
		template.stuff = dress.stuff
		return template
	end
	return Recipes.make(line, stage, dress.stuff, far, rest, slices)
end

return Stuffs
