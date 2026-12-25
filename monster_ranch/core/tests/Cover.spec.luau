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
					["en-us"] = "Mama Mountain is waking up...",
					["es-mx"] = "Mamá Montaña se está despertando...",
					["pt-br"] = "A Mamãe Montanha está acordando...",
					["de-de"] = "Mama Mountain is waking up...",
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
				expect({ cover(c).Fur.BackgroundTransparency, first:GetAttribute("Covered") }).toEqual({
					0,
					true,
				})
				c:Advance(0.3, 1 / 60)
				expect(first:GetAttribute("Covered")).toBe(false)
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
			expect({ cover(c) == nil, first:GetAttribute("Covered") }).toEqual({ true, false })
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

		it(
			"shares a frame: a part for everybody, all of it for who makes the others wait, a fixed one for what she looks at",
			function()
				local c = start({ boot = true })
				local Cover = c:require(c.core.Cover)
				c.world.game:GetService("ReplicatedFirst"):SetAttribute("Covered", nil)
				local clock = 0
				Cover.Clock = function()
					return clock
				end
				local function takes(dt: number, open: () -> () -> boolean): number
					Cover.Frame(dt)
					local more, steps = open(), 0
					repeat
						clock += 0.0001
						steps += 1
					until not more()
					return steps / 10 -- milliseconds
				end
				local function near(a: number, b: number)
					expect(math.abs(a - b) <= 0.11).toBe(true)
				end
				near(
					takes(1 / 30, function()
						return Cover.Work(0.003)
					end),
					1.4
				)
				near(
					takes(1 / 30, function()
						return Cover.Work(0.003, 0.012, true)
					end),
					2
				)
				near(
					takes(1 / 30, function()
						return Cover.Now(0.004, 0.012)
					end),
					4
				)
				near(
					takes(1 / 60, function()
						return Cover.Now(0.004, 0.012)
					end),
					4
				)
			end
		)

		it("a hundred plain things become real over several frames, faster behind the cover", function()
			t.Loader.mount("core/tests/fixtures")
			local function frames(closed: boolean): (number, number)
				local h = t.TestKernel.new({ systems = {} })
				local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
				-- A clock that runs while something is cloned: a tenth of a millisecond at every look.
				local extra, real = 0, c.globals.os.clock
				c.globals.os = setmetatable({
					clock = function()
						extra += 0.0001
						return real() + extra
					end,
				}, { __index = c.globals.os })
				c:Boot()
				-- Without the opening boot/client has said Ready by now; here she still sleeps.
				local first = c.world.game:GetService("ReplicatedFirst")
				first:SetAttribute("Ready", nil)
				first:SetAttribute("Covered", closed)
				local Kit = c.kernel.Core.World.Kit
				local list = {}
				for i = 1, 100 do
					list[i] = Kit:Put("foil/fx_lamp", c.globals.CFrame.new(i * 4, 0, 0))
				end
				local took, most, before = 0, 0, 0
				for _ = 1, 600 do
					c.world:Frame(1 / 60)
					local now = 0
					for _, one in list do
						now += if one:FindFirstChildWhichIsA("MeshPart") then 1 else 0
					end
					if now > before then
						took += 1
						most = math.max(most, now - before)
						before = now
					end
				end
				expect(before).toBe(100)
				expect(#Kit._changing).toBe(0)
				return took, most
			end
			local open, most = frames(false)
			local closed = frames(true)
			expect({ open >= 4, most <= 40, closed < open }).toEqual({ true, true, true })
		end)
	end)
end
