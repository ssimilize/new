--[[
	Rows: what a thing of a home is made of, and what it does: the same shape for a toy of content/Decor (many parts, its own
	act), a thing of a land (one recipe, an act by what it is) and a workplace (systems/work).

		Rows.get("toon/cottage") -> { id, size = studs around it as it was made, parts = { { name, x, y, z .., recipe = } }, act }
		Rows.add(fn(id) -> row | nil)      somebody else's things: work gives its places
]]

local replicated = game:GetService("ReplicatedStorage")
local Rig = require(replicated.Systems.Decor.Rig)
local Things = require(replicated.Systems.Home.Things)

local Grown = require(script.Parent.Grown)
local Keeps = require(script.Parent.Keeps)
local Natures = require(script.Parent.Natures)

local Rows = {}

local others: { (string) -> any } = {}
local known: { [string]: any } = {}
local books: { [string]: any } = {}

function Rows.add(fn: (string) -> any)
	table.insert(others, fn)
end

local function toy(id: string): any
	local plain, stuff = string.match(id, "^([^@]+)@?(%l*)$")
	local row = Rig.Row(plain :: string)
	if books[row.world] == nil then
		local module = replicated.Systems.Decor.Acts:FindFirstChild(row.world)
		books[row.world] = if module then require(module) :: any else {}
	end
	local parts = row.parts
	if stuff ~= "" then -- the same toy, sewn out of the stuff of another land
		parts = {}
		for index, part in row.parts do
			parts[index] = table.clone(part)
			parts[index].as, parts[index].recipe = Rig.Name(part), Rig.Recipe(row, part) .. "@" .. stuff
		end
	end
	return {
		id = id,
		world = row.world,
		size = row.size,
		parts = parts,
		act = books[row.world][string.sub(plain :: string, #row.world + 2)],
	}
end

function Rows.get(id: string): any
	local row = known[id]
	if row then
		return row
	end
	for _, fn in others do
		row = row or fn(id)
	end
	local thing = Things.get(id)
	if not row and thing then
		if thing.kind == "toy" then
			row = toy(id)
		else
			local recipe = if thing.kind == "work" then "toon/mill" else id
			if thing.kind == "grown" then
				recipe = thing.world .. "/" .. id
			end
			recipe = thing.recipe or recipe
			row = {
				id = id,
				world = thing.world,
				size = thing.radius,
				-- selene: allow(mixed_table)
				parts = { { "body", 0, thing.lift, 0, recipe = recipe } }, -- as in content/Decor
				act = Grown.act(id) or Keeps.act(id) or Natures.act(thing),
			}
		end
	end
	known[id] = row
	return row
end

return Rows
