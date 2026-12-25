--!strict
--[[
	Editable: nearly everything one sees here is drawn by code into editable meshes and pictures. In a published game Roblox makes none
	until the owner switches them on (Creator Dashboard, "Allow Mesh / Image APIs"), and then the world is empty without a word. So one
	of each is made once at the start, and the console says it plainly.

		Editable.check(service?) -> { string }       what cannot be made; warned once
]]

local Editable = {}

function Editable.check(service: any?): { string }
	local assets = service or game:GetService("AssetService") :: any
	local missing = {}
	for _, one in
		{
			{
				"meshes",
				function()
					return assets:CreateEditableMesh()
				end,
			},
			{
				"pictures",
				function()
					return assets:CreateEditableImage({ Size = Vector2.new(4, 4) })
				end,
			},
		} :: { { any } }
	do
		local ok, made = pcall(one[2])
		if ok and made then
			made:Destroy()
		else
			table.insert(missing, one[1])
		end
	end
	if #missing > 0 then
		warn(
			string.format(
				"[Editable] this game may not make editable %s: monsters, land and buttons will be missing. The owner of the game has to switch them on in the Creator Dashboard.",
				table.concat(missing, " and ")
			)
		)
	end
	return missing
end

return Editable
