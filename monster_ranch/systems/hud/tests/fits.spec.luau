-- The one dark hole on the ladder says what would fill it (NUMBERS.md 22.7).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("What fills the dark hole", function()
		local function what(state): string?
			local Fits = t.Shared("Hud", "Fits")
			local whole =
				{ grants = { step_3 = true, pages_25 = true }, pages = 30, step = 3, wins = 6, egg = false }
			for name, value in state or {} do
				whole[name] = value
			end
			return Fits.what(whole)
		end

		it("shows what is nearest of all that still gives a light", function()
			expect(what({ pages = 44 })).toBe("book") -- day seven: six pages to go, four steps, three wins
			expect(what({ pages = 49, egg = true })).toBe("egg")
			expect(what({ pages = 49, egg = false })).toBe("book")
			expect(what({ pages = 30, step = 6 })).toBe("flame") -- one step at home, twenty pages
			expect(what({ pages = 30, wins = 8 })).toBe("crown")
			local all = {}
			for reason in t.Content("Big").GRANTS do
				all[reason] = true
			end
			expect(what({ grants = all })).toBeNil()
		end)

		it("stands on the ladder only while exactly one light is missing for the next body", function()
			local h = t.TestKernel.new({ systems = {} })
			local p = h:Join()
			local c = t.ClientHarness.new(
				h,
				p,
				{ clients = { "hud" }, viewport = t.Roblox.Vector2.new(568, 320), touch = true }
			)
			c:Advance(1)
			local Hud = c.kernel:Get("Hud")
			local Live = c:require(c.world.game:GetService("ReplicatedStorage").Packages.Live)
			local size, free = Live.Value(2), Live.Value(4) -- seven lights; a hill wants eight
			Hud:Put("ladder", function(info)
				return Hud.Kit.Ladder({ Line = "cometkit", Size = size, Free = free, Centre = info.centre })
			end)
			c:Advance(1.5)
			local ladder = Hud:Find("ladder")
			local function shown(): any
				c:Advance(0.3)
				return ladder:FindFirstChild("Fits", true)
			end
			-- the hud has said it from the save already; here the spec says it itself
			Hud.Kit.Fits(nil)
			expect(shown()).toBeNil()
			Hud.Kit.Fits({ icon = "book", pool = 7 })
			local hint = shown()
			expect(hint ~= nil).toBe(true)
			local hole = ladder:FindFirstChild("Light8", true)
			expect({ hint.Position.X.Offset, hint.Position.Y.Offset }).toEqual({
				hole.Position.X.Offset,
				hole.Position.Y.Offset,
			})
			expect(hint:IsA("GuiButton")).toBe(false)
			free(3) -- two missing
			expect(shown()).toBeNil()
			free(5) -- none
			expect(shown()).toBeNil()
			free(4)
			Hud.Kit.Fits({ icon = "book", pool = 8 }) -- she has eight, one is only lent out
			expect(shown()).toBeNil()
			expect(c:Problems()).toEqual({})
		end)
	end)
end
