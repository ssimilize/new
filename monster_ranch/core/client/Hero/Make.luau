--!native
--[[
	Make: from a look to the parts of a hero. Every look is made once; heroes of the same look share its meshes and faces.

		Make.get(look, rest, options?) -> template    yields; rest() lets a frame pass. options: { far = true, side = 256 }
		    template = { groups, parts = { MeshPart }, chains, faces = { [name] = content }, triangles, pieces }
		Make.face(template, name, rest) -> content    a face is painted when it is asked for the first time
		Make.warm(look, far, side) .ready(look, far)  made ahead, in the background
		Make.hold(template) .leave(template)          a hero puts it on, takes it off. The last few that nobody wears are
		                                              kept (12 MB each, near), older ones are let go by themselves
		Make.forget(look)                             lets go of a look at once; who wears it keeps wearing it
		Make.kept() -> near, far                      so many are there now
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Packages = ReplicatedStorage.Packages

local Fill = require(Packages.Wear.Fill)
local Wear = require(Packages.Wear)

type Any = any

local Make = {}

-- A piece by its path, "hair/spark": a file of any system whose name begins with Hero.
local found: { [string]: Any } = {}
function Make.piece(path: string): Any
	if found[path] then
		return found[path]
	end
	local slot, id = string.match(path, "^(%w+)/(%w+)$")
	assert(slot, "no piece is called " .. path)
	for _, system in ReplicatedStorage.Systems:GetChildren() do
		local folder = string.sub(system.Name, 1, 4) == "Hero" and system:FindFirstChild("Wear")
		local place = folder and folder:FindFirstChild(slot)
		local file = place and place:FindFirstChild(id)
		if file then
			found[path] = (require :: any)(file)
			return found[path]
		end
	end
	error("there is no piece " .. path, 0)
end

local known: { [Any]: Any } = {}

-- What nobody wears, the oldest first.
local KEEP = { near = 3, far = 6 }
local idle: { near: { Any }, far: { Any } } = { near = {}, far = {} }

-- Only the thread to it is cut: its parts hang nowhere, so what nobody holds any more is gone, and who still holds the
-- template (a picture in the studio) can go on with it.
local function drop(template: Any)
	local own = known[template.look]
	if own and own[template.key] == template then
		own[template.key] = nil
		if next(own) == nil then
			known[template.look] = nil
		end
	end
end

local function rests(template: Any)
	local row = idle[template.key]
	table.insert(row, template)
	while #row > KEEP[template.key] do
		drop(table.remove(row, 1))
	end
end

function Make.hold(template: Any)
	template.users += 1
	local row = idle[template.key]
	local at = table.find(row, template)
	if at then
		table.remove(row, at)
	end
end

function Make.leave(template: Any)
	template.users -= 1
	if template.users == 0 then
		if template.gone then
			drop(template)
		else
			rests(template)
		end
	end
end

function Make.kept(): (number, number)
	local near, far = 0, 0
	for _, own in known do
		near += if own.near then 1 else 0
		far += if own.far then 1 else 0
	end
	return near, far
end

function Make.get(look: Any, rest: () -> (), options: Any?): Any
	local o: Any = options or {}
	local key = if o.far then "far" else "near"
	local own = known[look]
	if not own then
		own = {}
		known[look] = own
	end
	local template = own[key]
	if template then
		while not template.ready do
			if template.broken then
				error(template.broken, 0)
			end
			task.wait(0)
		end
		return template
	end
	template = { ready = false, look = look, key = key, users = 0 }
	own[key] = template
	local fine, problem = pcall(function()
		local side = o.side or 1024
		local hero = Wear.dress(look, Make.piece, o.far, side, rest)
		for _, why in hero.failed do
			warn("Hero: a piece is left out: " .. why)
		end
		rest()
		template.groups, template.parts = {}, {}
		template.chains, template.triangles, template.pieces = hero.chains, 0, hero.pieces
		template.face, template.faces, template.side = hero.face, {}, if o.far then 256 else 512
		for _, group in hero.groups do
			local part = Fill.part(group, rest)
			table.insert(template.groups, group)
			table.insert(template.parts, part)
			template.triangles += group.triangles
		end
		for name, sheet in hero.sheets do
			local picture = Fill.picture(sheet:Paint(Fill.tone, rest), side, rest)
			for i, group in template.groups do
				if group.sheet == name then
					template.parts[i].TextureContent = picture
				end
			end
		end
	end)
	if not fine then
		template.broken, own[key] = problem, nil
		error(problem, 0)
	end
	template.ready = true
	rests(template)
	return template
end

-- Makes it in the background, for a change of clothes that must not wait.
function Make.warm(look: Any, far: boolean?, side: number?)
	local began = os.clock()
	task.spawn(Make.get, look, function()
		if os.clock() - began > 0.003 then
			RunService.Heartbeat:Wait()
			began = os.clock()
		end
	end, { far = far, side = side or (if far then 256 else 1024) })
end

function Make.ready(look: Any, far: boolean?): boolean
	local own = known[look]
	local template = own and own[if far then "far" else "near"]
	return template ~= nil and template.ready
end

function Make.face(template: Any, name: string, rest: () -> ()): Any
	local faces = template.faces
	local face = faces[name]
	if face == nil then
		faces[name] = false -- being painted
		face = Fill.picture(Wear.Face.paint(template.face, name, template.side), template.side, rest)
		faces[name] = face
	end
	return face
end

function Make.forget(look: Any)
	for key, template in table.clone(known[look] or {}) do
		if not template.ready then
			continue
		end
		if template.users > 0 then
			template.gone = true
		else
			local at = table.find(idle[key], template)
			if at then
				table.remove(idle[key], at)
			end
			drop(template)
		end
	end
end

return Make
