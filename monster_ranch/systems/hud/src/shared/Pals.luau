--!strict
--[[
	Pals: the numbers of friends on Roblox who are on one server (server/Pals, client/Pals).
]]

return {
	MOVED = 6, -- studs: so far she has gone before the others hear of it
	EVERY = 1, -- seconds between two looks
	BESIDE = 5, -- studs between the two bodies when one comes to the other
	FIGHT = 72, -- so far from somebody in a fight one is set down: outside of it, and one may walk in
	NIGHT = 96, -- so far from the middle of a ranch in a Suction Night (it takes whoever is within 84)
	DEEP = -60, -- below this one is under the ground
	FAR = 90, -- studs: nearer than this she sees the wave herself
	CALL = {
		again = 12, -- seconds between two calls to the same one
		lives = 90, -- so long a call can be answered
		unheard = 3, -- so many in a row without an answer ...
		quiet = 180, -- ... and she has so many seconds of rest
	},
	HERE = 20, -- seconds: "I am here!" to the same one not more often
	CAME = 300, -- and that she has come into the game
}
