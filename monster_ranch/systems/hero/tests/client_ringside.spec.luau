-- She fights along (src/client/Ringside): what the show of a fight says of itself, and what she does with it. A show made of a table, no world.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function bench()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, clients = { "hero" } })
		local Ringside = c:require(c.systems.Hero.Ringside)
		local b: any = { did = {}, walker = {}, heard = {}, c = c }
		b.show = {
			uid = "u1",
			stars = 0,
			people = { u1 = { stars = 1 } },
			may = { [0] = true, [1] = true },
			May = function(show, size)
				return show.may[size] == true
			end,
			Nosing = function(show)
				return show.nose == true
			end,
			Chest = function()
				return c.globals.Vector3.new(0, 3, 0)
			end,
		}
		local ring = {
			Show = function()
				return b.on and b.show or nil
			end,
		}
		b.step = Ringside.start({
			Get = function(_, name)
				return if name == "Ring" then ring else nil
			end,
			Cue = {
				Subscribe = function(_, name, fn)
					b.heard[name] = fn
				end,
			},
		}, {
			Of = function()
				return b.walker
			end,
			Do = function(_, name, how)
				if name == "notice" then
					b.looks = how.at
				else
					table.insert(b.did, if name == "call" then "call" .. how.size else name)
				end
				return true
			end,
		})
		-- What she has done since the last time.
		function b.done(): { string }
			b.step(1 / 60)
			local list = b.did
			b.did = {}
			return list
		end
		return b
	end

	describe("Hero beside a fight", function()
		it("stands ready and watches, calls every body she may take, and shoves in a tie", function()
			local b = bench()
			b.heard["Big.Tapped"](1) -- without a fight a tap is no call
			expect(b.done()).toEqual({})
			expect(b.walker.Stance).toBe(nil)
			b.on = true
			expect(b.done()).toEqual({}) -- a star from before the fight was seen is no hit
			expect(b.walker.Stance).toBe("ringside")
			expect(b.looks().Y).toBe(3)
			b.heard["Big.Tapped"](1)
			b.heard["Big.Tapped"](3) -- not in this beat
			expect(b.done()).toEqual({ "call1" })
			b.show.nose = true
			b.heard["Big.Tapped"](2)
			expect(b.done()).toEqual({ "shove" })
			b.on = false
			expect(b.done()).toEqual({})
			expect(b.walker.Stance).toBe(nil)
			expect(b.looks()).toBe(nil)
		end)

		it("cheers a star, feels a hit, and shows once how it ended", function()
			local b = bench()
			b.on = true
			b.done()
			local cheers, ouches = {}, {}
			for n = 1, 3 do
				b.show.stars = n
				cheers[n] = b.done()[1]
				b.show.people.u1.stars += 1
				ouches[n] = b.done()[1]
				expect(b.done()).toEqual({})
			end
			for _, list in { cheers, ouches } do
				expect(#list).toBe(3)
				expect(list[1] ~= list[2] and list[2] ~= list[3]).toBe(true)
			end
			-- The foe is a body smaller: its stars go down again, that is no hit of mine.
			b.show.stars = 0
			expect(b.done()).toEqual({})
			b.show.over = "us"
			expect(b.done()).toEqual({ "won" })
			expect(b.done()).toEqual({})
			b.heard["Big.Tapped"](1)
			expect(b.done()).toEqual({})
			for over, act in { foe = "lost", both = "giggle" } do
				local other = bench()
				other.on = true
				other.done()
				other.show.over = over
				expect(other.done()).toEqual({ act })
			end
		end)

		it("knows every movement it asks for", function()
			local b = bench()
			local Wear = b.c:require(b.c.world.game:GetService("ReplicatedStorage").Packages.Wear)
			for _, name in { "shove", "fistpump", "applaud", "giggle", "startled", "phew", "facepalm" } do
				expect({ name, Wear.Poses.ACTS[name] ~= nil }).toEqual({ name, true })
			end
			expect(Wear.Poses.ROWS.ringside ~= nil).toBe(true)
		end)
	end)
end
