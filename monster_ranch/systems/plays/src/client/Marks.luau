--[[
	Marks: the number over every head, and a crown over whoever leads. No names: numbers are read by everybody.
		marks:Step(list)     { { key, at = Vector3 over the head, n, first, mine, colour, big } }      marks:Destroy()
]]
local Marks = {}
Marks.__index = Marks

local Thing = require(script.Parent.Thing)

function Marks.new(ctx: any): any
	local folder = Instance.new("Folder")
	folder.Name = "PlaysMarks"
	folder.Parent = workspace
	return setmetatable(
		{ ctx = ctx, folder = folder, all = {}, crown = Thing.new(ctx, "plays/crown"), turn = 0 },
		Marks
	)
end

function Marks:_new(big: boolean?): any
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "Mark", Vector3.one * 0.1, 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow =
		true, false, false, false, false
	part.Parent = self.folder
	local UI, label = self.ctx.UI, nil
	local stop = UI.Mount(part, function()
		label = UI.Text({
			Text = "0",
			Raw = true,
			Style = "title",
			On = "sky",
			Wrap = false,
			Size = UDim2.fromScale(1, 1),
		})
		return UI.Make("BillboardGui", {
			Name = "Points",
			Size = if big then UDim2.fromOffset(150, 72) else UDim2.fromOffset(110, 40),
			LightInfluence = 0,
			AlwaysOnTop = true,
			MaxDistance = 320,
			Children = { label },
		})
	end)
	return { part = part, label = label, stop = stop, n = -1 }
end

function Marks:Step(dt: number, list: { any })
	self.turn += dt * 1.6
	local seen, crowned = {}, false
	for _, row in list do
		local mark = self.all[row.key]
		if not mark then
			mark = self:_new(row.big)
			self.all[row.key] = mark
		end
		seen[row.key] = true
		mark.part.CFrame = CFrame.new(row.at)
		if mark.n ~= row.n or mark.mine ~= row.mine then
			mark.n, mark.mine = row.n, row.mine
			mark.label.Text = tostring(row.n)
			mark.label.TextColor3 = row.colour
				or if row.mine then Color3.fromRGB(255, 226, 92) else Color3.new(1, 1, 1)
		end
		if row.first and not crowned then
			crowned = true
			self.crown:Put(CFrame.new(row.crown) * CFrame.Angles(0, self.turn, 0), row.wide)
		end
	end
	for key, mark in self.all do
		if not seen[key] then
			mark.stop()
			mark.part:Destroy()
			self.all[key] = nil
		end
	end
	if not crowned then
		self.crown:Hide()
	end
end

function Marks:Destroy()
	self:Step(0, {})
	self.crown:Destroy()
	self.folder:Destroy()
end

return Marks
