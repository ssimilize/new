-- Milestones, client: a thing comes onto the shelf when the player has time to see it, the book by hand, a code, nothing left over.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector2 = t.Roblox.Vector2
	local FRAME = 1 / 30
	local SERVER = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "milestones" }

	local function start(options: any?): any
		local o = options or {}
		local h = o.h or t.TestKernel.new({ systems = SERVER })
		local p = o.p or h:Join()
		if o.prepare then
			o.prepare(h, p)
			p = h:Rejoin(p, 5)
			h:Advance(3)
		end
		local c = t.ClientHarness.new(h, p, {
			clients = o.clients or { "milestones" },
			viewport = o.viewport or Vector2.new(568, 320),
			touch = true,
			network = o.network,
			localeId = o.localeId,
		})
		c:Advance(2.5, FRAME)
		local w = { h = h, p = p, c = c, Router = c.kernel.Router }
		function w.find(name: string): any
			return c.playerGui:FindFirstChild(name, true)
		end
		function w.click(name: string)
			c:Click(w.find(name))
			c:Advance(0.6, FRAME)
		end
		-- How many cups stand on the shelf of a plot.
		function w.cups(folder: any?): number
			local count = 0
			for _, thing in (folder or c.world.workspace:FindFirstChild("Medals")):GetChildren() do
				if string.find(thing.Name, "mile_cup") then
					count += 1
				end
			end
			return count
		end
		return w
	end
	local function two(h: any, p: any)
		h:System("Pets"):Welcome(p, "staticat")
		h:System("Pets"):Welcome(p, "budling")
	end

	describe("Milestones client", function()
		it("what is there already lies there without a word, something new drops in and is named", function()
			local w = start({ prepare = two })
			expect(w.cups()).toBe(1)
			expect(w.find("Toast")).toBeNil()
			w.h:Section(w.p, "Milestones").count.wishes = 1
			w.h.kernel.Bus:Publish("Pets.Changed", w.p, { what = "fed" })
			w.c:Advance(3.2, FRAME)
			expect(w.cups()).toBe(2)
			expect(w.c:HasText("Wishes granted: 1")).toBe(true)
			expect(w.c.kernel:Get("Milestones"):MoreNew()).toBe(true)
			w.c:Advance(5, FRAME)
			expect(w.c:Problems()).toEqual({})
		end)

		it("it waits as long as a page is open or a flight goes on", function()
			local w = start({ prepare = two })
			w.Router:Open("Milestones.Book")
			w.h:Section(w.p, "Milestones").count.wishes = 1
			w.h.kernel.Bus:Publish("Pets.Changed", w.p, { what = "fed" })
			w.c:Advance(6, FRAME)
			expect(w.cups()).toBe(1)
			w.Router:Close()
			w.c.kernel.Core.UI.Hud:Mode("flight")
			w.c:Advance(4, FRAME)
			expect(w.cups()).toBe(1)
			w.c.kernel.Core.UI.Hud:Mode("ranch")
			w.c:Advance(4, FRAME)
			expect(w.cups()).toBe(2)
		end)

		it("the book: in, a family, back, codes, a present", function()
			local w = start({ prepare = two })
			w.c.kernel:Get("Milestones"):OpenMore()
			w.c:Advance(0.8, FRAME)
			expect(w.Router:Current()).toBe("Milestones.Book")
			expect(w.c.kernel:Get("Milestones"):MoreNew()).toBe(false)
			w.click("Tile_family")
			expect(w.find("Coin_lines6") ~= nil).toBe(true)
			expect(w.c:HasText("Kinds of pets: 5")).toBe(true)
			w.click("Back")
			w.click("Tile_codes")
			w.find("CodeBox").Text = "wrong one"
			w.c:Advance(0.2, FRAME)
			w.click("Send")
			expect(w.h:System("Decor"):Count(w.p, "toon_box")).toBe(0)
			w.c:Advance(2, FRAME)
			w.find("CodeBox").Text = "see saw"
			w.c:Advance(0.2, FRAME)
			w.click("Send")
			expect(w.h:System("Decor"):Count(w.p, "toon_box")).toBe(1)
			expect(w.c:HasText("A present for your ranch!")).toBe(true)
			expect(w.find("CodeBox").Text).toBe("") -- ready for the next one
			expect(w.c:Problems()).toEqual({})
		end)

		it("in Spanish and Portuguese no word is missing on any page", function()
			for _, locale in { "es-mx", "pt-br" } do
				local w = start({ prepare = two, localeId = locale })
				w.Router:Open("Milestones.Book")
				w.c:Advance(0.8, FRAME)
				for _, family in t.Shared("Milestones", "Medals").List do
					w.click("Tile_" .. family.id)
					w.click("Back")
				end
				w.click("Tile_codes")
				expect(w.c.kernel.Core.UI.Gaps()).toEqual({})
			end
		end)

		it("the shelf of a neighbour comes and goes with them", function()
			local h = t.TestKernel.new({ systems = SERVER })
			local p, q = h:Join(), h:Join()
			two(h, q)
			h:Advance(8)
			local w = start({ h = h, p = p })
			local plot = t.Content("Sky").plot(h:System("Ranch"):PlotOf(q))
			w.c.character:PivotTo(plot)
			w.c:Advance(3, FRAME)
			local shelves = 0
			for _, folder in w.c.world.workspace:GetChildren() do
				shelves += if folder.Name == "Medals" then 1 else 0
			end
			expect(shelves).toBe(2)
			h:Leave(q)
			w.c:Advance(4, FRAME)
			shelves = 0
			for _, folder in w.c.world.workspace:GetChildren() do
				shelves += if folder.Name == "Medals" then 1 else 0
			end
			expect(shelves).toBe(1)
		end)

		it("ten rounds through the book leave nothing behind", function()
			local w = start({ prepare = two })
			local function round()
				w.Router:Open("Milestones.Book")
				w.c:Advance(0.6, FRAME)
				w.click("Tile_flight")
				w.click("Back")
				w.Router:Close()
				w.c:Advance(1, FRAME)
			end
			round()
			local before = #w.c.playerGui:GetDescendants() + #w.c.world.workspace:GetDescendants()
			for _ = 1, 10 do
				round()
			end
			local after = #w.c.playerGui:GetDescendants() + #w.c.world.workspace:GetDescendants()
			expect(after <= before + 2).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)
	end)
end
