-- The rule of the Painted Forest: the flyer paints it, ink washes it off, a torn picture turns the year.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PLACE = 6

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { clients = { "world_painted" } })
		c.kernel.Prefs.Auto(false)
		c.kernel.Prefs.Quality(3)
		return c, c.kernel.Core.World.Stack
	end
	local function run(c, frames: number)
		for _ = 1, frames do
			c.world:Frame(1 / 60)
		end
	end
	local function floor(c): number
		return c:require(c.world.game:GetService("ReplicatedStorage").Content.Laws).floorStuds(PLACE)
	end

	describe("Painted Forest, its rule", function()
		it("is pencil until somebody comes, stays painted, and ink washes it off for a while", function()
			local c, Stack = client()
			local camera, C = c.world.workspace.CurrentCamera, t.Roblox.CFrame.new
			local low = floor(c)
			c.kernel.Core.Stage.World("painted", 0)
			camera.CFrame = C(4000, low - 400, 0)
			Stack:Show(PLACE - 0.9)
			run(c, 300)
			local function sketches(): number
				local n = 0
				for _, row in Stack._rows[PLACE].place.Data.rows do
					if row.drawn then
						n += 1
					end
				end
				return n
			end
			local all = sketches()
			expect(all >= 10).toBe(true)
			-- Half-way up: what stands lower is painted, the winter above is not.
			camera.CFrame = C(240, low + 200, 0)
			run(c, 200)
			local half = sketches()
			expect(half < all and half > 2).toBe(true)
			camera.CFrame = C(240, low + 590, 0)
			run(c, 240)
			expect(sketches()).toBe(0)
			camera.CFrame = C(200, low + 300, 0)
			run(c, 60)
			expect(sketches()).toBe(0)
			local Place = c:require(c.systems:FindFirstChild("WorldPainted").Place)
			Place.Bump()
			local washed = sketches()
			local light = c.kernel.Core.Stage.Light
			run(c, 15)
			expect(light.Now.colour < -0.8).toBe(true)
			expect(washed > 0 and washed <= 6).toBe(true)
			run(c, 60 * 9)
			expect(sketches()).toBe(0)
			expect(light.Now.colour > 0).toBe(true)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("turns the year for everything when a picture is torn", function()
			local c, Stack = client()
			local camera, C = c.world.workspace.CurrentCamera, t.Roblox.CFrame.new
			camera.CFrame = C(240, floor(c) + 590, 0)
			Stack:Show(PLACE - 0.9)
			run(c, 540)
			local function crowns(): string
				local names = {}
				for _, record in Stack._rows[PLACE].layers.body.things do
					local name = record.instance and record.instance.Name
					if
						name
						and table.find(
							{ "painted/rabbit", "painted/bear", "painted/lion", "painted/owl" },
							name
						)
					then
						table.insert(names, { string.sub(name, 9), record.instance:GetPivot().Position.Y })
					end
				end
				table.sort(names, function(a, b)
					return a[2] < b[2]
				end)
				local out = {}
				for _, one in names do
					table.insert(out, one[1])
				end
				return table.concat(out, " ")
			end
			expect(crowns()).toBe("rabbit bear lion owl")
			local Season = c:require(c.systems:FindFirstChild("WorldPainted").Season)
			local place = Stack._rows[PLACE].place
			Season.Turn(place, 2)
			run(c, 420)
			expect(crowns()).toBe("lion owl rabbit bear")
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("costs next to nothing while it paints", function()
			local c, Stack = client()
			local low = floor(c)
			c.world.workspace.CurrentCamera.CFrame = t.Roblox.CFrame.new(4000, low - 400, 0)
			Stack:Show(PLACE - 0.9)
			run(c, 300)
			c.world.workspace.CurrentCamera.CFrame = t.Roblox.CFrame.new(240, low + 590, 0)
			-- Two seconds in which one thing after the other is painted.
			local _, sum = c:Costs(2, 1 / 60)
			expect(if sum < 3 then "" else string.format("%.2f ms a frame", sum)).toBe("")
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)
	end)
end
