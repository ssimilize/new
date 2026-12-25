-- A place on the glass gives back what a newer thing covered: the door of a task is there again when a fight's ribbon goes.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("A place of the hud", function()
		it("gives back what was there before, door and all", function()
			local h = t.TestKernel.new({ systems = {} })
			local p = h:Join()
			local c = t.ClientHarness.new(
				h,
				p,
				{ clients = { "hud" }, viewport = t.Roblox.Vector2.new(568, 320), touch = true }
			)
			local Hud = c.kernel:Get("Hud")
			local left, fled = 0, 0
			local door = Hud:Door(function()
				left += 1
			end)
			c:Advance(1)
			local ribbon = Hud:Put("wake", function()
				return Hud.Kit.Ribbon({
					Name = "Fight",
					Do = function()
						fled += 1
					end,
				})
			end)
			c:Advance(1)
			expect(Hud:Find("wake").Name).toBe("Fight")
			expect(c.playerGui:FindFirstChild("Door", true)).toBeNil()
			ribbon()
			c:Advance(2)
			-- The door is back where one can touch it, and it still leads out.
			local back = Hud:Find("wake")
			expect(back.Name).toBe("Door")
			expect(back.Visible).toBe(true)
			c:Click(back)
			c:Advance(1)
			expect(left).toBe(1)
			expect(fled).toBe(0)

			-- What goes while it is covered does not come back.
			local first = Hud:Put("wake", function()
				return Hud.Kit.Ribbon({ Name = "First", Do = function() end })
			end)
			local second = Hud:Put("wake", function()
				return Hud.Kit.Ribbon({ Name = "Second", Do = function() end })
			end)
			first()
			second()
			c:Advance(2)
			expect(Hud:Find("wake").Name).toBe("Door")
			door()
			c:Advance(1)
			expect(Hud:Find("wake")).toBeNil()

			-- Four are kept underneath; the oldest of more is forgotten.
			local offs = {}
			for n = 1, 6 do
				offs[n] = Hud:Put("wake", function()
					return Hud.Kit.Ribbon({ Name = "Way" .. n, Do = function() end })
				end)
			end
			for n = 6, 2, -1 do
				expect(Hud:Find("wake").Name).toBe("Way" .. n)
				offs[n]()
			end
			expect(Hud:Find("wake")).toBeNil()
			c:Advance(1)
			expect(c:Problems()).toEqual({})
		end)

		it("leaves only who has won and what now, when a fight is over", function()
			local h = t.TestKernel.new({ systems = {} })
			local c = t.ClientHarness.new(
				h,
				h:Join(),
				{ clients = { "hud" }, viewport = t.Roblox.Vector2.new(568, 320), touch = true }
			)
			local Hud = c.kernel:Get("Hud")
			for _, id in { "ladder", "power", "tool", "map", "toast", "ring", "wake" } do
				Hud:Put(id, function()
					return Hud.Kit.Button({
						Name = "Try" .. id,
						Icon = "bolt",
						Size = 48,
						Do = function() end,
					})
				end)
			end
			local function there(): string
				c:Advance(2)
				local list = {}
				for _, id in { "ladder", "power", "tool", "map", "toast", "ring", "wake" } do
					if Hud:Find(id).Visible then
						table.insert(list, id)
					end
				end
				return table.concat(list, " ")
			end
			Hud:Quiet("fight", true)
			expect(there()).toBe("ladder power toast ring wake")
			Hud:Quiet("over", true)
			expect(there()).toBe("toast ring wake")
			Hud:Quiet("fight", false)
			expect(there()).toBe("toast ring wake")
			Hud:Quiet("over", false)
			expect(there()).toBe("ladder power tool map toast ring wake")
			expect(c:Problems()).toEqual({})
		end)
	end)
end
