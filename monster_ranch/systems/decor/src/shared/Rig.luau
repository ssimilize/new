--[[
	Rig: puts one piece of decor together from its row in content/Decor. The client and the galleries use it.

		local rig = Rig.Put(Kit, "toon_box", cframe, { parent = folder })
		rig.lid, rig.names                       -- the parts by name, and the recipes for Kit:Ready
		Rig.At(row, "lid")                       -- where a part rests, seen from the piece
]]

local replicated = game:GetService("ReplicatedStorage")
local Decor = require(replicated.Content.Decor)

local Rig = {}

local rad = math.rad

-- Also of those who are not for sale.
function Rig.Row(id: string): any
	return Decor.ById[id] or Decor.Corner[id]
end

function Rig.Name(part: any): string
	return part.as or part[1]
end

function Rig.Recipe(row: any, part: any): string
	return part.recipe or row.world .. "/decor_" .. part[1]
end

function Rig.Rest(part: any): CFrame
	return CFrame.new(part[2] or 0, part[3] or 0, part[4] or 0)
		* CFrame.fromEulerAnglesYXZ(rad(part[6] or 0), rad(part[5] or 0), rad(part[7] or 0))
end

function Rig.At(row: any, name: string): CFrame
	for _, part in row.parts do
		if Rig.Name(part) == name then
			return Rig.Rest(part)
		end
	end
	return CFrame.identity
end

function Rig.Names(id: string): { string }
	local names = {}
	local row = Rig.Row(id)
	for _, part in row.parts do
		table.insert(names, Rig.Recipe(row, part))
	end
	return names
end

function Rig.Put(Kit: any, id: string, cframe: CFrame, options: any?): (any, { string })
	local row = Rig.Row(id)
	local o = options or {}
	local scale = o.scale or 1
	local things = {}
	for _, part in row.parts do
		local rest = Rig.Rest(part)
		local tint = part.colour
			and Color3.fromRGB(part.colour // 65536, part.colour // 256 % 256, part.colour % 256)
		things[Rig.Name(part)] = Kit:Put(
			Rig.Recipe(row, part),
			cframe * (rest - rest.Position + rest.Position * scale),
			{ scale = scale * (part[8] or 1), parent = o.parent, colour = tint }
		)
	end
	return things, Rig.Names(id)
end

return Rig
