-- Client, in a running play: gives the drawn ground another material, to see which one does not shine in a low sun.
-- Set WHICH, run, wait a second, take the picture. Nothing is saved; "SmoothPlastic" puts it back.
local WHICH = "Plaster" -- SmoothPlastic, Plaster, Snow, Rubber, Cardboard
local count = 0
for _, folder in workspace:GetChildren() do
	if folder.Name == "DrawnLand" then
		for _, part in folder:GetDescendants() do
			if part:IsA("MeshPart") and part.Name == "Drawn" then
				part.Material = (Enum.Material :: any)[WHICH]
				count += 1
			end
		end
	end
end
return WHICH .. " on " .. count .. " tiles"
