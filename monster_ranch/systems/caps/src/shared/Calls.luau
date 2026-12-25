--!strict
--[[
	Calls: how each large thing of content/Opening calls her (design/wild/NUMBERS.md 22.25), as rows: no text, nothing to press. client/Invite plays them.

	  way     "letter"  something flies up to her from there, opens before her, and what is in it flies ahead to where it is
	          "light"   something rises over the horizon where it is, and waits until she has looked
	  wrap    what a letter comes in; nil = the thing comes as it is
	  shows   { { name of the Kit, wide = studs of its largest side, x, y, z = its middle, turn = degrees, colour?, move?, with? = { name | { name,
	          x, y, z, tilt x, y, z } } }, .. }    all of it about 4 wide, front +z. with: more pieces in the frame and size of this one
	  move    "sway" "swing" (hangs from above) "nod" "spin" "shiver" "bob" "looks" (to one side, then to her)
	  colour  of the glow and the trail      fx = what falls round it (Stage.Fx)      sound = when it comes, opens = when it is there

	Whoever builds one of these things may give it a better row here; a row that is missing calls with the letter alone (PLAIN).
]]

export type Show = {
	name: string,
	wide: number,
	x: number?,
	y: number?,
	z: number?,
	turn: number?,
	colour: number?,
	move: string?,
	with: { any }?,
}
export type Call = {
	way: string,
	wrap: string?,
	shows: { Show },
	colour: number,
	fx: string,
	sound: string,
	opens: string,
}

-- A new land: its lamp comes up behind the hem, in the light of that land.
local function land(id: string, colour: number, fx: string): Call
	return {
		way = "light",
		shows = { { name = "lamps/" .. id, wide = 3.6, move = "sway" } },
		colour = colour,
		fx = fx,
		sound = "rustle",
		opens = "unlock",
	}
end

local Calls: { [string]: Call } = {
	-- A giant dreams of his breakfast; the cloud with it stands over him.
	care = {
		way = "light",
		shows = {
			{ name = "care/bubble", wide = 4.6, move = "bob" },
			{ name = "care/pancake_smile", wide = 2.4, z = 0.7, move = "nod" },
		},
		colour = 0xF6C65B,
		fx = "sparkle",
		sound = "asks",
		opens = "pop",
	},
	-- One of them has turned her head, and looks at HER.
	dusk = {
		way = "light",
		shows = { { name = "dusk/kitten_head", wide = 4.6, move = "looks", with = { "dusk/kitten_big" } } },
		colour = 0xFFB454,
		fx = "fireflies",
		sound = "giant.look",
		opens = "light",
	},
	-- He has written it himself, on the water.
	raft = {
		way = "letter",
		wrap = "jelly/raft_letter",
		shows = { { name = "jelly/raft_hat", wide = 3.2, move = "sway" } },
		colour = 0x35CFC2,
		fx = "bubbles",
		sound = "whoosh",
		opens = "giggle",
	},
	-- The bell of a yard, and it trembles before anybody has touched it.
	night = {
		way = "letter",
		shows = { { name = "toon/home_bell_cup", wide = 3, move = "shiver" } },
		colour = 0x8E7BB8,
		fx = "stars",
		sound = "whoosh",
		opens = "bell",
	},
	train = {
		way = "letter",
		wrap = "kites/letter",
		shows = { { name = "train/engine", wide = 4.4, turn = 40, move = "bob" } },
		colour = 0x9C4F8B,
		fx = "dust",
		sound = "whoosh",
		opens = "launch",
	},
	-- A lantern, and three who want to play hang on it.
	small_cup = {
		way = "letter",
		shows = {
			{ name = "folk/lantern", wide = 3.4, y = 0.5, move = "swing" },
			{ name = "sketch/chick", wide = 1.2, x = -1.6, y = -1.4, z = 0.4, move = "nod" },
			{ name = "sketch/bunny", wide = 1.4, y = -1.7, z = 0.7, move = "nod" },
			{ name = "sketch/whale", wide = 1.2, x = 1.6, y = -1.4, z = 0.4, move = "nod" },
		},
		colour = 0xFFD54F,
		fx = "confetti",
		sound = "whoosh",
		opens = "fanfare",
	},
	painted = land("painted", 0xE8623F, "petals"),
	-- Somebody is cold over there.
	warm = {
		way = "light",
		shows = {
			{
				name = "warm/head",
				wide = 4,
				move = "shiver",
				with = {
					-- they hang: she is cold (systems/warm, Kitten and Form.EAR)
					{ "warm/ear", 16.5, 16.6, -3, 0.03, 0.45, -0.93 },
					{ "warm/ear_in", 16.5, 16.6, -3, 0.03, 0.45, -0.93 },
					{ "warm/ear", -16.5, 16.6, -3, 0.03, -0.45, 0.93 },
					{ "warm/ear_in", -16.5, 16.6, -3, 0.03, -0.45, 0.93 },
					"warm/face",
					"warm/eyes_sad",
				},
			},
		},
		colour = 0x9FD8FF,
		fx = "feathers",
		sound = "asks",
		opens = "asks",
	},
	-- The largest who sleeps dreams, and in the dream is a door.
	dreams = {
		way = "light",
		shows = {
			{ name = "care/bubble", wide = 4.6, colour = 0xD9C6FF, move = "bob" },
			{ name = "airs/door1", wide = 2.3, z = 0.7, move = "sway" },
		},
		colour = 0xB9A2FF,
		fx = "stars",
		sound = "yawn",
		opens = "light",
	},
	kites = {
		way = "light",
		shows = {
			{ name = "kites/far_star", wide = 2, x = -1.8, y = 0.7, move = "sway" },
			{ name = "kites/far_fish", wide = 2.2, y = -0.5, z = 0.5, move = "sway" },
			{ name = "kites/far_cloud", wide = 2, x = 1.9, y = 0.9, move = "sway" },
		},
		colour = 0xFF7FA6,
		fx = "sparkle",
		sound = "whoosh",
		opens = "giggle",
	},
	shops = {
		way = "letter",
		wrap = "kites/letter_pink",
		shows = { { name = "suds/basket", wide = 3.2, move = "swing" } },
		colour = 0x9CCC65,
		fx = "petals",
		sound = "whoosh",
		opens = "unwrap",
	},
	fluff = land("fluff", 0xFFD9EC, "feathers"),
	plans = {
		way = "letter",
		wrap = "kites/letter",
		shows = {
			{ name = "sketch/page", wide = 3.4, move = "sway" },
			{ name = "sketch/pencil", wide = 3, x = 1.1, y = -0.4, z = 0.6, turn = 20, move = "nod" },
		},
		colour = 0x4FC3F7,
		fx = "sparkle",
		sound = "whoosh",
		opens = "page",
	},
	clay = land("clay", 0xD9764A, "dust"),
	foil = land("foil", 0xE6F0FF, "confetti"),
	film = land("film", 0xFFE082, "stars"),
	-- The same lantern, and this time there is a crown on it.
	great_cup = {
		way = "letter",
		shows = {
			{ name = "folk/lantern", wide = 3.6, y = -0.4, move = "swing" },
			{ name = "dusk/king_crown", wide = 2, y = 1.9, move = "nod" },
		},
		colour = 0xFFD700,
		fx = "confetti",
		sound = "whoosh",
		opens = "fanfare",
	},
	moon = land("moon", 0xF3F0FF, "stars"),
}

local PLAIN: Call = {
	way = "letter",
	shows = { { name = "kites/letter", wide = 2.6, move = "sway" } },
	colour = 0xFFF3DC,
	fx = "sparkle",
	sound = "whoosh",
	opens = "unwrap",
}

return {
	Rows = Calls,
	Plain = PLAIN,
	of = function(id: string): Call
		return Calls[id] or PLAIN
	end,
	-- All it shows, for Kit:Expect.
	names = function(call: Call): { string }
		local names = { call.wrap }
		for _, show in call.shows do
			table.insert(names, show.name)
			for _, more in show.with or {} do
				table.insert(names, if type(more) == "table" then more[1] else more)
			end
		end
		return names :: { string }
	end,
}
