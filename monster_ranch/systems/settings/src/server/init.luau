--[[
	Settings, server: keeps what the player changed.

	Save      music, effects (0 to 1), buzz, motion, left, taps, gentle (yes or no), quality (0 = by itself, 1 to 3), language.
	          A key that is missing was never changed: the device decides.
	Actions   Set
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Systems.Settings.Rules)

local Settings = {
	Name = "Settings",
	Profile = {
		Version = 1,
		Default = function()
			return {}
		end,
	},
}

local ctx

function Settings.Init(context)
	ctx = context
	ctx.Net:Handle("Set", function(player, args)
		local save = ctx:Section(player)
		for key, value in Rules.clean(args) do
			if save[key] ~= value then
				save[key] = value
				ctx:Dirty(player, key)
			end
		end
		return table.clone(save)
	end)
end

return Settings
