-- The studio speaks Spanish and Portuguese: every page, the first visit, a parcel, what Gulp says and what the server refuses.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local start, FRAME = require("./lib/Client")(t)

	describe("HeroStudio client, words", function()
		for _, language in { "es-mx", "pt-br" } do
			it("has every word: " .. language, function()
				local w = start({ localeId = language, bag = { "wings/starfeather" } })
				w.own:Open("outfit")
				w.c:Advance(0.6, FRAME)
				for _, id in { "face", "hair", "back", "effects", "motion", "sets" } do
					w.own:Open(id)
					w.c:Advance(0.2, FRAME)
				end
				w.c.kernel.Router:Open("HeroStudio.Unpack")
				w.c:Advance(4.5, FRAME)
				local gaps
				w.c.world:Run(function()
					gaps = w.c.kernel.Core.UI.Gaps()
				end)
				expect(gaps).toEqual({})
			end)
		end

		it("no name, no word of Gulp and no answer of the server is missing in the lists", function()
			local Text = t.Shared("HeroStudio", "Text")
			local missing = {}
			local function has(text)
				if not (Text.es[text] and Text.pt[text]) then
					table.insert(missing, text)
				end
			end
			for _, set in t.Shared("HeroStudio", "Sets").List do
				has(set.name)
				has(set.idea)
			end
			local lists = 0
			local fs = require("@lune/fs")
			for _, file in { "client/Words.luau", "server/init.luau", "server/Show.luau" } do
				local source = fs.readFile("systems/hero_studio/src/" .. file)
				for text in
					string.gmatch(
						source,
						if file == "client/Words.luau" then '"([^"\n]+)"' else 'Fail%(%s*"([^"\n]+)"'
					)
				do
					lists += 1
					has(text)
				end
			end
			for file, pattern in
				{
					["server/Wild.luau"] = '"(%u[^"\n]+%.)"',
					["server/Parcels.luau"] = 'Fail%(%s*"([^"\n]+)"',
					["client/Ways.luau"] = '"(%u[^"\n]+)"',
				}
			do
				for text in string.gmatch(fs.readFile("systems/hero_studio/src/" .. file), pattern) do
					if
						not string.find(text, "Service", 1, true)
						and not string.find(text, "ReplicatedStorage", 1, true)
						and text ~= "Players" -- the engine's own name of a service, nobody reads it
					then
						has(text)
					end
				end
			end
			expect(lists > 25).toBe(true)
			expect(missing).toEqual({})
			for text, es in Text.es do
				local count = select(2, string.gsub(text, "%%s", ""))
				expect(select(2, string.gsub(es, "%%s", ""))).toBe(count)
				expect(select(2, string.gsub(Text.pt[text], "%%s", ""))).toBe(count)
			end
		end)
	end)
end
