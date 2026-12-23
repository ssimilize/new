-- The herd on the ranch and the ledger of the jar, headless.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector2, Vector3, CFrame = t.Roblox.Vector2, t.Roblox.Vector3, t.Roblox.CFrame
	local Laws, Lines, Ranch = t.Content("Laws"), t.Content("Lines"), t.Content("Ranch")

	local function world(options)
		local h = t.TestKernel.new({ systems = { "pets" } })
		local p = h:Join()
		if options.give then
			options.give(h, p)
		end
		local c = t.ClientHarness.new(h, p, {
			clients = { "pets" },
			viewport = Vector2.new(568, 320),
			network = options.network,
		})
		c:Advance(0.3)
		-- What went wrong stands in the failure, not only that something did.
		expect(table.concat(c:Problems(), "\n")).toBe("")
		return h, p, c, c.kernel:Get("Pets")
	end
	local function many(count: number, big: number?)
		return function(h, p)
			for index = 1, count do
				local line = Lines.List[index].id
				h:System("Pets"):Welcome(p, line, false)
				if big and index % 6 == 0 then
					h:Section(p, "Pets").pets[line].eaten = Laws.eatenFor(big, 0)
				end
			end
		end
	end

	describe("the herd", function()
		it("stands on the plot, everybody with room, giants behind the fence", function()
			local _, _, c, Pets = world({ give = many(36, 20000) })
			local plot = t.Content("Sky").plot(1)
			local list = Pets:Lines()
			expect(#list).toBe(36)
			local bodies = {}
			for _, line in list do
				local body = Pets:Body(line)
				expect(body ~= nil).toBe(true)
				local at = plot:PointToObjectSpace(body.place.Position)
				table.insert(bodies, { line = line, at = at, h = body.height })
				if Laws.bodyStuds(Pets:Kg(line)) >= Ranch.GIANT then
					expect(at.Z > 60).toBe(true)
				else
					expect(at.Z < 60 and math.abs(at.X) < 60).toBe(true)
				end
			end
			local tight = {}
			for index, a in bodies do
				for other = index + 1, #bodies do
					local b = bodies[other]
					local away = ((a.at - b.at) * Vector3.new(1, 0, 1)).Magnitude
					if away < 0.35 * (a.h + b.h) then
						table.insert(
							tight,
							string.format("%s %s %.1f of %.1f", a.line, b.line, away, a.h + b.h)
						)
					end
				end
			end
			expect(table.concat(tight, "\n")).toBe("")
			expect(table.concat(c:Problems(), "\n")).toBe("")
		end)

		it("lives: in a minute most of them have been somewhere, and nothing goes wrong", function()
			local _, _, c, Pets = world({ give = many(12, 20000) })
			local from = {}
			for _, line in Pets:Lines() do
				from[line] = Pets:Body(line).place.Position
			end
			local moved = {}
			for _ = 1, 60 do
				c:Advance(1, 0.1)
				for line, at in from do
					if (Pets:Body(line).place.Position - at).Magnitude > 0.8 then
						moved[line] = true
					end
				end
			end
			local count = 0
			for _ in moved do
				count += 1
			end
			expect(count >= 8).toBe(true)
			expect(table.concat(c:Problems(), "\n")).toBe("")
		end)

		it("lends a body to one at a time and takes her back home", function()
			local _, _, c, Pets = world({ give = many(3) })
			local line = Lines.List[1].id
			local body = Pets:Borrow(line, "Seesaw")
			expect(body ~= nil).toBe(true)
			expect(Pets:Borrow(line, "Flight")).toBeNil()
			local home = body.place.Position
			body:Place(CFrame.new(home + Vector3.new(6, 0, -20)))
			c:Advance(3)
			expect((body.place.Position - home).Magnitude > 15).toBe(true)
			Pets:GiveBack(line)
			c:Advance(6)
			expect((body.place.Position - home).Magnitude < 12).toBe(true)
			expect(Pets:Borrow(line, "Flight") ~= nil).toBe(true)
		end)
	end)
end
