--[[
	Brings: a guest of the week has given a piece for the home (server: Hold.Held, Rules.brings): it hangs over her head for four seconds, large enough to
	see what it is and what it is sewn from, then it is in the bag.
]]

local replicated = game:GetService("ReplicatedStorage")
local Live = require(replicated.Packages.Live)
local Picture = require(replicated.Systems.Decor.World.Picture)

local Rows = require(script.Parent.World.Rows)

local SHOWN = 4 -- seconds

return function(ctx: any)
	local UI, close, turn = ctx.UI, nil :: any, 0
	local function shut()
		if close then
			close()
			close = nil
		end
	end
	ctx.Net:On("Brings", function(news)
		local character = ctx.Player.Character
		local root = character and character.PrimaryPart
		local row = Rows.get(news.recipe)
		if not root or not row then
			return
		end
		shut()
		turn += 1
		local mine = turn
		local _, stop = Live.Scope(function()
			return UI.Bubble({
				At = root,
				Up = 5,
				Kind = "paper",
				Size = Vector2.new(112, 112),
				Children = {
					Picture(ctx, news.recipe, {
						Row = row,
						Size = UDim2.fromOffset(96, 96),
						Position = UDim2.fromOffset(8, 8),
					}),
				},
			})
		end)
		close = stop
		ctx.Stage.Moment("hatch", root.Position, { size = 0.8, rarity = "rare" })
		task.delay(SHOWN, function()
			if turn == mine then
				shut()
			end
		end)
	end)
	ctx.Bin:Add(shut)
end
