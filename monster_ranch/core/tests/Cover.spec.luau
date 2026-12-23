-- The cover of the first seconds (boot/first/Cover): there from the first frame, gone when the game says so, and nobody can
-- be locked in behind it.
local fs = require("@lune/fs")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	-- Only the engine and the cover; nothing of the game has arrived.
	local function start(options: any?)
		local more = options or {}
		local h = t.TestKernel.new({ systems = more.systems or {} })
		local c = t.ClientHarness.new(h, h:Join(), {
			cover = true,
			noBoot = more.boot ~= true,
			localeId = more.localeId,
			viewport = more.viewport,
		})
		local first = c.world.game:GetService("ReplicatedFirst")
		return c, first
	end
	local function cover(c): any
		return c.playerGui:FindFirstChild("Cover")
	end
	local function word(c): string?
		local label = cover(c) and cover(c):FindFirstChild("Word")
		return label and label.TextTransparency < 0.5 and label.Text or nil
	end
	local function lid(c): number
		return cover(c):FindFirstChild("Face", true).Eye.Room.Lid.Position.Y.Scale
	end

	describe("The cover", function()
		it("is there at once, over everything, without the grey one of Roblox and without a word", function()
			local c = start()
			expect(c.world.log.ownLoadingScreen).toBe(true)
			local gui = cover(c)
			expect({ gui.Fur.BackgroundTransparency, gui.ResetOnSpawn, gui.ScreenInsets.Name }).toEqual({
				0,
				false,
				"None",
			})
			for _, other in c.playerGui:GetChildren() do
				expect(other == gui or other.DisplayOrder < gui.DisplayOrder).toBe(true)
			end
			c:Advance(5)
			expect(word(c)).toBeNil()
			expect(cover(c).Fur.BackgroundTransparency).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it("breathes with closed eyes", function()
			local c = start()
			local shut, places = lid(c), {}
			for _ = 1, 6 do
				c:Advance(0.8)
				places[cover(c).Face.Position.Y.Scale] = true
				expect(lid(c)).toBe(shut)
			end
			local count = 0
			for _ in places do
				count += 1
			end
			expect(count > 3).toBe(true)
		end)

		it("has one line for who waits longer than six seconds, in three languages", function()
			for locale, text in
				{
					["en-us"] = "Big Mama is waking up...",
					["es-mx"] = "Big Mama se está despertando...",
					["pt-br"] = "A Big Mama está acordando...",
					["de-de"] = "Big Mama is waking up...",
				}
			do
				local c = start({ localeId = locale })
				c:Advance(7)
				expect(word(c)).toBe(text)
			end
		end)

		it("opens her eyes when the game is ready, then the picture, and leaves nothing behind", function()
			for _, how in { "awake", "asleep" } do
				local c, first = start()
				c:Advance(2)
				local shut = lid(c)
				first:SetAttribute("Ready", how)
				c:Advance(0.25, 1 / 60)
				expect(lid(c) < shut - 0.3).toBe(true)
				expect({ cover(c).Fur.BackgroundTransparency, first:GetAttribute("Open") }).toEqual({ 0 })
				c:Advance(0.3, 1 / 60)
				expect(first:GetAttribute("Open")).toBe(true)
				if how == "asleep" then
					expect(math.abs(lid(c) - shut) < 0.01).toBe(true) -- she sleeps again before one sees her
				end
				c:Advance(0.5, 1 / 60)
				expect(cover(c)).toBeNil()
				expect(c:Problems()).toEqual({})
			end
		end)

		it("goes by itself after twenty seconds when the game never says a word", function()
			local c, first = start()
			c:Advance(19.5)
			expect(cover(c) ~= nil).toBe(true)
			c:Advance(1.8, 1 / 60)
			expect({ cover(c) == nil, first:GetAttribute("Open") }).toEqual({ true, true })
		end)

		it("goes when the game runs without the opening", function()
			local c = start({ boot = true })
			c:Advance(1.2, 1 / 60)
			expect(cover(c)).toBeNil()
		end)

		it("stays through a long frame without a jump in her eyes", function()
			local c, first = start()
			c:Advance(1)
			first:SetAttribute("Ready", "awake")
			c:Advance(0.5, 0.5) -- one frame of half a second: the work behind it
			expect(cover(c).Fur.BackgroundTransparency).toBe(0)
		end)

		it("needs nothing of ours and is small", function()
			local source = fs.readFile("boot/first/Cover.client.luau")
			expect(#source < 30000).toBe(true)
			for _, word in { "require", 'WaitForChild%("Packages', "rbxassetid", "ReplicatedStorage" } do
				expect(string.find(source, word)).toBeNil()
			end
		end)
	end)
end
