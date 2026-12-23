--[[
	Wall: what stands on the plaza to look at: the longest chains of the week, and the picture of the last Great Launch.
		local wall = Wall.new(world)      wall:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)
local Spots = require(ReplicatedStorage.Systems.Together.Spots)

local DOTS = 40 -- on a stud
local ROWS = 5

local Wall = {}
Wall.__index = Wall

local function plate(folder: Instance, at: CFrame, size: Vector3): any
	local part = Instance.new("Part")
	part.Name = "Plate"
	part.Size, part.CFrame, part.Transparency = size, at, 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow =
		true, false, false, false, false
	part.Parent = folder
	return part
end

function Wall.new(world: any)
	local ctx = world.ctx
	local UI = ctx.UI
	-- Its front is +z: turned round to those who come from the clock.
	local at = Spots.PLAZA * CFrame.new(Spots.WALL) * CFrame.Angles(0, Spots.WALL_TURN, 0)
	local self = setmetatable({ world = world, stops = {} }, Wall)
	self.thing = ctx.World.Kit:Put("toon/plaza_wall", at, { parent = world.folder, shadow = true })
	local list = ctx:Use("global.Together.wall")
	local photo = ctx:Use("global.Together.photo")

	local function sheet(place: Vector3, wide: number, build: () -> any)
		local part = plate(world.folder, at * CFrame.new(place), Vector3.new(wide, 6, 0.05))
		local stop = UI.Mount(part, function()
			return UI.Make("SurfaceGui", {
				Name = "Sheet",
				Face = Enum.NormalId.Back,
				SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
				PixelsPerStud = DOTS,
				LightInfluence = 0.35,
				MaxDistance = 170,
				Children = build,
			})
		end)
		table.insert(self.stops, function()
			stop()
			part:Destroy()
		end)
	end

	local function title(text: string): any
		return UI.Text({
			Text = text,
			Style = "head",
			On = "paper",
			Wrap = false,
			Position = UDim2.fromOffset(4, 0),
			Size = UDim2.new(1, -8, 0, 34),
		})
	end

	sheet(Vector3.new(-5.6, 5.9, 0.46), 8.2, function()
		local rows: { any } = { title("Longest chains this week") }
		local now = list() or {}
		for index = 1, math.min(#now, ROWS) do
			local row, top = now[index], 40 + (index - 1) * 36
			table.insert(
				rows,
				UI.Icon(
					if index == 1 then "crown" else "ring",
					{ Size = 32, Position = UDim2.fromOffset(6, top) }
				)
			)
			table.insert(
				rows,
				UI.Text({
					Text = row.name,
					Raw = true,
					Style = "head",
					On = "paper",
					Align = "left",
					Wrap = false,
					Position = UDim2.fromOffset(46, top),
					Size = UDim2.new(1, -126, 0, 32),
				})
			)
			table.insert(
				rows,
				UI.Text({
					Text = tostring(row.value),
					Raw = true,
					Style = "title",
					On = "paper",
					Align = "right",
					Wrap = false,
					Position = UDim2.new(1, -84, 0, top),
					Size = UDim2.fromOffset(78, 32),
				})
			)
		end
		if #now == 0 then
			table.insert(
				rows,
				UI.Text({
					Text = "Nobody yet. Fly through the rings!",
					Style = "head",
					On = "paper",
					Position = UDim2.fromOffset(20, 90),
					Size = UDim2.new(1, -40, 0, 80),
				})
			)
		end
		return rows
	end)

	sheet(Vector3.new(5, 5.9, 0.46), 10.6, function()
		local last = photo()
		if not last then
			return {
				title("Last launch"),
				UI.Icon("camera", {
					Size = 90,
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.new(0.5, 0, 0, 56),
				}),
				UI.Text({
					Text = "Here comes a picture of all of you.",
					Style = "head",
					On = "paper",
					Position = UDim2.fromOffset(20, 158),
					Size = UDim2.new(1, -40, 0, 70),
				}),
			}
		end
		-- Everybody in one picture, two rows: nobody is first in it.
		local out: { any } = { title("Last launch") }
		local count = math.min(#last.riders, 8)
		local front = if count > 4 then math.ceil(count / 2) else count
		for index = 1, count do
			local row = last.riders[index]
			local behind = index > front
			local place = if behind then index - front else index
			local many = if behind then count - front else front
			local size = if count > 4 then 97 else 104
			table.insert(
				out,
				UI.Portrait({
					Pet = { line = row.line, form = Laws.form(row.kg) },
					Size = size,
					Text = row.name,
					Raw = true,
					Still = true,
					LayoutOrder = index,
					Position = UDim2.new(
						0.5,
						(place - 1 - many / 2) * (size + 8) + 4,
						0,
						if count > 4 then (if behind then 136 else 33) else 86
					),
				})
			)
		end
		return out
	end)

	-- The flash of the camera.
	local seen = (ctx.Store:Get("global.Together.photo") or {} :: any).at
	self.watch = ctx.Store:Watch("global.Together.photo", function(now)
		if self.thing and now and now.at ~= seen then
			seen = now.at
			local spot = (at * CFrame.new(5, 6, 2)).Position
			if world.near(spot, 120) then
				ctx.Stage.Fx:Burst("sparkle", spot, { size = 3 })
				ctx.Stage.Sound:Play("sticker", { at = spot })
			end
		end
	end)
	return self
end

function Wall:Destroy()
	for _, stop in self.stops do
		stop()
	end
	table.clear(self.stops)
	self.watch:Disconnect()
	if self.thing then
		self.world.ctx.World.Kit:Drop(self.thing)
		self.thing = nil
	end
end

return Wall
