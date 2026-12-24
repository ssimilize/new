--[[
	Notes: they hop out of whoever plays, sway upwards and are gone. Fifteen at most.

		local notes = Notes.new(ctx, folder)
		notes:Soon()                    somebody plays: they will be needed
		notes:Pop(position, size)       notes:Step(dt)       notes:Destroy()
]]

local COUNT = 15
local LIFE = 1.5
local THINGS = { "toon/band_note_1", "toon/band_note_2", "toon/band_note_3" }

local Notes = {}
Notes.__index = Notes

function Notes.new(ctx: any, folder: any)
	return setmetatable({ ctx = ctx, folder = folder, up = {}, turn = 0 }, Notes)
end

function Notes:Soon()
	self.ctx.World.Kit:Expect(THINGS)
end

function Notes:Pop(at: Vector3)
	if #self.up >= COUNT then
		return
	end
	self.turn += 1
	local thing = self.ctx.World.Kit:Put(
		THINGS[self.turn % #THINGS + 1],
		CFrame.new(at),
		{ parent = self.folder, shadow = false }
	)
	table.insert(
		self.up,
		{ thing = thing, at = at, age = 0, side = if self.turn % 2 == 0 then 1 else -1, phase = self.turn }
	)
end

function Notes:Step(dt: number)
	local eye = self.ctx.Stage.Camera and workspace.CurrentCamera.CFrame
	for index = #self.up, 1, -1 do
		local note = self.up[index]
		note.age += dt
		local share = note.age / LIFE
		if share >= 1 then
			self.ctx.World.Kit:Drop(note.thing)
			table.remove(self.up, index)
		else
			local rise = 1 - (1 - share) ^ 2
			local sway = math.sin(note.age * 5 + note.phase) * 0.7 + note.side * 1.6 * rise
			local at = note.at
				+ Vector3.new(0, 5.5 * rise - 2 * math.max(0, share - 0.7), 0)
				+ eye.RightVector * sway
			local flat = Vector3.new(eye.Position.X, at.Y, eye.Position.Z)
			-- The front of a thing is +z: it looks away from where lookAt points.
			note.thing:PivotTo(
				CFrame.lookAt(at, at * 2 - flat)
					* CFrame.Angles(0, 0, 0.35 * math.sin(note.age * 7 + note.phase))
			)
		end
	end
end

function Notes:Destroy()
	for _, note in self.up do
		self.ctx.World.Kit:Drop(note.thing)
	end
	table.clear(self.up)
end

return Notes
