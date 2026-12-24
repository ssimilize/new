--!native
--[[
	Crowd: which of the others are drawn with painted clothes. Thirty heroes with pictures would be 22 MB; so the few that one
	sees large have them (0.75 MB each), all others are the crowd: the same meshes, their colours in the corners.

		Crowd.step(dt, walkers)      walkers = { [player] = walker }; looks twice a second
		Crowd.tall(walker) -> number       how many points of the screen a stud of hers is now (0 = not seen)
]]

local Workspace = game:GetService("Workspace")

local Crowd = {
	MOST = 5, -- so many have pictures at the same time
	COMES = 20, -- points a stud: from here on she gets them (a picture has about 25 texels a stud) ...
	GOES = 14, -- ... and below this she gives them back
}

local AGAIN = 0.5 -- seconds
local wait = 0

function Crowd.tall(walker: any): number
	local camera = Workspace.CurrentCamera
	local k, far = walker.Hero._k, walker:Away()
	if not camera or not far then
		return 0
	end
	return camera.ViewportSize.Y / (2 * math.tan(math.rad(camera.FieldOfView) / 2)) * k / math.max(far, 1)
end

function Crowd.step(dt: number, walkers: { [any]: any })
	wait -= dt
	if wait > 0 then
		return
	end
	wait = AGAIN
	local list = {}
	for _, walker in walkers do
		local hero = walker.Hero
		if hero.Own or not hero:Ready() then
			continue
		end
		local tall = Crowd.tall(walker)
		if tall >= (if hero.Detail == "far" then Crowd.GOES else Crowd.COMES) then
			-- Whoever has them keeps them against one who is only a little nearer.
			table.insert(list, { walker = walker, tall = tall * (if hero.Detail == "far" then 1.25 else 1) })
		elseif hero.Detail == "far" then
			hero:As("crowd")
		end
	end
	table.sort(list, function(a, b)
		return a.tall > b.tall
	end)
	-- First who gives them back, then who gets them.
	for i = #list, 1, -1 do
		list[i].walker.Hero:As(if i > Crowd.MOST then "crowd" else "far")
	end
end

return Crowd
