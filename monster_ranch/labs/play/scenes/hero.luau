-- The player's character on her monster (lane hero): pulls the light out of a lolly, pours it into her kitten, is thrown up as it is a horse,
-- gallops, stands on the head of a house; the four calls, the twelve powers, how one sees that she won, and that she lost.
-- Nobody poses her here but the door (Hero:Do) and what really happens. One client; film from PlayStep 1 on, PlayPart says what is shown.
-- What one looks for: does she ever look glued on, are her hands where the light is, is her face the right one, does the monster hide her?
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local thumb = require(script.Parent.thumb) :: any

local LOLLY = "t_toon_310" -- a horse by nature, 22 studs from where she stands

return {
	seconds = 95,
	server = function(stage)
		thumb.start(stage, 0, -435, 0.75)
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local Powers = require(ReplicatedStorage.Content.Powers) :: any
		local my = thumb.new(stage)
		local function does(name: string, how: any?, seconds: number)
			local took = my.system("Hero", "Do", name, how)
			if not took then
				stage.note("refused " .. name, "Hero:Do said no")
			end
			my.stop(seconds)
		end
		my.size(0)
		my.stop(1.5)
		my.step("pull")
		stage.note("the lolly shrinks", tostring(my.system("Big", "Wish", LOLLY, 0)))
		my.stop(2.6)
		my.step("pour and pop")
		my.size(1)
		my.stop(2.6)
		my.step("gallop")
		my.to(15, -400, 9, 5)
		my.to(-120, -375, 12, 6)
		my.to(-250, -350, 12, 6, my.hops({ 0.8 }, 0.35))
		my.step("brake")
		my.stop(1.8)
		my.step("house")
		my.size(2)
		my.stop(3)
		for size = 0, 3 do
			my.step("call " .. size)
			does("call", { size = size }, 1.9)
		end
		my.size(1)
		my.stop(2)
		for _, power in Powers.List do
			my.step("power " .. power.id)
			does("power", { id = power.id }, 1.7)
		end
		my.step("won")
		does("won", nil, 5)
		my.to(-330, -330, 12, 4)
		my.step("lost")
		does("lost", nil, 5)
		my.to(-250, -350, 12, 4)
		my.done()
	end,
}
