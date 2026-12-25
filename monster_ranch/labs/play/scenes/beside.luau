-- The change of size with a friend beside her (lane body, wish of the lead for the first gate): in the grass before his horse, as large as
-- he is and off at a gallop side by side, a house that looks down on him, a hill with him between her feet, he comes after her, two hills
-- go home, and two kittens stand in the grass again. Two clients; film the first one from PlayStep 1 on.
-- Both go by the clock of the server, so nobody waits for the other. Headless: lune run labs/body/route beside
local thumb = require(script.Parent.thumb) :: any

local X, Z = -445, 330 -- the west road, it runs to the north (-z)

return {
	seconds = 60,
	server = function(stage)
		thumb.start(stage, X, Z, 0)
		thumb.start(stage, X + 9, Z - 9, 0.5, 2)
		task.wait(5)
		workspace:SetAttribute("PlayBeside", workspace:GetServerTimeNow())
	end,
	client = function(stage)
		if stage.index > 2 then
			return
		end
		local my = thumb.new(stage)
		local her = stage.index == 1
		my.size(if her then 0 else 1)
		while not workspace:GetAttribute("PlayBeside") do
			task.wait()
		end
		local began = workspace:GetAttribute("PlayBeside") :: number
		local function at(second: number)
			task.wait(math.max(0, began + second - workspace:GetServerTimeNow()))
		end
		at(3)
		my.step("she is a kitten before his horse")
		if her then
			my.to(X + 1, Z - 5, 2, 1.5)
			my.stop(0)
		end
		at(5.5)
		my.step("as large as he")
		if her then
			my.size(1)
		end
		at(7)
		my.step("side by side")
		my.to(if her then X - 2 else X + 11, 190, 8, 5)
		my.stop(0)
		at(12)
		my.step("she is a house")
		if her then
			my.size(2)
			at(13.4)
			my.to(X - 4, 140, 8, 3)
		else
			at(13)
			my.to(X + 16, 140, 6, 3)
		end
		my.stop(0)
		at(17)
		my.step("she is a hill")
		if her then
			my.size(3)
			at(19)
			my.to(X, 20, 16, 5)
		else
			at(18.4)
			my.to(X + 34, 60, 6, 4)
			my.to(X + 40, -20, 6, 4)
		end
		my.stop(0)
		at(25)
		my.step("he comes after her")
		if not her then
			my.size(2)
			at(26.2)
			my.size(3)
		end
		at(28.5)
		my.step("two hills")
		my.to(if her then X - 35 else X + 50, if her then 170 else 150, 16, 5) -- they turn round, and home they go
		my.stop(0)
		at(34)
		my.step("two kittens")
		my.size(0)
		at(36)
		if her then
			my.to(X - 7, 180, 5, 5)
		else
			my.to(X - 2, 184, 5, 5)
		end
		my.stop(0)
		at(42)
		my.done()
	end,
}
