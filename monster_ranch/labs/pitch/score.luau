--[[
	Score of the pitch video. The band plays what edit.py says (MUSIC), and every sound of the game that was filmed is played
	again at its second of the film, as far away as it was, in the key the band is in then. audio/studio/score.luau loads this
	file together with its own jobs.

		python labs/pitch/cut.py --sounds           edit.py and the takes -> build/pitch/sounds.json
		lune run audio/studio/score pitch           -> build/score/pitch_music.json and pitch_sounds.json
		python audio/studio/render.py pitch_music pitch_sounds        -> build/listen/*.wav
		python labs/pitch/mix.py                    -> build/pitch/mix.wav, which cut.py lays under the pictures
]]

local fs = require("@lune/fs")
local serde = require("@lune/serde")

return function(JOBS: any, studio: any, stage: (string) -> any, _: any, _band: any)
	function JOBS.pitch()
		local told: any = serde.decode("json", fs.readFile("build/pitch/sounds.json"))
		local room = studio()
		local music, sound = room.Band, room.Sound()
		stage("Where").distance = function(studs) -- the take has noted how far away it was
			return studs
		end

		local DO: { [string]: (any, any) -> () } = {
			world = function(id)
				music:World(id)
			end,
			energy = function(much)
				music:Energy(much)
			end,
			hush = function(how)
				music:Hush(how)
			end,
			hit = function(name, options)
				music:Hit(name, options)
			end,
			section = function(name)
				music:Section(name)
			end,
			resume = function()
				music:Resume()
			end,
			bang = function(name)
				music:Bang()
				room.Mark(name or "bang")
			end,
			mark = function(name)
				room.Mark(name)
			end,
			play = function(name, options)
				sound:Play(name, options)
			end,
			note = function(step, options)
				sound:Note(step, options)
			end,
			voice = function(line, options)
				sound:Voice(line, options.says, options)
			end,
			stop = function(name, seconds)
				sound:Stop(name, if type(seconds) == "number" then seconds else nil)
			end,
		}
		for _, row in told.rows do
			local at, what = row[1], row[2]
			if at > room.Clock() then
				room.Run(at - room.Clock())
			end
			if DO[what] then
				DO[what](row[3], row[4])
			end
		end
		room.Run(told.long - room.Clock())

		-- Two scores of one performance, so that the mix can say how loud each of them is.
		local whole = {}
		for _, voice in room.Voices do
			whole[voice] = voice.gone or false
		end
		for name, bus in { pitch_music = "music", pitch_sounds = "effects" } do
			for _, voice in room.Voices do
				voice.gone = whole[voice] or voice.bus ~= bus
			end
			room.Write(name)
		end
	end
end
