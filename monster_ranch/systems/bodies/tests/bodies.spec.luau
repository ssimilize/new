-- The packed shapes leave the server a piece at a time, whole and in order, and a client without them of its own
-- still shows the same pet.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local unbase64 = require("../../../scripts/runtime/MockEncoding").unbase64

	local function world()
		local h = t.TestKernel.new({ systems = { "bodies" } })
		h.kernel._systems.Bodies.module.Decode = function(text)
			return unbase64(buffer.fromstring(text))
		end
		return h, h:Join()
	end

	describe("Bodies server", function()
		it("sends every copy whole, in pieces of 32 KB at most", function()
			local h, p = world()
			for _, copy in { "1", "4", "4_far", "egg" } do
				local size, from, of = 0, 1, 1
				while from <= of do
					local answer = h:Call(p, "Bodies.Get", { line = "staticat", copy = copy, from = from })
					expect(buffer.len(answer.data) <= 32768).toBe(true)
					size += buffer.len(answer.data)
					of = answer.of
					from += 1
					h:Advance(0.1)
				end
				expect(of >= 2).toBe(true)
				expect(size > 30000 and size < 300000).toBe(true)
			end
		end)

		it("refuses what does not exist and what is no question", function()
			local h, p = world()
			for err, args in
				{
					NoSuchPiece = { line = "staticat", copy = "1", from = 300 },
					NoSuchBody = { line = "mossbun", copy = "4", from = 1 }, -- three forms, no mega
				}
			do
				expect(h:Reject(p, "Bodies.Get", args)).toBe(err)
			end
			for _, args in
				{
					{ line = "nobody", copy = "1", from = 1 },
					{ line = "staticat", copy = "7", from = 1 },
					{ line = "staticat", copy = "1", from = 0 },
					{ line = "staticat", copy = "1", from = 1.5 },
					{ line = "staticat", copy = "1" },
				}
			do
				h:Advance(1)
				expect(h:Reject(p, "Bodies.Get", args)).toBe("BadRequest")
			end
		end)
	end)

	describe("Bodies client", function()
		it("builds her from what the server sends, light copy first, and never twice", function()
			local h, p = world()
			local c = t.ClientHarness.new(h, p)
			c:Advance(0.5)
			-- As in the game: the client has only the bones.
			local content = c.globals.game:GetService("ReplicatedStorage").Content
			for _, piece in content.pets.staticat:GetChildren() do
				if piece:IsA("StringValue") then
					piece:Destroy()
				end
			end
			local Critters = c:require(c.core.Critters)
			local Shapes = c:require(c.core.Critters.Shapes)
			c.world.workspace.CurrentCamera.CFrame = c.globals.CFrame.new(0, 3, 22)
			c:Advance(0.1)
			local ask = Shapes.Ask
			Shapes.Ask = function(...)
				c.globals.task.wait(0.1) -- a way through the air
				return ask(...)
			end
			local pet = Critters.New({ line = "staticat", form = 1, size = 6, own = true, still = true })
			local light, full = nil, nil
			for i = 1, 600 do
				c:Advance(1 / 60, 1 / 60)
				if pet.mesh and pet.light and not light then
					light = i
				elseif pet.mesh and not pet.light and not full then
					full = i
				end
			end
			expect(light ~= nil and full ~= nil).toBe(true)
			expect(light < full).toBe(true)
			local once = Shapes.Fetched
			expect(once > 150000 and once < 250000).toBe(true)
			for _ = 1, 3 do
				Critters.New({ line = "staticat", form = 1, size = 6, still = true })
			end
			c:Advance(1)
			expect(Shapes.Fetched).toBe(once)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
