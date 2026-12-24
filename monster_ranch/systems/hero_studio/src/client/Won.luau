--[[
	Won: something new to wear has come, from a Hill, a champion, a friend, a dream. The card of the hud (Hud:Gift) shows her in it; one
	tap, and she has it on, wherever she is. Whoever lets it go finds the piece with a sparkle in the wardrobe.

		Won(ctx, own, { path })       own = the client module of HeroStudio
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage.Systems.HeroStudio
local Look = require(shared.Look)
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)

local Cloth = require(script.Parent.Cloth)
local Photo = require(script.Parent.Photo)

local MOST = 3 -- cards at a time; of more only the last ones are shown

-- On, in its own colours, and everybody sees it.
local function wear(ctx: any, own: any, row: any)
	local save = ctx.Store:Get("profile.HeroStudio")
	local look = Look.copy(Rules.look(save))
	look.wear[row.slot] = row.id
	if look.paint then
		look.paint[row.slot] = nil
	end
	own:Tried(row.path)
	task.spawn(function()
		ctx.Net:Request("Save", { outfit = save.on, code = Look.code(look) })
	end)
end

return function(ctx: any, own: any, paths: { string })
	local Hud, save = ctx:Get("Hud"), ctx.Store:Get("profile.HeroStudio")
	if not Hud or not save or not save.first then
		return -- who one is comes first; it sparkles then
	end
	local UI = Cloth(ctx)
	for i = math.max(1, #paths - MOST + 1), #paths do
		local row = Rows.ById[paths[i]]
		if row then
			Hud:Gift({
				Key = row.path,
				Text = row.name,
				Icon = "hanger",
				Art = function(side: number)
					local look = Rules.look(ctx.Store:Get("profile.HeroStudio"))
					return UI.Make("Frame", {
						Name = "Wall",
						Size = UDim2.fromOffset(side, side),
						BackgroundColor3 = Color3.fromRGB(158, 222, 206),
						ClipsDescendants = true,
						Children = {
							UI.Make("UICorner", { CornerRadius = UDim.new(0, 8) }),
							Photo.picture(UI, look, row.path),
						},
					})
				end,
				Do = function()
					wear(ctx, own, row)
				end,
			})
		end
	end
end
