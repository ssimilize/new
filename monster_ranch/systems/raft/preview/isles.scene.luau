-- Today's five islets. python tools/shot.py raft/isles --size 568x320 --scale 1 --strip 3
return function(s)
	local w = require("./Set")(s, { hour = 11 })
	local Isles = require(game:GetService("ReplicatedStorage").Systems.Raft.Isles)
	local day = w.h.kernel.State:GlobalRoot("Raft").isles.day
	for n, row in Isles.today(day) do
		local at = Isles.place(n)
		local stand = at * CFrame.new(5, 0.5, 6)
		w.Mount:Put(w.p, stand.X, stand.Y, stand.Z, "scene", 0)
		if n == 1 then
			w.Ready()
		end
		s:Step(1.5)
		for k = 1, row.need do
			w.h:Call(w.p, "Raft.Isle", { n = n, key = if row.does == "step" then k else 0 })
			s:Step(1)
		end
		s:Camera(
			CFrame.lookAt((at * CFrame.new(15, 13, 24)).Position, (at * CFrame.new(0, 3.5, -1)).Position),
			50
		)
		s:Shot(row.id)
	end
end
