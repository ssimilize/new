-- Eggs, the phone: the sticker book.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Lines, Worlds = t.Content("Lines"), t.Content("Worlds")
	local Vector2, Enum = t.Roblox.Vector2, t.Roblox.Enum
	local nest = require("./Nest")(t)

	local function fine(w)
		expect(table.concat(w.c:Problems(), "\n")).toBe("")
	end
	local function open(w, place: number?)
		w.c.kernel.Router:Open("Eggs.Book", place and { place = place } or nil)
		w.c:Advance(0.8)
	end
	local function find(w, name: string)
		return w.c.playerGui:FindFirstChild(name, true)
	end
	local function close(w)
		w.c.kernel.Router:Close()
		w.c:Advance(0.5)
	end

	describe("Eggs client, the book", function()
		it("without a pet every page has four shadows and says where they hatch", function()
			local w = nest.start({ clients = { "eggs" } })
			w.c:Click(w.c.kernel.Core.UI.Hud:Find("eggs_book"))
			w.c:Advance(0.8)
			for rarity = 1, 4 do
				local slot = find(w, "Sticker" .. rarity)
				expect(slot:FindFirstChild("Hint", true) ~= nil).toBe(true)
			end
			expect(find(w, "Found"):FindFirstChild("Text", true).Text).toBe("0/36")
			expect(find(w, "Glow")).toBe(nil)
			fine(w)
		end)

		it("one line: her sticker, and a tap sends her to the player", function()
			local w = nest.start({ lines = { "staticat" } })
			open(w, 1)
			local visited
			local Pets = w.c.kernel:Get("Pets")
			local old = Pets.Visit
			Pets.Visit = function(_, line)
				visited = line
			end
			w.c:Click(find(w, "Missing_budling"))
			expect(visited).toBe(nil)
			w.c:Click(find(w, "Sheet"):FindFirstChild("Pet_staticat", true))
			w.c:Advance(0.5)
			Pets.Visit = old
			expect(visited).toBe("staticat")
			expect(w.c.kernel.Router:IsOpen("Eggs.Book")).toBe(false)
			fine(w)
		end)

		it(
			"all 36: every page glows, in the craft of its world, and the interface is itself again afterwards",
			function()
				local lines = {}
				for _, line in Lines.List do
					table.insert(lines, line.id)
				end
				local w = nest.start({ lines = lines, clients = { "eggs" } })
				local UI = w.c.kernel.Core.UI
				open(w, 1)
				for place, world in Worlds.List do
					w.c:Click(find(w, "Page" .. place))
					w.c:Advance(0.5)
					expect(find(w, "World_" .. world.id) ~= nil).toBe(true)
					expect({ place, find(w, "Glow") ~= nil }).toEqual({ place, true })
					expect(UI.Skin()).toBe(world.id)
				end
				close(w)
				expect(UI.Skin()).toBe("toon")
				fine(w)
			end
		)

		it("turns with a swipe, with the shoulder buttons and with the arrow keys", function()
			local w = nest.start({ lines = { "staticat" }, clients = { "eggs" } })
			open(w, 1)
			local gui = find(w, "Missing_inklet")
			local at = gui.AbsolutePosition + gui.AbsoluteSize / 2
			local finger = w.c:Finger(at)
			for step = 1, 8 do
				finger:Move(at - Vector2.new(20 * step, step))
			end
			finger:Up()
			w.c:Advance(0.5)
			expect(find(w, "World_jelly") ~= nil).toBe(true)
			w.c:UseGamepad(true)
			w.c:Press(Enum.KeyCode.ButtonR1)
			w.c:Advance(0.5)
			expect(find(w, "World_clay") ~= nil).toBe(true)
			w.c:Press(Enum.KeyCode.Left)
			w.c:Advance(0.5)
			w.c:Press(Enum.KeyCode.ButtonL1)
			w.c:Advance(0.5)
			w.c:Press(Enum.KeyCode.ButtonL1) -- there is no page before the first
			w.c:Advance(0.5)
			expect(find(w, "World_toon") ~= nil).toBe(true)
			fine(w)
		end)

		it("a sticker out of the hatch waits in the button and is slapped onto its page", function()
			local w =
				nest.start({ lines = { "staticat", "budling", "inklet", "cometkit" }, clients = { "eggs" } })
			local Album = w.Eggs.Album
			Album.add({ line = "cometkit", new = true })
			Album.add({ line = "staticat", new = false }) -- a twin has her sticker already
			w.c:Advance(0.2)
			expect(Album.waiting()).toBe(1)
			w.c.kernel.Router:Open("Eggs.Book")
			w.c:Advance(0.6)
			expect(find(w, "Missing_cometkit") ~= nil).toBe(true)
			expect(find(w, "Glow")).toBe(nil)
			w.c:Advance(2.2)
			expect(find(w, "Pet_cometkit") ~= nil).toBe(true)
			expect(find(w, "Glow") ~= nil).toBe(true)
			expect(Album.waiting()).toBe(0)
			expect(find(w, "Spark")).toBe(nil)
			fine(w)
		end)

		it("says the odds and the promise of the server", function()
			local w = nest.start({
				clients = { "eggs" },
				before = function(h, p)
					h:Section(p, "Eggs").misses = 58
					h.kernel.State:Dirty(p, { "profile", "Eggs", "misses" })
				end,
			})
			local Config = t.Shared("Eggs", "Config")
			open(w, 10)
			for size, row in Config.ODDS do
				for rarity, value in row do
					expect(tonumber((string.gsub(find(w, `Odds{size}_{rarity}`).Text, "%%", "")))).toBe(value)
				end
			end
			expect(string.find(find(w, "Promise"):FindFirstChild("Text", true).Text, "42", 1, true) ~= nil).toBe(
				true
			)
			fine(w)
		end)

		it("ten books leave nothing, and the left hand changes nothing in them", function()
			local w = nest.start({ lines = { "staticat", "budling" }, clients = { "eggs" } })
			w.c.kernel.Prefs.LeftHanded(true)
			open(w, 1)
			close(w)
			local before = #w.c.playerGui:GetDescendants()
			local steps = w.c.kernel.Core.UI.Motion.count()
			for round = 1, 10 do
				w.c.kernel.Router:Open("Eggs.Book", { place = round })
				w.c:Advance(0.4)
				close(w)
			end
			w.c:Advance(1)
			expect(#w.c.playerGui:GetDescendants()).toBe(before)
			expect(w.c.kernel.Core.UI.Motion.count() <= steps).toBe(true)
			fine(w)
		end)
	end)
end
