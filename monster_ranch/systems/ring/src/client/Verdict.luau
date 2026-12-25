--[[
	Verdict: the only words of a fight, at its end. A woven label says who has won, a smaller one what follows from it, and where one
	may try it again at once there is one button.

		Verdict.says(how, name, row) -> { Text, Then?, Icon?, Again }      pure; how = "won" | "lost" | "both" | "bored" | "gone"
		local off, hush = Verdict.show(ctx, says, again)                   on the glass; again() = she has pressed; hush() = the words
		                                                                   go, the button stays: now something else is told
		Verdict.name(row) -> string                                        whoever stands on the other side
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Lines = require(ReplicatedStorage.Content.Lines)

local Verdict = {}

local BIG, SMALL = 20, 12 -- points, the letters
local WIDE, GAP = 440, 48

function Verdict.name(row: any): any
	local foe = row.foe
	local other = foe.user and Players:GetPlayerByUserId(foe.user)
	local line = Lines.ById[foe.line]
	return other and other.DisplayName or foe.name or line and line.name or foe.line
end

function Verdict.says(how: string, name: string, row: any): any
	local again = row.again == true
	if how == "won" then
		local holds = row.kind == "wild"
		return {
			Text = "You win!",
			Icon = "star",
			Then = if holds then "Now you may hold it." else nil,
			ThenIcon = "hand",
			Again = false,
		}
	elseif how == "lost" then
		-- Both may be of one kind: then only the word tells hers from the other one.
		return {
			Text = { if row.kind == "wild" then "The wild %s wins!" else "%s wins!", name },
			Again = again,
		}
	elseif how == "both" then
		return { Text = "It is a tie!", Then = "You both laugh.", Again = again }
	elseif how == "bored" then
		return {
			Text = { "%s has gone off to play.", name },
			Then = "It waited for you a long time.",
			ThenIcon = "clock",
			Again = again,
		}
	end
	return { Text = { "%s has left.", name }, Again = false }
end

function Verdict.show(ctx: any, says: any, again: () -> ()): (() -> (), () -> ())
	local Hud = ctx:Get("Hud")
	if not (Hud and Hud.Put) then
		return function() end, function() end
	end
	local Kit, Make = Hud.Kit, ctx.UI.Make
	local function has(icon: string?): string?
		return if icon and Kit.Has(icon) then icon else nil
	end
	local backs = {
		Hud:Put("toast", function()
			local children = {
				Kit.Label({
					Name = "Who",
					Text = says.Text,
					Icon = has(says.Icon),
					Tall = BIG,
					Most = WIDE,
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.fromScale(0.5, 0),
				}),
			}
			if says.Then then
				table.insert(
					children,
					Kit.Label({
						Name = "Then",
						Text = says.Then,
						Icon = has(says.ThenIcon),
						Tall = SMALL,
						Most = WIDE,
						Seed = 2,
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.new(0.5, 0, 0, GAP),
					})
				)
			end
			return Make("Frame", {
				Name = "Verdict",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(WIDE, GAP + 32),
				Children = children,
			})
		end),
	}
	if says.Again then
		table.insert(
			backs,
			Hud:Put("ring", function()
				return Kit.Button({ Name = "Again", Text = "Again", Icon = "ring", Width = 150, Do = again })
			end)
		)
	end
	return function()
		for _, back in backs do
			back()
		end
		table.clear(backs)
	end, function()
		local words = table.remove(backs, 1)
		if words then
			words()
		end
	end
end

return Verdict
