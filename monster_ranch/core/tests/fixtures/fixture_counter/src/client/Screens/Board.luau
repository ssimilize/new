-- A test screen (core/tests): the count and a button that adds one.
local Live = require(game:GetService("ReplicatedStorage").Packages.Live)

return {
	Build = function(ctx)
		local root = Instance.new("Frame")
		root.Name = "Board"
		root.Size = UDim2.fromOffset(300, 200)

		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromOffset(300, 50)
		label.Parent = root

		local button = Instance.new("TextButton")
		button.Text = "Add one"
		button.Position = UDim2.fromOffset(0, 100)
		button.Size = UDim2.fromOffset(100, 50)
		button.Parent = root
		button.Activated:Connect(function()
			ctx.Net:Request("Add", { amount = 1 })
		end)

		local _, destroy = Live.Scope(function()
			local count = ctx:Use("profile.FixtureCounter.count")
			Live.Effect(function()
				label.Text = "Count " .. tostring(count())
			end)
			return nil
		end)
		ctx.Bin:Add(destroy)

		return { Root = root }
	end,
}
