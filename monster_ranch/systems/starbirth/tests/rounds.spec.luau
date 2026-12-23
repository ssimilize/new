--[[
	Star Birth, the client, ten times: the whole farewell through the interface, with the real pets, flight, seesaw and ranch. Whatever the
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

	local function count(c): number
		return #c.world.workspace:GetDescendants() + #c.playerGui:GetDescendants()
	end

	describe("Star Birth, again and again", function()
		it("ten births leave nothing behind", function()
			local h, p, c, Starbirth = world()
			local before
			for round = 1, 10 do
				weigh(h, p, "staticat", 100 * TON, 0)
				c:Advance(1.5, 1 / 15)
				if round == 3 then
					before = count(c)
				end
				expect(inside(c, function()
					return Starbirth:Go("staticat")
				end)).toBe(true)
				for _ = 1, 60 * 15 do
					c:Advance(1 / 15, 1 / 15)
					if not Starbirth.Debug().act then
						break
					end
				end
				c:Advance(3, 1 / 15)
			end
			weigh(h, p, "staticat", 100 * TON, 0)
			c:Advance(1.5, 1 / 15)
			expect(h:System("Starbirth"):Births(p)).toBe(10)
			expect(math.abs(count(c) - before) <= 6).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
