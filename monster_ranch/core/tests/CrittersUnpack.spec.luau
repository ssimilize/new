-- The bodies that tools/pets.py packed: they come out whole, a little per frame.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("Critters: packed bodies", function()
		it("every copy of every line has whole faces, unit normals and shares that add up", function()
			local h = t.TestKernel.new({ systems = {} })
			local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
			local Unpack = c:require(c.core.Critters.Unpack)
			local store = c.globals.game:GetService("ReplicatedStorage").Content.pets
			expect(#store:GetChildren() >= 1).toBe(true)
			for _, line in store:GetChildren() do
				local copies = {}
				for _, piece in line:GetChildren() do
					if piece:IsA("StringValue") then
						local stem = string.match(piece.Name, "^(.+)%-%d+$")
						copies[stem] = copies[stem] or {}
						table.insert(copies[stem], piece)
					end
				end
				local rigs = c:require(line.Rigs) :: any
				for stem, pieces in copies do
					local rests, skin = 0, 0
					local far = string.match(stem, "^(.+)_far$")
					local clear = (rigs[far or stem] or {}).clear or {}
					for _, part in
						Unpack.parts(Unpack.open(pieces), function()
							rests += 1
						end)
					do
						expect(#part.faces).toBe(part.triangles)
						skin += if part.rigid
								or part.name == "volt"
								or clear[part.name]
							then 0
							else part.triangles
						-- A window over a belly: one looks through it, so from afar it is not there at all.
						expect(clear[part.name] == nil or (clear[part.name] > 0.4 and clear[part.name] < 1)).toBe(
							true
						)
						expect(far ~= nil and part.name == "gel").toBe(false)
						local corners = #part.places
						for i = 1, #part.faces, 97 do
							for _, v in part.faces[i] do
								expect(v >= 1 and v <= corners).toBe(true)
							end
						end
						for i = 1, corners, 97 do
							expect(math.abs(part.normals[i].Magnitude - 1) < 1e-3).toBe(true)
							if part.bones then
								local sum = 0
								for _, share in part.weights[i] do
									sum += share
								end
								expect(math.abs(sum - 1) < 1e-6).toBe(true)
								expect(#part.bones[i] <= 4).toBe(true) -- a bake keeps no more
							end
						end
						expect(buffer.len(part.pixels)).toBe(part.width * part.width * 4)
						expect(part.high.Y <= 2.4 and part.low.Y >= -0.3).toBe(true) -- a sun over the ears counts, a big wheel or a fan of lanterns too
					end
					expect(rests > 40).toBe(true)
					-- All that bends is one mesh, and the engine makes none with more: she would never leave her light copy.
					local said = string.format("%s/%s: %d triangles in one mesh", line.Name, stem, skin)
					expect({ skin <= 20000, said }).toEqual({ true, said })
				end
			end
		end)
	end)
end
