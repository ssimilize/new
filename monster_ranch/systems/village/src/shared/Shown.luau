--!strict
--[[
	Shown: the picture of a wish: a thing, and beside it the one who wishes, so large that one sees at once which is the larger.

		Shown.recipe(row, land?) -> recipe | nil    a thing of the kind it means, for when none stands here; nil = a monster is meant;
		                                         land = where it would like to go
		Shown.kit(id) -> Kit name                what one thing (not a toy of many parts) is drawn with
		Shown.clear(x, y, wide, high) -> aside, up        how far a cloud steps aside on the glass, so that no button lies over it. All in
		                                         halves of the glass: x, y = its middle from -1 to 1, wide, high = half of its own size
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

-- The buttons of the hud in the upper corners (systems/hud Places: team left, home and map right), in halves of the glass.
local BAR, LEFT, RIGHT, RIM = 0.6, -0.56, 0.68, 0.04

function Shown.clear(x: number, y: number, wide: number, high: number): (number, number)
	if math.abs(x) > 1 + wide or y < -1 or y > 2.5 then
		return 0, 0 -- nobody sees it
	end
	local up = math.min(0, 1 - RIM - high - y)
	local over = y + up + high - BAR -- so far it reaches up between the buttons
	if over <= 0 then
		return 0, up
	end
	local aside = 0
	if x - wide < LEFT then
		aside = LEFT - (x - wide)
	elseif x + wide > RIGHT then
		aside = RIGHT - (x + wide)
	end
	-- Down would be over the face of who thinks it: only when that is much less, or when there is no room between the buttons.
	if aside ~= 0 and (over * 2 < math.abs(aside) or 2 * wide > RIGHT - LEFT) then
		return 0, up - over
	end
	return aside, up
end

return Shown
