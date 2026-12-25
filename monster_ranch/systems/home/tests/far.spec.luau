-- What a ranch costs in a frame: a far one dozes, and on a weak phone what only stands there takes turns (previews/reports/frame.md 4, 9).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Vector3, CFrame = t.Shared("Home", "Rules"), t.Roblox.Vector3, t.Roblox.CFrame
	local FRAME = 1 / 30

	local function boot(count: number)
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home" },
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
					Get = function()
						return nil
					end,
					Key = function(_, p, id)
						return "m_" .. p.UserId .. "_" .. id
					end,
				},
			},
		})
		local p, b = h:Join(), h:Join()
		for _, player in { p, b } do
			local save = h:Section(player, "Home")
			for n = 1, count do
				save.pieces["p" .. n + 100] = {
					recipe = if n % 10 == 0 then "toon/cottage" else "toon/sunflower",
					x = -34 + (n % 18) * 4,
					z = -34 + (n // 18) * 4,
					turn = 0,
					size = if n % 10 == 0 then 1 else 0,
				}
			end
			h.kernel.State:Dirty(player, { "profile", "Home" })
		end
		h:Step()
		local c = t.ClientHarness.new(h, p)
		c:Advance(1.2, FRAME)
		return c, c.kernel:Get("Home"):_parts(), b
	end

	-- Milliseconds of one frame, the quietest of a few runs.
	local function cost(c, yard, at): number
		local best = math.huge
		c.world:Run(function()
			for _ = 1, 5 do
				local from = os.clock()
				for n = 1, 60 do
					yard:Step(FRAME, n / 15, at)
				end
				best = math.min(best, (os.clock() - from) / 60 * 1000)
			end
		end)
		return best
	end

	describe("Home, what a ranch costs", function()
		it("dozes when it is far, and is there again at once", function()
			local c, parts, b = boot(110)
			local yard = parts.others[b.UserId]
			local steps = 0
			yard:Extra("spec", {
				Step = function()
					steps += 1
				end,
			})
			local middle = Rules.frame(yard.site).Position
			local far, near = middle + Vector3.new(900, 0, 0), middle + Vector3.new(0, 0, 30)
			c.world:Run(function()
				for n = 1, 60 do
					yard:Step(FRAME, n / 15, far)
				end
			end)
			expect(steps >= 3 and steps <= 5).toBe(true)
			local clock = yard.clock
			steps = 0
			c.world:Run(function()
				for n = 1, 30 do
					yard:Step(FRAME, n / 15, near)
				end
			end)
			expect(steps).toBe(30)
			expect(yard.clock - clock >= 0.99).toBe(true) -- no second is lost
			local dozing = cost(c, yard, far)
			yard._dozes = function()
				return false
			end
			local awake = cost(c, yard, far)
			print(
				string.format(
					"home: a far ranch of 110 pieces %.3f ms a frame, dozing %.3f ms",
					awake,
					dozing
				)
			)
			expect(dozing < awake / 3).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("lets what only stands there take turns on a weak phone, and nothing else", function()
			local c, parts = boot(300)
			local yard = parts.mine
			local at = Rules.frame(yard.site).Position + Vector3.new(0, 3, 0)
			c.character.PrimaryPart.CFrame = CFrame.new(at)
			c:Advance(14, FRAME)
			local count = 0
			for _ in yard.pieces do
				count += 1
			end
			expect(count > 250).toBe(true)
			local level = 3
			local prefs = yard.ctx.Prefs
			yard.ctx = setmetatable({
				Prefs = setmetatable({
					Quality = function()
						return level
					end,
				}, { __index = prefs }),
			}, { __index = yard.ctx })
			local all = cost(c, yard, at)
			level = 1
			local third = cost(c, yard, at)
			print(
				string.format(
					"home: my ranch of %d pieces %.2f ms a frame, on a weak phone %.2f ms",
					count,
					all,
					third
				)
			)
			local _, piece = next(yard.pieces)
			local stepped = 0
			local step = piece.Step
			piece.Step = function(...)
				stepped += 1
				return step(...)
			end
			c.world:Run(function()
				for n = 1, 30 do
					yard:Step(FRAME, n / 15, at)
				end
			end)
			expect(stepped >= 9 and stepped <= 12).toBe(true)
			stepped, piece.held = 0, true
			c.world:Run(function()
				for n = 1, 30 do
					yard:Step(FRAME, n / 15, at)
				end
			end)
			expect(stepped).toBe(30)
			piece.held = nil
		end)
	end)
end
