-- The same number is the same night for everybody, and no night asks for what nobody can have.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Waves, Rules, Acts =
		t.Shared("Night", "Waves"), t.Shared("Night", "Rules"), t.Shared("Night", "Acts")
	local Big = t.Content("Big")

	local function text(value: any): string
		if type(value) ~= "table" then
			return tostring(value)
		end
		local keys = {}
		for key in value do
			table.insert(keys, tostring(key))
		end
		table.sort(keys)
		local out = {}
		for _, key in keys do
			local inner = value[key]
			table.insert(out, key .. "=" .. text(if inner == nil then value[tonumber(key)] else inner))
		end
		return "{" .. table.concat(out, ",") .. "}"
	end

	describe("Waves", function()
		it(
			"makes 200 nights: five waves, ways that exist, 40 heads at most, in the order they come",
			function()
				for guests = 0, 5, 5 do
					for night = 2, 200 do
						local one = Waves.of(night, guests)
						expect(#one.waves).toBe(5)
						expect(one.ways >= 2 and one.ways <= 6).toBe(true)
						for step, wave in one.waves do
							expect(wave.w).toBe(5 * (night - 1) + step)
							expect(#wave.list >= 1 and #wave.list <= Rules.MOST_AT_ONCE).toBe(true)
							local before = 0
							for _, head in wave.list do
								local kind = Rules.KindById[head.kind]
								expect(kind.from <= night and head.at >= before).toBe(true)
								expect(
									head.way >= 1
										and head.way <= one.ways
										and head.size >= 0
										and (head.size <= 2 or head.trick == "cousin")
								).toBe(true)
								expect(one.rule.size == nil or head.size == one.rule.size).toBe(true)
								expect(head.trick == nil or Rules.TrickById[head.trick].from <= night).toBe(
									true
								)
								before = head.at
							end
						end
					end
				end
			end
		)

		it("is the same night again, whoever asks and in whatever order", function()
			local first = text(Waves.of(37))
			Waves.of(38)
			expect(text(Waves.of(37))).toBe(first)
			expect(text(Waves.of(38)) == first).toBe(false)
			local alone, six = Waves.of(37), Waves.of(37, 5)
			expect(text(alone.traits)).toBe(text(six.traits))
			expect(text(alone.machine)).toBe(text(six.machine))
			expect(#six.waves[1].list > #alone.waves[1].list).toBe(true)
		end)

		it("shows whoever is new, and the new machine, in their first night", function()
			for _, kind in Rules.KINDS do
				if kind.from > 1 then
					for _, wave in Waves.of(kind.from).waves do
						expect(wave.list[1].kind).toBe(kind.id)
					end
				end
			end
			for _, machine in Rules.MACHINES do
				expect(Waves.of(machine.from).machine.id).toBe(machine.id)
			end
			expect(Waves.of(37).machine.id).toBe("bath")
		end)

		it("tells the first night by hand: four Nibs on two ways, no trait", function()
			local one = Waves.of(1)
			expect(#one.waves).toBe(3)
			expect(#one.traits).toBe(0)
			expect(one.ways).toBe(2)
			expect(one.waves[3].list[1].size).toBe(1)
			one.waves[1].list[1] = nil
			expect(#Waves.of(1).waves[1].list).toBe(1)
		end)

		it(
			"never asks for more light than one alone has, nor for two traits that exclude each other",
			function()
				for night = 1, 200 do
					local one = Waves.of(night)
					for _, ask in one.machine.asks do
						local cost = 0
						for _, size in ask do
							cost += Big.cost(size)
						end
						expect(cost <= Rules.AWAKE).toBe(true)
					end
					expect(#one.traits).toBe(if night < 5 then 0 elseif night < 15 then 1 else 2)
					for index, id in one.traits do
						expect(table.find(one.traits, id)).toBe(index)
						local other = Rules.TraitById[id].not_with
						expect(other == nil or table.find(one.traits, other) == nil).toBe(true)
					end
				end
			end
		)

		it("has an answer for every kind: what it loves and what does nothing to it are acts", function()
			for _, kind in Rules.KINDS do
				expect(kind.loves == nil or Acts.ById[kind.loves] ~= nil).toBe(true)
				expect(kind.never == nil or Acts.ById[kind.never] ~= nil).toBe(true)
			end
			expect(Rules.beats(1, 0) and Rules.beats(2, 1) and Rules.beats(0, 2) and Rules.beats(0, 3)).toBe(
				true
			)
			expect(Rules.beats(2, 0) or Rules.beats(1, 1) or Rules.beats(0, 1)).toBe(false)
		end)
	end)
end
