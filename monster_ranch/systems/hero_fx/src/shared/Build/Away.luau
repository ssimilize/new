--!strict
--[[
	Away: an awakening that is told in a painted room (Build/Room) happens far above the world, where no tree and no fence can
	stand in the room. Her place, and with it the game, stays where it is; only the pictures are up there.

		Away.go(s)            from the row that closes the room
		Away.home(s)          back: from the row that opens it, and from stop
		Away.at(hero) -> CFrame         where her feet are now, wherever that is
		Away.title(s, seconds, up?)     the name, down there where she stands
		Away.camera(s, name, fn)           fn(t, hero, feet) -> from, at, lens in studs before her feet: x to her left as she looks at
		                                us (right in the picture), y up, z nearer to us. Then s:Camera(name)
]]

type Any = any
local Away = {}
local UP = CFrame.new(0, 1400, 0)

function Away.at(hero: Any): CFrame
	local shift = hero.Shift
	return if shift then hero:Feet() * shift else hero:Feet()
end

function Away.go(s: Any)
	if s._film then
		s.hero.Shift = UP
	end
end

function Away.home(s: Any)
	(s.hero or s.kit.hero).Shift = nil
end

function Away.camera(s: Any, name: string, fn: (number, Any) -> (Vector3, Vector3, number))
	if not s.CAMERAS[name] then
		s.CAMERAS[name] = function(t: number, hero: Any): (Vector3, Vector3, number)
			local from, at, lens = fn(t, hero)
			local feet = Away.at(hero)
			-- She looks along -Z.
			return feet * Vector3.new(-from.X, from.Y, -from.Z), feet * Vector3.new(-at.X, at.Y, -at.Z), lens
		end
	end
	s:Camera(name)
end

-- The name stands where the pictures are; up = studs over the floor.
function Away.title(s: Any, seconds: number, up: number?)
	s:Title(seconds)
	local title = s._title
	if title and typeof(title.gui) == "Instance" and title.gui:IsA("BasePart") then
		title.gui.CFrame = Away.at(s.hero) * CFrame.new(0, up or 0, 0)
	end
end

return Away
