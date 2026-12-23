-- Settings, rules: the save and the Live values say the same.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Settings", "Rules")
	local Live = t.Package("Live")

	local function prefs(): any
		return {
			Motion = Live.Value(true),
			Quality = Live.Value(2),
			Auto = Live.Value(true),
			Effects = Live.Value(0.8),
			Music = Live.Value(0.6),
			Haptics = Live.Value(true),
			LeftHanded = Live.Value(false),
			Language = Live.Value("pt"),
		}
	end

	describe("Settings rules", function()
		it("an empty save leaves everything to the device", function()
			local p = prefs()
			Rules.apply(p, {})
			expect(Rules.read(p)).toEqual({
				music = 0.6,
				effects = 0.8,
				buzz = true,
				motion = true,
				left = false,
				language = "pt",
				quality = 0,
			})
		end)

		it("what is written comes back, a no as well as a yes", function()
			local p = prefs()
			local save =
				{ music = 0, buzz = false, motion = false, left = true, language = "es", quality = 3 }
			Rules.apply(p, save)
			local now = Rules.read(p)
			for key, value in save do
				expect(now[key]).toBe(value)
			end
			expect(now.effects).toBe(0.8)
			Rules.apply(p, { quality = 0 })
			expect(p.Auto()).toBe(true)
		end)

		it("a level the game chose by itself is nobody's change", function()
			local p = prefs()
			local before = Rules.read(p)
			p.Quality(1)
			expect(Rules.changes(before, Rules.read(p))).toBeNil()
			p.Auto(false)
			expect(Rules.changes(before, Rules.read(p))).toEqual({ quality = 1 })
		end)

		it("sends only what differs, in hundredths", function()
			local p = prefs()
			local before = Rules.read(p)
			p.Music(0.6000001)
			expect(Rules.changes(before, Rules.read(p))).toBeNil()
			p.Music(0.123456)
			p.Haptics(false)
			expect(Rules.changes(before, Rules.read(p))).toEqual({ music = 0.12, buzz = false })
		end)
	end)
end
