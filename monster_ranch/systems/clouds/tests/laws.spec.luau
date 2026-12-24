-- The laws that work in clouds: every water is a bath under a rainbow; the body she leaves under a prism sky stays and counts.
return function(t)
	local it, expect = t.it, t.expect
	local Laws, Big, Stuffs = t.Shared("Clouds", "Laws"), t.Content("Big"), t.Content("Stuffs")

	local function world()
		local w = { at = {}, coat = "clear", floor = 0, water = 0, dips = {}, size = {} } :: any
		w.h = t.TestKernel.new({
			systems = { "bag", "clouds" },
			stubs = {
				Big = {
					Size = function(_, key)
						return w.size[key] or 0
					end,
					Free = function()
						return 9
					end,
				},
				Mount = {
					Lead = function(_, player)
						return "x" .. player.UserId
					end,
					Busy = function(_, player)
						return w.busy and w.busy[player]
					end,
					Where = function(_, player)
						return w.at[player]
					end,
					Stuff = function()
						return w.wet or "ink"
					end,
					Dip = function(_, _, stuff)
						table.insert(w.dips, stuff)
						w.wet = stuff
						return true
					end,
				},
				Land = {
					Hour = function()
						return 12
					end,
					Floor = function()
						return w.floor
					end,
					Water = function()
						return w.water
					end,
					Weather = function()
						return w.coat
					end,
					WeatherAt = function()
						return w.coat
					end,
					SetWeather = function() end,
				},
			},
		})
		return w
	end

	it("a water has one bath under one rainbow, another under the next, and never her own", function()
		local seen, kinds = {}, 0
		for x = -900, 900, 100 do
			for spell = 1, 5 do
				local stuff = Laws.bath(x, x * 2, spell, "ink")
				expect(Stuffs.ById[stuff] ~= nil and stuff ~= "ink").toBe(true)
				expect(Laws.bath(x, x * 2, spell, "ink")).toBe(stuff)
				if not seen[stuff] then
					seen[stuff], kinds = true, kinds + 1
				end
			end
		end
		expect(kinds >= 7).toBe(true)
		for _, own in Stuffs.List do
			for spell = 1, 9 do
				expect(Laws.bath(10, 10, spell, own.id) ~= own.id).toBe(true)
			end
		end
	end)

	it("she is wet with it as long as she is in there, only under a rainbow", function()
		local w = world()
		local p = w.h:Join()
		w.at[p] = { x = 20, y = 0, z = 20, r = 0 }
		w.coat = "rainbow"
		w.h:Advance(1.2)
		expect(#w.dips).toBe(0) -- dry land
		w.water = 4
		w.h:Advance(2.2)
		expect(#w.dips >= 3).toBe(true)
		for _, stuff in w.dips do
			expect(stuff).toBe(w.dips[1]) -- it does not flicker, though her own stuff is another now
		end
		expect(w.h:Section(p, "Clouds").used.rainbow).toBe(true)
		local n = #w.dips
		w.at[p].y = 4 -- on a bridge
		w.h:Advance(1.2)
		expect(#w.dips).toBe(n)
		w.at[p].y, w.coat = 0, "clear"
		w.h:Advance(1.2)
		expect(#w.dips).toBe(n)
	end)

	it("the body she leaves stays for ten seconds, counts and carries", function()
		local w = world()
		local p, q = w.h:Join(), w.h:Join()
		local Clouds = w.h:System("Clouds")
		w.at[p], w.at[q] = { x = 5, y = 0, z = 5, r = 1 }, { x = 300, y = 0, z = 0, r = 0 }
		w.h.kernel.Bus:Publish("Big.Sized", p, { key = "x" .. p.UserId, size = 0, was = 3 })
		expect(#Clouds:Glass(0, 0, 40)).toBe(0) -- no prism
		w.coat = "prism"
		w.h.kernel.Bus:Publish("Big.Sized", p, { key = "t_toon_1", size = 0, was = 3 })
		expect(#Clouds:Glass(0, 0, 40)).toBe(0) -- a thing, not her
		w.h.kernel.Bus:Publish("Big.Sized", p, { key = "x" .. p.UserId, size = 0, was = 3 })
		local list = Clouds:Glass(0, 0, 40)
		expect(#list).toBe(1)
		expect(list[1].size).toBe(3)
		expect(list[1].player).toBe(p)
		expect(#Clouds:Glass(200, 0, 40)).toBe(0)
		w.h:Advance(1)
		expect(w.h:Section(p, "Clouds").used.prism).toBe(nil)
		w.at[q] = { x = 8, y = Laws.back(3), z = 5, r = 0 }
		w.h:Advance(1)
		expect(w.h:Section(p, "Clouds").used.prism).toBe(true)
		expect(w.h:Section(q, "Clouds").used.prism).toBe(nil)
		w.h:Advance(9)
		expect(#Clouds:Glass(0, 0, 40)).toBe(0)
	end)

	it("throws her onto its back, not over the hills", function()
		for size = 0, 3 do
			local high = Laws.up(size) ^ 2 / 280
			expect(high > Laws.back(size) + 3 and high < Laws.back(size) + 12).toBe(true)
			expect(Laws.half(size) < Big.SIZES[size + 1].studs / 2).toBe(true)
		end
	end)
end
