--!strict
--[[
	Cards: what the title cards beside the monsters of Film City say to somebody who does not read English. The workshop writes
	English cards (Kit/looks/film_fx: F.word, F.card); tools/pets.py puts these two calls into its copy for the game.

		Cards.all(english) -> { text }       every wording of a card: each is a drawing, made with the others
		Cards.now(english) -> text           the one for the language of now

	Only letters and signs of film_fx's own alphabet (no accents, no F, J, K, Q, X): a noise that everybody reads stays as it is.
]]

local Text = require(game:GetService("ReplicatedStorage").Packages.Text)

local WORDS: { [string]: { [string]: string } } = {
	es = {
		["ALL ABOARD!"] = "TODOS A BORDO!",
		["SORRY."] = "LO SIENTO.",
		["HELLO?"] = "HOLA?",
		["BOO!"] = "BU!",
		["HEE HEE"] = "HA HA",
		["MEOW"] = "MIAU",
	},
	pt = {
		["ALL ABOARD!"] = "TODOS A BORDO!",
		["SORRY."] = "DESCULPA.",
		["HELLO?"] = "ALO?",
		["BOO!"] = "BU!",
		["HEE HEE"] = "HI HI",
		["MEOW"] = "MIAU",
	},
}

local Cards = { WORDS = WORDS }

function Cards.all(english: string): { string }
	local out = { english }
	for _, language in { "es", "pt" } do
		local word = WORDS[language][english]
		if word and not table.find(out, word) then
			table.insert(out, word)
		end
	end
	return out
end

function Cards.now(english: string): string
	local words = WORDS[Text.Language()]
	return words and words[english] or english
end

return Cards
