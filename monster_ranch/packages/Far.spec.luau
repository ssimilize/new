-- Far: whoever is far away is drawn by a light copy, and changes when somebody comes near.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Far = t.Package("Far")
	local Shape = t.Package("Shape")
	local V, C = t.Roblox.Vector3.new, t.Roblox.CFrame.new

	-- A place with nothing but what Far asks of it.
	local function place(eye: any): any
		local one: any = { Still = false, Quality = 3, Data = {}, eye = eye, changes = {} }
		one.Kit = {
			_all = function()
				return {
					["x/hill"] = {},
					["x/hill_far"] = {},
					["x/post"] = {},
					["x/tile"] = {},
					["x/tile_dim"] = {},
				}
			end,
		}
		function one:Eye()
			return self.eye
		end
		function one:Put(name: string, cframe: any, options: any)
			self.last = { instance = { Name = name }, options = options, at = cframe }
			return self.last.instance, "life"
		end
		function one:_record(thing: any)
			return if self.last.instance == thing then self.last else nil
		end
		function one:_change(record: any, name: string)
			record.instance = { Name = name }
			table.insert(self.changes, name)
		end
		return one
	end

	describe("Far", function()
		it("adds a light copy that has the same size, and leaves the thing itself alone", function()
			local function ball()
				return { shape = Shape.ball(40, 12) }
			end
			local recipes = Far.Recipes(
				{ ["x/hill"] = { landmark = true, make = ball }, ["x/post"] = ball, ["x/tree"] = ball },
				{ "x/hill", { "x/post", 0.03 } },
				{ ["x/tree"] = 0.01 }
			)
			local function count(name: string): number
				local recipe = recipes[name]
				local made = (if type(recipe) == "table" then recipe.make else recipe)({})
				local ax, _, _, bx = made.shape:Bounds()
				expect(math.abs(bx - ax - 40) < 2.5).toBe(true)
				return made.shape:Stats().triangles
			end
			local full = ball().shape:Stats().triangles
			expect(count("x/hill")).toBe(full)
			expect(recipes["x/hill_far"].landmark).toBe(true)
			expect(count("x/hill_far") < full * 0.5).toBe(true)
			expect(count("x/post_far") < count("x/hill_far")).toBe(true)
			expect(count("x/tree") < full).toBe(true)
			expect(recipes["x/tree_far"]).toBe(nil)
		end)

		it(
			"changes once when somebody comes, once when he has gone, and not for a little to and fro",
			function()
				local here = place(V(0, 0, 600))
				local one = Far.Put(here, "x/hill", C(0, 0, 0), { scale = 1 })
				expect(one.instance.Name).toBe("x/hill_far")
				Far.Step(here, 1)
				expect(#here.changes).toBe(0)
				here.eye = V(0, 0, 100)
				Far.Step(here, 1)
				Far.Step(here, 1)
				expect(table.concat(here.changes, " ")).toBe("x/hill")
				here.eye = V(0, 0, one.far.near + 10)
				Far.Step(here, 1)
				expect(#here.changes).toBe(1)
				here.eye = V(0, 0, 600)
				Far.Step(here, 1)
				expect(table.concat(here.changes, " ")).toBe("x/hill x/hill_far")
				one.lost = true
				here.eye = V(0, 0, 0)
				Far.Step(here, 1)
				expect(#here.changes).toBe(2)
				expect(#here.Data.far).toBe(0)
			end
		)

		it("makes a copy without its ink for who is very far away", function()
			local function tile()
				local shape = Shape.ball(40, 12)
				for n = 1, #shape.o / 2 do
					shape.o[n] = -1
				end
				return { shape = shape }
			end
			local recipes = Far.Recipes({ ["x/tile"] = tile }, {}, nil, { ["x/tile"] = 0.002 })
			local made = recipes["x/tile_dim"]({}).shape
			expect(made:Stats().triangles <= tile().shape:Stats().triangles / 2 + 1).toBe(true)
			expect(table.find(made.o, -1)).toBe(nil)
			local here = place(V(0, 0, 900))
			local one = Far.Put(here, "x/tile", C(0, 0, 0), { scale = 1 })
			expect(one.instance.Name).toBe("x/tile_dim")
			here.eye = V(0, 0, 300)
			Far.Step(here, 1)
			here.eye = V(0, 0, 900)
			Far.Step(here, 1)
			expect(table.concat(here.changes, " ")).toBe("x/tile x/tile_dim")
		end)

		it("is itself in a picture, and when there is no light copy", function()
			local still = place(V(0, 0, 600))
			still.Still = true
			expect(Far.Put(still, "x/hill", C(0, 0, 0)).instance.Name).toBe("x/hill")
			local here = place(V(0, 0, 600))
			expect(Far.Put(here, "x/post", C(0, 0, 0)).instance.Name).toBe("x/post")
			Far.Step(here, 1)
			expect(#here.changes).toBe(0)
		end)
	end)
end
