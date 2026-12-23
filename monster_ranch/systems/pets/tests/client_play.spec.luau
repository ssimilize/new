-- What the player does with pets: a finger on her, her card, the team; and that nothing of it stays behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector2, Vector3 = t.Roblox.Vector2, t.Roblox.Vector3
	local Laws, Lines = t.Content("Laws"), t.Content("Lines")

	-- Pets as { line, kg }; the first of them jumps.
	local function world(list, options)
		options = options or {}
		local h = t.TestKernel.new({ systems = options.systems or { "pets" } })
		local p = h:Join()
		for _, row in list do
			h:System("Pets"):Welcome(p, row[1], false)
			local pet = h:Section(p, "Pets").pets[row[1]]
			pet.eaten, pet.shown = Laws.eatenFor(row[2], 0), Laws.form(row[2])
			pet.twins, pet.gift, pet.hearts = row[3] or 0, row[4] or 0, 40
		end
		h:Section(p, "Pets").team = { jump = { list[1][1] }, fly = {} }
		h:System("Pets"):AddStars(p, options.stars or 200, "flight")
		local c = t.ClientHarness.new(h, p, {
			clients = { "pets" },
			viewport = options.viewport or Vector2.new(568, 320),
			localeId = options.localeId,
			network = options.network,
			touch = options.touch,
		})
		c:Advance(0.5)
		expect(table.concat(c:Problems(), "\n")).toBe("")
		return h, p, c, c.kernel:Get("Pets")
	end
	local function centre(gui)
		return gui.AbsolutePosition + gui.AbsoluteSize / 2
	end
	local function named(c, name)
		return c.playerGui:FindFirstChild(name, true)
	end
	local function press(c, name)
		local gui = named(c, name)
		if not gui then
			error("no control named " .. name)
		end
		c:Click(gui)
		c:Advance(0.3)
	end
	local function clean(c)
		expect(table.concat(c:Problems(), "\n")).toBe("")
	end
	-- The camera looks at her from a few studs away (the CFrame.lookAt of the client: lune's own is transposed).
	local function face(c, Pets, line)
		local at = Pets:Body(line).place.Position
		c.world.workspace.CurrentCamera.CFrame = c.globals.CFrame.lookAt(at + Vector3.new(6, 5, -14), at)
		c:Advance(0.5)
		return named(c, "Pet_" .. line)
	end

	local function order()
		local _, _, c = world({ { "staticat", 20 } })
		return c:require(c.systems.Pets.Order)
	end

	describe("a finger on a pet", function()
		it("is never smaller than a thumb, also for a newborn", function()
			local _, _, c, Pets = world({ { "staticat", 20 } })
			local button = face(c, Pets, "staticat")
			expect(button.Visible).toBe(true)
			expect(button.AbsoluteSize.X >= 44 and button.AbsoluteSize.Y >= 44).toBe(true)
			clean(c)
		end)

		it("opens her card when it taps, and feeds her when it stays", function()
			local h, p, c, Pets = world({ { "staticat", 20 } })
			local finger = c:Finger(centre(face(c, Pets, "staticat")))
			c:Advance(0.05)
			finger:Up()
			c:Advance(0.5)
			expect(c.kernel.Router:IsOpen("Pets.PetCard")).toBe(true)
			c:Close("Pets.PetCard")
			c:Advance(0.6)
			finger = c:Finger(centre(face(c, Pets, "staticat")))
			c:Advance(1)
			finger:Up()
			c:Advance(3)
			expect(c.kernel.Router:IsOpen("Pets.PetCard")).toBe(false)
			expect(h:Section(p, "Pets").pets.staticat.eaten > 5).toBe(true)
			clean(c)
		end)

		it("pats her when it strokes: she leans in, and nothing is poured", function()
			local h, p, c, Pets = world({ { "staticat", 20 } })
			local reacted = {}
			c.kernel:_cue("Pets.Reacted"):Connect(function(line, kind)
				table.insert(reacted, line .. " " .. kind)
			end)
			local at = centre(face(c, Pets, "staticat"))
			local finger = c:Finger(at)
			for index = 1, 12 do
				finger:Move(at + Vector2.new(if index % 2 == 0 then 12 else -12, 0))
				c:Advance(0.03, 0.03)
			end
			expect(Pets:Body("staticat"):Doing()).toBe("pet")
			finger:Up()
			c:Advance(2)
			expect(reacted[1]).toBe("staticat pet")
			expect(h:Section(p, "Pets").pets.staticat.eaten).toBe(0)
			clean(c)
		end)

		it("does not reach the ranch beside the open team", function()
			local _, _, c, Pets = world({ { "staticat", 20 } })
			face(c, Pets, "staticat")
			c:Open("Pets.Team")
			c:Advance(0.5)
			local button = named(c, "Pet_staticat")
			expect(button == nil or not c:IsShown(button)).toBe(true)
			clean(c)
		end)
	end)

	describe("her card", function()
		it("swaps two bowls after showing both heights, also over a net that loses things", function()
			for _, network in { { lag = 0.2 }, { lag = 0.1, loss = 0.45, seed = 3 } } do
				local h, p, c, Pets = world({ { "staticat", 150 }, { "budling", 40 } }, { network = network })
				c:Open("Pets.PetCard", { line = "staticat" })
				c:Advance(0.6)
				press(c, "Bowls")
				press(c, "Other_budling")
				local pets = h:Section(p, "Pets").pets
				local cat, bud = pets.staticat.eaten, pets.budling.eaten
				expect(Pets:Kg("staticat")).toBe(Laws.kg(cat, 0)) -- only looked at so far
				press(c, "Swap")
				expect(Pets:Kg("staticat")).toBe(Laws.kg(bud, 0))
				c:Advance(20)
				expect(pets.staticat.eaten + pets.budling.eaten).toBe(cat + bud)
				expect(Pets:Kg("staticat")).toBe(Laws.kg(pets.staticat.eaten, 0))
				expect(Pets:Kg("budling")).toBe(Laws.kg(pets.budling.eaten, 0))
				clean(c)
			end
		end)

		it("gives her a name, and stays polite when the filter says no", function()
			local h, p, c = world({ { "staticat", 20 } })
			c:Open("Pets.PetCard", { line = "staticat" })
			c:Advance(0.6)
			named(c, "Rename").Focused:_fire()
			c:Type(named(c, "Rename"), "Mimi", true)
			c:Advance(1)
			expect(h:Section(p, "Pets").pets.staticat.name).toBe("Mimi")
			expect(c:HasText("Mimi")).toBe(true)
			c:Advance(3)
			named(c, "Rename").Focused:_fire()
			c:Type(named(c, "Rename"), "badword", true)
			c:Advance(1)
			expect(h:Section(p, "Pets").pets.staticat.name).toBe("Mimi")
			expect(c:HasText("Please pick another name for her.")).toBe(true)
			expect(c:HasText("Mimi")).toBe(true)
			clean(c)
		end)

		it("puts on what she owns and tells what is missing", function()
			local h, p, c = world({ { "staticat", 20, 0, 2 } })
			h:Section(p, "Pets").pets.staticat.coats = { "golden" }
			h.kernel.State:Dirty(p, { "profile", "Pets", "pets" })
			h.kernel.State:FlushAll()
			c:Open("Pets.PetCard", { line = "staticat" })
			c:Advance(0.6)
			press(c, "Wear")
			press(c, "Coat_golden")
			c:Advance(1)
			expect(h:Section(p, "Pets").pets.staticat.worn).toBe("golden")
			c:Advance(3)
			press(c, "Coat_frost")
			c:Advance(1)
			expect(h:Section(p, "Pets").pets.staticat.worn).toBe("golden")
			clean(c)
		end)
	end)

	describe("the team", function()
		it("changes by hand without holes", function()
			local Order = order()
			local team = { jump = { "a", "b" }, fly = { "c" } }
			expect(Order.put(team, "d", "jump", 6)).toEqual({ jump = { "a", "b", "d" }, fly = { "c" } })
			expect(Order.put(team, "d", "jump", 1)).toEqual({ jump = { "d", "b" }, fly = { "c" } })
			expect(Order.put(team, "a", "fly", 1)).toEqual({ jump = { "c", "b" }, fly = { "a" } })
			expect(Order.put(team, "a", "jump", 2)).toEqual({ jump = { "b", "a" }, fly = { "c" } })
			expect(Order.put(team, "a", "jump", 5)).toEqual({ jump = { "b", "a" }, fly = { "c" } })
			expect(Order.put(team, "a", "fly", 2)).toEqual({ jump = { "b" }, fly = { "c", "a" } })
			expect(Order.remove(team, "a")).toEqual({ jump = { "b" }, fly = { "c" } })
			local one = { jump = { "a" }, fly = {} }
			expect(Order.remove(one, "a")).toEqual(one)
			expect(Order.put(one, "a", "fly", 1)).toEqual(one)
			expect(team).toEqual({ jump = { "a", "b" }, fly = { "c" } })
		end)

		it("finds the heaviest jump and keeps the crew where it can", function()
			local Order = order()
			local pets = {}
			for index = 1, 8 do
				pets[Lines.List[index].id] = { eaten = index * 100, rank = 0, twins = 0 }
			end
			local crew = Lines.List[2].id
			local best = Order.best(pets, { jump = { Lines.List[1].id }, fly = { crew } }, 3, 2)
			expect(best.jump).toEqual({ Lines.List[8].id, Lines.List[7].id, Lines.List[6].id })
			expect(best.fly[1]).toBe(crew)
			expect(#best.fly).toBe(2)
		end)

		it("shows the new height at once and tells the server once", function()
			local h, p, c, Pets = world({ { "staticat", 30 }, { "budling", 500 } })
			c:Open("Pets.Team")
			c:Advance(0.6)
			local before = Pets:Height(Pets:Team())
			press(c, "Best")
			expect(Pets:Team().jump).toEqual({ "budling" })
			expect(Pets:Height(Pets:Team()) > before).toBe(true)
			c:Advance(1)
			expect(h:Section(p, "Pets").team.jump).toEqual({ "budling" })
			local calls = 0
			for _, action in c.requests do
				calls += if action == "Pets.Team" then 1 else 0
			end
			expect(calls).toBe(1)
			clean(c)
		end)

		it("takes a pet that is dragged from the strip onto the plank", function()
			for _, touch in { true, false } do
				local h, p, c = world({ { "staticat", 30 }, { "budling", 500 } }, { touch = touch })
				c:Open("Pets.Team")
				c:Advance(0.8)
				local from, to = centre(named(c, "Take_budling")), centre(named(c, "jump1"))
				local finger = c:Finger(from)
				finger:Move(from + Vector2.new(0, -2))
				finger:Move(from + Vector2.new(0, -20))
				c:Advance(0.1)
				expect(named(c, "Ghost") ~= nil).toBe(true)
				finger:Move(to)
				c:Advance(0.1)
				expect((centre(named(c, "Ghost")) - to).Magnitude < 3).toBe(true)
				finger:Up()
				c:Advance(1)
				expect(named(c, "Ghost")).toBeNil()
				expect(h:Section(p, "Pets").team.jump).toEqual({ "budling" })
				clean(c)
			end
		end)
	end)

	describe("everywhere", function()
		it("speaks Spanish and Portuguese without gaps", function()
			for _, locale in { "es-mx", "pt-br" } do
				local _, _, c, Pets = world({ { "staticat", 30 }, { "budling", 500 } }, { localeId = locale })
				Pets:Gift("staticat", 1)
				Pets:Gift("staticat", 3)
				for index, row in { "Bowls", "Wear" } do
					c:Open("Pets.PetCard", { line = if index == 1 then "staticat" else "budling" })
					c:Advance(0.5)
					press(c, row)
					press(c, if index == 1 then "Other_budling" else "Coat_frost")
					c:Close("Pets.PetCard")
				end
				c:Open("Pets.Team")
				c:Advance(0.5)
				c:Close("Pets.Team")
				local UI = c.kernel:Get("Pets") and c:require(c.core.UI)
				for _, english in
					{
						"That pet does not live here yet.",
						"A pet can only be in the team once.",
						"There is no place for one more on the plank yet.",
						"There is no seat for one more yet.",
						"She has not found that coat yet.",
						"Her hearts have not opened that yet.",
						"The name did not get through. Please try again.",
						"Please pick another name for her.",
						"New stars are waiting in the sky!",
					}
				do
					UI.Say(english)
				end
				for _, trick in t.Content("Tricks").List do
					UI.Say(trick.name)
					UI.Say(trick.text, "3")
				end
				for _, coat in t.Content("Coats").List do
					UI.Say(coat.weather)
				end
				expect(UI.Gaps()).toEqual({})
				clean(c)
			end
		end)

		it("stays out of sight until her egg is open, and can be lent", function()
			local h, p, c, Pets = world(
				{ { "staticat", 30 } },
				{ systems = { "pets", "eggs", "flight", "worlds" } }
			)
			local eggs = h:Section(p, "Eggs")
			eggs.shell = { line = "budling", coat = false, new = true }
			h.kernel.State:Dirty(p, { "profile", "Eggs", "shell" })
			h:System("Pets"):Welcome(p, "budling", false)
			h.kernel.State:FlushAll()
			c:Advance(1)
			expect(Pets:Body("budling") == nil).toBe(true)
			c.world:Run(function()
				c.kernel:_cue("Eggs.Hatched"):Fire({ line = "budling", coat = false, new = true })
			end)
			eggs.shell = false
			h.kernel.State:Dirty(p, { "profile", "Eggs", "shell" })
			h.kernel.State:FlushAll()
			c:Advance(1)
			local body = Pets:Borrow("budling", "Spec")
			expect(body ~= nil and body == Pets:Body("budling")).toBe(true)
			expect(Pets:Borrow("budling", "Else") == nil).toBe(true)
			local before = body.place
			c:Advance(6)
			expect((body.place.Position - before.Position).Magnitude < 0.01).toBe(true)
			Pets:GiveBack("budling")
			c:Advance(1)
			expect(Pets:Borrow("budling", "Else") == body).toBe(true)
			clean(c)
		end)

		it("does the same for whoever wants it calm, with the left hand and on a pad", function()
			local h, p, c, Pets = world({ { "staticat", 9000 }, { "budling", 95 } }, { stars = 3000 })
			local prefs = c.kernel.Prefs
			prefs.Motion(false)
			prefs.LeftHanded(true)
			h:Section(p, "Pets").team.jump = { "budling" }
			h.kernel.State:Dirty(p, { "profile", "Pets", "team" })
			h.kernel.State:FlushAll()
			c:Advance(0.5)
			local finger = c:Finger(centre(named(c, "Feed")))
			c:Advance(9)
			finger:Up()
			c:Advance(3)
			expect(Pets:Body("budling").form >= 2).toBe(true)
			c:UseGamepad(true)
			c:Open("Pets.Team")
			c:Advance(0.6)
			expect(c:Selected() ~= nil).toBe(true)
			c:Press("ButtonB")
			c:Advance(0.6)
			expect(c.kernel.Router:IsOpen("Pets.Team")).toBe(false)
			c:Open("Pets.PetCard", { line = "staticat" })
			c:Advance(0.6)
			clean(c)
		end)

		it("leaves nothing behind after ten meals, ten cards and ten teams", function()
			local _, _, c = world({ { "staticat", 5000 }, { "budling", 500 } }, { stars = 1000 })
			local function census(): { [string]: number }
				local list = {}
				for _, root in { c.playerGui, c.world.workspace } do
					for _, instance in root:GetDescendants() do
						if instance:FindFirstAncestor("StageFx") then
							continue -- the pool of the stage: a yawn somewhere fills it, and it empties itself
						end
						local name = instance.ClassName .. " " .. instance.Parent.Name .. "." .. instance.Name
						list[name] = (list[name] or 0) + 1
					end
				end
				return list
			end
			local function round()
				local finger = c:Finger(centre(named(c, "Feed")))
				c:Advance(0.4)
				finger:Up()
				c:Advance(0.6)
				c:Open("Pets.PetCard", { line = "staticat" })
				c:Advance(0.5)
				c:Close("Pets.PetCard")
				c:Open("Pets.Team")
				c:Advance(0.5)
				c:Close("Pets.Team")
				c:Advance(0.6)
			end
			for _ = 1, 3 do -- the pools fill
				round()
			end
			c:Advance(6)
			local before = census()
			for _ = 1, 10 do
				round()
			end
			c:Advance(6)
			local more = {}
			for name, count in census() do
				if count > (before[name] or 0) then
					table.insert(more, name .. " +" .. count - (before[name] or 0))
				end
			end
			expect(table.concat(more, ", ")).toBe("")
			clean(c)
		end)
	end)
end
