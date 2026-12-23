-- The first picture: an eye, back and down, the button, and what a tap does.
return function(s)
	local c = s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "opening" },
		clients = { "pets", "eggs", "flight", "seesaw", "ranch", "opening" },
	})
	local opening = c.kernel:Get("Opening")
	local function to(name: string, most: number)
		local waited = 0
		while opening:_now() ~= name and waited < most do
			s:Step(0.1)
			waited += 0.1
		end
	end
	s:Step(0.1)
	s:Shot("0.1 the very first")
	s:Step(0.3)
	local avatar = s:Avatar(c.character:GetPivot() * CFrame.new(0, -3, 0))
	s:Shot("0.4 an eye")
	s:Step(0.6)
	s:Shot("1.0")
	s:Step(0.6)
	s:Shot("1.6 back and down")
	s:Step(1.6)
	s:Shot("3.2 the button")
	s:Step(1.2)
	s:Shot("4.4 the thumb")
	to("throw", 12)
	avatar:Destroy()
	s:Step(0.8)
	s:Shot("she wakes")
	s:Step(1.7)
	s:Shot("she leaps")
end
