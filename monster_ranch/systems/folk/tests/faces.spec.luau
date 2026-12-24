-- No skin over an eye of the folk, and no eye that looks to the side: what one sees from the front, place by place.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Craft = t.Package("Craft")
	local Recipes = t.Package("Craft.Recipes")

	-- The triangle one sees at (x, y): the outermost of those that face the viewer.
	local function seen(shape, x, y)
		local f, X, Y, Z = shape.f, shape.x, shape.y, shape.z
		local best, at = nil, 0
		for i = 1, #f, 3 do
			local a, b, c = f[i], f[i + 1], f[i + 2]
			local au, av, bu, bv, cu, cv = X[a] - x, Y[a] - y, X[b] - x, Y[b] - y, X[c] - x, Y[c] - y
			local p, q, r = bu * cv - bv * cu, cu * av - cv * au, au * bv - av * bu
			if p >= 0 and q >= 0 and r >= 0 and p + q + r > 1e-12 then
				local z = (Z[a] * p + Z[b] * q + Z[c] * r) / (p + q + r)
				if not best or z > best then
					best, at = z, i
				end
			end
		end
		return at
	end

	describe("The faces of the folk", function()
		it("look at you with both eyes: no skin, beak or nose lies over them", function()
			local put, heads = Craft.Faces.put, 0
			Craft.Faces.put = function(body, o)
				local count = #body.f
				local whole = put(body, o)
				heads += 1
				for _, side in { -1, 1 } do
					for ring = 0, 3 do
						for i = 0, 15 do
							local a, r = i / 16 * 2 * math.pi, ring / 4 * 0.42 * o.size
							local x = side * o.size * (o.apart or 0.62) + math.cos(a) * r
							if seen(whole, x, o.y + math.sin(a) * r * 1.1) <= count then
								error(
									string.format(
										"head %d: something lies over eye %d, ring %d",
										heads,
										side,
										ring
									)
								)
							end
						end
					end
				end
				return whole
			end
			local ok, problem = pcall(function()
				local system = t.Loader.game:GetService("ReplicatedStorage").Systems.Folk
				for _, entry in
					Recipes.collect({
						GetChildren = function()
							return { system }
						end,
					})
				do
					if string.find(entry.name, "_head") then
						Recipes.compute(entry)
					end
				end
			end)
			Craft.Faces.put = put
			expect(problem).toBeNil()
			expect(ok).toBe(true)
			expect(heads).toBe(14)
		end)
	end)
end
