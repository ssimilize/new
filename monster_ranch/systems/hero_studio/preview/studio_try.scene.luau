-- A rare piece is tapped: it flies to her, the light goes, a beam falls on her, its name lands with its stars.
return function(s)
	local shared = game:GetService("ReplicatedStorage").Systems.HeroStudio
	local play = require(shared.Gallery)(s, { page = "outfit" })
	play.wait(1)
	local name
	for _, row in require(shared.Rows).Slot.top do
		name = if not name and row.tier >= 4 then "Piece_top_" .. row.id else name
	end
	play.click(name, 0.14)
	s:Shot("fly")
	s:Step(0.35)
	s:Shot("dark")
	s:Step(0.75)
	s:Shot("name")
	s:Step(1)
	s:Shot("proud")
end
