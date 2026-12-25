-- On the screen, the special ones: under a blanket, under a leaf, veiled, up on a roof.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	-- At the true beat of the server (a third of the herds every thirtieth of a second): the harness lets it tick once a second only in a long step, and the herds fall silent.
	local function go(c, seconds)
		for _ = 1, seconds * 30 do
			c:Advance(1 / 30, 1 / 30)
		end
	end

	-- How the things of a land look has its own specs.
	local function problems(c)
		return c:Problems({ "^%[Kit%]" })
	end

	local function world(clients)
		local at = {}
		local h = t.TestKernel.new({
			systems = { "big", "land", "friends", "wild" },
			stubs = {
				Mount = {
					Where = function(_, player)
						return at[player]
					end,
					Lead = function()
						return nil
					end,
					Noticed = function(_, player)
						return if at[player] and at[player].stuff == "fluff" then 0.25 else 1
					end,
					Busy = function()
						return nil
					end,
					Within = function()
						return {}
					end,
				},
			},
			startTime = 1_800_000_720,
		})
		local p = h:Join()
		local Wild = h:System("Wild")
		h:Advance(((12 - h:System("Land"):Hour()) % 24) * t.Content("Lands").DAY / 24)
		at[p] = { x = 335, z = 330, r = 0, land = "toon" }
		local c = t.ClientHarness.new(h, p, { clients = clients or { "big", "land", "wild" } })
		local V3, CF = t.Roblox.Vector3, t.Roblox.CFrame
		local function stand(x, z)
			at[p] = { x = x, z = z, r = 0, land = "toon" }
			local y = h:System("Land"):Height(x, z)
			c.character.PrimaryPart.CFrame = CF.new(x, y + 3, z)
			c.world.workspace.CurrentCamera.CFrame =
				CF.lookAt(V3.new(x, y + 16, z + 20), V3.new(x, y, z - 30))
		end
		stand(335, 330)
		return h, p, Wild, c, stand
	end

	describe("Wild on the screen, not on the ground", function()
		it("shows a lump under a blanket and nobody of that family, until they tumble out", function()
			local h, p, Wild, c, stand = world()
			go(c, 2)
			local due, waits
			for line, one in h:Client(p).session.Wild.blankets do
				one.line = line
				if one.knots == 0 then
					due = one
				elseif one.knots == 2 then
					waits = one
				end
			end
			local mine = c.kernel:Get("Wild")
			local function shown(one)
				local seen, there = 0, 0
				for _, row in Wild:Near(one.x, one.z, 90) do
					if row.guest and row.line == one.line then
						there += 1
						for _, near in mine:Near(t.Roblox.Vector3.new(row.x, 0, row.z), 12) do
							seen += if near.key == row.key then 1 else 0
						end
					end
				end
				return there, seen
			end
			stand(waits.x, waits.z + 12)
			go(c, 3)
			local there, seen = shown(waits)
			expect({ there > 0, seen }).toEqual({ true, 0 })
			stand(due.x, due.z + 12)
			go(c, 7)
			expect(h:LastEvent(p, "Wild.Woke").payload.line).toBe(due.line)
			there, seen = shown(due)
			expect({ there > 0, seen > 0 }).toEqual({ true, true })
			expect(problems(c)).toEqual({})
		end)

		it("hides who is veiled, and shows it again", function()
			local _, _, _, c = world()
			go(c, 3)
			local mine = c.kernel:Get("Wild")
			expect(mine:Stats().bodies > 0).toBe(true)
			mine:Veil("test", function(row)
				return row.x ~= nil
			end)
			go(c, 1)
			expect({ mine:Stats().bodies, mine:Stats().shapes }).toEqual({ 0, 0 })
			expect(mine:Stats().leaves).toBe(0)
			mine:Veil("test", nil)
			go(c, 1)
			expect(mine:Stats().bodies > 0).toBe(true)
			expect(problems(c)).toEqual({})
		end)

		it("shows them on the roofs at night: over the street, with pictures under them", function()
			local h, _, Wild, c, stand = world()
			h:Advance(((22 - h:System("Land"):Hour()) % 24) * t.Content("Lands").DAY / 24)
			stand(-318, -268)
			go(c, 12)
			local mine, Land = c.kernel:Get("Wild"), h:System("Land")
			local hang, high = 0, 0
			for _, row in Wild:Near(-330, -300, 110) do
				local at = row.act == "hang" and mine:At(row.key)
				if at then
					hang += 1
					high += if at.Position.Y - Land:Floor(row.x, row.z) > 4 then 1 else 0
				end
			end
			expect(hang >= 3).toBe(true)
			expect(high).toBe(hang)
			local stats = mine:Stats()
			expect({ stats.aloft >= hang, stats.pictures > 0, stats.pictures <= 18 }).toEqual({
				true,
				true,
				true,
			})
			-- She goes: nothing of theirs is left behind.
			stand(600, 600)
			go(c, 18)
			expect(mine:Stats().pictures).toBe(0)
			expect(problems(c)).toEqual({})
		end)

		it("lays a leaf over whoever has no body yet, and leaves nothing behind", function()
			local _, _, _, c = world()
			-- Bodies are made for so many true milliseconds a picture (Critters/Cover): how fast depends on the machine. Here one every two or
			-- three seconds (25 Dec 2026: ten after 14 s, twelve after 22 s).
			local stats
			for _ = 1, 15 do
				go(c, 2)
				stats = c.kernel:Get("Wild"):Stats()
				if stats.bodies > 9 then
					break
				end
			end
			-- A leaf only for those before her that are more than there may be bodies.
			expect({ stats.leaves < stats.bodies, stats.bodies > 9 }).toEqual({ true, true })
			expect(problems(c)).toEqual({})

			-- By itself, where no herd comes and goes.
			_, _, _, c = world({ "big", "land" })
			go(c, 1)
			local Tuft = c:require(c.systems.Wild.Tuft)
			local offs = {}
			local tuft = Tuft.new({
				World = c.kernel.Core.World,
				Bin = {
					Add = function(_, fn)
						table.insert(offs, fn)
					end,
				},
			})
			local before = #c.world.workspace:GetChildren()
			local row = { id = 3, stuff = "ink", studs = 3 }
			local other = { id = 4, stuff = "moon", studs = 8 }
			for i = 1, 30 do
				tuft:Show(row, 300, 5, 300, 0, 0, i / 30)
				tuft:Show(other, 320, 5, 300, 0, 9, i / 30)
				c:Advance(1 / 30, 1 / 30)
			end
			-- A leaf and its eyes each.
			expect({ tuft:Count(), #c.world.workspace:GetChildren() - before }).toEqual({ 2, 4 })
			tuft:Lift(row, 1.1)
			tuft:Step(1.3)
			expect({ tuft:Count(), row.tuft }).toEqual({ 1, nil })
			tuft:Step(1.7)
			offs[1]()
			expect({ tuft:Count(), #c.world.workspace:GetChildren() - before }).toEqual({ 0, 0 })
			expect(problems(c)).toEqual({})
		end)
	end)
end
