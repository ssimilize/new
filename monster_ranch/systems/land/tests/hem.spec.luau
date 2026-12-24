local MockAdapters = require("../../../scripts/runtime/MockAdapters")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Hem, Config = t.Shared("Land", "Hem"), t.Shared("Land", "Config")
	local Fold, Lands = t.Shared("Land", "Fold"), t.Content("Lands")

	describe("The hem of the folded land", function()
		it("has a place for every stitch, the pictures first, and each only once", function()
			local seen, ground = {}, false
			for i = 1, Hem.CELLS do
				local block, cell = Hem.place(i)
				local key = block * 1000 + cell
				expect(seen[key]).toBeNil()
				seen[key] = true
				local printed = Hem.printed(block, cell)
				expect(printed and ground).toBe(false) -- never back to a picture once the ground has begun
				ground = ground or not printed
			end
			expect(Hem.place(Hem.CELLS + 1)).toBe((Hem.place(1)))
		end)

		it(
			"lies on the front of the first roll, on the side of the open land, and reads from left to right",
			function()
				local land = Hem.land()
				expect(land).toBe("painted")
				for block = 1, Hem.BLOCKS do
					for _, cell in { 1, Hem.COLS, 60, Hem.BLOCK } do
						local at = Hem.spot(land, block, cell)
						local d = Fold.depth(at.Position.X, at.Position.Z)
						expect(d > 15 and d < 80).toBe(true)
						expect(math.abs(at.Position.Y - Fold.Height(at.Position.X, at.Position.Z)) < 2.5).toBe(
							true
						)
						expect(at.RightVector.Z > 0.99).toBe(true) -- she looks east, so south is to her right
					end
					local a, b = Hem.spot(land, block, 1).Position, Hem.spot(land, block, 2).Position
					expect(b.Z - a.Z > Hem.PITCH * 0.9).toBe(true)
				end
				local far, block = Hem.near(land, 640, 150)
				expect(block).toBe(1)
				expect(far < 60).toBe(true)
				expect((Hem.near(land, 0, 0)) > Config.HEM.reach).toBe(true)
				for _, other in Lands.NEXT do -- and every land that is still to come lies beside an open one, or behind one that opens before it
					expect(Lands.ById[other] ~= nil).toBe(true)
				end
			end
		)

		it("takes the colour of whoever sews, and begins again when it is full", function()
			local blocks = Hem.blank()
			local n, touched = Hem.sew(blocks, 0, { 3, 3, 5 })
			expect(n).toBe(3)
			expect(touched[1]).toBe(true)
			local block, cell = Hem.place(3)
			expect(Hem.colour(blocks[block], cell)).toBe(Hem.THREADS[5])
			expect(Hem.colour(blocks[16], 1)).toBeNil()
			Hem.sew(blocks, Hem.CELLS + 2, { 7 })
			expect(Hem.colour(blocks[block], cell)).toBe(Hem.THREADS[7])
			for _, text in blocks do
				expect(#text).toBe(Hem.BLOCK)
			end
		end)
	end)

	describe("Land:Stitch", function()
		it("counts for her, shows at once, and all servers sew at the same cloth", function()
			local network = MockAdapters.network()
			local function world()
				return t.TestKernel.new({ systems = { "big", "land" }, network = network })
			end
			local a, b = world(), world()
			local ann, ben = a:Join(11), b:Join(12)
			a:Advance(2)
			b:Advance(2)
			expect(a:System("Land"):Stitch(ann, 3, "treat")).toBe(3)
			expect(b:System("Land"):Stitch(ben, 2, "egg")).toBe(2)
			expect(a:Client(ann).global.Land.hem.n).toBe(3)
			expect(b:Client(ben).global.Land.hem.n).toBe(2)
			local said = a:LastEvent(ann, "Land.Stitched").payload
			expect(said).toEqual({ n = 3, first = 1, mine = 3 })
			expect(a:Section(ann, "Land").hem.painted).toBe(3)
			for _ = 1, 2 do
				a:Advance(Config.HEM.look + 5)
				b:Advance(Config.HEM.look + 5)
			end
			expect(network.shelf.hem_painted.n).toBe(5)
			local one, two = a:Client(ann).global.Land.hem, b:Client(ben).global.Land.hem
			expect(one.n).toBe(5)
			expect(one).toEqual(two)
		end)

		it("loses nothing while the shelf is away, nor when the last one leaves", function()
			local network = MockAdapters.network()
			local h = t.TestKernel.new({ systems = { "big", "land" }, network = network })
			local p = h:Join(11)
			h:Advance(2)
			network.shelfDown = true
			h:System("Land"):Stitch(p, 4, "dew")
			h:Advance(Config.HEM.trade * 3)
			expect(h:Client(p).global.Land.hem.n).toBe(4)
			network.shelfDown = false
			h:Advance(Config.HEM.trade + 2)
			expect(network.shelf.hem_painted.n).toBe(4)
			h:System("Land"):Stitch(p, 2, "jar")
			h:Leave(p)
			h:Advance(1)
			expect(network.shelf.hem_painted.n).toBe(6)
		end)
	end)

	describe("A finger that sews with stars", function()
		local HomeConfig, Server = t.Shared("Home", "Config"), t.Server("Land", "Hem")
		local function table_of(stars, step, x, z)
			local save, global, now = { hem = {} }, {}, 1e6
			local ctx = {
				Global = function()
					return global
				end,
				DirtyGlobal = function() end,
				Dirty = function() end,
				Section = function()
					return save
				end,
				Now = function()
					return now
				end,
				Net = { Fire = function() end },
				Bus = { Publish = function() end },
			}
			local purse = { stars = stars }
			local tools = {
				Bag = {
					Count = function()
						return purse.stars
					end,
					Take = function(_, _, _, _, n)
						if purse.stars < n then
							return false
						end
						purse.stars -= n
						return true
					end,
				},
				Home = {
					Step = function()
						return step
					end,
				},
				Mount = {
					Where = function()
						return { x = x, z = z }
					end,
				},
			}
			local hem = Server.new(ctx)
			return function(n)
				return hem:Sew({ UserId = 7 }, n, tools)
			end,
				purse,
				function(days)
					now += days * 86400
				end
		end
		local C = Config.HEM

		it("takes only what the next step of her home does not need", function()
			local need = HomeConfig.STEPS[C.step + 1].stars
			local sew, purse = table_of(need + C.price * 2 + 1, C.step, 620, 150)
			expect(sew(10)).toEqual({ ok = true, n = 2, left = C.day - 2 })
			expect(purse.stars).toBe(need + 1)
			expect(sew(1)).toEqual({ ok = false, why = "stars" })
		end)

		it("ends at forty a day, and goes on tomorrow", function()
			local sew, purse, wait = table_of(1e7, C.step, 620, 150)
			for _ = 1, C.day / 10 do
				expect(sew(10).ok).toBe(true)
			end
			expect(sew(1)).toEqual({ ok = false, why = "enough" })
			expect(purse.stars).toBe(1e7 - C.day * C.price)
			wait(1)
			expect(sew(10).left).toBe(C.day - 10)
		end)

		it("not from afar and not before her home is that large", function()
			expect(table_of(1e7, C.step, 0, 0)(1)).toEqual({ ok = false, why = "too far" })
			expect(table_of(1e7, C.step - 1, 620, 150)(1)).toEqual({ ok = false, why = "too early" })
		end)
	end)
end
