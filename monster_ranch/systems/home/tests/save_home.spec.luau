-- An old suitcase after an update took one thing out of the game.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local process = require("@lune/process")

	-- SAVE_FAULTS=1 runs a known fault as a plain case, which fails with what is wrong today. Without it the case passes as long as the
	-- fault is there (`says` = how it fails), and fails once it is mended: then make it an `it`. previews/reports/saves.md
	local function known(name: string, says: string, fn: () -> ())
		it(name, function()
			if process.env.SAVE_FAULTS then
				return fn()
			end
			local ok, why = pcall(fn)
			if ok then
				error("this fault is mended: make it a plain case")
			elseif not string.find(tostring(why), says, 1, true) then
				error(why, 0)
			end
		end)
	end

	local function boot(list: { any })
		local at = {}
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home" },
			stubs = {
				Mount = {
					Where = function(_, p)
						return at[p.UserId]
					end,
					Near = function()
						return true
					end,
					Busy = function() end,
					Put = function() end,
				},
				Friends = {
					Families = function()
						return 1
					end,
					List = function()
						return { "m1" }
					end,
					Team = function()
						return { "m1" }
					end,
					Get = function(_, _, id)
						return { line = id, stuff = "ink", coat = false, hat = false, id = id }
					end,
					Key = function(_, p, id)
						return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
					end,
				},
				Land = {
					Height = function()
						return 20
					end,
				},
			},
		})
		local p = h:Join()
		local site = h:System("Home"):Site(p)
		at[p.UserId] = { x = site.x, z = site.z, r = 0 }
		h:Section(p, "Home").cases = { c1 = list }
		h:Leave(p)
		p = h:Join(p.UserId)
		h:Advance(2)
		return h, p
	end

	local function count(h, p, recipe: string): number
		local save, n = h:Section(p, "Home"), 0
		for _, piece in save.pieces do
			n += if piece.recipe == recipe then 1 else 0
		end
		for _, list in save.cases do
			for _, piece in list do
				n += if piece.recipe == recipe then 1 else 0
			end
		end
		return n
	end

	local HOUSE = { recipe = "toon/cottage", x = 0, z = 0, turn = 0 }
	local GONE = { recipe = "toon/not_in_the_game", x = 20, z = 0, turn = 0 }
	local LAST = { recipe = "toon/sheep", x = -20, z = 0, turn = 0 }

	describe("A suitcase from before an update", function()
		it("gives back everything that is still in the game", function()
			local h, p = boot({ HOUSE, LAST })
			h:Call(p, "Home.Place", { recipe = HOUSE.recipe, x = 10, z = 8, turn = 0, case = "c1" })
			expect(count(h, p, HOUSE.recipe)).toBe(1)
			expect(count(h, p, LAST.recipe)).toBe(1)
		end)

		known(
			"keeps what lies behind a thing that is not in the game any more",
			"expected 0 to be 1",
			function()
				local h, p = boot({ HOUSE, GONE, LAST })
				h:Invoke(p, "Home.Place", { recipe = HOUSE.recipe, x = 10, z = 8, turn = 0, case = "c1" })
				expect(count(h, p, HOUSE.recipe)).toBe(1)
				expect(count(h, p, LAST.recipe)).toBe(1) -- neither at the ranch nor in the case
			end
		)
	end)
end
