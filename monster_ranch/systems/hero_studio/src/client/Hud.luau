--[[
	Hud: one button on the ranch for all of it. Gulp's hanger; around it a ring that says how near the wish is; a gift with a
	number when parcels wait. A tap opens the parcels first, then the studio.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage.Systems.HeroStudio
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)
local Calendar = require(game:GetService("ReplicatedStorage").Content.Calendar)
local Slots = require(shared.Slots)

return function(ctx: any): () -> ()
	local UI = ctx.UI
	return UI.Hud:Add({
		id = "hero_studio",
		slot = "left",
		order = 5,
		modes = { "ranch" },
		build = function()
			local save = ctx:Use("profile.HeroStudio")
			local function parcels(): number
				local now = save()
				return if now then #now.bag else 0
			end
			local function wish(): any
				local now = save()
				return now and now.wish and Rows.ById[now.wish]
			end
			return UI.Make("Frame", {
				Name = "HeroStudioPlace",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(52, 52),
				-- The opening asks who somebody is; whoever slipped past it is asked by this button after the first jump.
				Visible = function()
					local now = save()
					return now ~= nil and (now.first or now.throws > 0 or #now.bag > 0)
				end,
				Children = {
					function()
						if not wish() or parcels() > 0 then
							return nil
						end
						return UI.Ring({
							Value = function()
								local decor = ctx:Get("Decor")
								local now = save()
								return if now
									then (Rules.wish(
										now,
										if decor then decor:Hearts() else 0,
										Calendar.day(ctx:Now())
									))
									else 0
							end,
							Size = 52,
						})
					end,
					UI.Round({
						Name = "HeroStudioButton",
						Icon = function()
							local row = wish()
							return if parcels() > 0
								then "gift"
								elseif row then Slots.ById[row.slot].icon
								else "hanger"
						end,
						Kind = function()
							return if parcels() > 0 then "main" else "soft"
						end,
						Size = 44,
						Text = "Wardrobe",
						Badge = function()
							local n = parcels()
							return if n > 0 then n else nil
						end,
						Wants = function()
							return parcels() > 0
						end,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Do = function()
							local now = ctx.Store:Get("profile.HeroStudio")
							if now and not now.first then
								ctx:Get("HeroStudio"):First()
							elseif now and #now.bag > 0 then
								ctx.Router:Open("Unpack")
							else
								ctx:Get("HeroStudio"):Open()
							end
						end,
					}),
				},
			})
		end,
	})
end
