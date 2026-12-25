-- The first touch on the server: who may, and where the ranch is when its giant has carried it away.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local CFrame = t.Roblox.CFrame
	local BRICK = "home_brick"

	local function boot(): (any, any, any, any)
		local at, frame = {}, { now = CFrame.new(-552, 0, -262) }
		local owner
		local h = t.TestKernel.new({
			systems = { "chain" },
			stubs = {
				Home = {
					Site = function(_, player)
						return if player == owner then { id = "s20", x = -552, z = -262 } else nil
					end,
					Frame = function(_, player)
						return if player == owner then frame.now else nil, false
					end,
					Pieces = function()
						return {
							p1 = { recipe = BRICK, x = 0, z = 0, turn = 0, size = 0 },
							p2 = { recipe = BRICK, x = 0, z = 2, turn = 0, size = 0 },
						}
					end,
				},
				Mount = {
					Where = function(_, player)
						return at[player.UserId]
					end,
					Near = function(_, player, x, z, reach)
						local one = at[player.UserId]
						return one ~= nil and (one.x - x) ^ 2 + (one.z - z) ^ 2 < reach * reach
					end,
				},
				Bag = {
					Add = function()
						return 1
					end,
				},
			},
		})
		owner = h:Join()
		return h, owner, at, frame
	end

	describe("The first touch", function()
		it("is for whoever stands on the ranch, not for whoever is far away", function()
			local h, her, at = boot()
			at[her.UserId] = { x = -552, z = -200 }
			expect(h:Invoke(her, "Chain.Tickle", { site = "s20", slot = "p1" }).ok).toBe(true)
			h:Advance(20)
			at[her.UserId] = { x = 0, z = 0 }
			expect(h:Invoke(her, "Chain.Tickle", { site = "s20", slot = "p1" }).ok).toBe(false)
			at[her.UserId] = { x = -552, z = -200 }
			expect(h:Invoke(her, "Chain.Tickle", { site = "s3", slot = "p1" }).ok).toBe(false) -- nobody lives there
			expect(h:Invoke(her, "Chain.Tickle", { site = "s20", slot = "p9" }).ok).toBe(false)
		end)

		it("goes with the ranch when its giant has carried it into another land", function()
			local h, her, at, frame = boot()
			frame.now = CFrame.new(-1400, 60, 300)
			at[her.UserId] = { x = -1400, z = 340 }
			expect(h:Invoke(her, "Chain.Tickle", { site = "s20", slot = "p1" }).ok).toBe(true)
			h:Advance(20)
			at[her.UserId] = { x = -552, z = -262 } -- where it stood yesterday there is only grass
			expect(h:Invoke(her, "Chain.Tickle", { site = "s20", slot = "p1" }).ok).toBe(false)
		end)
	end)
end
