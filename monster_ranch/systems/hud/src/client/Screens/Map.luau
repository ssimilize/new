--[[
	Map: the quilt itself. Nine lands, each a patch of its own stuff. What you have found is on it in felt, what you have not
	is chalk; where you stand your monster stands. At most three pins. A tap on a land says its name; there is no list.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands) :: any
local Live = require(ReplicatedStorage.Packages.Live)

local WIDE, HIGH = 122, 74 -- a patch
local OVER = 5 -- so far one lies over the next
local SIDE = 1300
local CENTRE = Vector2.new(0.5, 0.5)

return {
	Build = function(ctx)
		local Hud = ctx:Get("Hud")
		local Kit, UI = Hud.Kit, ctx.UI
		local wide, high = WIDE * 3 - OVER * 2, HIGH * 3 - OVER * 2
		local root = UI.Make("Frame", {
			Name = "Map",
			BackgroundTransparency = 1,
			AnchorPoint = CENTRE,
			Position = UDim2.new(0.5, 0, 0.5, 12),
			Size = UDim2.fromOffset(wide, high),
		})
		local stop: any

		-- from the world to points of the quilt
		local function spot(x: number, z: number): UDim2
			local u, v = math.clamp(x / SIDE + 1.5, 0.05, 2.95), math.clamp(z / SIDE + 1.5, 0.05, 2.95)
			return UDim2.fromOffset(u / 3 * wide, v / 3 * high)
		end

		local function land(row: any, said: any): any
			local column, line = row.at[1] + 1, row.at[2] + 1
			local known = Hud:Knows(row.id)
			local x, y = column * (WIDE - OVER), line * (HIGH - OVER)
			local turn = ((column * 7 + line * 5) % 5 - 2) * 0.5
			local families = {}
			for index, id in row.homes do
				local found = Hud:Found(id)
				families[index] = Kit.Outline({
					Name = id,
					Line = id,
					Form = 1,
					Size = 25,
					State = if found then "now" else "chalk",
					AnchorPoint = CENTRE,
					Position = UDim2.fromOffset(WIDE / 2 + (index - 2.5) * 26, HIGH - 24),
					ZIndex = 3,
				})
			end
			return Kit.Pressable({
				Do = function()
					said(row.id)
				end,
			}, function(on)
				local art = UI.Make("Frame", {
					Name = "Art",
					BackgroundTransparency = 1,
					AnchorPoint = CENTRE,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(WIDE, HIGH),
					Rotation = turn,
					Children = {
						Kit.Patch({
							Stuff = row.stuff,
							Tone = if known then "bit" else "page",
							Round = 9,
							Seed = column * 3 + line + 2,
							Size = UDim2.fromOffset(WIDE, HIGH),
						}),
						if known then families else nil,
					},
				})
				return UI.Make("TextButton", {
					Name = "Land_" .. row.id,
					Position = UDim2.fromOffset(x, y),
					Size = UDim2.fromOffset(WIDE, HIGH),
					ZIndex = 1 + (column + line) % 2,
					On = on,
					Children = { art },
				}),
					art
			end)
		end

		local function build(): any
			local here = Hud:Where() or Vector3.zero
			local said = Live.Value(Lands.at(here.X, here.Z))
			local children = {}
			for _, row in Lands.List do
				table.insert(children, land(row, said))
			end
			for index, mark in Hud:Marks() do
				table.insert(
					children,
					Kit.Pin({
						Name = "Pin" .. index,
						Size = 30,
						Colour = mark.colour,
						Position = spot(mark.x, mark.z),
						ZIndex = 7,
					})
				)
			end
			local lead = Hud:Lead()
			table.insert(
				children,
				Kit.Outline({
					Name = "Me",
					Line = if lead then lead.line else "staticat",
					Form = 1,
					Size = 34,
					State = "now",
					Loop = Color3.fromRGB(255, 200, 60),
					AnchorPoint = Vector2.new(0.5, 0.8),
					Position = spot(here.X, here.Z),
					ZIndex = 8,
				})
			)
			table.insert(
				children,
				Kit.Label({
					Name = "Said",
					Text = function()
						return Lands.ById[said()].name
					end,
					Tall = 12,
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale(0.5, 0),
					ZIndex = 10,
				})
			)
			table.insert(
				children,
				Kit.Ribbon({
					Do = function()
						ctx.Router:Close()
					end,
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.new(1, -26, 0, -22),
					ZIndex = 9,
				})
			)
			return children
		end

		return {
			Root = root,
			Open = function()
				stop = stop or UI.Mount(root, build)
			end,
			Close = function()
				local old = stop
				stop = nil
				if old then
					task.delay(0.3, old)
				end
			end,
		}
	end,
}
