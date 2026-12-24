-- The tailor of Toon in his street: one walks in, three dolls have one's own face, one buys, comes out in it, and the others see it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rows = t.Shared("HeroStudio", "Rows")
	local Tailors = t.Shared("HeroStudio", "Tailors")
	local Vector2, CFrame = t.Roblox.Vector2, t.Roblox.CFrame
	local FRAME = 1 / 15

	local function client(h, p)
		local c = t.ClientHarness.new(h, p, {
			clients = { "bag", "hud", "hero_studio" },
			viewport = Vector2.new(568, 320),
			touch = true,
		})
		c:Advance(1, FRAME)
		return c
	end

	describe("HeroStudio: the tailor of Toon Meadows", function()
		it("is walked into, shows oneself three times, sews, and everybody sees it", function()
			local h = t.TestKernel.new({
				systems = { "bag", "hero_studio" },
				stubs = {
					Mount = {
						Where = function()
							return { land = "toon", x = 0, y = 0, z = 0 }
						end,
					},
				},
			})
			local p, other = h:Join(), h:Join()
			for _, player in { p, other } do
				h:Call(player, "HeroStudio.Save", { outfit = 1, code = h:System("HeroStudio"):Code(player) })
			end
			h:Advance(1)
			local c = client(h, p)
			local row = Tailors.ById.toon
			local place = CFrame.new(row.x, 0, row.z) * CFrame.Angles(0, math.rad(row.turn), 0)
			local function stand(z)
				c.character.PrimaryPart.CFrame = place * CFrame.new(-2, 3, z)
				c:Advance(3, FRAME)
			end
			local function shop()
				return c.world.workspace:FindFirstChild("Tailor_toon")
			end
			local function dolls()
				local n = 0
				for _, one in shop() and shop():GetChildren() or {} do
					n += if one.Name == "Hero" then 1 else 0
				end
				return n
			end
			stand(600)
			expect(shop()).toBeNil()
			stand(120) -- from the other end of the street: the shop, no doll yet
			expect(shop() ~= nil).toBe(true)
			expect(dolls()).toBe(0)
			stand(6)
			expect(dolls()).toBe(3)
			c:Press("E")
			c:Advance(1.5, FRAME)
			local first = Rows.From["tailor/toon"][1]
			local function card()
				return c.playerGui:FindFirstChild("Piece_" .. first.slot .. "_" .. first.id, true)
			end
			local hung = card()
			expect(hung ~= nil).toBe(true)
			expect(c:Problems({ "left out" })).toEqual({})
			h:System("Bag"):Add(p, "stuff", "ink", first.way.n, "test")
			c:Advance(0.5, FRAME)
			expect(card() == hung).toBe(true) -- a full bag moves the seam under it and hangs nothing anew
			c:Click(card())
			c:Advance(0.8, FRAME)
			expect(c:Problems({ "left out" })).toEqual({})
			c:Click(c.playerGui:FindFirstChild("Sew", true))
			c:Advance(4, FRAME)
			expect(h:System("HeroStudio"):Has(p, first.path)).toBe(true)
			c:Click(c.playerGui:FindFirstChild("Close", true))
			c:Advance(1, FRAME)
			expect(dolls()).toBe(3)
			-- On her own screen, and on that of somebody else.
			expect(table.find(c.kernel:Get("HeroStudio"):Look().pieces, first.path) ~= nil).toBe(true)
			local seen = client(h, other).kernel:Get("HeroStudio"):Look(p.UserId)
			expect(table.find(seen.pieces, first.path) ~= nil).toBe(true)
			stand(100)
			expect(dolls()).toBe(0)
			stand(600)
			expect(shop()).toBeNil()
			expect(c:Problems({ "left out" })).toEqual({})
		end)
	end)
end
