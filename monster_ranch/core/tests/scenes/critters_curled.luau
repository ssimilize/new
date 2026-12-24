-- What one sees while the bodies are still on their way: six families curled up asleep, at three sizes, then the same meadow with
-- the first of them awake.
return function(s)
	local C = s.Core.Critters
	local meshes = C.World.meshes
	local get = meshes.Get
	meshes.Get = function()
		return nil
	end
	s:Camera(CFrame.lookAt(Vector3.new(0, 7, 26), Vector3.new(0, 2.2, 0)), 36)
	local all = {}
	for i, line in { "staticat", "drizzlet", "mossbun", "inklet", "bubblin", "cindlet" } do
		local pet = C.New({
			line = line,
			form = (i - 1) % 3 + 1,
			size = ({ 2.4, 3.4, 5 })[(i - 1) % 3 + 1],
			still = true,
		})
		pet:Place(
			CFrame.new((i - 3.5) * 4.2, 0, (i % 2) * 3) * CFrame.Angles(0, math.pi + (i - 3.5) * 0.12, 0)
		)
		all[i] = pet
	end
	s:Step(1)
	s:Shot("curled up")
	meshes.Get = get
	all[1]:_fetch()
	all[4]:_fetch()
	s:Step(3)
	s:Shot("two awake")
end
