-- Somebody in the fur: three lands, a bath in four sizes, slips that end in a certainty.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Config = t.Shared("Stowaway", "Rules"), t.Shared("Stowaway", "Config")

	local function boot()
		local w = { at = {}, size = {}, given = {}, eggs = {}, known = {}, rests = {}, pool = 8 }
		w.h = t.TestKernel.new({
			systems = { "stowaway" },
			stubs = {
				Big = {
					Size = function(_, key)
						return w.size[key] or 0
					end,
					Pool = function()
						return w.pool
					end,
				},
				Land = {
					At = function(_, x)
						return if x < 100 then "toon" elseif x < 200 then "plush" else "jelly"
					end,
					Floor = function(_, _, z)
						return if z > 50 then -6 else 8
					end,
					Weather = function()
						return "snow"
					end,
				},
				Mount = {
					Where = function(_, player)
						return w.at[player]
					end,
					Lead = function(_, player)
						return "m_" .. player.UserId .. "_1"
					end,
				},
				Friends = {
					Wish = function(_, _, lines)
						for _, line in lines do
							if not w.known[line] then
								return { line = line, stuff = "jelly" }
							end
						end
						return nil
					end,
				},
				Nests = {
					Give = function(_, _, new)
						table.insert(w.eggs, new)
						return "e1"
					end,
				},
				Wild = {
					Ready = function(_, player)
						return not w.rests[player]
					end,
					Rest = function(_, player)
						w.rests[player] = true
					end,
					Give = function(_, _, way, who, size)
						table.insert(w.given, { way = way, line = who.line, stuff = who.stuff, size = size })
					end,
				},
			},
		})
		w.p = w.h:Join()
		w.at[w.p] = { x = 0, z = 0 }
		function w.Size(size)
			local key = "m_" .. w.p.UserId .. "_1"
			local was = w.size[key] or 0
			w.size[key] = size
			w.h.kernel.Bus:Publish("Big.Sized", w.p, { key = key, size = size, was = was })
		end
		function w.Row()
			return w.h:Session(w.p, "Stowaway").row
		end
		function w.Walk()
			for _, x in { 0, 150, 250 } do
				w.at[w.p] = { x = x, z = 0 }
				w.h:Advance(2)
			end
		end
		-- Waits until it sits on her head, or as far from it as it can be.
		function w.Wait(dry)
			for _ = 1, 400 do
				local at = Rules.at(w.Row(), w.h.adapters.Clock.Unix())
				if dry and at == 0 or not dry and at == 1 then
					return
				end
				w.h.adapters.advance(0.1)
			end
			error("it never comes there")
		end
		return w
	end

	describe("The leaf on her back", function()
		it("runs from the tail to the head and back, slower after each slip, and stays at last", function()
			local row = { from = 100, slips = 0, level = 3 }
			expect(Rules.at(row, 100)).toBe(1)
			expect(Rules.at(row, 100 + Config.ROUND / 2)).toBe(0)
			expect(Rules.dry(Rules.at(row, 100))).toBe(false)
			-- a thumb has more than a second
			local dry = 0
			for step = 0, 499 do
				dry += if Rules.kind(row, 100 + step * Config.ROUND / 500) then Config.ROUND / 500 else 0
			end
			expect(dry > 1.4).toBe(true)
			expect(Rules.round(2) > Rules.round(1)).toBe(true)
			row.slips = Config.CERTAIN
			for step = 0, 20 do
				expect(Rules.dry(Rules.at(row, 100 + step))).toBe(true)
			end
		end)

		it("points to the nearest water, and to none where there is none", function()
			local x, z = Rules.water(0, 0, function(_, pz)
				return if pz > 80 then -3 else 5
			end)
			expect(z > 80 and z < 140).toBe(true)
			expect(math.abs(x) < 60).toBe(true)
			expect(Rules.water(0, 0, function()
				return 4
			end)).toBeNil()
		end)
	end)

	describe("A stowaway", function()
		it("is there for certain after three lands, as soon as she stands as a hill", function()
			local w = boot()
			w.h:Advance(2)
			w.Size(3)
			w.h:Advance(2)
			expect(w.Row()).toBe(false)
			w.Walk()
			local row = w.Row()
			expect(row.level).toBe(3)
			-- she stood as a hill in jelly last
			expect(row.line).toBe(Config.FROM.jelly[1])
			expect(row.wet).toBe(false)
		end)

		it("needs a hill of her own and a way that has rested", function()
			local w = boot()
			w.pool = 7
			w.Size(3)
			w.Walk()
			expect(w.Row()).toBe(false)
			w.pool = 8
			w.rests[w.p] = true
			w.h:Advance(3)
			expect(w.Row()).toBe(false)
		end)

		it("comes into her hands after three right moments in the water, once", function()
			local w = boot()
			w.Size(3)
			w.Walk()
			w.at[w.p] = { x = 250, z = 90 }
			w.h:Advance(2)
			expect(w.Row().wet).toBe(true)
			for size = 2, 0, -1 do
				w.Wait(true)
				w.Size(size)
				if size > 0 then
					expect({ w.Row().level, w.Row().slips }).toEqual({ size, 0 })
				end
			end
			expect(w.given).toEqual({
				{ way = "stowaway", line = Config.FROM.jelly[1], stuff = "jelly", size = 0 },
			})
			expect(w.Row()).toBe(false)
			expect(w.rests[w.p]).toBe(true)
			w.Size(3)
			w.h:Advance(3)
			expect(w.Row()).toBe(false)
			expect(#w.given).toBe(1)
		end)

		it("falls in at the wrong moment, climbs up again, and holds still the third time", function()
			local w = boot()
			w.Size(3)
			w.Walk()
			w.at[w.p] = { x = 250, z = 90 }
			w.h:Advance(2)
			for slip = 1, Config.CERTAIN do
				w.Wait(false)
				w.Size(2)
				expect({ w.Row().level, w.Row().slips }).toEqual({ 3, slip })
				expect(w.h:LastEvent(w.p, "Stowaway.Slip").payload.level).toBe(3)
				w.Size(1) -- smaller still helps nothing: it sits on the water
				expect(w.Row().slips).toBe(slip)
				w.Size(3)
			end
			w.Size(2)
			expect({ w.Row().level, w.Row().slips }).toEqual({ 2, 0 })
		end)

		it("holds on tighter on dry land, and a jump over two sizes is a slip", function()
			local w = boot()
			w.Size(3)
			w.Walk()
			w.Wait(true)
			w.Size(2)
			expect({ w.Row().level, w.Row().slips }).toEqual({ 3, 0 })
			w.Size(3)
			w.at[w.p] = { x = 250, z = 90 }
			w.Wait(true)
			w.Size(0)
			expect({ w.Row().level, w.Row().slips }).toEqual({ 3, 1 })
			expect(#w.given).toBe(0)
		end)

		it("stays over night, and leaves its egg with whoever knows them all", function()
			local w = boot()
			w.Size(3)
			w.Walk()
			local line = w.Row().line
			w.p = w.h:Rejoin(w.p, 86400)
			w.at[w.p] = { x = 250, z = 90 }
			w.Size(3)
			w.h:Advance(2)
			expect(w.Row().line).toBe(line)
			for _, one in Config.FROM.jelly do
				w.known[one] = true
			end
			for size = 2, 0, -1 do
				w.Wait(true)
				w.Size(size)
			end
			expect(#w.given).toBe(0)
			expect(w.eggs).toEqual({ { line = line, coat = "snow", way = "stowaway" } })
			expect(w.h:LastEvent(w.p, "Stowaway.Found").payload.egg).toBe(true)
		end)
	end)
end
