-- The large things once more in the stuff of another land, sewn with a coarse thread: with the fine one they would be five times as
-- heavy. All others are made of it by themselves ("toon/task_stone@plush", client/Dress).
local Bedtime = require(script.Parent.bedtime)
local Bell = require(script.Parent.bell)
local Keyhole = require(script.Parent.keyhole)
local Shut = require(script.Parent.shut)

local function plush(recipe: any, coarse: number): any
	return function(make)
		local mine, Craft = table.clone(make), table.clone(make.Craft)
		mine.Craft = Craft
		Craft.toon = function(shape: any, options: any)
			return make.Craft.plush(shape, {
				unit = options.unit * coarse,
				fine = 0.6,
				stitch = 0.03,
				seams = {
					function(x: number)
						return x
					end,
				},
			})
		end
		return recipe(mine)
	end
end

return {
	["plush/task_den"] = { landmark = true, make = plush(Keyhole["toon/task_den"], 2.2) },
	["plush/task_bed"] = plush(Bedtime["toon/task_bed"], 6),
	["plush/task_gate"] = plush(Bell["toon/task_gate"], 3.4),
	["plush/task_bell"] = plush(Bell["toon/task_bell"], 4),
	["plush/task_blower"] = plush(Bell["toon/task_blower"], 2),
	["plush/task_cart"] = plush(Shut["toon/task_cart"], 2.2),
	["plush/task_mat"] = plush(Bell["toon/task_mat"], 2),
}
