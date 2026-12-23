--!strict
--[[
	Ranch: where things stand on a ranch, in studs. Every spot is in the frame of the plot (content/Sky.plot):
	0 is the middle of the grass, -Z looks at the tower, +X is the side a flight leaves to.

	                    tower
	      ramp ~~~> [pets] ==== seesaw ==== [player] ~~~> flight
	   Big Mama's hill      small meadow        pad, cradle, jar
	                 giants' meadow, behind the fence
]]

local Ranch = {}

Ranch.SEESAW = Vector3.new(4, 0, -34) -- the block under the plank; the plank lies along X
Ranch.RUNUP = Vector3.new(-50, 0, -34) -- small pets start here; giants leap from where they stand
Ranch.PAD = Vector3.new(38, 0, 2) -- the flower that catches a flyer
Ranch.PAD_RADIUS = 7
Ranch.CRADLE = Vector3.new(26, 0, 10) -- where an egg is put down
Ranch.FORECAST = Vector3.new(33, 0, 19) -- the board of the storm over the eggs; it looks at the pad and the cradle
Ranch.JAR = Vector3.new(48, 0, -18) -- the jar of stars
Ranch.PILE = Vector3.new(14, 0, 44) -- what the pets grazed while the player was away
Ranch.RULER = Vector3.new(24, 0, -55) -- the pole with nine worlds painted on it
Ranch.HILL = Vector3.new(-36, 0, 36) -- Big Mama sleeps here
Ranch.HILL_RADIUS = 18
Ranch.GATE = Vector3.new(0, 0, -60) -- to the plaza
Ranch.MEADOW = Vector3.new(-2, 0, 14) -- small pets live around here
Ranch.MEADOW_RADIUS = 26
Ranch.BACK = Vector3.new(0, 0, 105) -- giants live here, behind the fence, and look over it
Ranch.BACK_RADIUS = 40
Ranch.GIANT = 16 -- a pet of this height moves to the back
Ranch.RULER_STUDS = 45 -- 5 studs of pole for each world

-- The seesaw grows with the biggest jumper: half the length of the plank and the height of its middle.
function Ranch.plank(studs: number): (number, number)
	return math.clamp(5 + 0.4 * studs, 6, 26), math.clamp(1 + 0.09 * studs, 1.2, 6)
end

-- Where the player stands before a jump (low end), and where jumpers land (high end).
function Ranch.ends(studs: number): (Vector3, Vector3)
	local half, middle = Ranch.plank(studs)
	return Ranch.SEESAW + Vector3.new(half, 0.6, 0), Ranch.SEESAW + Vector3.new(-half, 2 * middle, 0)
end

return Ranch
