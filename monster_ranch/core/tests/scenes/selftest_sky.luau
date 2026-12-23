-- Lighting, Atmosphere, fog and the post effects: one scene in nine lights.
return function(s)
	s:Bare()
	local Lighting = game:GetService("Lighting")
	local M = Enum.Material
	workspace.Ground.Color, workspace.Ground.Material = Color3.fromRGB(116, 200, 90), M.SmoothPlastic
	for index = 0, 17 do
		local far = index // 2 * 22
		local tower = Instance.new("Part")
		tower.Size = Vector3.new(4, 6 + index % 5 * 2, 4)
		tower.Color = Color3.fromHSV(index / 18, 0.6, 1)
		tower.Material = if index % 5 == 4 then M.Neon else M.SmoothPlastic
		tower.Anchored = true
		tower.CFrame =
			CFrame.new((if index % 2 == 0 then -1 else 1) * (6 + far * 0.18), tower.Size.Y / 2, -far)
		tower.Parent = workspace
	end
	s:Avatar(CFrame.new(0, 0, 4) * CFrame.Angles(0, math.pi, 0))
	local camera = CFrame.lookAt(Vector3.new(0, 6, 22), Vector3.new(0, 5, 0))
	s:Camera(camera, 60)
	local made = {}
	local function shot(label: string, props, effects)
		Lighting.ClockTime, Lighting.Brightness, Lighting.FogEnd, Lighting.FogStart = 14, 2, 100000, 0
		Lighting.GeographicLatitude = 41.7
		Lighting.OutdoorAmbient, Lighting.Ambient = Color3.fromRGB(110, 110, 125), Color3.fromRGB(70, 70, 80)
		for key, value in props do
			Lighting[key] = value
		end
		for class, values in effects or {} do
			local effect = Instance.new(class)
			for key, value in values do
				effect[key] = value
			end
			effect.Parent = Lighting
			table.insert(made, effect)
		end
		s:Step(0.02)
		s:Shot(label)
		for _, effect in made do
			effect:Destroy()
		end
		table.clear(made)
	end
	shot("plain", {})
	shot("Atmosphere 0.4, haze 2", {}, {
		Atmosphere = {
			Density = 0.4,
			Haze = 2,
			Color = Color3.fromRGB(200, 220, 255),
			Decay = Color3.fromRGB(110, 140, 200),
		},
	})
	shot(
		"old fog, pink, 20 to 160",
		{ FogColor = Color3.fromRGB(255, 170, 200), FogStart = 20, FogEnd = 160 }
	)
	shot("evening, 17.8", { ClockTime = 17.8, GeographicLatitude = 0 })
	shot("night", { ClockTime = 0, OutdoorAmbient = Color3.fromRGB(50, 55, 90) })
	shot("shadows off", { GlobalShadows = false })
	Lighting.GlobalShadows = true
	shot("depth of field at 18", {}, {
		DepthOfFieldEffect = {
			FocusDistance = 18,
			InFocusRadius = 6,
			FarIntensity = 1,
			NearIntensity = 1,
		},
	})
	shot("bloom, warm, contrast", {}, {
		BloomEffect = { Intensity = 1, Size = 40, Threshold = 0.9 },
		ColorCorrectionEffect = {
			Contrast = 0.2,
			Saturation = 0.3,
			TintColor = Color3.fromRGB(255, 235, 210),
		},
	})
	shot("BlurEffect 20", {}, { BlurEffect = { Size = 20 } })
end
