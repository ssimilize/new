-- Four moods of Craft.Faces on the same body, from the recipes in core/tests/fixtures/fixture_kit.
--   python tools/shot.py world_faces --strip 4
return function(s)
	local Kit = s.Core.World.Kit
	local UP = CFrame.new(0, 400, 0)
	for _, world in { "clay", "plush", "fluff", "foil" } do
		s.Core.Stage.World(world, 0)
		local folder = Instance.new("Folder")
		folder.Parent = workspace
		local name = world .. "/fx_face"
		Kit:Put(name, UP, { parent = folder })
		Kit:Ready({ name }, 30)
		s:Camera(UP * CFrame.lookAt(Vector3.new(-1, 7, 19), Vector3.new(0, 6, 0)), 45)
		s:Step(0.1)
		s:Shot(world .. "_front")
		s:Camera(UP * CFrame.lookAt(Vector3.new(-14, 4, 13), Vector3.new(0, 6, 0)), 45)
		s:Step(0.1)
		s:Shot(world .. "_side")
		folder:Destroy()
	end
end
