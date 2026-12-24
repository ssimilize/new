--!strict
--[[
	Shown: the picture of a wish: a thing, and beside it the one who wishes, so large that one sees at once which is the larger.

		Shown.recipe(row, land?) -> recipe | nil    a thing of the kind it means, for when none stands here; nil = a monster is meant;
		                                         land = where it would like to go
		Shown.kit(id) -> Kit name                what one thing (not a toy of many parts) is drawn with
		Shown.pair(size | nil, g) -> thing, body       how high each is drawn, 0..1; no size: only the thing
]]

local replicated = game:GetService("ReplicatedStorage")
local Decor = require(replicated.Content.Decor)
local Things = require(replicated.Systems.Home.Things)
local Match = require(script.Parent.Match)
local Wishes = require(script.Parent.Wishes)

local Shown = {}

-- Not to scale: a hill beside a kitten would be a dot beside a wall. But larger is larger, and two sizes more than one.
local OTHER = { 1, 0.42, 0.26, 0.18 } -- by sizes apart, from none

local known: { [string]: string } = {}
local SAMPLES = {
	largest = "toon/sunflower",
	tidy = "toon/sunflower",
	wrong = "toon/sunflower",
	lookout = "toon/mill",
	view = "village/umble_up",
	smell = "toon/mill",
}

function Shown.recipe(row: Wishes.Row, land: string?): string?
	if row.pal then
		return nil
	elseif row.live == "land" then
		return "village/umble_" .. (land or "jelly")
	elseif known[row.id] then
		return known[row.id]
	end
	local found = SAMPLES[row.id]
	if not found and row.want then
		for _, piece in Decor.List do
			if Match.is(piece.id, row.want) then
				found = piece.id
				break
			end
		end
	end
	known[row.id] = found or "toon/sunflower"
	return known[row.id]
end

function Shown.kit(id: string): string
	local thing = Things.get(id)
	if thing and thing.recipe then
		return thing.recipe
	elseif thing and thing.kind == "work" then
		return "toon/mill" -- as at home, until work draws its places by itself
	elseif thing and thing.kind == "grown" then
		return "toon/" .. id
	end
	return id
end

function Shown.pair(size: number?, g: number): (number, number)
	if not size then
		return 1, 0
	end
	local by = size - g
	return if by >= 0 then 1 else OTHER[1 - by], if by <= 0 then 1 else OTHER[1 + by]
end

return Shown
