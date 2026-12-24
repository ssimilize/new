--# selene: allow(unused_variable)
-- Ranch, the client: what happens around the feet, the head and the camera of the player.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Yard = require("./Yard")(t)
	local Vector3, CFrame = t.Roblox.Vector3, t.Roblox.CFrame
	local FRAME = Yard.FRAME
	local HERD = { "staticat", "budling", "inklet", "cometkit" }

	local function look(c, plot, from, at)
		c.world.workspace.CurrentCamera.CFrame = plot * c.globals.CFrame.lookAt(from, at)
	end

	describe("Around the player", function()
		it("feet play: stones, fence, daisies; who holds still gets a mole and a butterfly", function()
			local h, p, c, ranch, parts = Yard.world({ settle = 3 })
			local things = parts.odd.things
			for index = 1, 8 do
				local at = things.stones.list[1][index]
				Yard.stand(c, Vector3.new(at[1], 0, at[2]))
				c:Advance(0.1, FRAME)
			end
			expect(things.stones.played).toBe(8)
			for index = 1, 40 do
				Yard.stand(c, Vector3.new(58, 0, -30 + index * 0.5))
				c:Advance(FRAME, FRAME)
			end
			expect(things.fence.count > 4).toBe(true)
			Yard.stand(c, Vector3.new(20, 0, -8))
			c:Advance(0.1, FRAME)
			expect(things.daisies.count > 0).toBe(true)
			c:Advance(9, 1 / 30)
			expect(things.mole.goal).toBe(1)
			expect(things.butterflies.list[1].sits).toBe(false) -- not before somebody has stood there for a while
			c:Advance(8, 1 / 30)
			expect(things.butterflies.list[1].sits).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("while the opening runs the mole stays down and no butterfly sits on the player", function()
			local h, p, c, ranch, parts = Yard.world({
				systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "opening" },
				settle = 3,
			})
			local things = parts.odd.things
			expect(c:Store("profile.Opening.done")).toBe(false)
			Yard.stand(c, Vector3.new(20, 0, -8))
			for _ = 1, 24 do
				c:Advance(0.5, 1 / 30)
				expect(things.mole.goal).toBe(0)
				expect(things.butterflies.list[1].sits ~= true).toBe(true)
			end
			h:Section(p, "Opening").done = true
			h.kernel.State:Dirty(p, { "profile", "Opening", "done" })
			h:Advance(1)
			c:Advance(5, 1 / 30)
			expect(things.mole.goal).toBe(1)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Around the camera", function()
		it(
			"butterflies and the cloud never come close to it, wherever it stands, and stay above the lawn",
			function()
				local h, p, c, ranch, parts = Yard.world({ settle = 3 })
				local things = parts.odd.things
				local plot = parts.odd.plot
				local bugs = things.butterflies.list
				Yard.stand(c, Vector3.new(4, 0, 4))
				local near, low, met = math.huge, math.huge, 0
				for index = 1, 240 do
					-- The camera goes and stands exactly where one of them is, high and low.
					local who = ({ bugs[1], bugs[2], things.drizzle })[index // 20 % 3 + 1]
					if index % 20 == 0 then
						local eye = who.place * Vector3.new(1, if index % 40 == 0 then 0.4 else 1, 1)
						look(c, plot, eye, eye + Vector3.new(0, 0, -10))
						met += 1
					end
					c:Advance(FRAME * 2, FRAME)
					local eye = plot:PointToObjectSpace(c.world.workspace.CurrentCamera.CFrame.Position)
					for _, bug in bugs do
						near = math.min(near, (bug.place - eye).Magnitude)
						low = math.min(low, bug.place.Y)
					end
					near = math.min(near, (things.drizzle.place - eye).Magnitude - 2)
				end
				expect(met).toBe(12)
				expect(near > 5.9).toBe(true)
				expect(low >= 0.99).toBe(true)
				expect(c:Problems()).toEqual({})
			end
		)

		it("the round grass is open: nothing the ranch puts there stands on it", function()
			local h, p, c, ranch, parts = Yard.world({ settle = 3 })
			-- 20 to the left and 43 ahead of the first look (labs/film)
			local from, to = Vector3.new(47, 0, 10), Vector3.new(6, 0, -36)
			local spot = (t.Roblox.CFrame.lookAt(from, to) * CFrame.new(-20, 0, -43)).Position
			for name, thing in parts.odd.things do
				if name ~= "mole" and name ~= "gnome" and name ~= "drizzle" and thing.at then
					local way = (thing.at() - spot) * Vector3.new(1, 0, 1)
					expect(way.Magnitude > 10).toBe(true)
				end
			end
		end)
	end)
end
