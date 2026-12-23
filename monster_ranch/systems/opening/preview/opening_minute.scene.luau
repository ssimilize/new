-- The first minute in eight pictures, "Who are you?" in the middle of it.
--   python tools/shot.py opening/opening_minute --strip 4 --size 568x320
local MORE = false -- true: one more picture of the way home
return function(s)
	local c = s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "hero_studio", "opening" },
		clients = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "hero_studio", "opening" },
	})
	local opening, Flight = c.kernel:Get("Opening"), c.kernel:Get("Flight")
	local own = c.kernel:Get("HeroStudio")
	local Portrait = require(own.Portrait)
	Portrait.Budget = 0.5 -- a full PC draws a frame in seconds
	local function to(done: () -> boolean, most: number)
		local waited = 0
		while not done() and waited < most do
			s:Step(0.1)
			waited += 0.1
		end
	end
	local function step(name: string, most: number)
		to(function()
			return opening:_now() == name
		end, most)
	end
	local function phase(name: string): () -> boolean
		return function()
			local now = Flight:Now()
			return now ~= nil and now.phase == name
		end
	end
	local function photos()
		to(function()
			return Portrait.waiting() == 0
		end, 10)
		s:Step(0.4)
	end
	local function click(name: string)
		c:Click(c.playerGui:FindFirstChild(name, true))
		s:Step(1.5)
	end
	s:Step(3.2)
	s:Shot("she sleeps")
	step("throw", 14)
	to(phase("gift"), 60)
	s:Step(1.4)
	s:Shot("who flies there")
	step("egg", 40)
	s:Step(2)
	s:Shot("home with the egg")
	step("who", 40)
	s:Shot("the kitten has found the player")
	s:Step(1.8)
	photos()
	s:Shot("who are you?")
	click("Pick_2")
	click("Pick_1")
	click("Pick_3")
	s:Shot("that is me")
	click("Done")
	s:Shot("home again: her meal")
	if MORE then
		s:Step(2)
		s:Shot("two seconds later")
	end
	step("fly", 60)
	to(phase("climb"), 12)
	s:Step(2)
	s:Shot("the hero flies")
end
