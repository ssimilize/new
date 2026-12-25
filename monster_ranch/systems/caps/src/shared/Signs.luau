--!strict
--[[
	Signs: the picture that hangs under a cap of the endless row: what there is, never a word. One or two things of the Kit, the upper one first.

	  Signs.of(up) -> { { name, colour? } }      up = profile.Caps.up; {} for a row of content/Firsts: that cap has its own pattern

	What stands in the world shows itself: the golden thing, the toy, the patch, a thing out of the dream. A weather is a cloud in its colour, a
	body is what everybody calls it: a kitten, a horse, a house, a hill.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)

export type Sign = { name: string, colour: Color3? }

local Signs = {}

Signs.BODY = { "dusk/kitten_head", "toys/horse", "toon/cottage", "toon/hill" } -- by size, 0 first
local GIANT: { [string]: string } = { king = "dusk/king_crown", kitten = "dusk/kitten_head" }
local HEART, BOOK, FLAG = "toon/lost_heart", "lamps/book", "toon/task_flag_done"

local colours: { [string]: Color3 } = {}
for _, coat in Coats.List do
	colours[coat.id] = coat.colour
end

local function cloud(what: string): Sign
	return { name = "plush/cloud", colour = colours[string.match(what, "_(%l+)$") or ""] }
end

local OF: { [string]: (string) -> { Sign } } = {
	wish = function()
		return { { name = "care/bubble", colour = Color3.fromHex("FFE082") } } -- village/thought glows white and has no shape
	end,
	wonder = function()
		return { { name = "toon/rainbow" } }
	end,
	hill = function()
		return { { name = "toon/decor_gong" } }
	end,
	family = function()
		return { { name = HEART } }
	end,
	look = function(what)
		return { cloud(what), { name = HEART } }
	end,
	coat = function(what)
		return { cloud(what), { name = BOOK } }
	end,
	page = function()
		return { { name = BOOK } }
	end,
	champion = function()
		return { { name = "folk/rosette" } }
	end,
	giant = function(what)
		return { { name = GIANT[what] or "dusk/pawshade" } }
	end,
	need = function()
		return { { name = "care/pancake_smile" } }
	end,
	stripe = function(what)
		return { cloud(what), { name = FLAG } }
	end,
	flag = function()
		return { { name = FLAG } }
	end,
	memory = function()
		return { { name = "painted/picture" } }
	end,
	gold = function(what)
		return { { name = what } }
	end,
	body = function(what)
		local recipe, size = string.match(what, "^(.+)_(%d)$")
		return { { name = recipe or what }, { name = Signs.BODY[(tonumber(size) or 0) + 1] } }
	end,
	love = function()
		return { { name = "plush/paw" }, { name = HEART } } -- which body it loves one finds out by watching
	end,
	patch = function(what)
		-- Its place in the list and the number on the patch are not always the same: folk knows.
		local Folk = ReplicatedStorage.Systems:FindFirstChild("Folk")
		local n = tonumber(string.match(what, "%d+")) or 1
		return { { name = if Folk then require(Folk.Turns).patch(n) else "folk/patch_" .. n } }
	end,
	toy = function(what)
		return { { name = what } }
	end,
	dream = function(what)
		local list: { Sign } = { { name = "care/bubble", colour = Color3.fromHex("D9C6FF") } }
		local Dreams = ReplicatedStorage.Systems:FindFirstChild("Dreams")
		local Places = Dreams and Dreams:FindFirstChild("Places")
		local place = Places and (require(Places) :: any).ById[what]
		if place then
			table.insert(list, { name = (place.world or place.id) .. "/" .. place.near[1] })
		end
		return list
	end,
	fire = function()
		return { { name = "folk/camp_flame" } }
	end,
}

function Signs.of(up: any): { Sign }
	local kind, what = string.match(up.id, "^news (%S+) (.+)$")
	return if kind and OF[kind] then OF[kind](what :: string) else {}
end

return Signs
