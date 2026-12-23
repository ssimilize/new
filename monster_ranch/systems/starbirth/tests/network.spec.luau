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

	describe("Star Birth, the network and the neighbours", function()
		it(
			"a client that lies to itself about her weight: the server says no, she steps down again",
			function()
				local h, p, c, Starbirth = world({ 60, 80, 40 })
				inside(c, function()
					function Starbirth.Ready()
						return true
					end
					return Starbirth:Go("staticat")
				end)
				local acts = watch(c, Starbirth, 30)
				expect(table.find(acts, "burst")).toBe(nil)
				c:Advance(2, FRAME)
				expect(mode(c)).toBe("ranch")
				expect(h:System("Starbirth"):Births(p)).toBe(0)
				expect(h:System("Pets"):Kg(p, "staticat")).toBeCloseTo(60 * TON, 1)
				expect(c.kernel:Get("Pets"):Body("staticat").kg).toBeCloseTo(60 * TON, 1)
				expect(c:Problems()).toEqual({})
			end
		)

		it("a server that never answers: she floats home as heavy as she was", function()
			local h, p, c, Starbirth = world()
			c.network = { lag = 100 }
			letGo(c)
			local acts = watch(c, Starbirth, 60)
			expect(acts).toEqual({ "come", "wait", "rise", "back" })
			c.network = {}
			c:Advance(3, FRAME)
			expect(mode(c)).toBe("ranch")
			expect(h:System("Starbirth"):Births(p)).toBe(0)
			expect(c.kernel:Get("Pets"):Body("staticat").kg).toBeCloseTo(100 * TON, 1)
			-- And then she goes after all.
			letGo(c)
			expect(watch(c, Starbirth, 60)).toEqual(WHOLE)
			expect(h:System("Starbirth"):Births(p)).toBe(1)
			expect(c:Problems()).toEqual({})
		end)

		it("a slow and lossy network: one birth, and the picture agrees with the save", function()
			for seed = 1, 2 do
				local h, p, c, Starbirth = world()
				c.network = { lag = 0.4, loss = 0.35, seed = seed }
				letGo(c)
				local acts = watch(c, Starbirth, 60)
				c.network = {}
				c:Advance(8, FRAME)
				local births = h:System("Starbirth"):Births(p)
				expect(births).toBe(1)
				expect(acts).toEqual(WHOLE)
				expect(c.kernel:Get("Pets"):Body("staticat").kg).toBeCloseTo(Laws.NEWBORN_KG, 1)
				expect(c:Problems()).toEqual({})
			end
		end)

		it("a birth next door: seen from here, and there for who comes later", function()
			local h, _, c, Starbirth = world()
			local q = join(h, { 100, 80, 40 })
			c:Advance(1, FRAME)
			local show =
				h:Call(q, "Starbirth.Begin", { id = h:Client(q).session.Flight.next.id, line = "staticat" })
			c:Advance(show.last + 0.2, FRAME)
			h:Call(q, "Seesaw.Taps", { id = show.id, taps = { 0, 0 } })
			c:Advance(1, FRAME)
			local skies = Starbirth.Debug().skies
			local key = "p" .. show.plot
			expect(key ~= "p1").toBe(true)
			expect(mode(c)).toBe("ranch")
			c:Advance(8, FRAME)
			expect(skies:At(key, "staticat") ~= nil).toBe(true)
			expect(c:Problems()).toEqual({})
			-- Somebody who joins now.
			local r = h:Join()
			local late = t.ClientHarness.new(h, r, { clients = { "pets", "seesaw", "starbirth" } })
			late:Advance(2, FRAME)
			expect(late.kernel:Get("Starbirth").Debug().skies:At(key, "staticat") ~= nil).toBe(true)
			expect(late:Problems()).toEqual({})
		end)
	end)
end
