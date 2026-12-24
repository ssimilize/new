-- Gulp comes home: on the first evening, when the first thing stands on the ranch, through the gate and only once.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Home", "Rules")
	local Vector2, CFrame = t.Roblox.Vector2, t.Roblox.CFrame
	local FRAME = 1 / 30

	local function boot(known)
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home", "hero_studio" },
			stubs = {
				Land = {
					Height = function()
						return 0
					end,
				},
				Mount = {
					Where = function()
						return nil
					end,
					Busy = function()
						return nil
					end,
				},
				Friends = {
					List = function()
						return {}
					end,
					Team = function()
						return {}
					end,
				},
			},
		})
		local p = h:Join()
		if known then
			h:Call(p, "HeroStudio.Save", { outfit = 1, code = h:System("HeroStudio"):Code(p) })
		end
		h:Step()
		local c = t.ClientHarness.new(h, p, {
			clients = { "big", "bag", "home", "hud", "hero_studio" },
			viewport = Vector2.new(568, 320),
			touch = true,
		})
		local w = { h = h, p = p, c = c, own = c.kernel:Get("HeroStudio"), placed = false }
		-- The story of the first evening, as far as it is needed here.
		local ctx = w.own.Context
		local get = ctx.Get
		ctx.Get = function(self, name)
			if name == "Story" then
				return {
					Did = function(_, step)
						return step == "place" and w.placed
					end,
				}
			end
			return get(self, name)
		end
		c:Advance(1.2, FRAME)
		w.site = c.kernel:Get("Home"):Mine()
		function w.stand(x, z)
			c.character.PrimaryPart.CFrame = Rules.frame(w.site) * CFrame.new(x, 3, z)
			c:Advance(0.8, FRAME)
		end
		function w.gulp()
			return c.world.workspace:FindFirstChild("GulpAtHome")
		end
		return w
	end

	describe("HeroStudio: Gulp at home", function()
		it("waits for the first thing on the ranch, hops in, and asks who one is", function()
			local w = boot(false)
			w.stand(20, 0)
			expect(w.gulp()).toBeNil()
			w.placed = true
			w.c:Advance(1, FRAME)
			expect(w.c:Problems({ "left out" })).toEqual({})
			expect(w.gulp() ~= nil).toBe(true)
			w.c:Advance(8, FRAME)
			expect(w.own.Came).toBe(true)
			expect(w.c.playerGui:FindFirstChild("HeroFirst", true)).toBeNil() -- it never asks by itself
			w.stand(20, -8) -- beside it
			w.c:Press("E")
			w.c:Advance(1.5, FRAME)
			expect(w.c.playerGui:FindFirstChild("Pick_1", true) ~= nil).toBe(true)
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it("stands there for whoever has chosen, and is gone when one is far away", function()
			local w = boot(true)
			expect(w.own:New()).toBe(false)
			w.stand(20, 0)
			w.c:Advance(2, FRAME)
			expect(w.c:Problems({ "left out" })).toEqual({})
			expect(w.site ~= nil and w.c.kernel:Get("Home"):Yard() ~= nil).toBe(true)
			expect(w.gulp() ~= nil).toBe(true)
			w.stand(400, 400)
			w.c:Advance(1, FRAME)
			expect(w.gulp()).toBeNil()
			w.stand(20, 0)
			expect(w.gulp() ~= nil).toBe(true)
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)
	end)
end
