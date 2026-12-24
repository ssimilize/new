--[[
	Heap: keeps the garbage collector in step.

	Luau collects a little with every new object, two kilobytes of work each, however large the object is. Whoever makes many
	small ones pays for them; a picture of four megabytes pays as much as an empty table. A client that builds bodies makes
	thousands of large buffers and strings, so garbage piled up to six times of what lived. Heap.Pace() catches up: one tiny
	object for every kilobyte that came since it was called last. It costs what the collector would have cost. It is called
	at every frame and where the stand-ins make something large: one frame may build a hundred megabytes of bodies.
]]

local Heap = {}

local last = gcinfo() -- KB

function Heap.Pace()
	for _ = 1, gcinfo() - last do
		local _garbage = {}
	end
	last = gcinfo()
end

return Heap
