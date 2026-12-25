-- What is said where the interface does not reach: the cards beside the monsters of Film City, and the sentence with which the server
-- sends somebody back whose ranch could not be opened.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Help = require("./CrittersHelp")(t)

	describe("Cards", function()
		it("speak the language of now, and every wording has a drawing", function()
			local c, Critters = Help.client()
			local Cards = c:require(c.core.Critters.Cards)
			local Text = c:require(c.world.game.ReplicatedStorage.Packages.Text)
			local one = Critters.New({ line = "wyrmlet", form = 3, own = true, still = true })
			Help.steps(c, 0.5)
			local shown = {}
			for _, language in { "en", "es", "pt" } do
				Text.SetLanguage(language)
				table.insert(
					shown,
					Cards.now("ALL ABOARD!") .. " " .. Cards.now("SORRY.") .. " " .. Cards.now("TOOT!")
				)
			end
			Text.SetLanguage("en")
			expect(shown).toEqual({
				"ALL ABOARD! SORRY. TOOT!",
				"TODOS A BORDO! LO SIENTO. TOOT!",
				"TODOS A BORDO! DESCULPA. TOOT!",
			})
			expect(Cards.all("SORRY.")).toEqual({ "SORRY.", "LO SIENTO.", "DESCULPA." })
			one:Destroy()
			expect(Help.problems(c)).toBe("")
		end)
	end)

	describe("Fields", function()
		it("go to Roblox under the three names it knows", function()
			local Fields = t.Core("server", "Fields")
			expect(Fields.of({ line = "onceling", first = true })).toEqual({
				CustomField01 = "first true",
				CustomField02 = "line onceling",
			})
			expect(Fields.of(nil)).toBe(nil)
		end)
	end)

	describe("Editable", function()
		it("says in the console what this game may not draw", function()
			local Editable = t.Core("client", "Editable")
			local gone = 0
			local thing = {
				Destroy = function()
					gone += 1
				end,
			}
			local service = {
				CreateEditableMesh = function()
					return thing
				end,
				CreateEditableImage = function()
					return thing
				end,
			}
			expect(Editable.check(service)).toEqual({})
			expect(gone).toBe(2)
			service.CreateEditableImage = function(): any
				return nil
			end
			expect(Editable.check(service)).toEqual({ "pictures" })
		end)
	end)

	describe("Farewell", function()
		it("says it in the language of the account, and in English to everybody else", function()
			local Farewell = t.Core("server", "Farewell")
			local line = "We could not find your ranch just now. Please come in again."
			expect(Farewell.say("en-us", line)).toBe(line)
			expect(Farewell.say(nil, line)).toBe(line)
			expect(Farewell.say("de-de", line)).toBe(line)
			expect(Farewell.say("es-mx", line)).toBe(
				"No encontramos tu rancho en este momento. Vuelve a entrar, por favor."
			)
			expect(Farewell.say("pt-br", line)).toBe(
				"Não achamos seu rancho agora. Entre de novo, por favor."
			)
		end)
	end)
end
