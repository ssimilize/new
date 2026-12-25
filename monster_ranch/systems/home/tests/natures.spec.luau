-- Everything that can stand at home does something when it is touched, in every size, and lets go of everything again.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Things = t.Shared("Home", "Rules"), t.Shared("Home", "Things")
	local Keeps, Kinds = t.Shared("Home", "Keeps"), t.Shared("Home", "Kinds")
	local Config = t.Shared("Home", "Config")
	local CFrame = t.Roblox.CFrame
	local FRAME = 1 / 30
	local LAND = {
		house = "toon/cottage",
		bounce = "toon/dough",
		ring = "jelly/bell",
		leaf = "painted/tree",
		beast = "toon/sheep",
		wet = "sugar/fall",
		spin = "clay/wheel",
		plain = "toon/bale",
	}

	describe("Home, what things do", function()
		it("answers every touch, small and large", function()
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
							return { "m1" }
						end,
						Team = function()
							return { "m1" }
						end,
						Get = function(_, _, id)
							return { line = "line_" .. id, stuff = "ink", coat = false, hat = false }
						end,
						Key = function(_, p, id)
							return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
						end,
					},
				},
			})
			local p = h:Join()
			local Home = h:System("Home")
			h:Section(p, "Home").step = 10
			local ids = { Config.SEED.id, "home_bloom_moon" }
			for kind, id in LAND do
				expect(kind .. " " .. tostring(Things.get(id) ~= nil)).toBe(kind .. " true")
				if kind ~= "wet" then
					expect(id .. " " .. Kinds.of(id)).toBe(id .. " " .. kind)
				end
				table.insert(ids, id)
			end
			local count = 0
			for id in Keeps do
				table.insert(ids, "dream_" .. id)
				count += 1
			end
			expect(count).toBe(12)
			local size = 0
			for index, id in ids do
				local slot = Home:Add(p, id, (index % 6) * 11 - 30, (index // 6) * 11 - 18)
				expect(id .. " " .. tostring(slot ~= nil)).toBe(id .. " true")
				size = (size + 1) % 4
				Home:Pieces(p)[slot].size = size
			end
			h:Step()
			local c = t.ClientHarness.new(h, p)
			c:Advance(1, FRAME)
			local home = c.kernel:Get("Home")
			c.character.PrimaryPart.CFrame = Rules.frame(home:Mine()) * CFrame.new(0, 3, 30)
			c:Advance(1, FRAME)
			local yard = home:Yard()
			for _, piece in yard.pieces do
				expect(piece.Id .. (if piece.act.touch then " answers" else " is dead")).toBe(
					piece.Id .. " answers"
				)
				c.world:Run(function()
					piece:Touch(yard.player, "pet")
				end)
			end
			c:Advance(3.5, FRAME)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
