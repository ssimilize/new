-- A set as far as it is built: its colours and every piece of it that any lane has made.
local fs = require("@lune/fs")
local process = require("@lune/process")
local Loader = require("../../../../scripts/runtime/Loader")

-- The plain one-piece under everything: never in a colour near the skin, or she would look undressed.
local function suit(own: any): number
	local function apart(one: number): number
		local sum = 0
		for shift = 0, 16, 8 do
			sum += math.abs(bit32.extract(one, shift, 8) - bit32.extract(own.skin or 0xF6D3B8, shift, 8))
		end
		return sum
	end
	for _, name in { "main", "second", "accent" } do
		if own[name] and apart(own[name]) > 170 then
			return own[name]
		end
	end
	return 0x3A4A7A
end

return function(id: string, piece: any, more: any?): any
	local own = Loader.get("Systems.HeroHair.Palettes")[id]
	local pieces = {}
	for _, system in fs.readDir("systems") do
		local home = "systems/" .. system .. "/src/shared/Wear"
		if
			string.sub(system, 1, 4) ~= "hero"
			or (process.env.HH_OWN and system ~= "hero_hair")
			or not fs.isDir(home)
		then
			continue
		end
		for _, slot in fs.readDir(home) do
			for _, file in fs.readDir(home .. "/" .. slot) do
				local name = string.match(file, "^(%w+)%.luau$")
				local fine, one = pcall(piece, slot .. "/" .. (name or ""))
				if name and fine and one.set == id and (one.make or one.front) then
					table.insert(pieces, slot .. "/" .. name)
				end
			end
		end
	end
	local face = { eye = own.eye, eye2 = own.eye2, brow = own.brow, lash = own.lash, glow = own.glow }
	for key, value in more or {} do
		face[key] = value
	end
	return { colours = own, face = face, pieces = pieces, body = { suit = suit(own) } }
end
