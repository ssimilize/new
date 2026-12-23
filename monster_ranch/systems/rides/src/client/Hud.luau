--[[
	Hud: "Ride" beside a pet that can carry me, "Climb on" beside a friend on one, "Race" beside the sign with the snail;
	what she can do while I sit up there; the faces of the runners to cheer for.
]]

local replicated = game:GetService("ReplicatedStorage")
local Live = require(replicated.Packages.Live)

return function(ctx: any, Rides: any, rider: any, races: any)
	local UI = ctx.UI
	local live = Rides.Live

	ctx.Bin:Add(UI.Hud:Add({
		id = "rides_near",
		slot = "right",
		order = 4,
		build = function()
			return UI.Round({
				Icon = "paw",
				Name = "Ride",
				Text = function()
					return if live.Friend() then "Climb on" else "Ride"
				end,
				Named = true,
				Kind = "good",
				Size = 60,
				Visible = function()
					return rider.On() == nil and (live.Friend() ~= nil or live.Pet() ~= nil)
				end,
				Do = function()
					Rides:Ride()
				end,
			})
		end,
	}))

	ctx.Bin:Add(UI.Hud:Add({
		id = "rides_race",
		slot = "right",
		order = 5,
		build = function()
			return UI.Round({
				Icon = "flag",
				Name = "Race",
				Text = "Race",
				Named = true,
				Kind = "main",
				Size = 60,
				Visible = function()
					return live.Sign() and races.Now() == nil and rider.On() == nil
				end,
				Do = function()
					Rides:Race()
				end,
			})
		end,
	}))

	ctx.Bin:Add(UI.Hud:Add({
		id = "rides_ride",
		slot = "bottomRight",
		order = 9,
		build = function()
			return UI.Make("Frame", {
				Name = "RidePlace",
				BackgroundTransparency = 1,
				-- An empty place takes no room from the others.
				Size = function()
					return if rider.On() then UDim2.fromOffset(212, 128) else UDim2.fromOffset(0, 0)
				end,
				Children = function()
					local on = rider.On()
					if not on then
						return nil
					end
					return {
						on == "drive" and UI.Thumb({
							Name = "Hop",
							Icon = "jump",
							Text = "Hop",
							Size = 92,
							Kind = "main",
							AnchorPoint = Vector2.new(1, 1),
							Position = UDim2.fromScale(1, 1),
							Down = function()
								rider:Trick("hop")
							end,
						}),
						on == "drive" and UI.Round({
							Name = "Nap",
							Icon = "moon",
							Text = function()
								return if rider.Asleep() then "Wake up" else "Nap"
							end,
							Named = true,
							Size = 56,
							Position = UDim2.fromOffset(56, 52),
							Do = function()
								rider:Trick(if Live.Untrack(function()
										return rider.Asleep()
									end)
									then "wake"
									else "nap")
							end,
						}),
						UI.Round({
							Name = "GetOff",
							Icon = "home",
							Text = "Get off",
							Named = true,
							Kind = "soft",
							Size = 56,
							AnchorPoint = if on == "drive" then Vector2.zero else Vector2.new(1, 0),
							Position = if on == "drive"
								then UDim2.fromOffset(-14, 52)
								else UDim2.new(1, -8, 0, 52),
							Do = function()
								rider:End()
							end,
						}),
					}
				end,
			})
		end,
	}))

	ctx.Bin:Add(UI.Hud:Add({
		id = "rides_cheer",
		slot = "bottom",
		order = 5,
		build = function()
			return UI.Make("Frame", {
				Name = "CheerPlace",
				BackgroundTransparency = 1,
				Size = function()
					return if races.Now() then UDim2.fromOffset(290, 78) else UDim2.fromOffset(0, 0)
				end,
				Children = function()
					local now = races.Now()
					if not now then
						return nil
					end
					local out: { any } = {
						UI.Text({
							Text = "Cheer them on!",
							Style = "body",
							On = "sky",
							Size = UDim2.fromOffset(245, 22),
						}),
					}
					for lane, row in now.runners do
						table.insert(
							out,
							UI.Portrait({
								Name = "Cheer_" .. lane,
								Pet = { line = row.line, form = 1 },
								Size = 46,
								Position = UDim2.fromOffset((lane - 1) * 49, 24),
								Do = function()
									races:Cheer(lane)
								end,
							})
						)
					end
					return out
				end,
			})
		end,
	}))
end
