-- HeroStudio: what one's hero looks like and which pieces one has. What each payload means: README.md beside this folder.
return function(T)
	local path = T.string(40, 3)
	return {
		Actions = {
			-- A look as its short code into one of the eight outfits, and it is put on -> { code, dropped = { path } }.
			-- What the player does not own is left out, never an error
			Save = { args = T.struct({ outfit = T.integer(1, 8), code = T.string(140, 10) }), rate = 3 },
			-- Puts on a kept outfit -> { on }
			Wear = { args = T.struct({ outfit = T.integer(1, 8) }), rate = 4 },
			-- A piece for hearts of the ranch -> { hearts }. Asked twice it costs once
			Buy = { args = T.struct({ path = path }), rate = 4 },
			-- The piece one hopes for, or "none" -> { wish }
			Wish = { args = T.struct({ path = path }), rate = 4 },
			-- Opens the oldest parcel of the bag -> { path }
			Unpack = { args = T.none, rate = 2 },
			-- Onto the stage of the plaza, or down again -> { place }: 1 = up there, 2 = next
			Show = { args = T.struct({ on = T.boolean }), rate = 2 },
			-- A heart for whoever stands there, one a day for each hero -> { hearts }
			Love = { args = T.struct({ user = T.integer() }), rate = 3 },
			-- She shows a pose or a dance of hers, uses what she holds ("hand/hammer"), plays with her companion or awakens, wherever she stands; "none"
			-- ends it -> { path }
			Move = { args = T.struct({ path = path }), rate = 2 },
			-- The awakening, for everybody around -> { awake }
			Shine = { args = T.none, rate = 1 },
		},
		Events = {
			"Got", -- { paths, why }: pieces that came by themselves
			"Moved", -- { user, path }: somebody shows something
		},
		Topics = {
			"Changed", -- { code }: somebody wears something else
			"Got", -- { path, why }
		},
		Cues = {
			"Changed", -- userId, look for Hero.New: somebody looks different now
			"Moved", -- userId, path: somebody shows a pose, a dance, an awakening, or "none"
			"Open", -- true while the studio is on the screen
		},
		State = { profile = true, global = true },
	}
end
