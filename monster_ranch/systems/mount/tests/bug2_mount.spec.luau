-- Faults of the client that somebody else has found by reading (previews/reports/bugs_client.md, 25 Dec). Each case says what should be
-- true (mended on 25 Dec); the ones called "control" show that the case itself is sound.
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local V3, CF = t.Roblox.Vector3, t.Roblox.CFrame
	local FRAME = 1 / 30

	local function server()
		local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
		local Big = h:System("Big")
		function Big:Pool()
			return 12
		end
		return h, h:System("Mount")
	end

	-- The friend's Roblox body, which the engine brings a moment after the first news of the server.
	local function arrives(c, q, at)
		c.world:Run(function()
			local make = c.Instance.new
			local model, root = make("Model"), make("Part")
			root.Name, root.Size, root.Anchored = "HumanoidRootPart", V3.new(2, 2, 1), true
			root.CFrame = CF.new(at.x, at.y + 3, at.z)
			root.Parent = model
			make("Humanoid").Parent = model
			model.PrimaryPart = root
			model.Parent = c.world.workspace
			local other = RobloxMock.newInstance(c.world, "Player")
			RobloxMock.rawSet(other, "Name", "Friend")
			RobloxMock.rawSet(other, "UserId", q.UserId)
			RobloxMock.rawSet(other, "Character", model)
			RobloxMock.rawSet(other, "Parent", c.world.game:GetService("Players"))
		end)
	end

	describe("Mount, faults of the client", function()
		it("nobody takes her out of a fight, and whoever loses her hears of it once", function()
			local h = server()
			local p = h:Join()
			local c = t.ClientHarness.new(h, p)
			c:Advance(1)
			local mine, heard, cues = c.kernel:Get("Mount"), {}, {}
			c.kernel:_cue("Mount.Taken"):Connect(function(why)
				table.insert(cues, why)
			end)
			c.world:Run(function()
				local function lost(name: string)
					return function(by: string)
						-- what everybody does who puts his things away
						mine:Carry(nil)
						mine:Give(name)
						table.insert(heard, name .. " by " .. by .. ", now " .. tostring(mine:Busy()))
					end
				end
				expect(mine:Take("evening", lost("evening"))).toBe(true)
				expect(mine:Take("evening")).toBe(true) -- the same word twice is once
				mine:Carry({ hero = mine:Place(), pose = "sit", speed = 40 })
				expect(mine:Take("photo")).toBe(true) -- without a word it goes as before
				mine:Give("evening") -- too late, she is not his
				expect(mine:Busy()).toBe("photo")
				mine:Give("photo")
				expect(mine:Busy()).toBe(nil)
				expect(mine:Take("evening", lost("evening"))).toBe(true)
				expect(mine:Take("ring", lost("ring"))).toBe(true)
				expect(mine:Take("film", lost("film"))).toBe(false)
				expect(mine:Take("home")).toBe(false)
				expect(mine:Busy()).toBe("ring")
				expect(mine:Take("hold", lost("hold"))).toBe(true) -- what one has won one holds
				mine:Give("hold")
				expect(mine:Take("film", lost("film"))).toBe(true)
				mine:Give("film")
			end)
			c:Advance(0.5)
			expect(heard).toEqual({
				"evening by photo, now photo",
				"evening by ring, now ring",
				"ring by hold, now hold",
			})
			expect(cues).toEqual({
				"evening",
				"photo",
				false,
				"evening",
				"ring",
				"hold",
				false,
				"film",
				false,
			})
			expect(c:Problems()).toEqual({})
		end)

		for _, late in { false, true } do
			it(
				if late
					then "a friend who is on foot already when I join stands beside her monster, not in it"
					else "control: a friend who gets off while I look stands beside her monster",
				function()
					local h, Mount = server()
					local p, q = h:Join(), h:Join()
					h:Call(q, "Big.Size", { key = Mount:Lead(q), size = 1 })
					h:Advance(1)
					if late then
						h:Call(q, "Mount.Foot", { on = true })
						h:Advance(1)
					end
					local c = t.ClientHarness.new(h, p)
					c:Advance(1)
					arrives(c, q, Mount:Where(q))
					c:Advance(1, FRAME)
					if not late then
						h:Call(q, "Mount.Foot", { on = true })
					end
					c:Advance(3, FRAME)
					local mine = c.kernel:Get("Mount")
					expect(Mount:Afoot(q)).toBe(true)
					expect(mine:Afoot(q.UserId)).toBe(true)
					local at = Mount:Where(q)
					local way = mine:Body(q.UserId).place.Position - V3.new(at.x, at.y, at.z)
					expect((way * V3.new(1, 0, 1)).Magnitude > 2).toBe(true)
					expect(c:Problems()).toEqual({})
				end
			)
		end

		for _, takes in { false, true } do
			it(
				if takes
					then "the wind of a gallop is off the screen while a fight has her"
					else "control: the wind of a gallop is off the screen when she stands",
				function()
					local h, Mount = server()
					local p = h:Join()
					local c = t.ClientHarness.new(h, p)
					c:Advance(1)
					local mine = c.kernel:Get("Mount")
					local human = c.character:FindFirstChildOfClass("Humanoid")
					local Fx, told, most = c.kernel.Core.Stage.Fx, 0, 0
					local lines = Fx.Lines
					Fx.Lines = function(self, strength)
						told, most = strength, math.max(most, strength)
						return lines(self, strength)
					end
					c.world:Run(function()
						c.kernel:Get("Big"):Tap(1)
					end)
					c:Advance(1, FRAME)
					Mount:Put(p, -440, 20, 260, "lab", 0) -- open ground
					c:Advance(0.5, FRAME)
					RobloxMock.rawSet(human, "MoveDirection", V3.new(0, 0, -1))
					for _ = 1, 90 do
						c:Advance(FRAME)
						if told > 0.1 then
							break
						end
					end
					expect(told > 0.1).toBe(true) -- she gallops, and the wind is seen
					RobloxMock.rawSet(human, "MoveDirection", V3.zero)
					if takes then
						c.world:Run(function()
							mine:Take("ring") -- as ring, hold and the film do it
							mine:Carry({ hero = mine:Place(), pose = "stand" })
						end)
					end
					c:Advance(4, FRAME)
					expect(told).toBe(0)
					expect(c:Problems()).toEqual({})
				end
			)
		end
	end)
end
