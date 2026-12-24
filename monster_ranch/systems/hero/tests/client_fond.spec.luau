-- A finger that stays on her own monster is a hand (src/client/Fond, Door): what begins it, what ends it. A hero, a monster and a Mount made
-- of tables; that her palms lie in the fur is seen in the film (tools/puppet fond).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function bench(cuddle: boolean?)
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, clients = { "hero" } })
		local V3, CF = c.globals.Vector3, c.globals.CFrame
		local Door = c:require(c.systems.Hero.Door)
		local b: any =
			{ c = c, told = {}, hearts = 0, gap = 1.2, afoot = true, cuddles = 0, mouth = 40, poses = {} }
		b.critter = {
			body = {},
			form = 2,
			height = 8,
			place = CF.new(0, 0, -3),
			LookAt = function() end,
			Own = function(_, name)
				b.own = name
				return {
					Stop = function()
						b.own = nil
					end,
				}
			end,
			Local = function()
				return CF.new(0, 5, -b.mouth) -- so far before her face
			end,
			Do = function(_, name)
				b.monster = name
				return {
					Stop = function()
						b.monster = nil
					end,
				}
			end,
		}
		local walker = {
			Doing = "stand",
			Hero = {
				Ready = function()
					return true
				end,
				Feet = function()
					return CF.new(0, 0, 0)
				end,
				Head = function()
					return CF.new(0, 5, -3)
				end,
				Side = function()
					return b.gap, V3.new(0, 3.5, -b.gap)
				end,
				Back = function(_, studs)
					b.back = studs or b.back or 0
					return b.back
				end,
				Do = function(_, name)
					b.hands = name
				end,
				Deeds = function()
					return b.hands
				end,
			},
			Mind = { React = function() end, Notice = function() end },
			Riding = function()
				return not b.afoot
			end,
		}
		function walker:Pose(name)
			self._gesture = name
			table.insert(b.poses, name or "none")
		end
		b.walker = walker
		local Mount: any = {
			Body = function()
				return b.critter
			end,
			Lead = function()
				return "m_1_a"
			end,
			Afoot = function()
				return b.afoot
			end,
		}
		if cuddle then
			function Mount.Cuddle(_, on)
				b.cuddles = if on then 1 else 0
				b.cheek = on == true
			end
		end
		local ctx = {
			Player = { UserId = 1 },
			Get = function(_, name)
				return if name == "Mount" then Mount else nil
			end,
			Cue = {
				Publish = function(_, name, _, id)
					table.insert(b.told, name .. " " .. id)
				end,
			},
			Net = {
				Request = function() end,
			},
			Stage = {
				Sound = {
					Play = function() end,
				},
				Fx = {
					Burst = function(_, name)
						b.hearts += if name == "hearts" then 1 else 0
					end,
				},
			},
		}
		local door = Door.new(ctx, {
			Of = function()
				return walker
			end,
		}, {})
		function b.go(seconds: number)
			for _ = 1, math.ceil(seconds * 10) do
				c.world:Run(function()
					door:Step(0.1)
				end)
				c:Advance(0.1)
			end
		end
		function b.finger(want: number?)
			c.world:Run(function()
				if want then
					door:Held("m_1_a", nil, nil, want)
				else
					door:Held(false)
				end
			end)
		end
		return b
	end

	describe("Hero: a hand in the fur", function()
		it("begins when the finger stays, and lasts as long as it does", function()
			local b = bench()
			b.finger(0)
			b.go(0.1)
			expect(b.hands).toBe(nil) -- a tap is on its way: she gets on
			b.go(0.4)
			expect({ b.hands, b.walker._gesture, b.monster }).toEqual({ "fondhorse", "fondhorse", "pet" })
			b.go(5)
			expect(b.hearts).toBe(3)
			b.finger(nil)
			b.go(0.1)
			expect({ b.hands or false, b.walker._gesture or false, b.monster or false }).toEqual({
				false,
				false,
				false,
			})
			expect(b.told).toEqual({ "Felt fond", "Felt none" })
			-- A tap is nothing.
			b.finger(0)
			b.go(0.1)
			b.finger(nil)
			b.go(1)
			expect(#b.told).toBe(2)
			expect(b.c:Problems()).toEqual({})
		end)

		it(
			"is not begun by a finger that slides, and ends when she walks off and when she gets on",
			function()
				local b = bench()
				local function begin()
					b.finger(nil)
					b.walker.Doing = "stand"
					b.finger(0)
					b.go(0.5)
					expect(b.hands).toBe("fondhorse")
				end
				b.finger(0)
				b.finger(0.5) -- before her hand is there: another size is wanted, and no hand
				b.go(0.6)
				expect(b.monster).toBe(nil)
				begin()
				b.walker._gesture = nil -- the walker does that as soon as she goes
				b.go(0.1)
				expect({ b.hands or false, b.monster or false }).toEqual({ false, false })
				begin()
				b.afoot = false
				b.go(0.1)
				expect({ b.hands or false, b.monster or false }).toEqual({ false, false })
			end
		)

		it("calls the monster when somebody brings it, and else does without what is too far away", function()
			local far = bench()
			far.gap = 6
			far.finger(0)
			far.go(1)
			expect({ far.hands or false, next(far.told) or false }).toEqual({ false, false })
			local b = bench(true)
			b.gap = 6
			b.finger(0)
			b.go(1)
			expect({ b.cuddles, b.hands or false }).toEqual({ 1, false })
			expect(b.poses[1]).toBe("beckon")
			b.gap = 1.5
			b.go(1)
			expect(b.hands).toBe("fondhorse")
			b.finger(nil)
			b.go(0.1)
			expect(b.cuddles).toBe(0)
			b.poses = {}
			-- It does not come: after a while nobody waits any more.
			b.gap = 6
			b.finger(0)
			b.go(7)
			expect(b.cuddles).toBe(0)
		end)

		it("touches noses first, if they can, and not again a moment later", function()
			local b = bench(true)
			b.mouth = 1
			b.finger(0)
			b.go(0.5)
			-- They have touched: there is a heart, and its head goes up again.
			expect({ b.walker._gesture, b.own or false, b.hands or false }).toEqual({
				"nosehorse",
				false,
				false,
			})
			expect({ b.hearts, b.cheek }).toEqual({ 1, false })
			b.go(1.5)
			expect({ b.hands, b.cheek, b.back }).toEqual({ "fondhorse", true, 0 }) -- a cheek for her hand, and nobody pushes her
			b.finger(nil)
			b.go(0.5)
			b.poses = {}
			b.finger(0)
			b.go(0.5)
			expect(b.poses).toEqual({ "fondhorse" })
		end)

		it("lets it turn its nose to her first, and goes on without when it does not come near", function()
			local b = bench(true)
			b.mouth = 4
			b.finger(0)
			b.go(0.6)
			expect({ b.walker._gesture or false, b.own or false, b.cheek }).toEqual({ false, false, false })
			b.mouth = 1.8 -- before her now, but still too high up to touch
			b.go(0.2)
			expect({ b.walker._gesture, b.own }).toEqual({ "nosehorse", "nose" })
			b.go(0.2)
			b.mouth = 1.2
			b.go(0.1)
			expect({ b.hearts, b.own or false }).toEqual({ 1, false })
			local other = bench(true)
			other.mouth = 4
			other.finger(0)
			other.go(2)
			expect({ other.hands, other.hearts, other.cheek }).toEqual({ "fondhorse", 1, true }) -- the heart is of her hand
		end)

		it("goes on when it grows under her hand, in the way of the new size", function()
			local b = bench()
			b.finger(0)
			b.go(0.5)
			b.finger(0.5) -- now a slide is a wish of the monster's size, and her hand stays
			b.go(0.1)
			expect(b.hands).toBe("fondhorse")
			b.critter.form = 3
			b.go(0.2)
			expect({ b.hands or false, b.monster or false }).toEqual({ false, false })
			b.go(1)
			expect({ b.hands, b.monster }).toEqual({ "fondhouse", "pet" })
			expect(b.told).toEqual({ "Felt fond" })
			b.finger(nil)
			b.go(0.1)
			expect(b.hands).toBe(nil)
			expect(b.c:Problems()).toEqual({})
		end)
	end)
end
