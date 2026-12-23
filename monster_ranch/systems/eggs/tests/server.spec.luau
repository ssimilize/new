-- Eggs, the server: the draw against its odds, the promise, twins and coats, the shell. With the real Pets and Worlds.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Eggs", "Rules")
	local Weather = t.Shared("Eggs", "Weather")

	local function start()
		local h = t.TestKernel.new({ systems = { "pets", "worlds", "eggs" } })
		local p = h:Join()
		return h, p, h:System("Eggs"), h:System("Pets")
	end

	local function order(more: { [string]: any }?): any
		local row: any = { nest = 1, size = 1, glow = 0, coat = false, counts = true }
		for key, value in more or {} do
			row[key] = value
		end
		return row
	end

	describe("Eggs server", function()
		it("draws what the shell says, for every size", function()
			-- 25,000 draws of a size through the server's own path; the promise is kept away.
			local h, p, eggs = start()
			for size = 1, 4 do
				local seen = { 0, 0, 0, 0 }
				local glow = size * 2
				for _ = 1, 25000 do
					local shell = eggs:Draw(p, order({ size = size, glow = glow, counts = false }))
					seen[shell.rarity] += 1
				end
				local odds = Rules.odds(size, glow)
				for rarity = 1, 3 do
					local share = seen[rarity] / 25000 * 100
					expect(math.abs(share - odds[rarity]) < math.max(1.2, odds[rarity] * 0.05)).toBe(true)
				end
				-- Legendaries are few: within four deviations.
				local wait = odds[4] / 100 * 25000
				expect(math.abs(seen[4] - wait) < 4 * math.sqrt(wait) + 1).toBe(true)
			end
			expect(h:Section(p, "Eggs").misses).toBe(0)
			expect(eggs:Hatched(p)).toBe(100000)
		end)

		it("the second pet is never a twin, and comes as often as the shell says", function()
			local h, p, eggs, pets = start()
			local save = h:Section(p, "Pets")
			local DRAWS = 6000
			for _, case in
				{ { "staticat", 1, 1 }, { "staticat", 1, 4 }, { "staticat", 2, 2 }, { "budling", 1, 1 } }
			do
				local line, nest, size = case[1], case[2], case[3]
				local seen = { 0, 0, 0, 0 }
				local odds = Rules.odds(size, 4, nil, Rules.twin(nest, { [line] = true }))
				for index = 1, DRAWS do
					save.pets = {}
					pets:Welcome(p, line)
					-- Counting or not makes no difference; the promise is kept away.
					h:Section(p, "Eggs").misses = 0
					local shell =
						eggs:Draw(p, order({ nest = nest, size = size, glow = 4, counts = index % 2 == 0 }))
					if not shell.new or shell.line == line then
						error(line .. " got a twin")
					end
					seen[shell.rarity] += 1
				end
				for rarity = 1, 4 do
					local wait = odds[rarity] / 100 * DRAWS
					local off = math.abs(seen[rarity] - wait)
					expect(
						off <= 4.5 * math.sqrt(wait * (1 - odds[rarity] / 100)) + (if wait > 0 then 1 else 0)
					).toBe(true)
				end
			end
		end)

		it("with two lines at home twins come again, and a named egg is always who was named", function()
			local h, p, eggs, pets = start()
			h.kernel.Rng.Next = function()
				return 0.99
			end
			expect(eggs:Draw(p, order()).line).toBe("staticat") -- the very first one is anybody
			expect(eggs:Draw(p, order({ line = "staticat" })).twins).toBe(1)
			expect(eggs:Draw(p, order()).line).toBe("budling")
			expect(#pets:Lines(p)).toBe(2)
			expect(eggs:Draw(p, order()).line).toBe("staticat")
			h.kernel.Rng.Next = nil
		end)

		it("a promised legendary who already lives there alone stays promised", function()
			local h, p, eggs, pets = start()
			pets:Welcome(p, "cometkit")
			h:Section(p, "Eggs").misses = 99
			expect(eggs:Draw(p, order()).line).toBe("budling")
			local next = eggs:Draw(p, order({ nest = 2 }))
			expect(next.rarity).toBe(4)
			expect(next.new).toBe(true)
		end)

		it("the hundredth counting egg without a legendary is one", function()
			local h, p, eggs, pets = start()
			for _, line in { "staticat", "budling", "inklet" } do -- nobody is missing whom twins could bring
				pets:Welcome(p, line)
			end
			h.kernel.Rng.Next = function()
				return 0.99 -- always a common
			end
			for index = 1, 99 do
				expect(eggs:Draw(p, order()).rarity).toBe(1)
				expect(h:Section(p, "Eggs").misses).toBe(index)
				-- Hops in between move nothing and are never the promised one.
				expect(eggs:Draw(p, order({ counts = false })).rarity).toBe(1)
				expect(h:Section(p, "Eggs").misses).toBe(index)
			end
			local shell = eggs:Draw(p, order({ nest = 4 }))
			expect(shell.rarity).toBe(4)
			expect(shell.line).toBe("tinselkit")
			expect(h:Section(p, "Eggs").misses).toBe(0)
			h.kernel.Rng.Next = nil
		end)

		it("a lucky legendary sets the promise back", function()
			local h, p, eggs = start()
			h:Section(p, "Eggs").misses = 70
			h.kernel.Rng.Next = function()
				return 0
			end
			expect(eggs:Draw(p, order({ counts = false })).rarity).toBe(4)
			expect(h:Section(p, "Eggs").misses).toBe(0)
			h.kernel.Rng.Next = nil
		end)

		it("a line that is here gets a twin, and a coat goes to her", function()
			local h, p, eggs, pets = start()
			local first = eggs:Draw(p, order({ line = "budling" }))
			expect(first.new).toBe(true)
			expect(first.rarity).toBe(2)
			local second = eggs:Draw(p, order({ line = "budling", coat = "frost" }))
			expect(second.new).toBe(false)
			expect(second.twins).toBe(1)
			expect(second.up).toBe(true)
			expect(second.coat).toBe("frost")
			expect(second.newCoat).toBe(true)
			local third = eggs:Draw(p, order({ line = "budling", coat = "frost" }))
			expect(third.newCoat).toBe(false)
			expect(pets:Get(p, "budling").coats).toEqual({ "frost" })
			expect(eggs:CoatShare(p)).toBeCloseTo(0.01, 9)
			-- A coat nobody knows is no coat.
			expect(eggs:Draw(p, order({ line = "budling", coat = "hail" })).coat).toBe(false)
			expect(h:Client(p).profile.Eggs.shell.line).toBe("budling")
		end)

		it("she moves in once: Open again and again, and a rejoin before it", function()
			local h, p, eggs, pets = start()
			local drawn = 0
			h.kernel.Bus:Subscribe("Eggs.Drawn", function()
				drawn += 1
			end)
			eggs:Draw(p, order({ line = "staticat" }))
			local shell = eggs:Shell(p)
			expect(shell.line).toBe("staticat")
			local again = h:Rejoin(p, 7200)
			expect(eggs:Shell(again)).toEqual(shell)
			expect(pets:Has(again, "staticat")).toBe(true)
			for _ = 1, 10 do
				h:Call(again, "Eggs.Open")
				h:Advance(1)
			end
			expect(eggs:Shell(again)).toBe(false)
			expect(pets:Get(again, "staticat").twins).toBe(0)
			expect(eggs:Hatched(again)).toBe(1)
			expect(drawn).toBe(1)
			expect(eggs:Shell(h:Rejoin(again, 60))).toBe(false)
		end)

		it("only nests that were passed may be picked", function()
			local _, p, eggs, pets = start()
			expect(eggs:MayPick(p, 1, 1)).toBe(true)
			expect(eggs:MayPick(p, 2, 1)).toBe(false)
			expect(eggs:MayPick(p, 0, 5)).toBe(false)
			expect(eggs:MayPick(p, 1.5, 5)).toBe(false)
			expect(eggs:MayPick(p, 9, 12)).toBe(true)
			expect(eggs:MayPick(p, 10, 12)).toBe(false)
			expect(eggs:DefaultNest(p, 3)).toBe(3)
			for rarity = 1, 3 do
				pets:Welcome(p, Rules.line(3, rarity))
			end
			expect(eggs:DefaultNest(p, 3)).toBe(2)
			-- Whatever nest an order names, the egg comes from a world.
			expect(eggs:Draw(p, order({ nest = 40 })).nest).toBe(9)
		end)

		it("weather: none before Clay Canyon is open, and the old one holds for five seconds", function()
			local h, p, eggs = start()
			local now = h.kernel.Clock.Now()
			h:Advance(Weather.changesAt(now) - now - 10) -- ten seconds before a change
			now = h.kernel.Clock.Now()
			local place, coat
			for nest, over in Weather.sky(now) do
				if not Weather.at(nest, now + 20) then
					place, coat = nest, over
				end
			end
			expect(eggs:Weather(p, place)).toBe(nil)
			h:System("Worlds"):Reach(p, 400)
			expect(eggs:Weather(p, place)).toBe(coat)
			expect(eggs:Weather(p, place, "prism")).toBe(coat)
			h:Advance(14) -- four seconds after it
			expect(eggs:Weather(p, place)).toBe(nil)
			expect(eggs:Weather(p, place, coat)).toBe(coat)
			h:Advance(2)
			expect(eggs:Weather(p, place, coat)).toBe(nil)
		end)

		it(
			"the first storm waits for a player without a coat, and Storm Season has one for everybody",
			function()
				local h, p, eggs, pets = start()
				h:System("Worlds"):Reach(p, 400)
				local calm
				for nest = 1, 9 do
					calm = if Weather.at(nest, h.kernel.Clock.Now()) then calm else nest
				end
				expect(eggs:Weather(p, calm)).toBe(nil)
				expect(eggs:Weather(p, calm, nil, true)).toBe("thunder")
				h:Section(p, "Eggs").hatched = 39
				expect(eggs:Weather(p, calm)).toBe("thunder")
				pets:Welcome(p, "budling", "thunder")
				expect(eggs:Weather(p, calm)).toBe(nil)
			end
		)

		it(
			"every twin leaves a print, the egg after the eighth is the missing one, and then it begins anew",
			function()
				local h, p, eggs, pets = start()
				local save = h:Section(p, "Eggs")
				pets:Welcome(p, "staticat")
				pets:Welcome(p, "budling")
				h.kernel.Rng.Next = function()
					return 0.99 -- always a common
				end
				for count = 1, 8 do
					-- A hop counts as well, and an egg with a name.
					local shell = eggs:Draw(
						p,
						order({
							counts = count % 2 == 0,
							line = if count == 5 then "budling" else nil,
						})
					)
					expect(shell.new).toBe(false)
					expect(shell.prints).toBe(count)
					expect(shell.called).toBe(false)
					expect(eggs:Prints(p, 1)).toBe(count)
					expect(eggs:Prints(p, 2)).toBe(0)
				end
				expect(h:Client(p).profile.Eggs.prints.toon).toBe(8)
				-- Other nests know nothing of it; a named egg leaves the full nest alone.
				expect(eggs:Draw(p, order({ nest = 2 })).line).toBe("bubblin")
				expect(eggs:Draw(p, order({ line = "staticat" })).prints).toBe(8)
				save.misses = 99 -- even a promised legendary lets her go first ...
				local shell = eggs:Draw(p, order())
				expect(shell.line).toBe("inklet")
				expect(shell.new).toBe(true)
				expect(shell.called).toBe(true)
				expect(shell.prints).toBe(false)
				expect(eggs:Draw(p, order()).line).toBe("cometkit") -- ... and is the next one
				expect(eggs:Prints(p, 1)).toBe(nil)
				expect(eggs:Draw(p, order()).prints).toBe(false)
				expect(save.prints).toEqual({})
				-- The second world: common is here, uncommon and rare come one after the other.
				for _, want in { 2, 3 } do
					for count = 1, 8 do
						expect(eggs:Draw(p, order({ nest = 2, line = "bubblin" })).prints).toBe(count)
					end
					expect(eggs:Draw(p, order({ nest = 2 })).rarity).toBe(want)
				end
				expect(eggs:Prints(p, 2)).toBe(nil)
				h.kernel.Rng.Next = nil
			end
		)

		it("somebody who comes by luck takes no print away while another one is missing", function()
			local h, p, eggs, pets = start()
			pets:Welcome(p, "staticat")
			pets:Welcome(p, "bubblin")
			for _ = 1, 5 do
				eggs:Draw(p, order({ line = "staticat" }))
			end
			eggs:Draw(p, order({ line = "inklet" }))
			expect(eggs:Prints(p, 1)).toBe(5)
			eggs:Draw(p, order({ line = "cometkit" }))
			eggs:Draw(p, order({ line = "cometkit" })) -- the twin of a legendary is a twin
			expect(eggs:Prints(p, 1)).toBe(6)
			eggs:Draw(p, order({ line = "budling" }))
			expect(eggs:Prints(p, 1)).toBe(nil)
			expect(h:Section(p, "Eggs").prints.toon).toBe(nil)
		end)

		it("25,000 eggs with any number of prints are what the cards said before each of them", function()
			local h, p, eggs, pets = start()
			local save, home = h:Section(p, "Eggs"), h:Section(p, "Pets")
			local rng = t.Package("Rng").new(77)
			local seen, want, spread = { 0, 0, 0, 0 }, { 0, 0, 0, 0 }, { 0, 0, 0, 0 }
			local called, legends = 0, 0
			for _ = 1, 25000 do
				local nest, size, glow = rng:Int(1, 9), rng:Int(1, 4), rng:Int(0, 8)
				local id = t.Content("Worlds").List[nest].id
				home.pets = {}
				for rarity = 1, 4 do
					if rng:Next() < 0.6 then
						pets:Welcome(p, Rules.line(nest, rarity))
					end
				end
				if rng:Next() < 0.5 then
					pets:Welcome(p, Rules.line(nest % 9 + 1, 1))
				end
				save.misses = 0
				save.prints = { [id] = rng:Int(0, 8) }
				local before = save.prints[id]
				local due = Rules.due(nest, home.pets, save.prints)
				local odds = Rules.chances(nest, size, glow, home.pets, save.prints)
				local shell = eggs:Draw(p, order({ nest = nest, size = size, glow = glow, counts = false }))
				if due then
					called += 1
					legends += if shell.rarity == 4 then 1 else 0
					if not shell.new or shell.rarity ~= due or save.prints[id] then
						error("the full nest gave the wrong one")
					end
				elseif not shell.new and shell.prints and shell.prints ~= before + 1 then
					error("a print got lost")
				end
				for rarity = 1, 4 do
					local share = odds[rarity] / 100
					seen[rarity] += if shell.rarity == rarity then 1 else 0
					want[rarity] += share
					spread[rarity] += share * (1 - share)
				end
			end
			expect(called > 1500).toBe(true)
			expect(legends).toBe(0)
			for rarity = 1, 4 do
				expect(math.abs(seen[rarity] - want[rarity]) <= 4.5 * math.sqrt(spread[rarity]) + 1).toBe(
					true
				)
			end
		end)

		it("prints survive a rejoin, come out of an old save as none, and no message can make one", function()
			local h, p, eggs, pets = start()
			pets:Welcome(p, "staticat")
			pets:Welcome(p, "budling")
			for _ = 1, 3 do
				eggs:Draw(p, order({ line = "staticat" }))
			end
			-- The server dies between the egg and the show: shell, twin and print are in the same save.
			local again = h:Rejoin(p, 600)
			expect(eggs:Prints(again, 1)).toBe(3)
			expect(eggs:Shell(again).prints).toBe(3)
			expect(pets:Get(again, "staticat").twins).toBe(3)
			for _, payload in { {}, { prints = 8 }, { 8 }, "toon", { prints = { toon = 8 } } } do
				h:Invoke(again, "Eggs.Open", payload)
				h:Advance(1)
			end
			for _, action in { "Eggs.Print", "Eggs.Prints", "Eggs.Drawn" } do
				h:Reject(again, action, { nest = 1 })
			end
			expect(eggs:Prints(again, 1)).toBe(3)
			-- A save from before there were prints.
			h:Section(again, "Eggs").prints = nil
			local old = h:Rejoin(again, 60)
			expect(eggs:Prints(old, 1)).toBe(0)
			expect(eggs:Draw(old, order({ line = "budling" })).prints).toBe(1)
		end)

		it("events may make rare eggs likelier", function()
			local h, p, eggs = start()
			local asked
			eggs:RegisterOdds("Season", function(_, row)
				asked = row
				return 1000
			end)
			h.kernel.Rng.Next = function()
				return 0.5
			end
			local shell = eggs:Draw(p, order({ size = 2 }))
			h.kernel.Rng.Next = nil
			expect(asked.size).toBe(2)
			expect(shell.rarity >= 3).toBe(true)
		end)
	end)
end
