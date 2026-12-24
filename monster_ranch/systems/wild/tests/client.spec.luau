-- The herds on the screen: who is told is there, stands where the server says, moves smoothly, and is gone when it is far.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Wild", "Config")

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

	local function world()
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
		h:Advance(((12 - h:System("Land"):Hour()) % 24) * 60)
		at[p] = { x = 335, z = 330, r = 0, land = "toon" }
		local c = t.ClientHarness.new(h, p, { clients = { "big", "land", "wild" } })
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

	describe("Wild on the screen", function()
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
			h:Advance(((22 - h:System("Land"):Hour()) % 24) * 60)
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

		it("shows everybody who is near, where they are", function()
			local _, _, Wild, c, stand = world()
			go(c, 3)
			expect(problems(c)).toEqual({})
			local mine = c.kernel:Get("Wild")
			local near = Wild:Near(335, 330, Config.SEEN[1] - 15)
			expect(#near > 4).toBe(true)
			for _, row in near do
				local seen = mine:Row(row.key)
				expect(seen ~= nil).toBe(true)
				expect({ seen.line, seen.size, seen.stuff }).toEqual({ row.line, row.size, row.stuff })
				expect(math.sqrt((seen.x - row.x) ^ 2 + (seen.z - row.z) ^ 2) < 12).toBe(true)
			end
			expect(mine:Stats().all >= #near).toBe(true)
			-- Far away nobody of them is left, neither as a row nor as a body.
			Wild:Spawn({ line = "staticat", stuff = "ink", size = 1, x = -600, z = -570 })
			stand(-600, -600)
			go(c, 3)
			expect(mine:Row(near[1].key)).toBe(nil)
			expect(problems(c)).toEqual({})
		end)

		it("moves without a jump, also when packets are lost or late", function()
			local h, _, Wild, c = world()
			go(c, 3)
			local mine = c.kernel:Get("Wild")
			local key = Wild:Near(335, 330, 100)[1].key
			local from = Wild:Get(key)
			Wild:Tell(key, "sit", 5, from.x + 30, from.z)
			c.network.streams = {}
			for i = 1, 60 do
				c.network.streams[i] = if i % 5 == 0 then "lost" elseif i % 7 == 0 then "late" else "fine"
			end
			local was, most = mine:At(key).Position, 0
			for _ = 1, 150 do
				c:Advance(1 / 30, 1 / 30)
				local now = mine:At(key).Position
				most = math.max(most, (now - was).Magnitude)
				was = now
			end
			expect(most < 1.6).toBe(true)
			expect(math.abs(was.X - Wild:Get(key).x) < 2.5).toBe(true)
			expect(h ~= nil).toBe(true)
		end)

		it("lets nobody vanish while the server stutters", function()
			local h, _, Wild, c = world()
			go(c, 3)
			local mine = c.kernel:Get("Wild")
			local before = mine:Stats()
			expect(before.bodies > 0).toBe(true)
			-- Four seconds in which the server says nothing at all.
			local tick = h.adapters._step
			h.adapters._step = nil
			go(c, 4)
			expect(mine:Stats().all).toBe(before.all)
			expect(mine:Stats().bodies >= before.bodies).toBe(true)
			h.adapters._step = tick
			go(c, 1)
			expect(mine:Row(Wild:Near(335, 330, 60)[1].key) ~= nil).toBe(true)
			expect(problems(c)).toEqual({})
		end)

		it("lays a leaf over whoever has no body yet, and leaves nothing behind", function()
			local _, _, _, c = world()
			go(c, 4)
			local mine = c.kernel:Get("Wild")
			expect(mine:Stats().leaves).toBe(0) -- all bodies are here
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
			expect({ tuft:Count(), #c.world.workspace:GetChildren() - before }).toEqual({ 2, 2 })
			tuft:Lift(row, 1)
			tuft:Step(1.3)
			expect({ tuft:Count(), row.tuft }).toEqual({ 1, nil })
			tuft:Step(1.7)
			offs[1]()
			expect({ tuft:Count(), #c.world.workspace:GetChildren() - before }).toEqual({ 0, 0 })
			expect(problems(c)).toEqual({})
		end)

		it("asks first for the bodies of those who live where she comes down", function()
			local _, _, Wild, c = world()
			go(c, 2)
			local Critters = c.kernel.Core.Critters
			local real, names = Critters.Preload, {}
			Critters.Preload = function(line, form, stuff)
				table.insert(names, line .. form .. stuff)
				return real(line, form, stuff)
			end
			c.world.workspace.CurrentCamera.CFrame = t.Roblox.CFrame.new(335, 900, 900)
			local near = Wild:Near(335, 330, 120)[1]
			c.kernel:Get("Wild"):Soon(near.x, near.z)
			go(c, 1.5)
			Critters.Preload = real
			expect(#names > 0).toBe(true)
			expect(#names <= 16).toBe(true)
			expect(table.find(names, near.line .. (near.size + 1) .. near.stuff) ~= nil).toBe(true)
			expect(problems(c)).toEqual({})
		end)

		it("tells the ring who wants to play, and when it has given up", function()
			local _, _, Wild, c = world()
			local told = {}
			c.world:Run(function()
				c.kernel:_cue("Wild.Bowed"):Connect(function(who)
					table.insert(told, "bowed " .. who.key)
				end)
				c.kernel:_cue("Wild.Rested"):Connect(function(who)
					table.insert(told, "rested " .. who.key)
				end)
			end)
			go(c, 3)
			local one = { key = Wild:Spawn({ line = "staticat", stuff = "ink", size = 1, x = 352, z = 330 }) }
			go(c, 3)
			Wild:Tell(one.key, "bow", 2)
			go(c, 4)
			expect(table.find(told, "bowed " .. one.key) ~= nil).toBe(true)
			expect(table.find(told, "rested " .. one.key) ~= nil).toBe(true)
			expect(problems(c)).toEqual({})
		end)
	end)
end
