-- Writes down the light of the toon world by day, for the lab in Studio.
return function(s)
	s.Core.Stage.World("toon", 0)
	s:Step(3)
	local L = game:GetService("Lighting")
	local out = {}
	for _, k in
		{
			"Ambient",
			"OutdoorAmbient",
			"Brightness",
			"ClockTime",
			"GeographicLatitude",
			"ExposureCompensation",
			"ColorShift_Top",
			"ColorShift_Bottom",
			"EnvironmentDiffuseScale",
			"EnvironmentSpecularScale",
			"ShadowSoftness",
			"FogEnd",
		}
	do
		table.insert(out, k .. "=" .. tostring(L[k]))
	end
	print(table.concat(out, "; "))
	for _, c in L:GetChildren() do
		local t = { c.ClassName }
		for _, k in
			{
				"Density",
				"Offset",
				"Color",
				"Decay",
				"Glare",
				"Haze",
				"Intensity",
				"Size",
				"Threshold",
				"Brightness",
				"Contrast",
				"Saturation",
				"TintColor",
				"Spread",
				"FarIntensity",
				"Enabled",
			}
		do
			local ok, v = pcall(function()
				return c[k]
			end)
			if ok and v ~= nil then
				table.insert(t, k .. "=" .. tostring(v))
			end
		end
		print(table.concat(t, " "))
	end
	s:Shot("light")
end
