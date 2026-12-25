-- A wish from before an update that took it out of content/Wishes: what it does to everybody else on the server.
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

	local function boot(wish: string?)
		local at = {}
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home", "village" },
			stubs = {
				Land = {
					Height = function()
						return 0
					end,
				},
				Mount = {
					Where = function(_, player)
						return at[player.UserId]
					end,
					Near = function()
						return true
					end,
					Busy = function() end,
					Lead = function(_, player)
						return "m_" .. player.UserId .. "_1"
					end,
				},
				Friends = {
					Families = function()
						return 1
					end,
					List = function()
						return { "m1", "m2" }
					end,
					Team = function()
						return { "m1" }
					end,
					Get = function(_, _, id)
						return { line = "line_" .. id, stuff = "ink", coat = false, hat = false }
					end,
					Key = function(_, player, id)
						return "m_" .. player.UserId .. "_" .. string.sub(id, 2)
					end,
					Remember = function() end,
				},
			},
		})
		local list = {}
		for n = 1, 2 do
			local p = h:Join()
			local site = h:System("Home"):Site(p)
			at[p.UserId] = { x = site.x, z = site.z, r = 0 }
			h:System("Home"):Add(p, "toon_fountain", 10, -8, 0)
			list[n] = p
		end
		h:Advance(3)
		if wish then
			h:Section(list[1], "Village").asks.f1 = { wish = wish, g = 0, who = "mole" }
		end
		return h, list
	end

	-- A new wish for the second player: seen by everybody once the village has looked at her ranch.
	local function seen(wish: string?): boolean
		local h, list = boot(wish)
		local other = list[2]
		h:Section(other, "Village").asks =
			{ f1 = { wish = t.Shared("Village", "Wishes").List[1].id, g = 0, who = "mole" } }
		h:Advance(3)
		for _, warning in t.warnings do
			if string.find(warning, "[Scheduler] Village failed", 1, true) then
				return false -- the look of this second stopped at that ranch: whoever comes after it in the list gets nothing
			end
		end
		local shown = h:Client(list[1]).global.Village.wishes
		local row = shown["u" .. other.UserId]
		return row ~= nil and row.f1 ~= nil and row.f1.wish == t.Shared("Village", "Wishes").List[1].id
	end

	describe("A wish from before an update", function()
		it("the wish of the second player shows beside one of the game", function()
			expect(seen(t.Shared("Village", "Wishes").List[2].id)).toBe(true)
		end)

		known("that is not in the game any more hides nobody else's", "expected false to be true", function()
			expect(seen("not_in_the_game")).toBe(true)
		end)
	end)
end
