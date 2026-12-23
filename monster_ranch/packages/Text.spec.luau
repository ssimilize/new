return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Text = t.Package("Text")

	describe("Text.stars", function()
		it("writes small numbers in full and large ones short", function()
			for value, text in
				{
					[0] = "0",
					[950] = "950",
					[999.9] = "999",
					[1000] = "1,000",
					[1250] = "1,250",
					[9999] = "9,999",
					[12400] = "12.4K",
					[10000] = "10K",
					[999999] = "999K",
					[1e6] = "1M",
					[3.1e6] = "3.1M",
					[340e9] = "340B",
				}
			do
				expect(Text.stars(value)).toBe(text)
			end
			expect(Text.stars(-1250)).toBe("-1,250")
			expect(Text.stars(0 / 0)).toBe("0")
		end)

		it("has a short suffix for every thousandfold up to the largest number", function()
			expect(Text.stars(2e30)).toBe("2No")
			expect(Text.stars(2e33)).toBe("2aa")
			expect(Text.stars(2.5e36)).toBe("2.5ab")
			local seen = {}
			for power = 4, 308 do
				local text = Text.stars(10 ^ power)
				expect(#text).toBeAtMost(7)
				expect(string.match(text, "^10*%a+$") ~= nil).toBe(true)
				expect(seen[text]).toBeNil()
				seen[text] = true
			end
			expect(#Text.stars(math.huge)).toBeAtMost(7)
		end)

		it("never shows more than there is", function()
			expect(Text.stars(12499)).toBe("12.4K")
			expect(Text.stars(1999999)).toBe("1.9M")
		end)
	end)

	describe("Text.weight and height", function()
		it("climbs through the units", function()
			for kg, text in
				{ [20] = "20 kg", [850] = "850 kg", [1200] = "1.2 t", [340000] = "340 t", [4.1e6] = "4.1 kt" }
			do
				expect(Text.weight(kg)).toBe(text)
			end
			expect(Text.weight(7e9)).toBe("7 Mt")
			expect(Text.weight(5e12)).toBe("5 Gt")
			expect(Text.weight(2.5e19)).toBe("25M Gt")
			expect(Text.weight(1e6 - 1)).toBe("999 t")
			expect(Text.height(120)).toBe("120 m")
			expect(Text.height(2540)).toBe("2.5 km")
			expect(Text.height(400000)).toBe("400 km")
			expect(Text.height(3.2e8)).toBe("320K km")
		end)
	end)

	describe("Text.time", function()
		it("names the two largest units", function()
			for seconds, text in
				{
					[0] = "0s",
					[45] = "45s",
					[60] = "1m",
					[180] = "3m",
					[7800] = "2h 10m",
					[7200] = "2h",
					[187200] = "2d 4h",
				}
			do
				expect(Text.time(seconds)).toBe(text)
			end
			expect(Text.time(0.2)).toBe("1s")
			expect(Text.time(3599)).toBe("1h")
			expect(Text.clock(75)).toBe("1:15")
			expect(Text.clock(4000)).toBe("1:06:40")
		end)
	end)

	describe("Languages", function()
		it("writes Spanish and Portuguese numbers and units", function()
			expect(Text.stars(1250, "es")).toBe("1.250")
			expect(Text.stars(12400, "pt")).toBe("12,4K")
			expect(Text.weight(1200, "pt")).toBe("1,2 t")
			expect(Text.time(7800, "es")).toBe("2 h 10 min")
			expect(Text.percent(0.038, "es")).toBe("3,8%")
			expect(Text.times(1.15)).toBe("x1.15")
		end)

		it("remembers the language it was set to", function()
			Text.SetLanguage("pt-br")
			expect(Text.height(2540)).toBe("2,5 km")
			Text.SetLanguage("fr")
			expect(Text.height(2540)).toBe("2.5 km")
		end)
	end)
end
