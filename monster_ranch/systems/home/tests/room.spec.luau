-- A house from inside: which size of guest it lets in, where the walls are, and that one is out again in every case.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Rooms = t.Shared("Home", "Rules"), t.Shared("Home", "Rooms")
	local CFrame, Vector3 = t.Roblox.CFrame, t.Roblox.Vector3
	local FRAME = 1 / 30

	-- So many friends, each of another family: that many lights of the home.
	local function names(count)
		local list = {}
		for index = 1, count do
			list[index] = "m" .. index
		end
		return list
	end

	describe("Home, rooms", function()
		it("keeps one within its walls and lets one out through the door", function()
			for _, shape in { "square", "round" } do
				local frame = CFrame.new(100, 7, -40) * CFrame.Angles(0, 1.1, 0)
				local world = Rooms.world(frame, shape, 2)
				local function at(u, v)
					local p = frame * Vector3.new(u, 0, v)
					local x, z, wall = world.push(p.X, p.Z, 1, 7, 12, 5)
					local own = frame:PointToObjectSpace(Vector3.new(x, 7, z))
					return own.X, own.Z, wall
				end
				local u, v, wall = at(3, -2)
				expect(math.abs(u - 3) < 1e-6 and math.abs(v + 2) < 1e-6 and wall == nil).toBe(true)
				u, v, wall = at(-30, -4)
				expect(wall).toBe("wall")
				expect(math.sqrt(u * u) <= 9.01 and math.abs(v) <= 9.01).toBe(true)
				_, v = at(8, 14) -- beside the door is wall
				expect(v <= 9.01).toBe(true)
				_, v = at(0.5, 12)
				expect(math.abs(v - 12) < 0.01).toBe(true)
				expect(Rooms.left(frame, 2, frame * Vector3.new(0, 0, 12))).toBe(true)
				expect(Rooms.left(frame, 2, frame * Vector3.new(0, 0, 8))).toBe(false)
				expect(world.ground(0, 0)).toBe(7)
				expect(world.roof(0, 0)).toBe(22)
			end
			expect(Rooms.shape("toon/cottage")).toBe("square")
			-- A passage to the next room, 24 studs to the side and a stud higher.
			local frame = CFrame.new(0, 7, 0)
			local ways = { { to = Vector3.new(24, 8, 0), wide = 3 } }
			local sewn = Rooms.world(frame, "square", 2, nil, nil, ways)
			local x, z = sewn.push(13, 1, 1, 7, 12, 5)
			expect(x == 13 and z == 1).toBe(true)
			x, z = sewn.push(13, 6, 1, 7, 12, 5) -- beside the arch is wall
			expect(x <= 9.01 and z == 6).toBe(true)
			expect(sewn.ground(24, 0)).toBe(8)
			expect(sewn.ground(5, 0)).toBe(7)
			expect(Rooms.shape("fluff_igloo")).toBe("round")
		end)

		it("opens for who walks up to the door, shows what is inside, and shuts behind", function()
			local size, worlds, slot, inn, firm = 0, {}, nil, nil, false
			local h = t.TestKernel.new({
				systems = { "big", "bag", "home" },
				stubs = {
					Land = {
						Height = function()
							return 0
						end,
					},
					Mount = {
						Where = function()
							return nil
						end,
						Busy = function()
							return nil
						end,
					},
					Friends = {
						List = function()
							return names(8)
						end,
						Team = function()
							return names(8)
						end,
						Get = function(_, _, id)
							return { line = "line_" .. id, stuff = "ink", coat = false, hat = false }
						end,
						Key = function(_, p, id)
							return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
						end,
					},
				},
			})
			local p = h:Join()
			local Home = h:System("Home")
			slot = Home:Add(p, "toon/cottage", 0, 10)
			local key = Rules.key(p.UserId, slot)
			expect(h:System("Big"):SetSize(p, key, 1)).toBe(true)
			h:System("Bag"):Add(p, "thing", "toon/sheep", 1, "test")
			inn = h:Call(
				p,
				"Home.Place",
				{ recipe = "toon/sheep", x = 0, z = 0, turn = 0, on = slot, at = "heart" }
			).slot
			h:Step()
			local c = t.ClientHarness.new(h, p)
			local get = c.kernel.Get
			c.kernel.Get = function(self, name)
				if name == "Mount" then
					return {
						Busy = function() end,
						Lead = function() end,
						Place = function()
							return c.character.PrimaryPart.CFrame
						end,
						Take = function()
							return not firm
						end,
						Give = function() end,
						Fling = function() end,
						Carry = function(_, carry)
							c.character.PrimaryPart.CFrame = carry.hero
						end,
						Body = function() end,
						Size = function()
							return size
						end,
						World = function(_, world)
							table.insert(worlds, world or false)
						end,
						Solids = function()
							return nil
						end,
						Eye = function()
							return { yaw = 0 }
						end,
					}
				end
				return get(self, name)
			end
			c:Advance(1.2, FRAME)
			local home = c.kernel:Get("Home")
			local frame = Rules.frame(home:Mine())
			local function stand(x, z)
				c.character.PrimaryPart.CFrame = frame * CFrame.new(x, 3, z)
				c:Advance(0.8, FRAME)
			end
			stand(0, 30)
			local inner = Rules.key(p.UserId, inn)
			expect(home:Root(key) ~= nil and home:Root(inner) == nil).toBe(true)
			size = 1
			stand(0, 15) -- as large as the house: no
			expect(#worlds).toBe(0)
			stand(0, 30)
			size = 0
			stand(0, 15)
			expect(type(worlds[1])).toBe("table")
			-- One hop over the doorstep, and she is in the room.
			local function own(): Vector3
				return frame:PointToObjectSpace(c.character.PrimaryPart.Position)
			end
			expect(own().Z < 14).toBe(true)
			expect(home:Yard().open).toBe(slot)
			expect(home:Root(inner) ~= nil).toBe(true)
			local walls = home:Yard().folder:FindFirstChild("HomeRoomLamp")
			expect(walls ~= nil).toBe(true)
			stand(0, 30)
			expect(worlds[2]).toBe(false)
			expect(home:Yard().open).toBeNil()
			expect(home:Root(inner)).toBeNil()
			-- Out through the door and still before it: it stays shut until one has stepped away.
			c:Advance(1, FRAME)
			stand(0, 15)
			stand(0, 17.2)
			local count = #worlds
			c:Advance(2, FRAME)
			expect(#worlds).toBe(count)
			expect(home:Yard().open).toBeNil()
			stand(0, 30)
			table.clear(worlds)
			worlds[1], worlds[2] = true, false
			-- Slow pictures: she stands before the door and the house is whole, until its room has floor and walls.
			c:Advance(1, FRAME)
			local kit = home:Yard().ctx.World.Kit
			local expect_, missing = kit.Expect, { "toon/home_wall_", "toon/home_roof_" }
			kit.Expect = function(self, names, ...)
				local here = expect_(self, names, ...)
				for _, name in if type(names) == "string" then { names } else names do
					for _, late in missing do
						if string.sub(name, 1, #late) == late then
							return false
						end
					end
				end
				return here
			end
			local function whole(): boolean
				local own = home:Yard().pieces[slot]
				for _, part in own.order do
					for _, one in part.list or {} do
						if one.part.LocalTransparencyModifier ~= 0 then
							return false
						end
					end
				end
				return true
			end
			table.clear(worlds)
			stand(0, 15)
			c:Advance(8, FRAME)
			expect(#worlds).toBe(0)
			expect(home:Yard().open).toBeNil()
			expect(whole()).toBe(true)
			missing = { "toon/home_roof_" } -- the walls have come, the roof has not: she has waited long enough
			c:Advance(1, FRAME)
			expect(#worlds).toBe(1)
			expect(home:Yard().open).toBe(slot)
			expect(whole()).toBe(false)
			stand(0, 30)
			-- She pushes on while the door waits, and slides along the round front: it is still this door she wants.
			c:Advance(1, FRAME)
			table.clear(worlds)
			missing = { "toon/home_wall_" }
			stand(0, 15)
			stand(5, 14)
			expect(#worlds).toBe(0)
			missing = {}
			c:Advance(1, FRAME)
			expect(home:Yard().open).toBe(slot)
			expect(math.abs(own().X) < 3 and own().Z < 14).toBe(true)
			kit.Expect = nil
			stand(0, 30)
			-- Something holds her outside of the open room: it does not stay open.
			c:Advance(1, FRAME)
			firm = true
			stand(0, 15)
			expect(home:Yard().open).toBe(slot)
			c:Advance(1.5, FRAME)
			expect(home:Yard().open).toBeNil()
			firm = false
			stand(0, 30)
			expect(whole()).toBe(true)
			-- She falls asleep in her room, is far away in a dream, and wakes where she lay: the room is there again.
			c:Advance(1, FRAME)
			stand(0, 15)
			stand(0, 10)
			expect(home:Yard().open).toBe(slot)
			stand(7000, 0)
			expect(home:Yard().open).toBeNil()
			c:Advance(3, FRAME)
			stand(0, 10)
			c:Advance(2, FRAME)
			expect(home:Yard().open).toBe(slot)
			stand(0, 30)
			expect(home:Yard().open).toBeNil()
			table.clear(worlds)
			worlds[1], worlds[2] = true, false
			-- It grows while I am in it: out I pop.
			c:Advance(1, FRAME)
			stand(0, 15)
			expect(#worlds).toBe(3)
			h:System("Big"):SetSize(p, key, 2)
			c:Advance(0.3, FRAME)
			expect(worlds[4]).toBe(false)
			expect(c:Problems()).toEqual({})
		end)

		it("climbs the pole from one room into the one on top of it, and slides down again", function()
			local h = t.TestKernel.new({
				systems = { "big", "bag", "home" },
				stubs = {
					Land = {
						Height = function()
							return 0
						end,
					},
					Mount = {
						Where = function()
							return nil
						end,
						Busy = function()
							return nil
						end,
					},
					Friends = {
						List = function()
							return names(20)
						end,
						Team = function()
							return names(20)
						end,
						Get = function(_, _, id)
							return { line = "line_" .. id, stuff = "ink", coat = false, hat = false }
						end,
						Key = function(_, p, id)
							return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
						end,
					},
				},
			})
			local p = h:Join()
			local Home, Big = h:System("Home"), h:System("Big")
			h:System("Bag"):Add(p, "thing", "toon/cottage", 1, "test")
			local low = Home:Add(p, "toon/cottage", 0, 10)
			expect(Big:SetSize(p, Rules.key(p.UserId, low), 1)).toBe(true)
			h:Advance(1.2)
			local high = h:Call(
				p,
				"Home.Place",
				{ recipe = "toon/cottage", x = 0, z = 0, turn = 0, on = low, at = "top" }
			).slot
			expect(Big:SetSize(p, Rules.key(p.UserId, high), 1)).toBe(true)
			h:Step()
			local c = t.ClientHarness.new(h, p)
			local get = c.kernel.Get
			c.kernel.Get = function(self, name)
				if name == "Mount" then
					return {
						Busy = function() end,
						Lead = function() end,
						Place = function()
							return c.character.PrimaryPart.CFrame
						end,
						Take = function() end,
						Give = function() end,
						Fling = function() end,
						Carry = function() end,
						Body = function() end,
						Size = function()
							return 0
						end,
						World = function() end,
						Solids = function()
							return nil
						end,
						Eye = function()
							return { yaw = 0 }
						end,
					}
				end
				return get(self, name)
			end
			c:Advance(1.2, FRAME)
			local yard = c.kernel:Get("Home"):Yard()
			local frame = Rules.frame(yard.site)
			local function stand(z)
				c.character.PrimaryPart.CFrame = frame * CFrame.new(0, 3, z)
				c:Advance(0.8, FRAME)
			end
			stand(30)
			stand(15)
			expect(yard.open).toBe(low)
			expect(#yard.room.touches).toBe(1)
			stand(11)
			c.world:Run(function()
				yard.room:Climb(high, true)
			end)
			-- The mount of this spec carries nobody: she is put where the pole has brought her as soon as that room opens.
			local function carried(slot)
				for _ = 1, 60 do
					if yard.open == slot then
						break
					end
					c:Advance(0.1, FRAME)
				end
				expect(yard.open).toBe(slot)
				local feet = yard.pieces[slot].At.Position.Y + 3
				c.character.PrimaryPart.CFrame = frame * CFrame.new(0, feet, 11)
				c:Advance(3, FRAME)
				expect(yard.open).toBe(slot)
			end
			carried(high)
			expect(yard.room.here).toBe(true)
			expect(yard.player.ride).toBeNil()
			c.world:Run(function()
				yard.room:Climb(low, false)
			end)
			carried(low)
			stand(30)
			expect(yard.open).toBeNil()
			expect(#yard.room.touches).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it("walks from one house into the next one it is sewn to", function()
			local h = t.TestKernel.new({
				systems = { "big", "bag", "home" },
				stubs = {
					Land = {
						Height = function()
							return 0
						end,
					},
					Mount = {
						Where = function()
							return nil
						end,
						Busy = function()
							return nil
						end,
					},
					Friends = {
						List = function()
							return names(20)
						end,
						Team = function()
							return names(20)
						end,
						Get = function(_, _, id)
							return { line = "line_" .. id, stuff = "ink", coat = false, hat = false }
						end,
						Key = function(_, p, id)
							return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
						end,
					},
				},
			})
			local p = h:Join()
			local Home = h:System("Home")
			local a, b = Home:Add(p, "toon/cottage", -6, 10), Home:Add(p, "toon/cottage", 6, 10)
			for _, slot in { a, b } do
				expect(h:System("Big"):SetSize(p, Rules.key(p.UserId, slot), 1)).toBe(true)
			end
			h:Step()
			local c = t.ClientHarness.new(h, p)
			c:Advance(1.2, FRAME)
			local yard = c.kernel:Get("Home"):Yard()
			local frame = Rules.frame(yard.site)
			local function stand(x, z)
				c.character.PrimaryPart.CFrame = frame * CFrame.new(x, 3, z)
				c:Advance(0.8, FRAME)
			end
			stand(-6, 30)
			expect(next(yard.extras.seams.all) ~= nil).toBe(true)
			local from, to = yard.want[a].x, yard.want[b].x
			stand(from, yard.want[a].z + 5)
			expect(yard.open).toBe(a)
			expect(#yard.room.ways).toBe(1)
			stand(from, yard.want[a].z)
			expect(yard.open).toBe(a)
			stand(to - 2, yard.want[b].z)
			expect(yard.open).toBe(b)
			stand(to, yard.want[b].z + 9)
			expect(yard.open).toBeNil()
			expect(yard.folder:FindFirstChild("HomePassage")).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("keeps the sizes in a lantern and gives them back in a wave from the gate", function()
			local h = t.TestKernel.new({
				systems = { "big", "bag", "home" },
				stubs = {
					Land = {
						Height = function()
							return 0
						end,
					},
					Mount = {
						Where = function()
							return nil
						end,
						Busy = function()
							return nil
						end,
					},
					Friends = {
						List = function()
							return names(20)
						end,
						Team = function()
							return names(20)
						end,
						Get = function(_, _, id)
							return { line = "line_" .. id, stuff = "ink", coat = false, hat = false }
						end,
						Key = function(_, p, id)
							return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
						end,
					},
				},
			})
			local p = h:Join()
			local Home, Big = h:System("Home"), h:System("Big")
			h:System("Bag"):Add(p, "star", "all", 300, "test")
			h:System("Bag"):Add(p, "stuff", "ink", 20, "test")
			h:Call(p, "Home.Step", { to = 2 })
			local near, far = Home:Add(p, "toon/cottage", 4, 26), Home:Add(p, "toon/cottage", 0, -26)
			for _, slot in { near, far } do
				expect(Big:SetSize(p, Rules.key(p.UserId, slot), 2)).toBe(true)
			end
			h:Step()
			local c = t.ClientHarness.new(h, p)
			c:Advance(0.5, FRAME)
			local home = c.kernel:Get("Home")
			c.character.PrimaryPart.CFrame = Rules.frame(home:Mine()) * CFrame.new(0, 3, 44)
			c:Advance(1.2, FRAME)
			local moods = home:Yard().extras.moods
			expect(moods.all[1].lit).toBe(false)
			moods:Take(1) -- still empty: nothing happens but a word
			expect(home:Root(Rules.key(p.UserId, near)).grown.Goal > 1).toBe(true)
			h:Advance(3)
			moods:Keep(1)
			c:Advance(0.7, FRAME)
			expect(moods.all[1].lit).toBe(true)
			for _, slot in { near, far } do
				Big:SetSize(p, Rules.key(p.UserId, slot), 0)
			end
			h:Step()
			c:Advance(1, FRAME)
			local function goal(slot)
				return home:Root(Rules.key(p.UserId, slot)).grown.Goal
			end
			local small = goal(near)
			expect(small < 1 and goal(far) == small).toBe(true)
			h:Advance(3)
			moods:Take(1)
			c:Advance(0.8, FRAME)
			expect(goal(near) > small and goal(far) == small).toBe(true)
			c:Advance(1.2, FRAME)
			expect(goal(far)).toBe(goal(near))
			expect(c:Problems()).toEqual({})
		end)
	end)
end
