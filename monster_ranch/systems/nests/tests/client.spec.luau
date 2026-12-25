-- Eggs on the screen: on the back, at the nest, behind me, and out of the shell. Without any neighbour's client.
local World = require("./World")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector2, Vector3 = t.Roblox.Vector2, t.Roblox.Vector3
	local LAGOON = { x = 0, z = 900, r = 0 }
	local EGG = 0.92 -- how large it is in the show (World/Hatch)

	local function find(c, name)
		return c.world.workspace:FindFirstChild(name, true)
	end
	local function count(c, name)
		local n = 0
		for _, one in c.world.workspace:GetChildren() do
			n += if one.Name == name then 1 else 0
		end
		return n
	end
	-- An egg that only has to be opened in the lagoon.
	local function warm(w, p, id, land)
		w:Egg(p, id).warm[land or "jelly"] = 2400
		w:Told(p)
	end
	-- As her own screen asks: what has changed comes back with the answer.
	local function ask(c, action, args)
		local ok, answer = c:Request(action, args)
		assert(ok, answer)
		return answer
	end

	describe("Nests on the screen", function()
		it("puts the egg on my back, lets it look out, and sends it home", function()
			local w = World.new(t)
			local p = w:Join()
			local c = w:Screen(p)
			c:Advance(1.5)
			expect(c:Problems()).toEqual({})
			local Nests = c.kernel:Get("Nests")
			expect(Nests:Back()).toBeNil()
			local id = ask(c, "Nests.Lay", { a = "m1", b = "m2" }).egg
			c:Advance(1.5)
			expect(c:Problems()).toEqual({})
			expect(count(c, "NestEgg")).toBe(1)
			ask(c, "Nests.Carry", { egg = id })
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			local egg = Nests:Back()
			expect(egg ~= nil).toBe(true)
			expect(count(c, "NestEgg")).toBe(1)
			-- it hangs behind me, not under the ground and not in the sky
			local root = c.character:FindFirstChild("HumanoidRootPart").Position
			expect((egg.Host.Position - root).Magnitude < 4).toBe(true)
			w:Egg(p, id).warm.jelly = 1000
			w:Ride(p, LAGOON.x, LAGOON.z, 6)
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			expect(egg.Stage).toBe(1)
			ask(c, "Nests.Carry", { egg = "none" })
			c:Advance(2)
			expect(c:Problems()).toEqual({})
			expect(Nests:Back()).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("opens in three taps where the land is ready, and somebody made of it is there", function()
			local w = World.new(t)
			local p = w:Join()
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			w.h:Advance(1)
			w.h:Call(p, "Nests.Carry", { egg = id })
			warm(w, p, id)
			local c = w:Screen(p)
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			local Nests = c.kernel:Get("Nests")
			-- in the wrong land nothing happens
			c.world:Run(function()
				Nests:Open(id)
			end)
			c:Advance(4)
			expect(c:Problems()).toEqual({})
			expect(#w.joined).toBe(0)
			w.at[p] = LAGOON
			w:Stand(c, p)
			w:Ride(p, LAGOON.x, LAGOON.z, 6)
			w.at[p] = LAGOON
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			local born
			c.world:Run(function()
				Nests:Open(id)
			end)
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			expect(#w.joined).toBe(0) -- it stands there and waits for me
			-- The eye is close: the egg fills a third of the picture and more, and nearly in the middle.
			local function share(): (number, number)
				local camera = c.world.workspace.CurrentCamera
				local at = camera.CFrame:PointToObjectSpace(
					find(c, "NestEgg"):FindFirstChildWhichIsA("BasePart", true).Position
				)
				local high = 2 * -at.Z * math.tan(math.rad(camera.FieldOfView) / 2)
				return 4 * EGG / high, math.abs(at.X) / high
			end
			for _ = 1, 3 do
				local tall, aside = share()
				expect(tall > 0.3 and tall < 0.9).toBe(true)
				expect(aside < 0.15).toBe(true)
				c:Finger(Vector2.new(400, 200)):Up()
				c:Advance(0.5)
				expect(c:Problems()).toEqual({})
			end
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			expect(#w.joined).toBe(1)
			born = w.joined[1].new
			expect(born.stuff).toBe("jelly")
			expect(born.line).toBe("staticat")
			c:Advance(9)
			expect(c:Problems()).toEqual({})
			expect(count(c, "NestEgg")).toBe(0)
			expect(Nests:Back()).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("a warm egg calls once, twice, impatiently, rests, and a tap on it opens it", function()
			local w = World.new(t)
			local p = w:Join()
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			w.h:Advance(1)
			w.h:Call(p, "Nests.Carry", { egg = id })
			local c = w:Screen(p)
			c:Advance(1)
			local egg = c.kernel:Get("Nests"):Back()
			local heard = {}
			local call = egg.Call
			egg.Call = function(self, count)
				table.insert(heard, count)
				return call(self, count)
			end
			c:Advance(12)
			expect(heard).toEqual({}) -- cold: not a sound of that kind
			warm(w, p, id, "toon")
			w.h:System("Nests"):Jar(p, "candy") -- makes the save travel
			c:Advance(15)
			expect(c:Problems()).toEqual({})
			expect(heard).toEqual({ 1, 2, 3 })
			c:Advance(10)
			expect(#heard).toBe(3)
			c:Advance(12)
			expect(heard[4]).toBe(1)
			-- the finger finds the egg itself: where it is seen, under the bar that Roblox keeps at the top
			local button = c.playerGui:FindFirstChild("NestBack", true)
			expect(button ~= nil and button.Visible).toBe(true)
			local finger = c:Finger(button.AbsolutePosition + button.AbsoluteSize / 2)
			expect(finger.Button and finger.Button.Name).toBe("NestBack")
			finger:Up()
			c:Advance(1)
			expect(c.kernel:Get("Nests"):Back()).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it("opens by itself when nobody taps, and gives the egg back when the server refuses", function()
			local w = World.new(t)
			local p = w:Join()
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			w.h:Advance(1)
			w.h:Call(p, "Nests.Carry", { egg = id })
			warm(w, p, id, "toon")
			w.full = true
			local c = w:Screen(p)
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			local Nests = c.kernel:Get("Nests")
			c.world:Run(function()
				Nests:Open(id)
			end)
			c:Advance(9)
			expect(c:Problems()).toEqual({})
			expect(#w.joined).toBe(0)
			expect(Nests:Back() ~= nil).toBe(true)
			w.full = false
			c.world:Run(function()
				Nests:Open(id)
			end)
			c:Advance(16)
			expect(c:Problems()).toEqual({})
			expect(#w.joined).toBe(1)
			expect(Nests:Back()).toBeNil()
			expect(c:Problems()).toEqual({})
		end)

		it(
			"shows what it wants to see, thinks again when stroked, and wears what is poured over it",
			function()
				local w = World.new(t)
				local p = w:Join()
				local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
				w.h:Advance(1)
				w.h:Call(p, "Nests.Carry", { egg = id })
				w:Egg(p, id).ask = 0
				local c = w:Screen(p)
				c:Advance(1)
				expect(c:Problems()).toEqual({})
				local function bubble()
					return c.playerGui:FindFirstChild("Bubble", true) ~= nil
				end
				expect(bubble()).toBe(false)
				w:Wish(p, id, "song", "toon")
				w:Told(p)
				w.h:System("Nests"):Jar(p, "candy") -- makes the save travel
				w:Ride(p, w.at[p].x, w.at[p].z, 6)
				c:Advance(0.5)
				expect(c:Problems()).toEqual({})
				expect(bubble()).toBe(true)
				c:Advance(8) -- it says it, and is quiet again
				expect(bubble()).toBe(false)
				w:Wish(p, id, "ring", "toon")
				w:Tell(p, "Ring.Over", { won = true })
				c:Advance(0.5)
				expect(c:Problems()).toEqual({})
				expect(bubble()).toBe(true) -- a hand: stroke me
				w:Home(p)
				w:Stand(c, p)
				c:Advance(1.5)
				expect(c:Problems()).toEqual({})
				ask(c, "Nests.Pour", { egg = id, coat = "candy" })
				c:Advance(1)
				expect(c:Problems()).toEqual({})
				expect(c.kernel:Get("Nests"):Back()._coat).toBe("candy")
			end
		)

		it("has the egg that hops stand still when I turn round, and wishes with a bubble", function()
			local w = World.new(t)
			local p = w:Join()
			w.at[p] = { x = 0, z = 0, r = 0 }
			local id = w.h:System("Nests"):Give(p, { line = "budling", way = "lostEgg" })
			w:Egg(p, id).ask = 0
			w:Tell(p, "Home.Up", { woke = false }) -- before that it asks for nothing
			local c = w:Screen(p)
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			local egg = find(c, "NestEgg"):FindFirstChild("Host")
			local before = egg.Position
			-- away from it: it comes after me
			w.at[p] = { x = 0, z = -40, r = 0 }
			w:Stand(c, p)
			c:Advance(2)
			expect(c:Problems()).toEqual({})
			expect((egg.Position - before).Magnitude > 20).toBe(true)
			-- it wishes for a size
			expect(w:Egg(p, id).wish ~= false).toBe(true)
			expect(c.playerGui:FindFirstChild("Bubble", true) ~= nil).toBe(true)
			-- facing it: not a step more, although I go backwards
			w.at[p] = { x = 0, z = -44, r = math.pi }
			w:Stand(c, p)
			c:Advance(0.3)
			expect(c:Problems()).toEqual({})
			before = egg.Position
			w.at[p] = { x = 0, z = -50, r = math.pi }
			w:Stand(c, p)
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			expect(((egg.Position - before) * Vector3.new(1, 0, 1)).Magnitude < 0.8).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("shows the eggs of others and what they hatch, and nothing stays behind", function()
			local w = World.new(t)
			local p, q = w:Join(1001), w:Join(1002)
			local c = w:Screen(p)
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			w.h.kernel.Net:Fire(p, "Nests.Born", {
				user = q.UserId,
				id = "m9",
				line = "budling",
				stuff = "moon",
				coat = false,
				x = w.at[p].x + 10,
				z = w.at[p].z,
			})
			c:Advance(1)
			expect(c:Problems()).toEqual({})
			expect(#c.kernel.Core.Critters.List()).toBe(1)
			c:Advance(80)
			expect(c:Problems()).toEqual({})
			expect(#c.kernel.Core.Critters.List()).toBe(0)
			expect(find(c, "Shell")).toBeNil()
			expect(c:Problems()).toEqual({})
		end)
	end)
end
