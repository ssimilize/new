-- Nobody gets stuck without a finger: every page and every tray of the open world, walked through with a pad only and with keys only. It is
-- the real wheel, the real choice after a fight and the real blanket's button names, so whoever renames a button hears of it here.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local FRAME = 1 / 30
	-- a page that is there only for its own moment: name of the page = why it is not opened here
	local LEFT_OUT = { ["HeroStudio.Unpack"] = "opens itself after a parcel, its button is a press anywhere" }

	local function start(touch: boolean?)
		local h = t.TestKernel.new({ systems = { "big", "bag", "friends", "hero_studio", "settings" } })
		local p = h:Join()
		local id = h:System("Friends")
			:Join(p, { line = "staticat", stuff = "ink", way = "giveBack", start = 1 })
		local c = t.ClientHarness.new(h, p, {
			set = "wild",
			clients = { "big", "bag", "friends", "hud", "hero", "hold", "hero_studio", "settings" },
			viewport = t.Roblox.Vector2.new(844, 390),
			touch = touch,
		})
		c:Advance(2, FRAME)
		return c, c.kernel:Get("Hud"), id or "m1"
	end

	local function pages(c): { string }
		local names = {}
		for name in c.kernel.Router._entries do
			if not LEFT_OUT[name] then
				table.insert(names, name)
			end
		end
		table.sort(names)
		return names
	end

	local function walk(c, id: string, press: string, chosen: boolean): { string }
		local stuck = {}
		local Router = c.kernel.Router
		for _, name in pages(c) do
			Router:Open(name, { id = id, land = "toon" })
			c:Advance(1.4, FRAME)
			if not Router:IsOpen(name) then
				table.insert(stuck, name .. " does not open")
			else
				local at = c:Selected()
				-- a page that is no page (the photo, her own room) has a hand of its own on the pad
				if
					chosen
					and Router:Current() == name
					and not (at and at:IsDescendantOf(Router:Root(name)))
				then
					table.insert(stuck, name .. " chooses nothing")
				end
				for _ = 1, 3 do -- a page inside a page goes back one step at a time
					if Router:IsOpen(name) then
						c:Press(press)
						c:Advance(0.8, FRAME)
					end
				end
				if Router:IsOpen(name) then
					table.insert(stuck, name .. " does not close with " .. press)
					Router:Close(name)
					c:Advance(0.8, FRAME)
				end
			end
		end
		return stuck
	end

	describe("Without a finger", function()
		it("with a pad: every page", function()
			local c, _, id = start()
			c:UseGamepad(true)
			expect(walk(c, id, "ButtonB", true)).toEqual({})
		end)

		it("with keys: every page", function()
			local c, _, id = start(false)
			expect(walk(c, id, "Backspace", false)).toEqual({})
		end)

		it("the ring of feelings: opens, has the first one chosen, closes", function()
			for _, pad in { true, false } do
				local c, Hud = start(if pad then nil else false)
				c:UseGamepad(pad)
				if not pad then
					c:Press("G")
				else
					c:Press("ButtonR3")
				end
				c:Advance(0.8, FRAME)
				local ring = Hud:Find("feel")
				expect(ring ~= nil).toBe(true)
				if pad then
					expect(c:Selected():IsDescendantOf(ring)).toBe(true)
				end
				c:Press(if pad then "ButtonB" else "G")
				c:Advance(0.4, FRAME)
				expect(Hud:Find("feel")).toBeNil()
				expect(c:Selected()).toBeNil()
			end
		end)

		it("after a won fight: the kind answer is chosen, and B gives it too", function()
			for _, press in { "ButtonA", "ButtonB" } do
				local c, Hud = start()
				c:UseGamepad(true)
				local said = {}
				local Choice = c:require(c.systems.Hold.Choice)
				local choice = Choice.new(
					c.kernel:Get("Hold") and c.kernel._systems.Hold.ctx or c.kernel._systems.Hud.ctx,
					{ hearts = 1, need = 3, lights = 3, line = "staticat", size = 1 },
					{
						Give = function(back)
							table.insert(said, back)
						end,
						Treat = function() end,
					}
				)
				choice:Ask(nil)
				c:Advance(1.6, FRAME)
				expect(c:Selected() and c:Selected().Name).toBe("Back")
				c:Press("DPadLeft")
				expect(c:Selected().Name).toBe("Keep")
				c:Press("DPadRight")
				c:Press(press)
				expect(said).toEqual({ true })
				choice:Destroy()
				c:Advance(0.3, FRAME)
				expect(Hud:Find("ring")).toBeNil()
				expect(c:Selected()).toBeNil()
			end
		end)
	end)
end
