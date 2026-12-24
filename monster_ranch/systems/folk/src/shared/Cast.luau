--[[
	Cast: who the folk are. A new one is a row here, a row in Looks and its recipes.

	Muchlings   carry off monsters for Baron Most and are far too ticklish for the job. One a land; today's sack is another one than yesterday's.
	  land, name    brains = how he chooses bodies in the ring (systems/ring Brains): the first until you have beaten him once, then the next:
	                what he has learned from you     say = his own words for hello, a lost ring, a won one
	  den           where he lives, with a washing line for the sacks I have opened
	Champions   three a land; they stand where the page of the land says (Land:Spots(land, "champion"), same id) and teach one habit each
	  n           1 to 3: which of the three (its piece in content/Hearts, its weeks in content/Calendar)
	  hearts      of the land, before they fight       team = families, first to last, in the stuff of the land; stuffs = in these
	  brain       Brains row (ring), or one of Habits  size = the largest body of the team
	  tell        what the body does before it changes, so that one can learn it: it goes by the beat ("duck", "whistle", "chairs", "pairs"),
	              by the stars he has got ("brave", "ring", "juggle") or by what has just happened ("arms", "wobble"): client Person
	  back        what he says when he sees her come again: she has beaten him, she has lost, rides a hill, or a monster of a family he has in his team
	  prize       recipe for the ranch                 title = what one may call oneself afterwards
	Barons      Baron Most beside what he has done to a land (client World/Baron), one a land. x, z, turn: where, and that he looks at it
	  part        what of him is `large` times too large until it is put right: "hat", "foot", "nose"        say = hello, after
]]
return {
	Barons = {
		toon = {
			x = -270,
			z = -300,
			turn = 90, -- at the biggest underpants of the world
			part = "hat",
			large = 3.1,
			say = { hello = "Big hat, big baron!", after = "My hat! It was so grand!" },
		},
		plush = {
			x = -150,
			z = 380,
			turn = 101, -- at the hole in the quilt
			part = "foot",
			large = 3.6,
			say = { hello = "Big slippers, big steps!", after = "Now my toes are cold!" },
		},
		jelly = {
			x = -80,
			z = 360,
			turn = -107, -- at the bath duck
			part = "nose",
			large = 3.3,
			say = { hello = "I can smell the whole sea!", after = "I smell nothing at all!" },
		},
	},
	Muchlings = {
		nib = {
			land = "toon",
			name = "Nib",
			den = { x = 430, z = -190, turn = -70 }, -- his home: from the middle of the land, and where its door looks
			brains = { "shy", "copycat", "stubborn", "even" },
			say = { hello = "Not my sack!", lost = "Hihihi! All yours!", won = "Hop, hop! Once more?" },
		},
		tuck = {
			land = "plush",
			name = "Tuck",
			den = { x = 320, z = -340, turn = -7 },
			brains = { "even", "shy", "stubborn", "copycat" },
			say = {
				hello = "Sack? What sack?",
				lost = "Haha, that tickles!",
				won = "Soft landing, wasn't it?",
			},
		},
		drip = {
			land = "jelly",
			name = "Drip",
			den = { x = -340, z = 320, turn = 80 },
			brains = { "copycat", "stubborn", "shy", "even" },
			say = { hello = "It is only laundry!", lost = "Splat! You win!", won = "So slippery!" },
		},
	},
	Champions = {
		honk = {
			land = "toon",
			n = 1,
			name = "Madame Honk",
			hearts = 2,
			team = { "budling", "staticat", "budling" },
			brain = "ducks",
			size = 2,
			tell = "duck",
			prize = "folk/prize_peg",
			title = "Goose tamer",
			back = {
				beaten = "You again! Clean paws?",
				lost = "Dry now? Then come!",
				hill = "That needs a big tub!",
				family = "Mine duck better, honk!",
			},
			say = { hello = "Wipe your paws!", lost = "Honk! Spotless!", won = "Rinse, and again!" },
		},
		baa = {
			land = "toon",
			n = 2,
			name = "Conductor Baa",
			hearts = 4,
			team = { "staticat", "inklet", "staticat" },
			brain = "timetable",
			size = 2,
			tell = "whistle",
			prize = "folk/prize_ticket",
			title = "Always on time",
			back = {
				beaten = "Our winner, first class!",
				lost = "The next train is here!",
				hill = "That one needs two seats!",
				family = "One of my passengers!",
			},
			say = { hello = "All aboard!", lost = "Right on time!", won = "Next train, please!" },
		},
		bean = {
			land = "toon",
			n = 3,
			name = "Grandpa Bean",
			hearts = 6,
			team = { "cometkit", "inklet", "budling" },
			brain = "chairs",
			size = 2,
			tell = "chairs",
			prize = "folk/prize_leaf",
			title = "Bean counter",
			back = {
				beaten = "My chair thief is back!",
				lost = "I kept your chair warm!",
				hill = "No chair fits that one!",
				family = "Ho! Like my own three!",
			},
			say = {
				hello = "Sit down, sit down!",
				lost = "Ho! My chair is gone!",
				won = "Round and round we go!",
			},
		},

		hold = {
			land = "plush",
			n = 1,
			name = "Mister Hold",
			hearts = 2,
			team = { "mochibun", "mossbun", "drizzlet" },
			stuffs = { "plush", "paint", "plush" },
			brain = "holds",
			size = 2,
			tell = "arms",
			prize = "plush/prize_hug",
			title = "Good to hold",
			back = {
				beaten = "One more hug for winners!",
				lost = "I still hold your place!",
				hill = "My arms are too short!",
				family = "Family! Come here!",
			},
			say = {
				hello = "Come here, you!",
				lost = "Oof! Now that was a hug!",
				won = "I hold on to this one!",
			},
		},
		darn = {
			land = "plush",
			n = 2,
			name = "Professor Darn",
			hearts = 4,
			team = { "aurowl", "tinselkit", "pengling" },
			stuffs = { "plush", "plush", "fluff" },
			brain = "socks",
			size = 2,
			tell = "pairs",
			prize = "plush/prize_socks",
			title = "Finder of socks",
			back = {
				beaten = "Did you take a sock?",
				lost = "I have sorted them again!",
				hill = "Hoo! What a big sock!",
				family = "Hoo! That makes a pair!",
			},
			say = {
				hello = "One is missing. Always!",
				lost = "Hoo! A perfect pair!",
				won = "Left, left, and... left?",
			},
		},
		thimble = {
			land = "plush",
			n = 3,
			name = "Sir Thimble",
			hearts = 6,
			team = { "mochibun", "scarabit", "yetikit" },
			stuffs = { "plush", "clay", "fluff" },
			brain = "courage",
			size = 3,
			tell = "brave",
			prize = "plush/prize_pin",
			title = "Knight of the pin",
			back = {
				beaten = "I was only resting!",
				lost = "Back? How brave of you!",
				hill = "I am not hiding. I sit.",
				family = "A fellow knight!",
			},
			say = {
				hello = "En garde! A little.",
				lost = "I was not afraid at all!",
				won = "Ha! Who squeaked there?",
			},
		},
		moo = {
			land = "jelly",
			n = 1,
			name = "Moo",
			hearts = 2,
			team = { "bubblin", "mochibun", "bubblin" },
			stuffs = { "jelly", "plush", "moon" },
			brain = "swims",
			size = 2,
			tell = "ring",
			prize = "jelly/prize_ring",
			title = "Good swimmer",
			back = {
				beaten = "I have practised diving!",
				lost = "The water is still warm!",
				hill = "Is that an island?",
				family = "Moo! It floats like mine!",
			},
			say = { hello = "Is it deep here?", lost = "Moo! I can swim!", won = "Splish and splash!" },
		},
		custard = {
			land = "jelly",
			n = 2,
			name = "Custard",
			hearts = 4,
			team = { "jellow", "castlet", "gulperling" },
			stuffs = { "jelly", "clay", "jelly" },
			brain = "nerves",
			size = 2,
			tell = "wobble",
			prize = "jelly/prize_pudding",
			title = "Nerves of pudding",
			back = {
				beaten = "Oh dear. You again. Hi.",
				lost = "I still feel sorry!",
				hill = "Please do not sit on me!",
				family = "It wobbles like mine!",
			},
			say = {
				hello = "Oh no. Oh dear. Hello.",
				lost = "It is over! How lovely!",
				won = "Did I do that?",
			},
		},
		octavio = {
			land = "jelly",
			n = 3,
			name = "Pulpino",
			hearts = 6,
			team = { "tempestray", "orbiton", "lodebug" },
			stuffs = { "jelly", "moon", "foil" },
			brain = "juggles",
			size = 2,
			tell = "juggle",
			prize = "jelly/prize_balls",
			title = "Catcher of balls",
			back = {
				beaten = "I dropped nothing today!",
				lost = "I kept a ball for you!",
				hill = "I cannot juggle that one!",
				family = "Can yours juggle, too?",
			},
			say = {
				hello = "Watch the ball!",
				lost = "Eight arms and none was free!",
				won = "And up it goes!",
			},
		},
	},
}
