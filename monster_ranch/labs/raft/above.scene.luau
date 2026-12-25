-- The lagoon from above, to see where a giant has room to swim.   python tools/shot.py labs/raft/above.scene.luau --size 900x900
return function(s)
	s:Play({
		systems = { "bag", "big", "land", "friends", "mount", "jelly" },
		clients = { "big", "land", "friends", "mount", "hud", "jelly" },
	}, function(c, h, player)
		c:Advance(0.5)
		h:System("Mount"):Put(player, -100, 5, 1500, "scene")
		c:Advance(1)
	end)
	s.Core.World.Kit:Ready(s.Core.World.Kit:Names("jelly"), 100)
	s:Step(2)
	s:Camera(CFrame.lookAt(Vector3.new(0, 700, 1330), Vector3.new(0, 0, 1329)), 55)
	s:Shot("above")
	s:Camera(CFrame.lookAt(Vector3.new(-330, 90, 1500), Vector3.new(-120, 5, 1330)), 60)
	s:Shot("west")
	s:Camera(CFrame.lookAt(Vector3.new(60, 60, 1010), Vector3.new(120, 10, 1200)), 70)
	s:Shot("north east")
end
