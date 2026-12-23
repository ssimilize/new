--[[
	Birth: what it means before it happens. From left to right: she as she is, her picture in the sky, the kitten that comes home;
	below the dip in the height, the way back and what it is worth; then one button. Nothing about it is small print.

		Router:Open("Starbirth.Birth", { line = "staticat" })
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local Live = require(replicated.Packages.Live)
local Night = require(replicated.Systems.Starbirth.Night)
local Text = require(replicated.Packages.Text)

local CENTRE = Vector2.new(0.5, 0.5)
local STAR, THREAD, EYE =
	Color3.fromRGB(255, 244, 210), Color3.fromRGB(140, 180, 255), Color3.fromRGB(255, 200, 80)

return {
	Build = function(ctx: any)
		local UI = ctx.UI
		local Starbirth = ctx:Get("Starbirth")
		local Pets = ctx:Get("Pets")
		local root = UI.Make("Frame", {
			Name = "Birth",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})
		local stop: any = nil

		-- Her star picture on a piece of night.
		local function picture(line: string, size: number): any
			local scale = (size - 22) / Night.SIZE
			local parts = {}
			local function dot(
				x: number,
				y: number,
				wide: number,
				tall: number,
				colour: Color3,
				turn: number?,
				z: number?
			)
				table.insert(
					parts,
					UI.Make("Frame", {
						Name = "Light",
						AnchorPoint = CENTRE,
						BackgroundColor3 = colour,
						BorderSizePixel = 0,
						Position = UDim2.new(0.5, x * scale, 0.5, -y * scale),
						Size = UDim2.fromOffset(wide, tall),
						Rotation = turn or 0,
						ZIndex = z or 2,
						Children = { UI.Make("UICorner", { CornerRadius = UDim.new(1, 0) }) },
					})
				)
			end
			for _, stroke in Night.points(line) do
				local corners = {}
				for _, point in stroke do
					if point[3] == 1 then
						table.insert(corners, point)
					end
				end
				for index, a in corners do
					local b = corners[index % #corners + 1]
					local way = Vector2.new(b[1] - a[1], b[2] - a[2])
					dot(
						(a[1] + b[1]) / 2,
						(a[2] + b[2]) / 2,
						way.Magnitude * scale,
						2,
						THREAD,
						-math.deg(math.atan2(way.Y, way.X))
					)
					dot(a[1], a[2], 5, 5, STAR, 0, 3)
				end
			end
			local x, y = Night.eyes(line)
			dot(x - 2.1, y, 6, 7, EYE, 0, 3)
			dot(x + 2.1, y, 6, 7, EYE, 0, 3)
			return UI.Make("Frame", {
				Name = "Picture",
				BackgroundColor3 = Color3.fromRGB(38, 36, 98),
				Size = UDim2.fromOffset(size, size),
				LayoutOrder = 3,
				Children = {
					UI.Make("UICorner", { CornerRadius = UDim.new(0, 18) }),
					UI.Make("UIStroke", { Thickness = 3, Color = Color3.fromRGB(43, 30, 60) }),
					parts,
				},
			})
		end

		local function arrow(order: number): any
			return UI.Icon("arrowRight", { Size = 28, LayoutOrder = order })
		end

		local function fact(x: number, wide: number, icon: string, title: any, below: any): any
			return UI.Make("Frame", {
				Name = "Fact_" .. icon,
				BackgroundTransparency = 1,
				Position = UDim2.new(x, 0, 1, -58),
				Size = UDim2.new(wide, -6, 0, 50),
				Children = {
					UI.Icon(icon, { Size = 34, Position = UDim2.fromOffset(0, 6) }),
					UI.Text({
						Name = "Title",
						Text = title,
						Raw = type(title) == "function" or nil,
						Style = "body",
						Align = "left",
						Position = UDim2.fromOffset(40, 0),
						Size = UDim2.new(1, -40, 0, 22),
					}),
					UI.Text({
						Name = "Below",
						Text = below,
						Style = "small",
						Muted = true,
						Align = "left",
						Position = UDim2.fromOffset(40, 21),
						Size = UDim2.new(1, -40, 0, 32),
					}),
				},
			})
		end

		local function build(line: string)
			-- What was last seen: the panel outlives a change of the team by a moment.
			local known: any = Live.Untrack(function()
				return Starbirth:Preview(line)
			end)
			local now = Live.Map(function()
				known = Starbirth:Preview(line) or known
				return known
			end)
			local first = known
			local form = Laws.form(first.kg)
			local function why(): any
				local preview = now()
				if preview.ready then
					return false
				elseif preview.reason == "too_light" then
					return { "She has to weigh %s first.", Text.weight(Laws.starReadyKg(preview.rank - 1)) }
				elseif preview.reason == "others_light" then
					return { "Her friends need %s more to lift her.", Text.weight(preview.missing.others) }
				end
				return "She has to stand on the ramp first."
			end
			return UI.Panel({
				Name = "Panel",
				Title = { "%s and the stars", Starbirth:NameOf(line) },
				Icon = "star",
				Scroll = false,
				Main = {
					UI.Button({
						Name = "LetHerFly",
						Text = "Let her fly",
						Icon = "star",
						Kind = "main",
						Wants = function()
							return now().ready
						end,
						Off = why,
						Do = function()
							ctx.Router:Close("Birth")
							Starbirth:Go(line)
						end,
					}),
				},
				Note = function()
					local reason = why()
					if not reason then
						return UI.Text({
							Name = "Stays",
							Text = "Her name, her coats and her heart stay as they are.",
							Style = "small",
							Align = "left",
							Size = UDim2.new(1, 0, 0, 36),
						})
					end
					return UI.Bar({
						Name = "Missing",
						Value = function()
							local preview = now()
							local floor = Laws.starReadyKg(preview.rank - 1)
							if preview.missing.her > 0 then
								return preview.kg / floor
							end
							local need = math.max(preview.kg, floor)
							return math.min(1, preview.others / need)
						end,
						Kind = "good",
						Icon = if known.missing.her > 0 then "paw" else "friends",
						Text = reason,
						Tall = 30,
						Size = UDim2.new(1, -8, 0, 30),
					})
				end,
				Children = {
					UI.Row({
						Gap = 10,
						Position = UDim2.fromOffset(0, 0),
						Size = UDim2.new(1, 0, 1, -62),
						Children = {
							UI.Portrait({
								Name = "Now",
								Pet = { line = line, form = form },
								Size = 100,
								LayoutOrder = 1,
								Text = function()
									return Text.weight(now().kg)
								end,
								Raw = true,
							}),
							arrow(2),
							picture(line, 104),
							arrow(4),
							UI.Portrait({
								Name = "Then",
								Pet = { line = line, form = 1 },
								Size = 92,
								LayoutOrder = 5,
								Text = Text.weight(Laws.NEWBORN_KG),
								Raw = true,
							}),
						},
					}),
					fact(0, 0.3, "flag", function()
						local metres = now().metres
						return Text.height(metres.before) .. " > " .. Text.height(metres.after)
					end, "Your next jump will be lower."),
					fact(0.3, 0.32, "clock", function()
						local back = now().back
						return if back.flights
							then UI.Say("About %s flights", tostring(back.flights))
							else UI.Say("%s stars", Text.stars(back.stars))
					end, "Then she is as heavy as today."),
					fact(0.62, 0.38, "star", function()
						return UI.Say("She grows %s times as fast", tostring(now().times))
					end, "For good, from every star."),
				},
			})
		end

		return {
			Root = root,
			Open = function(params: any)
				local line = params and params.line
				if stop then
					stop()
					stop = nil
				end
				if
					not Pets
					or not line
					or not Live.Untrack(function()
						return Starbirth:Preview(line)
					end)
				then
					ctx.Router:Close("Birth")
					return
				end
				stop = UI.Mount(root, function()
					return build(line)
				end)
			end,
			Close = function()
				if stop then
					stop()
					stop = nil
				end
			end,
		}
	end,
}
