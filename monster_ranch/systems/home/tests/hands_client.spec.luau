-- Two things in one go: one on another, a row out of a tail, a second one by holding, into a house and all of it back again.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Things = t.Shared("Home", "Rules"), t.Shared("Home", "Things")
	local Vector2, Vector3, CFrame = t.Roblox.Vector2, t.Roblox.Vector3, t.Roblox.CFrame
	local FRAME = 1 / 30

	local function boot(before)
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
						return { "m1", "m2" }
					end,
					Team = function()
						return { "m1", "m2" }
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
		if before then
			before(h, p)
		end
		h:Step()
		local c = t.ClientHarness.new(h, p, { viewport = Vector2.new(568, 320) })
		c:Advance(1.2, FRAME)
		local home = c.kernel:Get("Home")
		return h, p, c, home, home:_parts()
	end
	local function inside(c, fn)
		c.world:Run(fn)
	end
	local function stand(c, site, x, z)
		c.character.PrimaryPart.CFrame = Rules.frame(site) * CFrame.new(x, 3, z)
		c:Advance(0.6, FRAME)
	end
	local function press(c, name)
		c:Click(c.playerGui:FindFirstChild(name, true) or error("nothing is called " .. name))
		c:Advance(0.6, FRAME)
	end
	local function pieces(h, p)
		return h:System("Home"):Pieces(p)
	end

	local function seen(c, at)
		local point = c.world.workspace.CurrentCamera:WorldToScreenPoint(at)
		return Vector2.new(point.X, point.Y)
	end
	local function pull(c, from, to)
		local finger = c:Finger(from)
		for step = 1, 6 do
			finger:Move(from + (to - from) * (step / 6))
			c:Advance(0.07, FRAME)
		end
		finger:Up()
		c:Advance(0.8, FRAME)
	end

	describe("Home, hands of the client", function()
		it("pulls one onto another, which carries it, and takes it back", function()
			local a, b
			local h, p, c, home = boot(function(h, p)
				a = h:System("Home"):Add(p, "toon/cottage", 0, 4)
				b = h:System("Home"):Add(p, "toon/sheep", 12, 4)
			end)
			stand(c, home:Mine(), 0, 22)
			press(c, "HomeBuild")
			local build = home:_parts().build
			local house, sheep = home:Root(Rules.key(p.UserId, a)), home:Root(Rules.key(p.UserId, b))
			inside(c, function()
				build:Choose(a)
				build:Size(1)
			end)
			c:Advance(1.5, FRAME)
			inside(c, function()
				build:Choose(b)
			end)
			c:Advance(1, FRAME)
			local high = Things.get("toon/cottage").height * house.Scale
			pull(c, seen(c, sheep.At.Position), seen(c, house.At.Position + Vector3.new(0, 0.8 * high, 0)))
			expect(pieces(h, p)[b].on).toBe(a)
			expect(pieces(h, p)[b].at).toBe("top")
			inside(c, function()
				build:Choose(nil)
			end)
			c:Advance(1.5, FRAME)
			expect(math.abs(sheep.At.Position.Y - house.At.Position.Y - high) < 0.4).toBe(true)
			local before = sheep.At.Position.Y
			inside(c, function()
				build:Choose(a)
				build:Size(2)
			end)
			c:Advance(2.5, FRAME)
			expect(sheep.At.Position.Y > before * 2).toBe(true)
			-- Back: the size, then the sheep is on the grass again.
			press(c, "HomeSize1")
			inside(c, function()
				build:Choose(nil)
			end)
			c:Advance(0.5, FRAME)
			for _ = 1, 3 do
				press(c, "HomeBack")
				c:Advance(0.8, FRAME)
			end
			expect(pieces(h, p)[b].on).toBeNil()
			expect(pieces(h, p)[b].x).toBe(12)
			expect(c:Problems()).toEqual({})
		end)

		it("draws a row out of the tail and a second one out of a still finger", function()
			local a
			local h, p, c, home = boot(function(h, p)
				a = h:System("Home"):Add(p, "toon/sheep", -20, 10)
				h:System("Bag"):Add(p, "thing", "toon/sheep", 9, "test")
			end)
			stand(c, home:Mine(), -10, 24)
			press(c, "HomeBuild")
			local build = home:_parts().build
			inside(c, function()
				build:Choose(a)
			end)
			c:Advance(1, FRAME)
			local count = Rules.count(pieces(h, p))
			local tail = seen(c, build.it.tail.Position)
			pull(c, tail, tail + Vector2.new(150, 0))
			local more = Rules.count(pieces(h, p)) - count
			expect(more >= 2 and more <= 9).toBe(true)
			expect(h:System("Bag"):Count(p, "thing", "toon/sheep")).toBe(9 - more)
			expect(next(home:_parts().mine.coming)).toBeNil()
			inside(c, function()
				build:Choose(nil)
			end)
			c:Advance(0.5, FRAME)
			press(c, "HomeBack")
			c:Advance(1, FRAME)
			expect(Rules.count(pieces(h, p))).toBe(count)
			local sheep = home:Root(Rules.key(p.UserId, a))
			local finger = c:Finger(seen(c, sheep.At.Position + Vector3.new(0, 0.6, 0)))
			c:Advance(0.8, FRAME)
			finger:Up()
			c:Advance(1, FRAME)
			expect(Rules.count(pieces(h, p))).toBe(count + 1)
			expect(c:Problems()).toEqual({})
		end)

		it("puts a thing into a house and the furnished house into the bag, and out again", function()
			local a, b
			local h, p, c, home = boot(function(h, p)
				a = h:System("Home"):Add(p, "toon/cottage", 0, 4)
				b = h:System("Home"):Add(p, "toon/sheep", 14, 4)
				h:System("Big"):SetSize(p, Rules.key(p.UserId, a), 1)
			end)
			stand(c, home:Mine(), 0, 22)
			press(c, "HomeBuild")
			local build = home:_parts().build
			inside(c, function()
				build:Choose(b)
			end)
			c:Advance(1, FRAME)
			local house, sheep = home:Root(Rules.key(p.UserId, a)), home:Root(Rules.key(p.UserId, b))
			pull(c, seen(c, sheep.At.Position), seen(c, house.At.Position + Vector3.new(0, 0.6, 0)))
			expect(pieces(h, p)[b].at).toBe("heart")
			inside(c, function()
				build:Choose(nil)
			end)
			c:Advance(0.6, FRAME)
			expect(home:Root(Rules.key(p.UserId, b))).toBeNil() -- the door is shut
			inside(c, function()
				build:Choose(a)
			end)
			press(c, "HomeAway")
			c:Advance(1, FRAME)
			expect(pieces(h, p)[a]).toBeNil()
			expect(#h:Section(p, "Home").cases.c1).toBe(2)
			press(c, "Shelf_!c1")
			c:Advance(1, FRAME)
			expect(h:Section(p, "Home").cases.c1).toBeNil()
			local inn = 0
			for _, piece in pieces(h, p) do
				inn += if piece.at == "heart" then 1 else 0
			end
			expect(inn).toBe(1)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
