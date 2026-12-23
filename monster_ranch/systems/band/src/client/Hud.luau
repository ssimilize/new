--[[
	Hud: near the stage one button to it, and while conducting how wild it is, the row of good beats, and what to do next.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local Config = require(ReplicatedStorage.Systems.Band.Config)

return function(ctx: any, Band: any, lead: any, near: any)
	local UI = ctx.UI

	ctx.Bin:Add(UI.Hud:Add({
		id = "band_button",
		slot = "topRight",
		order = 8,
		build = function()
			return UI.Round({
				Icon = "music",
				Name = "Band",
				Text = "Band",
				Named = true,
				Visible = near,
				Do = function()
					Band:Open()
				end,
			})
		end,
	}))

	ctx.Bin:Add(UI.Hud:Add({
		id = "band_lead",
		slot = "bottom",
		order = 6,
		build = function()
			return UI.Make("Frame", {
				Name = "LeadPlace",
				BackgroundTransparency = 1,
				Size = function()
					return if lead.On() then UDim2.fromOffset(340, 104) else UDim2.fromOffset(0, 0)
				end,
				Children = function()
					if not lead.On() then
						return nil
					end
					return {
						UI.Text({
							Text = function()
								local bars = lead.Bars()
								return if bars
									then { "Recording: %s", tostring(bars) }
									else "Tap on the beat, slide for loud and soft"
							end,
							Style = "body",
							On = "sky",
							Position = UDim2.fromOffset(-40, 0),
							Size = UDim2.new(1, 80, 0, 24),
						}),
						UI.Bar({
							Name = "Energy",
							Value = function()
								return lead.E() / Config.WILD
							end,
							Icon = "flame",
							Kind = function()
								return if lead.E() >= 9 then "bad" else "good"
							end,
							Position = UDim2.fromOffset(74, 46),
							Size = UDim2.fromOffset(192, 26),
						}),
						UI.Text({
							Raw = true,
							Text = function()
								local row = lead.Row()
								return if row > 1 then "×" .. row else ""
							end,
							Style = "head",
							On = "sky",
							Position = UDim2.fromOffset(74, 74),
							Size = UDim2.fromOffset(192, 28),
						}),
						UI.Round({
							Name = "Record",
							Icon = "note",
							Text = "Record",
							Named = true,
							Kind = "bad",
							Size = 56,
							Position = UDim2.fromOffset(0, 30),
							Off = function()
								return lead.Bars() ~= nil
							end,
							Do = function()
								lead:Record()
							end,
						}),
						UI.Round({
							Name = "LeadDone",
							Icon = "check",
							Text = "Done",
							Named = true,
							Kind = "good",
							Size = 56,
							Position = UDim2.fromOffset(284, 30),
							Do = function()
								lead:End()
							end,
						}),
					}
				end,
			})
		end,
	}))
	return Live
end
