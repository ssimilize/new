--!native
--[[
	Make: from a look to the parts of a hero. Every look is made once; heroes of the same look share its meshes.

		Make.get(look, rest) -> template       yields; rest() lets a frame pass
		    template = { groups, parts = { MeshPart }, chains, faces = { [name] = content }, triangles }
		Make.numbers(look, rest) -> hero       only the numbers (Wear), for specs and the workshop
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages

local Fill = require(Packages.Wear.Fill)
local Wear = require(Packages.Wear)

type Any = any

local Make = {}

function Make.numbers(look: Any): Any
	local w = Wear.new(look.colours)
	for _, piece in look.pieces or {} do
		piece.make(w, look)
	end
	Wear.Body.make(w, look.body)
	return w:Finish()
end

local known: { [Any]: Any } = {}

function Make.get(look: Any, rest: () -> ()): Any
	if known[look] then
		return known[look]
	end
	local hero = Make.numbers(look)
	local template = hero
	template.parts, template.faces = {}, {}
	known[look] = template
	for i, group in hero.groups do
		template.parts[i] = Fill.part(group, rest)
	end
	return template
end

return Make
