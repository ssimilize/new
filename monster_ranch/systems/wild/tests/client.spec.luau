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
		h:Advance(((12 - h:System("Land"):Hour()) % 24) * t.Content("Lands").DAY / 24)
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

		it(
			"puts one piece on the head of everybody who is wild, and it flies off whoever becomes a friend",
			function()
				local h, _, Wild, c = world()
				go(c, 4)
				local mine = c.kernel:Get("Wild")
				local stats = mine:Stats()
				expect(stats.marks > 0).toBe(true)
				expect(stats.marks <= stats.bodies).toBe(true)
				local function piece(critter)
					for _, one in critter.model:GetDescendants() do
						if string.find(one.Name, "mark_") then
							return one
						end
					end
					return nil
				end
				local key, body
				for _, row in Wild:Near(335, 330, 120) do
					local one = mine:Body(row.key)
					if one and piece(one) then
						key, body = row.key, one
						break
					end
				end
				expect(body ~= nil).toBe(true)
				-- Won: the body goes, the piece flies and is gone a moment later.
				Wild:Remove(key, "joined")
				go(c, 0.4)
				expect(mine:Body(key)).toBe(nil)
				expect(mine:Stats().flying).toBe(1)
				go(c, 2)
				expect(mine:Stats().flying).toBe(0)
				-- On somebody else's critter: it grows with her, and she shakes it off.
				local pet = c.kernel.Core.Critters.New({
					line = "staticat",
					form = 2,
					stuff = "plush",
					size = 8,
					own = true,
				})
				pet:Place(t.Roblox.CFrame.new(335, 40, 330))
				go(c, 2)
				local before = mine:Stats().marks
				local off = mine:Wear(pet, "plush")
				go(c, 0.5)
				expect(piece(pet) ~= nil).toBe(true)
				expect(mine:Stats().marks >= before).toBe(true)
				pet:Resize(16, 0)
				go(c, 0.5)
				expect(piece(pet) ~= nil).toBe(true)
				off(true)
				off(true)
				go(c, 0.5)
				expect(piece(pet)).toBe(nil)
				expect(mine:Stats().flying).toBe(1)
				go(c, 2)
				expect(mine:Stats().flying).toBe(0)
				off()
				pet:Destroy()
				expect(h ~= nil and problems(c)).toEqual({})
			end
		)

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

		it(
			"tells the workshop who may be her next fight: the nearest one awake, and nobody when she is alone",
			function()
				local _, _, Wild, c, stand = world()
				local Critters = c.kernel.Core.Critters
				local real, asked, told = Critters.Foe, 0, nil
				Critters.Foe = function(line, stuff, form)
					asked += 1
					told = line and { line, stuff, form }
					return true
				end
				go(c, 3)
				expect(asked >= 6 and asked <= 12).toBe(true)
				expect(told ~= nil).toBe(true)
				Wild:Spawn({ line = "staticat", stuff = "ink", size = 2, x = 336, z = 331 })
				go(c, 2)
				expect(told).toEqual({ "staticat", "ink", 3 })
				stand(-600, -600)
				go(c, 12)
				expect(told).toBe(nil)
				Critters.Foe = real
				expect(problems(c)).toEqual({})
			end
		)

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
