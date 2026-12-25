--[[
	Sides: Roblox's stick and jump button for a left-handed child: the stick under the right thumb, jumping under the left one, where the
	sizes stand then (Prefs.LeftHanded). Roblox has no setting for it, but both are plain frames in PlayerGui.TouchGui that ask
	where they lie at every touch, so they can be moved. They are laid out anew when the phone turns; then they are moved again.

		Sides(playerGui, LeftHanded (Live), Live) -> stop()
]]

local MOVES = { DynamicThumbstickFrame = true, ThumbstickFrame = true, JumpButton = true }

-- The same place seen in a mirror.
local function across(one: any): UDim2
	local at, size = one.Position, one.Size
	local from = one.AnchorPoint.X
	return UDim2.new(
		1 - at.X.Scale - size.X.Scale * (1 - 2 * from),
		-at.X.Offset - size.X.Offset * (1 - 2 * from),
		at.Y.Scale,
		at.Y.Offset
	)
end

return function(playerGui: any, LeftHanded: any, Live: any): () -> ()
	local moved: { [any]: any } = {}
	local links: { any } = {}

	local function lay(one: any)
		local put = moved[one]
		local left = Live.Untrack(function()
			return LeftHanded()
		end) == true
		if put.busy or put.left == left then
			return
		end
		put.busy, put.left = true, left
		one.Position = across(one)
		put.busy = false
	end

	local function take(one: any)
		if not MOVES[one.Name] or not one:IsA("GuiObject") or moved[one] then
			return
		end
		moved[one] = { left = false, busy = false }
		-- Roblox has laid it out again, on its own side
		table.insert(
			links,
			one:GetPropertyChangedSignal("Position"):Connect(function()
				if not moved[one].busy then
					moved[one].left = false
					lay(one)
				end
			end)
		)
		lay(one)
	end

	local function look(gui: any)
		if gui.Name ~= "TouchGui" then
			return
		end
		for _, one in gui:GetDescendants() do
			take(one)
		end
		table.insert(links, gui.DescendantAdded:Connect(take))
	end

	for _, gui in playerGui:GetChildren() do
		look(gui)
	end
	table.insert(links, playerGui.ChildAdded:Connect(look))
	local stop = Live.Effect(function()
		LeftHanded()
		for one in moved do
			lay(one)
		end
	end)
	return function()
		stop()
		for _, link in links do
			link:Disconnect()
		end
	end
end
