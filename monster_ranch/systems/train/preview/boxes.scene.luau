-- Nobody came: the folk live in matchboxes and hold up their houses. She gives one of them her light.
local Film = require("../tests/Film")

return function(s)
	local f = Film.new(s, { land = "toon", lights = 3 })
	local d = f.d
	d:Come("toon")
	f.h:Advance(d.Config.LONG + 160)
	s:Step(2)
	f:Baked("train/", "nib")
	local box = f.h.kernel.State:GlobalRoot("Train").box
	if not box then
		print("film: no boxes", d:See() and d:See().phase)
		return
	end
	local row = box.rows[1]
	local base = CFrame.new(row.x, d.Land:Height(row.x, row.z), row.z)
	d:Go(row.x + 14, row.z + 34)
	d:Size(1)
	s:Step(2)
	f:At(base, { 46, 26, 60 }, { 0, 3, 0 }, 55)
	s:Step(1)
	s:Shot("1 the village of matchboxes")
	local at = f.c.kernel:Get("Train"):Part("Left").rows[1].at
	f:At(CFrame.new(at.Position), { 11, 7, 15 }, { 0, 4.5, 0 }, 45)
	s:Step(0.6)
	s:Shot("2 he holds up his house")
	f:Eyes()
	s:Step(1)
	s:Shot("3 as she sees it")
	d:Size(0)
	s:Step(1)
	d.real:Slide("r_box_1", 1)
	f:At(base, { 36, 18, 50 }, { 0, 8, 0 }, 55)
	s:Step(1.2)
	s:Shot("4 a house again")
end
