-- Tiny wishes, the server: somebody a stud high looks for a home under the doorstep, once a real day (shared/Tiny).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Tiny = t.Shared("Home", "Config"), t.Shared("Home", "Tiny")
	local TOWN = Config.TOWN

	local function boot()
		local at = {}
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home" },
			stubs = {
				Land = {
					Height = function()
						return 0
					end,
				},
				Mount = {
					Where = function(_, p)
						return at[p.UserId]
					end,
					Near = function()
						return true
					end,
					Busy = function()
						return nil
					end,
					Put = function() end,
				},
				Friends = {
					List = function()
						return { "m1" }
					end,
					Team = function()
						return { "m1" }
					end,
					Get = function()
						return { line = "budling", stuff = "ink", coat = false, hat = false }
					end,
					Key = function(_, p, id)
						return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
					end,
				},
			},
		})
		local Home, Bag = h:System("Home"), h:System("Bag")
		local p = h:Join()
		local function home()
			local x, z = Home:Spot(p, 0, 0)
			at[p.UserId] = { x = x, y = 0, z = z }
		end
		home()
		local function tomorrow()
			p = h:Rejoin(p, 86400)
			home()
			h:Advance(1)
			return p, h:Section(p, "Home").tiny
		end
		return h, p, Bag, tomorrow
	end

	describe("Home, tiny wishes", function()
		it("nobody comes to who has nothing small", function()
			local h, p, _, tomorrow = boot()
			expect(h:Section(p, "Home").tiny.want).toBe(false)
			local _, tiny = tomorrow()
			expect({ tiny.want, tiny.n }).toEqual({ false, 0 })
		end)

		it("wishes for something she has, moves in and pays once", function()
			local h, p, Bag, tomorrow = boot()
			Bag:Add(p, "thing", "toon/cottage", 1, "test")
			Bag:Add(p, "thing", "toon/sheep", 1, "test")
			local tiny
			p, tiny = tomorrow()
			local want = tiny.want
			expect(want == "toon/cottage" or want == "toon/sheep").toBe(true)
			p, tiny = tomorrow()
			expect(tiny.want).toBe(want) -- it waits, and is in no hurry
			local other = if want == "toon/sheep" then "toon/cottage" else "toon/sheep"
			local function put(recipe, x, z)
				h:Advance(1)
				return h:Call(p, "Home.Place", { recipe = recipe, x = x, z = z, turn = 0 }).slot
			end
			put(other, -10, 20)
			expect(tiny.want).toBe(want)
			local slot = put(want, -20, 0) -- somewhere else
			expect(tiny.want).toBe(want)
			local stars = Bag:Count(p, "star", "all")
			h:Call(p, "Home.Move", { slot = slot, x = TOWN.x - 10, z = TOWN.z, turn = 0 })
			expect({ tiny.n, tiny.want, tiny.slot }).toEqual({ 1, false, slot })
			expect(Bag:Count(p, "star", "all")).toBe(stars + Tiny.STARS)
			h:Advance(1)
			h:Call(p, "Home.Away", { slot = slot })
			put(want, TOWN.x - 10, TOWN.z)
			expect({ tiny.n, tiny.want, Bag:Count(p, "star", "all") }).toEqual({
				1,
				false,
				stars + Tiny.STARS,
			})
			h:Advance(60)
			expect(h:Section(p, "Home").tiny.want).toBe(false) -- one a day, also when yesterday's was met today
			p, tiny = tomorrow()
			expect({ tiny.n, tiny.want }).toEqual({ 1, other })
		end)
	end)
end
