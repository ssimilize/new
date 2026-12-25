-- The nine laws of the stuffs, each once, from the ink bath over the eastern meadow (lane body).
-- One client. Headless: lune run labs/body/route laws
local thumb = require(script.Parent.thumb) :: any

return {
	seconds = 64,
	server = function(stage)
		thumb.start(stage, -300, 341, -math.pi / 2)
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local my = thumb.new(stage)
		-- The button is held from one second of the way to another.
		local function held(from: number, long: number): (number) -> ()
			return function(t)
				if t >= from and t < from + long then
					my.hop(0.1)
				end
			end
		end
		my.step("ink") -- off the ramp and on over the air, to the table
		my.size(1)
		my.law("ink")
		my.to(-110, 330, 8, 7)
		my.stop(0.8)
		my.step("foil") -- a sail: down from the table over the brook
		my.law("foil")
		my.to(-96, 262, 8, 7, held(0.4, 9))
		my.stop(0.6)
		my.step("jelly")
		my.law("jelly")
		my.to(-14, 262, 8, 9, held(0.3, 9))
		my.stop(0.5)
		my.step("moon") -- one jump over the second brook
		my.law("moon")
		my.to(58, 262, 8, 7, held(0.2, 0.6))
		my.stop(0.5)
		my.step("paint") -- two rounds: in the second she slides on her own trail
		my.law("paint")
		for turn = 0, 17 do
			local a = turn * math.pi / 4
			my.to(90 + 26 * math.cos(a), 340 + 26 * math.sin(a), 8, 2)
		end
		my.step("clay") -- flat between two trees
		my.law("clay")
		my.to(150, 458, 8, 5)
		my.to(238, 458, 8, 5)
		my.stop(0.5)
		my.step("plush") -- up the trees
		my.law("plush")
		my.to(190, 474, 4, 8)
		my.stop(1)
		my.step("film") -- over the edge, and back in time before she is down
		my.law("film")
		my.to(190, 440, 8, 0.9)
		my.hop(0.2)
		my.stop(2)
		stage.note("film: back at", tostring(my.place()))
		my.step("fluff") -- as quiet as a flock of down, a kitten goes to the sheep
		my.law("fluff")
		my.size(0)
		my.to(284, 416, 5, 9)
		my.stop(1.5)
		my.done()
	end,
}
