--[[
	King: King Pudding from the Sugar Kingdom, out for a walk. His body is the one of the dream (systems/world_sugar); this file only lets him
	hop, listen and laugh.

		King.Names() -> { recipe }         what he is made of
		King.new(ctx, scale) -> figure
		figure:Pose(foot, how)             foot: where he stands, front +z. how = { now, mood, squash, share = of his wish, hop, bare = without cherry }
		figure:Destroy()
]]

local Dream = require(game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldSugar.King)

local King = {}
King.__index = King

function King.Names(): { string }
	return {
		"sugar/king",
		"sugar/king_stern",
		"sugar/king_laugh",
		"sugar/king_crown",
		"sugar/king_arm",
		"sugar/king_sceptre",
		"sugar/king_plate",
		"sugar/cherry",
	}
end

function King.new(ctx: any, scale: number): any
	local self = setmetatable({ ctx = ctx, things = {} }, King)
	-- What his own file asks a place of the tower for.
	self.king = Dream.New({
		At = function()
			return CFrame.new(0, -4000, 0)
		end,
		Put = function(_, name: string, at: CFrame, o: any)
			local thing = ctx.World.Kit:Put(name, at, { scale = o.scale })
			table.insert(self.things, thing)
			return thing, ctx.World.Life:Add(thing, { far = 4000 })
		end,
	}, scale)
	return self
end

function King:Pose(foot: CFrame, how: any)
	local now, mood = how.now, how.mood
	local happy = mood == "glad" or mood == "joy" or mood == "goes"
	local wobble = if mood == "joy" then 0.7 elseif happy then 0.5 else 0.14 + 0.6 * how.share
	local wave = now * 5.6
	Dream.Pose(self.king, foot, {
		squash = how.squash * (1 + 0.07 * wobble * math.sin(wave * 2)),
		lean = 0.13 * wobble * math.sin(wave),
		turn = 0.09 * math.sin(now * 0.7),
		look = if happy or how.share > 0.55 then "laugh" else "stern",
		left = if happy
			then 1.5 + 0.4 * math.sin(wave)
			else (how.open or 0) * 0.9 + 0.35 + 0.5 * wobble * math.sin(wave),
		right = if happy
			then 1.5 - 0.4 * math.sin(wave)
			else (how.open or 0) * 0.9 + 0.7 + 0.4 * wobble * math.sin(wave + 1),
		hop = how.hop,
		cherry = not how.bare,
	})
end

function King:Destroy()
	for _, thing in self.things do
		self.ctx.World.Kit:Drop(thing)
	end
end

return King
