-- What a store cannot keep never reaches it, and the rest of the save goes through (core/server/Storable, Data, the mock stores).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Storable = t.Core("server", "Storable")
	local MemoryStores = t.Core("server", "MemoryStores")
	local MockAdapters = t.MockAdapters

	local function loop(): any
		local it: any = { name = "a" }
		it.inner = { back = it }
		return it
	end

	-- { name, a bad value for the field `it`, what is said, what is written when the store has nothing there }
	local CASES = {
		{ "NaN", 0 / 0, "Shop.it is nan" },
		{ "infinity", math.huge, "Shop.it is inf" },
		{ "minus infinity", -math.huge, "Shop.it is -inf" },
		{ "a function", function() end, "Shop.it is a function" },
		{ "an instance", t.Roblox.Instance.new("Part"), "Shop.it is a Instance" },
		{ "a Vector3", t.Roblox.Vector3.new(1, 2, 3), "Shop.it is a Vector3" },
		{ "a CFrame", t.Roblox.CFrame.new(), "Shop.it is a CFrame" },
		{ "a Color3", t.Roblox.Color3.new(), "Shop.it is a Color3" },
		{ "text that is no UTF-8", "\255\254", "Shop.it is no UTF-8" },
		{ "a buffer", buffer.create(2), "Shop.it is a buffer" },
		{ "a table in itself", loop(), "Shop.it.inner.back contains itself", { name = "a", inner = {} } },
		-- selene: allow(mixed_table)
		{ "mixed keys", { 1, 2, a = 3 }, "Shop.it has numbers and names as keys", { a = 3 } },
		{ "a list with a hole", { 1, nil, 3 }, "Shop.it is a list with holes", { 1, 3 } },
		{
			"numbers for names",
			{ [77] = true, [99] = true },
			"Shop.it is a list with holes, or has numbers for names",
		},
		{ "a truth as key", { [true] = 1, a = 2 }, "Shop.it has a key that is a boolean", { a = 2 } },
		{ "NaN in a list", { 1, 0 / 0, 3 }, "Shop.it.2 is nan", { 1, 3 } },
	}

	local function boot(adapters: any?): any
		adapters = adapters or MockAdapters.new()
		local kernel = t.Core("server", "Kernel").new({
			adapters = adapters,
			contracts = t.Package("Contracts").new(),
		})
		local h = { adapters = adapters, kernel = kernel, ctx = nil :: any }
		for _, name in { "Shop", "Other" } do
			kernel:AddSystem({
				Name = name,
				Profile = {
					Version = 1,
					Default = function()
						return { n = 0 }
					end,
				},
				Init = function(ctx)
					h[name] = ctx
				end,
			})
		end
		kernel:Start()
		function h.join(user: number)
			local player = t.TestKernel.fakePlayer(user)
			adapters._onAdded(player)
			return player
		end
		return h
	end

	describe("Each thing a store cannot keep", function()
		for _, case in CASES do
			it(case[1] .. ": as the store has it, or left out; the rest is saved", function()
				for _, before in { "none", "good" } do
					table.clear(t.warnings)
					local h = boot()
					local p = h.join(1)
					local shop, other = h.Shop:Section(p), h.Other:Section(p)
					local good: any = if type(case[2]) == "table" then { 7, 8 } else 7
					if before == "good" then
						shop.it = good
						expect(h.Shop:SaveNow(p)).toBe(true)
					end
					shop.it, shop.n, other.n = case[2], 5, 6
					expect(h.Shop:SaveNow(p)).toBe(true)
					local data = h.adapters.store.player_1.data
					expect({ data.Shop.n, data.Other.n }).toEqual({ 5, 6 })
					if before == "none" then
						expect(data.Shop.it).toEqual(case[4])
					elseif case[4] == nil or case[1] == "mixed keys" then
						expect(data.Shop.it).toEqual(good)
					end
					expect(Storable.refuses(data)).toBeNil()
					expect(shop.it == case[2] or case[2] ~= case[2]).toBe(true) -- the section itself is left alone

					-- Once, with section and path.
					expect(#t.warnings).toBe(1)
					expect(t.warnings[1]).toContain(case[3])
					h.Shop:SaveNow(p)
					expect(#t.warnings).toBe(1)
				end
			end)

			it(case[1] .. ": both mock stores refuse it, with the path, and write nothing", function()
				local adapters = MockAdapters.new()
				local path = string.gsub(case[3], "^Shop", "value")
				local ok, why = adapters.DataStore:Update("k", function()
					return { it = case[2] }
				end)
				expect(ok).toBe(false)
				expect(why).toContain(path)
				expect(adapters.store.k).toBeNil()
				local store = MemoryStores.new():GetDataStore("a")
				ok, why = pcall(store.UpdateAsync, store, "k", function()
					return { it = case[2] }
				end)
				expect(ok).toBe(false)
				expect(why).toContain(path)
				expect(pcall(store.SetAsync, store, "k", { it = case[2] })).toBe(false)
				expect(store:GetAsync("k")).toBeNil()
			end)
		end

		it("the last save at the door goes through as well", function()
			local h = boot()
			local p = h.join(1)
			h.Shop:Section(p).it, h.Other:Section(p).n = 0 / 0, 9
			h.adapters._onRemoving(p)
			local row = h.adapters.store.player_1
			expect({ row.data.Other.n, row.lock == nil }).toEqual({ 9, true })
		end)

		it("more than 4 MB is refused", function()
			local adapters = MockAdapters.new()
			local ok, why = adapters.DataStore:Update("k", function()
				return { text = string.rep("a", 4194304) }
			end)
			expect(ok).toBe(false)
			expect(why).toContain("4 MB")
		end)
	end)

	describe("A save that is in order", function()
		it("is written as it is, not copied", function()
			local data =
				{ A = { list = { 1, 2 }, none = {}, text = "grüße", deep = { a = { b = { false } } } } }
			local same = { "twice" }
			data.A.one, data.A.two = same, same -- in two places is not in itself
			expect(Storable.fit(data, nil, error) == data).toBe(true)
			expect(Storable.refuses(data)).toBeNil()
		end)
	end)
end
