-- What she cannot build yet: the card says with a picture what is missing, and a touch marks where the next bit lies, until there is enough.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Home", "Rules")
	local Config = t.Shared("Home", "Config")
	local CFrame, Vector2 = t.Roblox.CFrame, t.Roblox.Vector2
	local FRAME = 1 / 30

	local function boot(before, more)
		local h = t.TestKernel.new({
			systems = { "big", "bag", "land", "friends", "mount", "crumbs", "home", more },
		})
		local p = h:Join()
		if before then
			before(h, p)
		end
		h:Step()
		local c = t.ClientHarness.new(h, p, { viewport = Vector2.new(568, 320), ground = false })
		c:Advance(1.2, FRAME)
		local home = c.kernel:Get("Home")
		local w: any = { h = h, p = p, c = c, home = home, marks = {} }
		local get = c.kernel.Get
		c.kernel.Get = function(self, name)
			if name == "Hud" then
				return {
					Mark = function(_, id, mark)
						w.marks[id] = mark
						return function()
							if w.marks[id] == mark then
								w.marks[id] = nil
							end
						end
					end,
					Offer = function()
						return function() end
					end,
					Quiet = function() end,
				}
			end
			return get(self, name)
		end
		function w.stand(x, z)
			local at = (Rules.frame(home:Mine()) * CFrame.new(x, 0, z)).Position
			h:System("Mount"):Put(p, at.X, h:System("Land"):Height(at.X, at.Z), at.Z, "test")
			c:Advance(1.6, FRAME)
		end
		function w.press(name)
			c:Click(c.playerGui:FindFirstChild(name, true) or error("nothing is called " .. name))
			c:Advance(0.8, FRAME)
		end
		return w
	end

	-- From the left: a card lies in a cell of the row.
	local function where(card): number
		return card.Parent.Position.X.Offset
	end

	describe("Home, what is missing", function()
		it(
			"begins with what can be made when the bag is empty, and shows on the card what is missing",
			function()
				local w = boot(function(h, p)
					h:System("Bag"):Add(p, "stuff", "ink", 1, "test")
					h:System("Bag"):Add(p, "star", "all", 90, "test")
				end)
				w.stand(0, 20)
				w.press("HomeBuild")
				local card = w.c.playerGui:FindFirstChild("Shelf_toon_sign", true)
				expect(card ~= nil).toBe(true)
				expect(w.c:HasText("1/3")).toBe(true)
				expect(w.c:Problems()).toEqual({})
			end
		)

		it("a touch puts the hammer away and marks the nearest crumb, then the next, then home", function()
			local w = boot(function(h, p)
				h:System("Bag"):Add(p, "stuff", "ink", 1, "test")
				h:System("Bag"):Add(p, "star", "all", 90, "test")
			end)
			w.stand(0, 20)
			w.press("HomeBuild")
			w.press("Shelf_toon_sign")
			expect(w.home:Placing()).toBe(false)
			local mark = w.marks["home.errand"]
			expect(mark ~= nil).toBe(true)
			expect(mark.icon).toBe("home_drop")
			local spot = w.home:Errand()
			expect(spot.stuff).toBe("ink")
			local me = w.home:Where()
			expect(math.abs(spot.x - me.X) < 200 and math.abs(spot.z - me.Z) < 200).toBe(true)
			-- Far away there is enough: the pin stands at home.
			w.stand(0, 160)
			w.h:System("Bag"):Add(w.p, "stuff", "ink", 2, "test")
			w.c:Advance(1.2, FRAME)
			expect(w.marks["home.errand"].icon).toBe("home")
			w.stand(0, 20)
			w.c:Advance(1, FRAME)
			expect(w.marks["home.errand"]).toBeNil()
			-- The hammer opens on that very toy, and now it is made.
			w.press("HomeBuild")
			w.press("Shelf_toon_sign")
			w.c:Advance(1, FRAME)
			local slot = w.h:System("Home"):Find(w.p, "toon_sign")
			expect(slot ~= nil).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)

		it("first visit, nothing in the bag: one card works at once, no card ever says no", function()
			local w = boot(nil, "work") -- its workplaces stand in the same row
			local bag = w.h:System("Bag")
			expect({ bag:Count(w.p, "star", "all"), bag:Count(w.p, "stuff", "ink") }).toEqual({ 0, 0 })
			w.stand(0, 20)
			w.press("HomeBuild")
			local works, others = 0, {}
			for _, one in w.c.playerGui:GetDescendants() do
				if string.sub(one.Name, 1, 6) == "Shelf_" then
					if one.Name == "Shelf_" .. Config.FIRST_TOY then
						works += 1
					else
						table.insert(others, one.Name)
					end
				end
			end
			expect({ works, #others > 0 }).toEqual({ 1, true })
			local first = w.c.playerGui:FindFirstChild("Shelf_" .. Config.FIRST_TOY, true)
			local places = 0
			for _, name in others do
				places += if string.find(name, "^Shelf_work_") then 1 else 0
				expect(where(w.c.playerGui:FindFirstChild(name, true)) > where(first)).toBe(true)
			end
			expect(places > 0).toBe(true)
			w.press(others[1]) -- not this one yet: it marks where the first bit lies
			expect(w.c:HasText("Not enough for that yet.")).toBe(false)
			expect(w.home:Errand() ~= nil).toBe(true)
			w.press("HomeBuild")
			w.press("Shelf_" .. Config.FIRST_TOY)
			w.c:Advance(1, FRAME)
			expect(w.c:HasText("Not enough for that yet.")).toBe(false)
			expect(w.h:System("Home"):Find(w.p, Config.FIRST_TOY) ~= nil).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)

		it("what others make here says what is missing too, and never stands before the present", function()
			local w = boot()
			w.home:Makes("test", {
				list = function()
					return { { id = "toon/cottage", can = false, price = 100 } }
				end,
				make = function()
					return false, "Not enough for that yet."
				end,
			})
			w.stand(0, 20)
			w.press("HomeBuild")
			local first, left = nil, math.huge
			for _, one in w.c.playerGui:GetDescendants() do
				if string.sub(one.Name, 1, 6) == "Shelf_" and where(one) < left then
					first, left = one.Name, where(one)
				end
			end
			expect(first).toBe("Shelf_" .. Config.FIRST_TOY)
			expect(where(w.c.playerGui:FindFirstChild("Shelf_toon/cottage", true)) > left).toBe(true)
			expect(w.c:HasText("0/100")).toBe(true)
			expect(w.c:HasText("Not enough for that yet.")).toBe(false)
			expect(w.c:Problems()).toEqual({})
		end)

		it("the very first toy is a present, once", function()
			local w = boot()
			w.stand(0, 20)
			w.press("HomeBuild")
			w.press("Shelf_" .. Config.FIRST_TOY)
			w.c:Advance(1, FRAME)
			local home, bag = w.h:System("Home"), w.h:System("Bag")
			expect(home:Find(w.p, Config.FIRST_TOY) ~= nil).toBe(true)
			expect(bag:Count(w.p, "star", "all") >= 0).toBe(true)
			w.h:Advance(2)
			local answer = w.h:Invoke(w.p, "Home.Make", { id = Config.FIRST_TOY, have = 0 })
			expect(answer.ok).toBe(false)
		end)
	end)
end
