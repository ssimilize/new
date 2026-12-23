-- Pets, the server: the jar, feeding, swapping, the team, twins, presents and names, honest and forged.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws = t.Content("Laws")
	local Lines = t.Content("Lines")

	-- A player with these lines; every topic of Pets is written down.
	local function start(lines: { string }?, options: any?)
		local h = t.TestKernel.new({
			systems = { "pets" },
			adapters = options and options.adapters,
		})
		local p = h:Join()
		local pets = h:System("Pets")
		local heard = {}
		for _, topic in { "Changed", "Arrived", "Twin", "Fed", "Grown" } do
			h.kernel.Bus:Subscribe("Pets." .. topic, function(_, detail)
				table.insert(heard, { topic = topic, detail = detail })
			end)
		end
		for _, line in lines or {} do
			pets:Welcome(p, line)
		end
		table.clear(heard)
		return h, p, pets, heard
	end

	local function count(heard: { any }, topic: string): number
		local n = 0
		for _, row in heard do
			n += if row.topic == topic then 1 else 0
		end
		return n
	end

	describe("Pets server", function()
		it("feeding takes from the jar exactly what the pet eats", function()
			local h, p, pets, heard = start({ "staticat" })
			expect(pets:AddStars(p, 240, "flight")).toBe(240)
			local answer = h:Call(p, "Pets.Feed", { line = "staticat", stars = 100 })
			expect(answer.fed).toBe(100)
			expect(answer.jar).toBe(140)
			expect(answer.kg).toBeCloseTo(Laws.kg(100), 9)
			expect(answer.form).toBe(1)
			expect(count(heard, "Fed")).toBe(1)
			expect(count(heard, "Changed")).toBe(1)
			h:Advance(1)
			-- More than is there: she gets what is there.
			answer = h:Call(p, "Pets.Feed", { line = "staticat", stars = 1e6 })
			expect(answer.fed).toBe(140)
			expect(answer.jar).toBe(0)
			expect(pets:Kg(p, "staticat")).toBeCloseTo(Laws.kg(240), 9)
			h:Advance(1)
			table.clear(heard)
			answer = h:Call(p, "Pets.Feed", { line = "staticat", stars = 5 })
			expect(answer.fed).toBe(0)
			expect(#heard).toBe(0)
			local client = h:Client(p)
			expect(client.profile.Pets.jar).toBe(0)
			expect(client.profile.Pets.pets.staticat.eaten).toBe(240)
		end)

		it("nothing changes for a pet that is not here, no stars, or stars back", function()
			local h, p, pets = start({ "staticat" })
			pets:AddStars(p, 50, "flight")
			expect(h:Reject(p, "Pets.Feed", { line = "budling", stars = 10 })).toContain("live here")
			h:Advance(1)
			expect(h:Reject(p, "Pets.Feed", { line = "staticat", stars = 0 })).toBe("BadRequest")
			h:Advance(1)
			expect(h:Reject(p, "Pets.Feed", { line = "staticat", stars = -10 })).toBe("BadRequest")
			expect(pets:Stars(p)).toBe(50)
			expect(pets:Has(p, "budling")).toBe(false)
			expect(pets:Kg(p, "budling")).toBe(0)
		end)

		it("a hundred kilograms: she grows once, and her new form is remembered as seen", function()
			local h, p, pets, heard = start({ "staticat" })
			local need = math.ceil(Laws.eatenFor(100))
			pets:AddStars(p, need * 3, "flight")
			h:Call(p, "Pets.Feed", { line = "staticat", stars = need - 1 })
			expect(count(heard, "Grown")).toBe(0)
			h:Advance(1)
			h:Call(p, "Pets.Feed", { line = "staticat", stars = 1 })
			expect(count(heard, "Grown")).toBe(1)
			expect(pets:Form(p, "staticat")).toBe(2)
			expect(pets:Get(p, "staticat").shown).toBe(2)
			h:Advance(1)
			h:Call(p, "Pets.Feed", { line = "staticat", stars = 5 })
			expect(count(heard, "Grown")).toBe(1)
		end)

		it("swapping bowls moves food and star ranks and nothing else, and twice is as before", function()
			local h, p, pets, heard = start({ "staticat", "budling" })
			pets:Welcome(p, "budling", "frost")
			pets:AddHearts(p, "budling", 4)
			pets:StarBirth(p, "staticat")
			pets:AddStars(p, 1e6, "flight")
			h:Call(p, "Pets.Feed", { line = "staticat", stars = 1e6 })
			local before = t.Package("TableUtil").deepCopy(h:Section(p, "Pets").pets)
			local heavy = pets:Kg(p, "staticat")
			expect(pets:Form(p, "staticat")).toBe(4)
			h:Advance(1)
			table.clear(heard)

			local answer = h:Call(p, "Pets.Swap", { a = "staticat", b = "budling" })
			expect(answer.b).toBeCloseTo(heavy, 6)
			expect(answer.a).toBe(20)
			expect(count(heard, "Grown")).toBe(2)
			expect(count(heard, "Changed")).toBe(1)
			local budling = pets:Get(p, "budling")
			expect(budling.rank).toBe(1)
			expect(budling.shown).toBe(4)
			expect(budling.coats).toEqual({ "frost" })
			expect(budling.hearts).toBe(4)
			expect(budling.twins).toBe(1)

			h:Advance(1)
			h:Call(p, "Pets.Swap", { a = "staticat", b = "budling" })
			local after = h:Section(p, "Pets").pets
			after.budling.shown = before.budling.shown -- she was a mega for a moment
			expect(after).toEqual(before)
			h:Advance(1)
			-- With herself: nothing, and no word about it.
			table.clear(heard)
			h:Call(p, "Pets.Swap", { a = "staticat", b = "staticat" })
			expect(#heard).toBe(0)
			h:Advance(1)
			expect(h:Reject(p, "Pets.Swap", { a = "staticat", b = "inklet" })).toContain("live here")
		end)

		it("the first pet takes the first place, nobody after her does", function()
			local h, p, pets = start({ "staticat", "budling" })
			expect(pets:Team(p)).toEqual({ jump = { "staticat" }, fly = {} })
			expect(h:Reject(p, "Pets.Team", { jump = { "staticat", "budling" }, fly = {} })).toContain(
				"plank"
			)
			h:Advance(1)
			expect(h:Reject(p, "Pets.Team", { jump = { "staticat" }, fly = { "budling" } })).toContain("seat")
			expect(pets:Team(p)).toEqual({ jump = { "staticat" }, fly = {} })
		end)

		it("places and seats come from who sells them, and a failing seller changes no saved team", function()
			local h, p, pets = start({ "staticat", "budling", "bubblin" })
			local broken = false
			pets:RegisterPlaces("Seesaw", function()
				return 1
			end)
			pets:RegisterSeats("Seesaw", function()
				assert(not broken, "no seats today")
				return 1
			end)
			local team = { jump = { "budling", "staticat" }, fly = { "bubblin" } }
			expect(h:Call(p, "Pets.Team", team)).toEqual(team)
			expect(pets:Team(p)).toEqual(team)
			expect(h:Client(p).profile.Pets.team).toEqual(team)
			broken = true
			h:Advance(1)
			expect(h:Reject(p, "Pets.Team", { jump = { "budling" }, fly = { "bubblin" } })).toContain("seat")
			expect(pets:Team(p)).toEqual(team)
			-- What Team gives away is a copy.
			table.clear(pets:Team(p).jump)
			expect(#pets:Team(p).jump).toBe(2)
		end)

		it("twins raise the family at 1, 3, 7, 15 and 31, and a coat counts once", function()
			local h, p, pets, heard = start()
			local first = pets:Welcome(p, "budling", "thunder")
			expect(first).toEqual({ new = true, twins = 0, family = 0, up = false, newCoat = true })
			expect(count(heard, "Arrived")).toBe(1)
			local ups = {}
			for twin = 1, 40 do
				local welcome = pets:Welcome(p, "budling", if twin == 2 then "frost" else "thunder")
				expect(welcome.new).toBe(false)
				expect(welcome.twins).toBe(twin)
				expect(welcome.newCoat).toBe(twin == 2)
				if welcome.up then
					table.insert(ups, twin)
				end
			end
			expect(ups).toEqual({ 1, 3, 7, 15, 31 })
			expect(count(heard, "Twin")).toBe(40)
			expect(pets:Coats(p)).toBe(2)
			expect(pets:Get(p, "budling").worn).toBe("frost")
			expect(pets:Shine(p, { "budling" })).toBeCloseTo(0.3, 9)
			expect(h:Client(p).profile.Pets.pets.budling.twins).toBe(40)
		end)

		it("stars: whole, all or nothing, and no strange number gets in", function()
			local _, p, pets = start()
			expect(pets:AddStars(p, 10.9, "flight")).toBe(10)
			expect(pets:AddStars(p, 0 / 0, "flight")).toBe(0)
			expect(pets:AddStars(p, -5, "flight")).toBe(0)
			expect(pets:AddStars(p, "9" :: any, "flight")).toBe(0)
			expect(pets:TakeStars(p, 11, "seat")).toBe(false)
			expect(pets:TakeStars(p, 0 / 0, "seat")).toBe(false)
			expect(pets:TakeStars(p, -3, "seat")).toBe(false)
			expect(pets:Stars(p)).toBe(10)
			expect(pets:TakeStars(p, 10, "seat")).toBe(true)
			expect(pets:Stars(p)).toBe(0)
			expect(pets:AddStars(p, math.huge, "flight")).toBe(1e300)
			expect(pets:AddStars(p, 1e300, "flight")).toBe(0)
			expect(pets:Stars(p)).toBe(1e300)
		end)

		it("hearts open presents one after the other and put them on", function()
			local h, p, pets = start({ "staticat" })
			expect(pets:AddHearts(p, "staticat", 2)).toBe(2)
			expect(#h:Events(p, "Pets.Gift")).toBe(0)
			expect(h:Reject(p, "Pets.Dress", { line = "staticat", gift = 1 })).toContain("hearts")
			expect(pets:AddHearts(p, "staticat", 1)).toBe(3)
			expect(h:LastEvent(p, "Pets.Gift").payload).toEqual({ line = "staticat", gift = 1 })
			expect(pets:Get(p, "staticat").gift).toBe(1)
			pets:AddHearts(p, "staticat", 40)
			expect(pets:Get(p, "staticat").gift).toBe(4)
			h:Advance(1)
			expect(h:Call(p, "Pets.Dress", { line = "staticat", gift = 2 }).gift).toBe(2)
			h:Advance(1)
			expect(h:Call(p, "Pets.Dress", { line = "staticat", gift = 0 }).gift).toBe(0)
			expect(pets:AddHearts(p, "inklet", 1)).toBe(0)
		end)

		it("coats: only found ones, and none takes them off", function()
			local h, p, pets = start({ "staticat" })
			expect(h:Reject(p, "Pets.Dress", { line = "staticat", coat = "frost" })).toContain("found")
			pets:Welcome(p, "staticat", "frost")
			h:Advance(1)
			expect(h:Call(p, "Pets.Dress", { line = "staticat", coat = "none" }).worn).toBe(false)
			h:Advance(1)
			expect(h:Call(p, "Pets.Dress", { line = "staticat", coat = "frost" }).worn).toBe("frost")
			expect(h:Client(p).profile.Pets.pets.staticat.worn).toBe("frost")
		end)

		it("names go through the filter, and what it refuses is not saved", function()
			local h, p, pets = start({ "staticat" })
			expect(h:Call(p, "Pets.Name", { line = "staticat", name = "  Zappy " }).name).toBe("Zappy")
			h:Advance(3)
			expect(h:Reject(p, "Pets.Name", { line = "staticat", name = "badword" })).toContain(
				"another name"
			)
			h:Advance(3)
			local filter = h.adapters.Text.Filter
			h.adapters.Text.Filter = function()
				return nil
			end
			expect(h:Reject(p, "Pets.Name", { line = "staticat", name = "Bolt" })).toContain("again")
			h.adapters.Text.Filter = filter
			expect(pets:Get(p, "staticat").name).toBe("Zappy")
			h:Advance(3)
			expect(h:Call(p, "Pets.Name", { line = "staticat", name = "   " }).name).toBe(false)
			expect(pets:Get(p, "staticat").name).toBe(false)
		end)

		it("a star birth empties the bowl and makes every star count four times", function()
			local h, p, pets = start({ "staticat" })
			pets:AddStars(p, 1000, "flight")
			h:Call(p, "Pets.Feed", { line = "staticat", stars = 500 })
			expect(pets:StarBirth(p, "staticat")).toBe(1)
			expect(pets:Kg(p, "staticat")).toBe(20)
			h:Advance(1)
			h:Call(p, "Pets.Feed", { line = "staticat", stars = 500 })
			expect(pets:Kg(p, "staticat")).toBeCloseTo(Laws.kg(2000), 6)
			expect(pets:StarBirth(p, "budling")).toBe(0)
		end)

		it("all 36 come back after a night, and a line the game lost is kept but never shown", function()
			local all = {}
			for _, row in Lines.List do
				table.insert(all, row.id)
			end
			local h, p, pets = start(all)
			expect(pets:Lines(p)).toEqual(all)
			local save = h:Section(p, "Pets")
			save.pets.dodo = table.clone(save.pets.staticat)
			table.insert(save.team.jump, "dodo")
			table.insert(save.team.fly, "staticat") -- twice in the team: an old bug
			local again = h:Rejoin(p, 8 * 3600)
			expect(pets:Lines(again)).toEqual(all)
			expect(pets:Has(again, "dodo")).toBe(false)
			expect(h:Section(again, "Pets").pets.dodo ~= nil).toBe(true)
			expect(pets:Team(again)).toEqual({ jump = { "staticat" }, fly = {} })
			local line, kg = pets:Heaviest(again)
			expect(kg).toBe(20)
			expect(line).toBe("staticat")
		end)
	end)
end
