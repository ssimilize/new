--[[
	HillRows: under the quilt, one patch for each Hill of the land that was tapped (at first the one she stands in). No word.

		its face      chalk while she has never met it; in felt once she has helped it or beaten one like it
		a gold paw    beside the face: she has won against one like it with one monster that stood there alone
		eight paws    under the face, one for each of her families that did so, in the family's colour; the rest are empty stitches
		a cloud       in the colour of its weather, while the gong is for it (it is awake, or the next to wake)

	A tap plants a flag with its light before the Hill's door (Hud:Mark) and closes the map.

		HillRows.Build(ctx, said, wide) -> Frame or nil     said = Live land id, wide = of the quilt; nil: this game has no Hills
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands) :: any
local Lines = require(ReplicatedStorage.Content.Lines) :: any
local Skies = require(ReplicatedStorage.Content.Skies) :: any

local CENTRE = Vector2.new(0.5, 0.5)
local GOLD = Color3.fromRGB(255, 200, 60)
local CELL, HIGH, PAWS = 88, 44, 8
local FLAG = 180 -- seconds the light stays on the way

local HillRows = { HIGH = HIGH }

function HillRows.Build(ctx: any, said: any, wide: number): any
	local folder = ReplicatedStorage.Systems:FindFirstChild("Hills")
	if not folder then
		return nil
	end
	local Rows = (require(folder.Config) :: any).Rows
	local Hud = ctx:Get("Hud")
	local Kit, UI = Hud.Kit, ctx.UI

	-- A pad and three toes. colour = nil: only the stitches.
	local function paw(name: string, size: number, colour: Color3?): any
		local function dot(x: number, y: number, w: number, h: number): any
			return UI.Make("Frame", {
				AnchorPoint = CENTRE,
				Position = UDim2.fromScale(x, y),
				Size = UDim2.fromScale(w, h),
				BackgroundColor3 = colour or GOLD,
				BackgroundTransparency = if colour then 0 else 1,
				Children = {
					UI.Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
					UI.Make("UIStroke", {
						Color = function()
							return Kit.Stuff().page.text
						end,
						Thickness = 1,
						Transparency = if colour then 0 else 0.55,
					}),
				},
			})
		end
		return UI.Make("Frame", {
			Name = name,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(size, size),
			Children = {
				dot(0.5, 0.72, 0.66, 0.52),
				dot(0.15, 0.36, 0.3, 0.36),
				dot(0.5, 0.18, 0.3, 0.36),
				dot(0.85, 0.36, 0.3, 0.36),
			},
		})
	end

	local function read(path: string): any
		return ctx.Store:Get(path)
	end

	local function cell(row: any, at: number): any
		local key = row.key
		local paws = (read("profile.Hills.paws") or {})[key] or {}
		local families = {}
		for family in paws do
			table.insert(families, family)
		end
		table.sort(families)
		local met = #families > 0
			or (read("profile.Hills.beat") or {})[key] == true
			or ((read("profile.Hills.helped") or {})[key] or 0) > 0
		local function calls(): boolean
			local awake = read("global.Hills.awake")
			return read("global.Hills.coming") == key or type(awake) == "table" and awake.key == key
		end
		local prints = {}
		for i = 1, PAWS do
			local line = families[i] and Lines.ById[families[i]]
			local print =
				paw(if line then "Paw_" .. line.id else "Empty" .. i, 9, line and line.colour or nil)
			print.Position = UDim2.fromOffset((CELL - PAWS * 10) / 2 + (i - 1) * 10, HIGH - 11)
			table.insert(prints, print)
		end
		local gold = #families > 0 and paw("GoldPaw", 14, GOLD) or nil
		if gold then
			gold.Position, gold.ZIndex = UDim2.fromOffset(CELL / 2 - 30, 9), 3
		end
		local weather = nil
		for _, sky in if calls() then Skies.List else {} do
			if sky.coat == row.coat then
				weather = Kit.Cloud({
					Name = "Calls",
					Size = 22,
					Dye = sky.dye,
					Position = UDim2.fromOffset(CELL / 2 + 14, 0),
					ZIndex = 3,
				})
			end
		end
		return Kit.Pressable({
			Do = function()
				Hud:Mark("map_hill", {
					icon = "flag",
					x = row.door[1],
					z = row.door[2],
					colour = GOLD,
					order = 9, -- she has just asked for it
					till = ctx:Now() + FLAG,
				})
				ctx.Router:Close()
			end,
		}, function(on)
			local art = UI.Make("Frame", {
				Name = "Art",
				BackgroundTransparency = 1,
				AnchorPoint = CENTRE,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(CELL, HIGH),
				Children = {
					Kit.Patch({
						Tone = if met then "bit" else "page",
						Round = 9,
						Seed = at + 3,
						Size = UDim2.fromOffset(CELL, HIGH),
					}),
					Kit.Outline({
						Name = "Face",
						Line = row.line,
						Form = 4,
						Size = 32,
						State = if met then "now" else "chalk",
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.fromScale(0.5, 0),
						ZIndex = 2,
					}),
					gold,
					weather,
					UI.Make("Frame", {
						Name = "Paws",
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						ZIndex = 3,
						Children = prints,
					}),
				},
			})
			return UI.Make("TextButton", {
				Name = "Hill_" .. key,
				Position = UDim2.fromOffset(at, 0),
				Size = UDim2.fromOffset(CELL, HIGH),
				BackgroundTransparency = 1,
				Text = "",
				On = on,
				Children = { art },
			}),
				art
		end)
	end

	return UI.Make("Frame", {
		Name = "Hills",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 1),
		Size = UDim2.fromOffset(wide, HIGH),
		ZIndex = 9,
		Children = {
			function()
				local id = said()
				if not (Lands.open(id) and Hud:Knows(id)) then
					return nil
				end
				local mine = {}
				for _, row in Rows do
					if row.land == id then
						table.insert(mine, row)
					end
				end
				table.sort(mine, function(a, b)
					return a.n < b.n
				end)
				local cells = {}
				local left = (wide - #mine * CELL - (#mine - 1) * 8) // 2
				for i, row in mine do
					cells[i] = cell(row, left + (i - 1) * (CELL + 8))
				end
				return UI.Make("Frame", {
					Name = "Row_" .. id,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					Children = cells,
				})
			end,
		},
	})
end

return HillRows
