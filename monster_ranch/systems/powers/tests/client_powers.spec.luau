-- With a thumb: the light is there in the frame of the press, others see it too, and everything stands where it stood.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local FRAME = 1 / 30
	local one: { any }? = nil

	-- The real server and client of the open world, as far as powers need it, on the meadow of Toon. One for all cases: to open it takes
	-- a minute on a busy machine, and four of them were more than a run is given (24 Dec, "no answer within 300 s").
	local function game(): (any, any, any, any)
		if one then
			local h, p, c, Powers = table.unpack(one)
			for _ = 1, 40 do -- she catches her breath after the last case
				if Powers:Ready() and Powers._play:Count() == 0 then
					break
				end
				c:Advance(0.5, FRAME)
			end
			return h, p, c, Powers
		end
		local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount", "powers" } })
		local p = h:Join()
		local c =
			t.ClientHarness.new(h, p, { clients = { "big", "land", "friends", "mount", "hud", "powers" } })
		c:Advance(1, FRAME)
		one = { h, p, c, c.kernel:Get("Powers") }
		return h, p, c, c.kernel:Get("Powers")
	end
	-- Beside something with a key, so that a kitten has what to reach for.
	local function beside(h, p, c): any
		local Land = h:System("Land")
		for _, row in Land:Things(0, 0, 500) do
			if row.natural == 1 and not row.lost then -- lost: it lies under the sleeping dog
				h:System("Mount"):Put(p, row.x + 8, Land:Height(row.x + 8, row.z), row.z, "test")
				c:Advance(0.6, FRAME)
				return row
			end
		end
		error("nothing on the meadow")
	end

	describe("Powers on the screen", function()
		it("shows at the touch, adopts the server's word, lets go again", function()
			local h, p, c, Powers = game()
			beside(h, p, c)
			expect(Powers:Ready()).toBe(true)
			c.network.lag = 0.4
			c:Press("Q")
			local play = Powers._play
			expect(play:Count()).toBe(1)
			expect(play.list[1].id).toBe(0)
			expect(Powers:Ready()).toBe(false)
			c:Advance(1, FRAME)
			expect(play:Count()).toBe(1)
			expect(play.list[1].id > 0).toBe(true)
			c.network.lag = 0
			expect(#h:System("Powers"):Airs(h:System("Mount"):Where(p).x, h:System("Mount"):Where(p).z, 40)).toBe(
				1
			)
			c:Advance(8, FRAME)
			expect(play:Count()).toBe(0)
			expect(Powers:Ready()).toBe(true)
			expect(table.concat(c:Problems(), " | ")).toBe("")
		end)

		it("X on a pad casts and touches nothing beside her, and touches again while she rests", function()
			local h, p, c, Powers = game()
			beside(h, p, c)
			c:Advance(0.5, FRAME)
			local touched = 0
			local stop = c.kernel.Core.UI.Touch({
				At = function()
					return c.kernel:Get("Mount"):Place().Position
				end,
				Do = function()
					touched += 1
				end,
			})
			c:Advance(0.3, FRAME)
			c:Press("ButtonX")
			c:Advance(0.3, FRAME)
			expect({ Powers._play:Count(), touched }).toEqual({ 1, 0 })
			c:Press("ButtonX")
			c:Advance(0.3, FRAME)
			expect({ Powers._play:Count(), touched }).toEqual({ 1, 1 })
			stop()
			expect(table.concat(c:Problems(), " | ")).toBe("")
		end)

		it("lends its button and keys, and gets them back", function()
			local _, _, c, Powers = game()
			local pressed = 0
			local back = Powers:Lend({
				Power = function()
					return "comet"
				end,
				Fill = function()
					return 1
				end,
				Do = function()
					pressed += 1
				end,
			})
			c:Advance(0.3, FRAME)
			c:Press("Q")
			expect(pressed).toBe(1)
			expect(Powers._play:Count()).toBe(0)
			back()
			c:Press("Q")
			expect(pressed).toBe(1)
			expect(Powers._play:Count()).toBe(1)
			expect(table.concat(c:Problems(), " | ")).toBe("")
		end)

		it("puts every thing back where it stood", function()
			local h, p, c, Powers = game()
			local row = beside(h, p, c)
			local Land = c.kernel:Get("Land")
			for _ = 1, 60 do -- the land is read a slice a frame
				if Land:Root(row.key) then
					break
				end
				c:Advance(0.5, FRAME)
			end
			local root = Land:Root(row.key)
			expect(root ~= nil).toBe(true)
			local stood = root:GetPivot()
			local n = 0
			for _, power in t.Content("Powers").List do
				n += 1
				local at = h:System("Mount"):Where(p)
				local told = {
					id = 900 + n,
					line = "staticat",
					power = power.id,
					stuff = "ink",
					size = 1,
					shape = "line",
					x = at.x,
					z = at.z,
					tx = row.x - 82,
					tz = row.z,
					reach = 90,
					land = "toon",
					keys = { row.key },
					user = 1,
					step = 1,
					from = false,
					meet = false,
					awake = 1,
					quiet = false,
				}
				c.world:Run(function()
					Powers._play:Show(told)
				end)
				c:Advance(0.8, FRAME)
				c.world:Run(function()
					Powers._play:Clear()
				end)
				c:Advance(0.1, FRAME)
				expect((root:GetPivot().Position - stood.Position).Magnitude < 0.01).toBe(true)
			end
			expect(table.concat(c:Problems(), " | ")).toBe("")
		end)

		it("under embers a kitten that jumps at a lamp is carried up, and falls when it is over", function()
			local h, p, c = game()
			local Warm = t.Shared("Powers", "Warm")
			local Land, Mount = h:System("Land"), c.kernel:Get("Mount")
			local lamp
			-- With the sky open over it: what is put under something is put on top of it (63.9 studs before any jump, 25 Dec).
			local function open(one: any): boolean
				return Land:Height(one.x + 4, one.z + 4) - Land:Floor(one.x + 4, one.z + 4) < 1
			end
			for _, row in Land:Things(0, 0, 700) do
				if Warm.is(row.recipe) and row.natural <= 1 and not row.lost and open(row) then
					lamp = row
					break
				end
			end
			expect(lamp ~= nil).toBe(true)
			local x, z = lamp.x + 4, lamp.z + 4
			local function highest(): number
				h:System("Mount"):Put(p, x, Land:Floor(x, z), z, "test")
				c:Advance(0.6, FRAME)
				c.world:Run(function()
					Mount:Fling(40) -- a kitten's jump
				end)
				local top = 0
				for _ = 1, 24 do
					c:Advance(0.25, FRAME)
					top = math.max(top, Mount:Place().Position.Y - Land:Floor(x, z))
				end
				return top
			end
			local jump = highest()
			expect(jump > 1 and jump < 20).toBe(true)
			Land:SetWeather("toon", "ember", 60)
			c:Advance(10, FRAME)
			local top = highest()
			if not (top > jump + 10 and top < 60) then
				error(string.format("%s: a jump %.1f, in the warm air %.1f", lamp.recipe, jump, top))
			end
			Land:SetWeather("toon", "clear", 1)
			c:Advance(6, FRAME)
			expect(Mount:Place().Position.Y - Land:Floor(x, z) < top - 10).toBe(true)
			expect(table.concat(c:Problems(), " | ")).toBe("")
		end)
	end)
end
