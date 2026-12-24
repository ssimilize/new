-- The 300 pieces of the measurement (labs/play/scenes/walk.luau) as they stand on his back. python tools/shot.py walk/deck --size 960x540
return function(s)
	local deck = require("../../../labs/play/scenes/walk").Build(s.Core.World.Kit, true)
	print(string.format("%d pieces, %d parts", deck.pieces, deck.parts))
	s:Camera(CFrame.lookAt(Vector3.new(95, 70, 130), Vector3.new(0, 0, 5)), 55)
	s:Step(1 / 60)
	s:Shot("300 pieces on his back")
end
