-- Building with one thumb: out of the bag, pulled, turned, through the four sizes, away; and what a neighbour sees of it.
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

	describe("Home, client", function()
		it("sets a house down, pulls, turns, grows and pockets it with one thumb", function()
			local h, p, c, home = boot(function(h, p)
				h:System("Bag"):Add(p, "thing", "toon/cottage", 2, "test")
			end)
			local site = home:Mine()
			expect(site.id).toBe("s20")
			stand(c, site, 0, 20)
			press(c, "HomeBuild")
			expect(home:Placing()).toBe(true)
			press(c, "Shelf_toon/cottage")
			c:Advance(1, FRAME)
			expect(pieces(h, p).p2.recipe).toBe("toon/cottage")
			expect(h:System("Bag"):Count(p, "thing", "toon/cottage")).toBe(1)
			local build = home:_parts().build
			local was = table.clone(pieces(h, p).p2)
			-- Pulled with a finger that starts on it.
			local piece = home:Root(Rules.key(p.UserId, "p2"))
			local at = c.world.workspace.CurrentCamera:WorldToScreenPoint(piece.At.Position)
			local finger = c:Finger(Vector2.new(at.X, at.Y))
			finger:Move(Vector2.new(at.X + 60, at.Y))
			c:Advance(0.1, FRAME)
			finger:Move(Vector2.new(at.X + 90, at.Y + 4))
			finger:Up()
			c:Advance(1, FRAME)
			local now = pieces(h, p).p2
			expect(now.x ~= was.x or now.z ~= was.z).toBe(true)
			press(c, "HomeTurn")
			expect(pieces(h, p).p2.turn).toBe(1)
			-- 2 friends and 2 for the step are 4 lights: a house costs 3, a hill 8.
			for size = 1, 2 do
				press(c, "HomeSize" .. size)
				c:Advance(1.5, FRAME)
				expect(pieces(h, p).p2.size).toBe(size)
				local want = Things.scale(Things.get("toon/cottage"), size)
				expect(math.abs(piece.Scale - want) < 0.02 * want).toBe(true)
			end
			press(c, "HomeSize3")
			expect(pieces(h, p).p2.size).toBe(2)
			press(c, "HomeSize0")
			c:Advance(1.5, FRAME)
			expect(pieces(h, p).p2.size).toBe(0)
			press(c, "HomeAway")
			c:Advance(0.6, FRAME)
			expect(pieces(h, p).p2).toBeNil()
			expect(home:Root(Rules.key(p.UserId, "p2"))).toBeNil()
			expect(h:System("Bag"):Count(p, "thing", "toon/cottage")).toBe(2)
			press(c, "HomeDone")
			expect(home:Placing()).toBe(false)
			expect(build.it).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("keeps what is asked while the first answer is on its way", function()
			local h, p, c, home = boot(function(h, p)
				h:System("Bag"):Add(p, "thing", "toon/sheep", 1, "test")
			end)
			stand(c, home:Mine(), 0, 20)
			local build = home:_parts().build
			inside(c, function()
				home:Build("toon/sheep")
				build:Turn()
				build:Turn()
				build:Size(1)
				build:Choose(nil)
			end)
			c:Advance(2.5, FRAME)
			local sheep = pieces(h, p).p2
			expect(sheep.turn).toBe(2)
			expect(sheep.size).toBe(1)
			inside(c, function()
				home:Build("toon/sheep") -- there is no second one
			end)
			c:Advance(1.5, FRAME)
			expect(Rules.count(pieces(h, p))).toBe(2)
			expect(next(home:_parts().mine.coming)).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("shows a neighbour's ranch, in the sizes it has, and lets go of it", function()
			local b
			local h, _, c, home = boot(function(h)
				b = h:Join()
				h:System("Bag"):Add(b, "thing", "toon/cottage", 1, "test")
				h:Call(b, "Home.Place", { recipe = "toon/cottage", x = 10, z = 0, turn = 3 })
				h:Advance(1)
				h:Call(b, "Big.Size", { key = Rules.key(b.UserId, "p2"), size = 2 })
			end)
			local site = h:System("Home"):Site(b)
			stand(c, site, 0, 30)
			c:Advance(3, FRAME)
			local key = Rules.key(b.UserId, "p2")
			local piece = home:Root(key)
			expect(piece ~= nil).toBe(true)
			expect(math.abs(piece.Scale - Things.scale(Things.get("toon/cottage"), 2)) < 0.05).toBe(true)
			expect(home:_parts().here()).toBe(false) -- not invited
			h:Call(b, "Big.Size", { key = key, size = 0 })
			c:Advance(2, FRAME)
			expect(piece.Scale < 0.2).toBe(true)
			local folder = home:_parts().others[b.UserId].folder
			h:Leave(b)
			c:Advance(2, FRAME) -- the server here steps once a second, and the phone looks four times a second
			expect(home:Root(key)).toBeNil()
			expect(folder.Parent).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("plays with what one walks into, and a hill does not swallow anybody", function()
			local h, p, c, home, parts = boot(function(h, p)
				h:System("Bag"):Add(p, "thing", "toon_bouncer", 1, "test")
				h:System("Home"):Add(p, "toon_bouncer", 10, 0)
			end)
			stand(c, home:Mine(), 30, 20)
			c:Advance(1, FRAME)
			local slot = h:System("Home"):Find(p, "toon_bouncer")
			local piece = parts.mine.pieces[slot]
			local spot = parts.mine.want[slot]
			local played = 0
			parts.mine:Extra("spec", {
				Played = function()
					played += 1
				end,
			})
			stand(c, home:Mine(), spot.x, spot.z)
			expect(played).toBe(1)
			stand(c, home:Mine(), 40, 20)
			c:Advance(4, FRAME)
			stand(c, home:Mine(), spot.x + 1, spot.z)
			h:Call(p, "Big.Size", { key = Rules.key(p.UserId, slot), size = 2 })
			c:Advance(0.2, FRAME)
			expect(c.character.PrimaryPart.AssemblyLinearVelocity.Magnitude > 20).toBe(true)
			c:Advance(2, FRAME)
			expect(piece.Scale > 2).toBe(true)
			expect(
				(piece.At.Position - Vector3.new(0, piece.At.Y, 0) - (Rules.frame(home:Mine()) * Vector3.new(
					spot.x,
					0,
					spot.z
				))).Magnitude < 0.1
			).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
