-- Eggs, the phone: paw prints on the card, in the book and on the nest.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Eggs", "Rules")
	local nest = require("./Nest")(t)
	local draw, land, till = nest.draw, nest.land, nest.till

	local function fine(w)
		expect(table.concat(w.c:Problems(), "\n")).toBe("")
	end
	-- Staticat and Budling are at home, so the nest of the meadow lacks Inklet.
	local function start(prints: number, options: any?)
		local o = options or {}
		o.lines = o.lines or { "staticat", "budling" }
		o.before = function(h, p)
			h:Section(p, "Eggs").prints = { toon = prints }
			h.kernel.State:Dirty(p, { "profile", "Eggs", "prints" })
		end
		return nest.start(o)
	end
	local function sync(w)
		w.h.kernel.State:FlushAll()
		w.c:Advance(0.3)
	end
	-- What stands on the nest: the world and how many, and as many things.
	local function rim(w): any
		local on = w.Eggs.Show().Rim
		local things = 0
		for _ in on._puppet.layers do
			things += 1
		end
		return { on.World, on.Count, things }
	end
	local function heard(w): { [string]: number }
		local count: { [string]: number } = {}
		local sound = w.c.kernel.Core.Stage.Sound
		local play = sound.Play
		sound.Play = function(self, name, ...)
			count[name] = (count[name] or 0) + 1
			return play(self, name, ...)
		end
		return count
	end
	local function card(w): (any, () -> ())
		local made
		local stop = w.c.kernel.Core.UI.Mount(w.c.playerGui.Hud.Layer, function()
			made = w.Eggs:Card({ Nest = 1, Size = 1, Best = true, Do = function() end })
			return made
		end)
		w.c:Advance(1)
		return made, stop
	end

	describe("Eggs client, paw prints", function()
		it("the card shows them, and only a full nest changes the odds", function()
			for _, prints in { 0, 3, 7, 8 } do
				local w = start(prints, { clients = { "eggs" } })
				local before = #w.c.playerGui:GetDescendants()
				local made, stop = card(w)
				local pets = w.h:Section(w.p, "Pets").pets
				local want = Rules.chances(1, 1, 0, pets, { toon = prints })
				expect(want[3] == 100).toBe(prints == 8)
				expect(made:FindFirstChild("Prints", true) ~= nil).toBe(true)
				expect(made:FindFirstChild("Due", true) ~= nil).toBe(prints == 8)
				for rarity = 1, 4 do
					local cell = made:FindFirstChild("Rarity" .. rarity, true)
					if prints == 8 and rarity ~= 3 then
						expect(cell).toBe(nil)
					else
						local text = string.gsub(cell:FindFirstChild("Odds", true).Text, "%%", "")
						expect(tonumber(text)).toBe(want[rarity])
					end
				end
				local egg = w.Eggs:New(1, 1)
				egg:Odds(0)
				expect(egg.Egg._bands[1].to == 0).toBe(prints == 8)
				egg:Destroy()
				stop()
				expect(#w.c.playerGui:GetDescendants()).toBe(before)
				fine(w)
			end
		end)

		it(
			"where they can call nobody the card, the book and the odds say that eight bring a coat",
			function()
				local three = { "staticat", "budling", "inklet" }
				for _, prints in { 0, 5, 8 } do
					local w = start(prints, { lines = three, clients = { "eggs" } })
					local made, stop = card(w)
					expect(made:FindFirstChild("Prints", true) ~= nil).toBe(true)
					expect(made:FindFirstChild("Due", true)).toBe(nil)
					expect(made:FindFirstChild("Coat", true).Text).toBe(
						if prints == 8 then "Now a new coat!" else "8 = a new coat"
					)
					for rarity = 1, 4 do -- the odds stay
						expect(made:FindFirstChild("Rarity" .. rarity, true) ~= nil).toBe(true)
					end
					expect(rim(w)[2]).toBe(prints)
					stop()
					w.c.kernel.Router:Open("Eggs.Book", { place = 1 })
					w.c:Advance(1.2)
					local page = w.c.playerGui:FindFirstChild("World_toon", true)
					expect(page:FindFirstChild("Prints", true) ~= nil).toBe(true)
					expect(page:FindFirstChild("Missing_cometkit", true):FindFirstChild("Prints", true)).toBe(
						nil
					)
					expect(page:FindFirstChild("Coats", true).Text).toBe(
						if prints == 8 then "Next egg: a new coat!" else "Eight: a new coat"
					)
					w.c.kernel.Router:Close()
					w.c:Advance(0.5)
					w.c.kernel.Router:Open("Eggs.Book", { place = 10 })
					w.c:Advance(0.6)
					local said = w.c.playerGui:FindFirstChild("Prints", true).Text
					expect(string.find(said, "new coat", 1, true) ~= nil).toBe(true)
					expect(string.find(said, "Toon Meadows", 1, true) ~= nil).toBe(prints == 8)
					fine(w)
				end
			end
		)

		it("where nothing is left to bring the card says that they rest, and counts nothing", function()
			local w = start(5, { lines = { "staticat", "budling", "inklet" }, clients = { "eggs" } })
			for _, pet in w.h:Section(w.p, "Pets").pets do
				for _, coat in t.Content("Coats").List do
					table.insert(pet.coats, coat.id)
				end
			end
			w.h.kernel.State:Dirty(w.p, { "profile", "Pets", "pets" })
			sync(w)
			local made, stop = card(w)
			expect(made:FindFirstChild("Prints", true)).toBe(nil)
			expect(made:FindFirstChild("Coat", true).Text).toBe("The prints rest")
			expect(rim(w)[2]).toBe(0)
			stop()
			fine(w)
		end)

		it(
			"the coat they bring runs over the shell when they jump in, and her own print is the first again",
			function()
				local w = start(8, { lines = { "staticat", "budling", "inklet" } })
				local tell = land(w, true)
				w.h.kernel.Rng.Next = function()
					return 0.99
				end
				local shell = w.h
					:System("Eggs")
					:Draw(w.p, { nest = 1, size = 1, glow = 0, coat = false, counts = true })
				w.h.kernel.Rng.Next = nil
				expect({ shell.line, shell.gift, shell.prints }).toEqual({ "staticat", true, 1 })
				sync(w)
				tell(shell)
				till(w, "sit")
				expect(rim(w)).toEqual({ "toon", 8, 8 })
				expect(nest.show(w).egg.Coat).toBe(nil) -- nothing is given away
				till(w, "glow")
				w.c:Advance(0.8)
				expect(nest.show(w).egg.Coat).toBe(shell.coat)
				till(w, "love")
				w.c:Advance(1.4)
				expect(rim(w)).toEqual({ "toon", 1, 1 })
				local said = false
				for _, one in w.c.playerGui:FindFirstChild("Born", true):GetDescendants() do
					said = said or (one:IsA("TextLabel") and one.Text == "A coat from the prints!")
				end
				expect(said).toBe(true)
				till(w, nil)
				sync(w)
				expect(rim(w)).toEqual({ "toon", 1, 1 })
				fine(w)
			end
		)

		it("a twin presses her paw: one print, one thump, and it stays", function()
			local w = start(4)
			expect(rim(w)).toEqual({ "toon", 4, 4 })
			local sounds = heard(w)
			local tell = land(w, true)
			local shell = draw(w, { new = false })
			local count = shell.prints
			sync(w) -- the save knows it already, the nest does not
			expect(rim(w)[2]).toBe(4)
			tell(shell)
			till(w, "glow")
			expect(rim(w)).toEqual({ "toon", count - 1, count - 1 })
			till(w, "love")
			w.c:Advance(1.1) -- the hatch stops time for a blink
			expect(rim(w)).toEqual({ "toon", count, count })
			expect(sounds.splat).toBe(1)
			expect(w.Eggs.Show().Rim:Busy()).toBe(false)
			till(w, nil)
			w.c:Advance(1)
			expect(rim(w)).toEqual({ "toon", count, count })
			fine(w)
		end)

		it("a show that is ended by a tap leaves the print all the same", function()
			local w = start(2)
			local shell = draw(w, { new = false })
			land(w, true)(shell)
			till(w, "love")
			w.Eggs.Show():_finish(nest.show(w))
			sync(w)
			expect(rim(w)).toEqual({ "toon", shell.prints, shell.prints })
			fine(w)
		end)

		it("the eighth lights all of them up, and they jump into the egg they called", function()
			local w = start(7)
			local shell = w.h
				:System("Eggs")
				:Draw(w.p, { nest = 1, line = "staticat", size = 1, glow = 0, coat = false })
			expect(shell.prints).toBe(8)
			local sounds = heard(w)
			land(w, true)(shell)
			till(w, "love")
			w.c:Advance(1.4)
			for _, layer in w.Eggs.Show().Rim._puppet.layers do
				expect(layer.lit).toBe(true)
			end
			expect(sounds.star).toBe(8)
			till(w, nil)
			sync(w)
			expect(rim(w)).toEqual({ "toon", 8, 8 })

			local next =
				w.h:System("Eggs"):Draw(w.p, { nest = 1, size = 1, glow = 0, coat = false, counts = true })
			expect({ next.line, next.called, next.new }).toEqual({ "inklet", true, true })
			sync(w)
			land(w, true)(next)
			till(w, "sit")
			expect(rim(w)).toEqual({ "toon", 8, 8 })
			till(w, "love")
			w.c:Advance(0.3)
			expect(rim(w)).toEqual({ "toon", 0, 0 })
			local born = w.c.playerGui:FindFirstChild("Born", true)
			local said = false
			for _, one in born:GetDescendants() do
				said = said or (one:IsA("TextLabel") and one.Text == "The paw prints called her!")
			end
			expect(said).toBe(true)
			till(w, nil)
			sync(w)
			expect(rim(w)).toEqual({ "toon", 0, 0 })
			fine(w)
		end)

		it("after a join the print waits for its shell", function()
			local w = start(5)
			local shell = draw(w, { new = false })
			local c = t.ClientHarness.new(w.h, w.p, { clients = { "eggs", "pets" }, viewport = w.c.viewport })
			c:Advance(1)
			local on = c.kernel:Get("Eggs").Show().Rim
			expect({ on.World, on.Count }).toEqual({ "toon", shell.prints - 1 })
		end)

		it("the book has them beside the one they call", function()
			for _, prints in { 3, 8 } do
				local w = start(prints, { clients = { "eggs" } })
				w.c.kernel.Router:Open("Eggs.Book", { place = 1 })
				w.c:Advance(1.2)
				local function part(name: string): any
					return w.c.playerGui:FindFirstChild(name, true)
				end
				expect(part("Missing_inklet"):FindFirstChild("Prints", true) ~= nil).toBe(true)
				expect(part("Missing_cometkit"):FindFirstChild("Prints", true)).toBe(nil)
				expect(part("Missing_inklet"):FindFirstChild("Hint", true).Text).toBe(
					if prints == 8 then "In the next egg!" else "On the meadow"
				)
				w.c.kernel.Router:Close()
				w.c:Advance(0.5)
				w.c.kernel.Router:Open("Eggs.Book", { place = 10 })
				w.c:Advance(0.6)
				expect(string.find(part("Prints").Text, "Toon Meadows", 1, true) ~= nil).toBe(prints == 8)
				fine(w)
			end
		end)
	end)
end
