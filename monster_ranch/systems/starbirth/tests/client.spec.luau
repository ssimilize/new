--[[
	Star Birth, the client: the whole farewell through the interface, with the real pets, flight, seesaw and ranch. Whatever the
	network does, nobody sees a pet go that is still there, and nobody loses one.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws = t.Content("Laws")
	local Vector2 = t.Roblox.Vector2
	local TON = 1000
	local FRAME = 1 / 30

	local function weigh(h, p, line: string, kg: number, rank: number?)
		local pet = h:Section(p, "Pets").pets[line]
		pet.rank = rank or pet.rank
		pet.eaten = math.ceil(Laws.eatenFor(kg, pet.rank))
		pet.shown = Laws.form(kg)
		h.kernel.State:Dirty(p, { "profile", "Pets", "pets" })
	end

	local function join(h, tons: { number })
		local p = h:Join()
		for index, line in { "staticat", "budling", "inklet" } do
			h:System("Pets"):Welcome(p, line)
			weigh(h, p, line, tons[index] * TON)
		end
		h:Section(p, "Seesaw").places = 3
		h:Call(p, "Pets.Team", { jump = { "budling", "staticat", "inklet" }, fly = {} })
		h:Advance(1)
		return p
	end

	local function world(tons: { number }?, options: any?)
		local h = t.TestKernel.new({
			systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "starbirth" },
		})
		local p = join(h, tons or { 100, 80, 40 })
		options = options or {}
		local c = t.ClientHarness.new(h, p, {
			clients = { "pets", "seesaw", "starbirth" },
			viewport = Vector2.new(568, 320),
			localeId = options.localeId,
		})
		c:Advance(2, FRAME)
		return h, p, c, c.kernel:Get("Starbirth")
	end

	local function inside(c, fn: () -> any): any
		local out
		c.world:Run(function()
			out = fn()
		end)
		return out
	end

	local function mode(c): string
		return inside(c, function()
			return c.kernel.Core.UI.Hud.Current()
		end)
	end

	-- Runs until the show is over; which acts were seen, in their order, and what the server had said by then.
	local function watch(c, Starbirth, seconds: number)
		local acts, known = {}, {}
		for _ = 1, seconds / FRAME do
			c:Advance(FRAME, FRAME)
			local now = Starbirth.Debug()
			if not now.act then
				break
			elseif acts[#acts] ~= now.act then
				table.insert(acts, now.act)
				known[now.act] = now.known
			end
		end
		return acts, known
	end

	local function letGo(c, text: string?)
		c:Open("Starbirth.Birth", { line = "staticat" })
		c:Advance(0.6, FRAME)
		c:Click(c:Button(text or "Let her fly"))
	end

	local WHOLE = { "come", "wait", "rise", "burst", "stay", "fall", "egg", "love" }

	describe("Star Birth client", function()
		it("from her card to the kitten on the grass", function()
			local h, p, c, Starbirth = world()
			local mine = h:Section(p, "Pets").pets.staticat
			mine.name = "Mia"
			h.kernel.State:Dirty(p, { "profile", "Pets", "pets" })
			c:Advance(0.2, FRAME)
			local cues = {}
			for _, name in { "Left", "Home" } do
				c.kernel:_cue("Starbirth." .. name):Connect(function(...)
					table.insert(cues, { name, ... })
				end)
			end
			c:Open("Pets.PetCard", { line = "staticat" })
			c:Advance(1, FRAME)
			c:Click(c.playerGui:FindFirstChild("Birth", true))
			c:Advance(0.6, FRAME)
			expect(c:HasText("Mia and the stars")).toBe(true)
			expect(c:HasText("Her name, her coats and her heart stay as they are.")).toBe(true)
			c:Click(c:Button("Let her fly"))
			-- What was seen before the server knew it.
			local acts, known = watch(c, Starbirth, 60)
			expect(acts).toEqual(WHOLE)
			expect(known.burst).toBe("born")
			expect(cues).toEqual({ { "Left", "staticat" }, { "Home", "staticat", 1 } })
			expect(mine.rank).toBe(1)
			expect(h:System("Pets"):Kg(p, "staticat")).toBe(Laws.NEWBORN_KG)
			expect(h:System("Starbirth"):Births(p)).toBe(1)
			expect(h:System("Flight"):Running(p)).toBe(nil)

			c:Advance(3, FRAME)
			expect(mode(c)).toBe("ranch")
			local Pets = c.kernel:Get("Pets")
			local body = Pets:Body("staticat")
			expect(body.form).toBe(1)
			expect(body.kg).toBeCloseTo(Laws.NEWBORN_KG, 1)
			expect(Starbirth.Debug().skies:At("p1", "staticat") ~= nil).toBe(true)
			-- She is nobody's any more, and the next one can go.
			expect(inside(c, function()
				local free = Pets:Borrow("staticat", "Spec") ~= nil
				Pets:GiveBack("staticat")
				return free
			end)).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("a finger goes on where nothing but waiting is left", function()
			local _, _, c, Starbirth = world()
			letGo(c)
			local began = c.world:Clock()
			local stay, love = 0, 0
			for _ = 1, 60 / FRAME do
				c:Advance(FRAME, FRAME)
				local act = Starbirth.Debug().act
				if not act then
					break
				end
				stay += act == "stay" and FRAME or 0
				love += act == "love" and FRAME or 0
				if act ~= "come" and act ~= "wait" and math.floor(c.world:Clock() * 10) % 5 == 0 then
					c:Finger(Vector2.new(200, 60)):Up()
				end
			end
			expect(stay < 1.4).toBe(true)
			expect(love < 2.2).toBe(true)
			expect(c.world:Clock() - began > 15).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("too light, or friends too light: no button on the card, no show, nothing written", function()
			local h, p, c, Starbirth = world({ 60, 80, 40 })
			c:Open("Starbirth.Birth", { line = "staticat" })
			c:Advance(0.6, FRAME)
			expect(c:HasText("She has to weigh 100 t first.")).toBe(true)
			c:Click(c:Button("Let her fly"))
			c:Advance(1, FRAME)
			expect(Starbirth.Debug().act).toBe(nil)
			-- The laziest cheat: asking the server oneself.
			local id = c:Store("session.Flight.next.id")
			local ok, answer = c:Request("Starbirth.Begin", { id = id, line = "staticat" })
			expect(ok).toBe(true)
			expect(answer.refused).toBe("too_light")
			c:Advance(20, FRAME)
			expect(h:System("Starbirth"):Births(p)).toBe(0)
			expect(h:Section(p, "Pets").pets.staticat.rank).toBe(0)
			expect(h:System("Pets"):Kg(p, "staticat")).toBeCloseTo(60 * TON, 1)

			weigh(h, p, "staticat", 130 * TON)
			c:Close("Starbirth.Birth")
			c:Advance(1, FRAME)
			c:Open("Starbirth.Birth", { line = "staticat" })
			c:Advance(0.6, FRAME)
			local need = table.concat(c:Texts(c:Screen("Starbirth.Birth")), " | ")
			expect(need).toContain("Her friends need 9.9 t more to lift her.")
			expect(inside(c, function()
				return Starbirth:Go("staticat")
			end)).toBe(false)
			expect(c:Problems()).toEqual({})
		end)

		it("speaks Spanish and Portuguese", function()
			for locale, words in { ["es-mx"] = { "Déjala volar" }, ["pt-br"] = { "Deixe ela voar" } } do
				local _, _, c, Starbirth = world(nil, { localeId = locale })
				letGo(c, words[1])
				c:Advance(0.5, FRAME)
				expect(Starbirth.Debug().act).toBe("come")
				expect(c:Problems()).toEqual({})
			end
		end)
	end)
end
