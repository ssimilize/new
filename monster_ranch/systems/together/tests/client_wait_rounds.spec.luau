-- The games of the plaza again and again on one phone, in Spanish and Portuguese: nothing stays behind, no word is missing.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")(t)
	local Spots, Config = t.Shared("Together", "Spots"), t.Shared("Together", "Config")
	local CFrame, Vector3 = t.Roblox.CFrame, t.Roblox.Vector3
	local FRAME = 1 / 15

	describe("For those who wait, ten rounds", function()
		for _, language in { "es-mx", "pt-br" } do
			it("leaves nothing behind, " .. language, function()
				local h, players, c = Phone.world(3, Phone.QUARTER + 40, { localeId = language })
				-- Somebody stands about: bubble tag is offered in company only.
				c.character:PivotTo(Spots.PLAZA * CFrame.new(0, 3, 0))
				Phone.see(c, { player = players[2], character = c.character })
				local function stand(at: any)
					c.character:PivotTo(Spots.PLAZA * CFrame.new(at + Vector3.new(0, 3, 0)))
					c:Advance(0.5, FRAME)
				end
				local function press(name: string)
					local button = Phone.button(c, name)
					assert(button, "no button " .. name)
					c:Click(button)
				end
				local function round()
					stand(Spots.CIRCLE + Vector3.new(0, 0, 10))
					press("Sit")
					c:Advance(0.5, FRAME)
					press("Sit")
					stand(Spots.TOWER + Vector3.new(0, 0, -11))
					h:Call(players[2], "Together.Stack", { line = "budling", x = 0 })
					press("Stack")
					c:Advance(0.8, FRAME)
					press("LetGo")
					c:Advance(1.5, FRAME)
					h:Invoke(players[3], "Together.Stack", { line = "budling", x = 100 })
					press("BubbleTag")
					h:Call(players[2], "Together.Tag", { on = true })
					c:Advance(2, FRAME)
					press("BubbleTag")
					h:Call(players[2], "Together.Tag", { on = false })
					h:Leave(players[3])
					players[3] = h:Join()
					h:System("Pets"):Welcome(players[3], "budling")
					c:Advance(Config.TOWER_FELL + 1, FRAME)
				end
				local function count(): number
					-- The pets of who built climb down, the last toast is gone.
					c:Advance(9, FRAME)
					local n = 0
					for _, thing in c.world.workspace:FindFirstChild("Together"):GetChildren() do
						-- The sign with the best tower comes with the first one and stays. Signs with names: contents may change.
						n += if thing.Name == "Tag" or thing.Name == "Plate" then 0 else 1
					end
					return n
				end
				round()
				h:Leave(players[2])
				players[2] = h:Join()
				h:System("Pets"):Welcome(players[2], "budling")
				local before = count()
				for _ = 1, 9 do
					round()
				end
				h:Advance(Config.TOWER_IDLE + 5)
				expect(count()).toBe(before)
				local gaps
				c.world:Run(function()
					gaps = c.kernel.Core.UI.Gaps()
				end)
				expect(gaps).toEqual({})
				expect(c:Problems()).toEqual({})
				-- The quietest of three: other programs on the PC only ever make it slower.
				local cost = math.huge
				for _ = 1, 3 do
					cost = math.min(cost, c:Costs(1, 1 / 60)["Together.Friends"].average)
				end
				expect(math.max(cost, 0.8)).toBe(0.8)
			end)
		end
	end)
end
