--[[
	Portrait: a small picture of a piece on the player's own hero. A quiet far body in the colours of the look, with this piece
	and the few that belong beside it; she always wears a top and trousers. Made when it is asked for, one after the other, a few
	milliseconds a frame. The last forty are kept, older ones are made again when somebody comes back to them.

		Portrait.into(frame, look, path, done?)        frame = ViewportFrame; it is filled when the picture is ready, then done(true), or
		                                      done(false) when there is none. path: a piece, "set/<id>" for a whole set,
		                                      "look/now" for all she wears
		Portrait.ahead({ { look, path } })    these are asked for next: made while nothing else waits. A new list ends the old one
		Portrait.kept() -> number
		Portrait.Step(dt, clock)              every frame: pictures of the page "motion" move, dance, walk and fly by themselves.
		                                      clock = seconds of the music. A few pictures a frame, never more than Portrait.Move
		Portrait.key(look, path) -> string    the same key, the same picture
		Portrait.clear()                      when the studio closes: nothing stays
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Wear = require(ReplicatedStorage.Packages.Wear)
local shared = ReplicatedStorage.Systems.HeroStudio
local Look = require(shared.Look)
local Rows = require(shared.Rows)
local Slots = require(shared.Slots)

local Figure = Wear.Figure

local Portrait = { Budget = 0.003, KEEP = 40, Move = 0.0016 } -- seconds a frame; pictures; seconds a frame for what moves

-- What stands beside a piece in its picture; the rest of the outfit is left out, it only costs.
local BESIDE = {
	hair = { "hair", "top", "bottom" }, -- under a hat or beside horns there is hair
	outfit = { "hair", "top", "bottom", "shoes", "fabric" },
	back = { "hair", "top", "bottom", "shoes" },
	face = { "hair", "top", "bottom" },
}

-- { height, studs away, degrees around her, degrees from above, studs to the right }; lens 20
local VIEWS = {
	head = { 4.15, 11.5, 24, 4 },
	face = { 3.85, 9, 10, 2 },
	eyes = { 3.75, 7, 0, 0 },
	chest = { 2.7, 12, 22, 4 },
	legs = { 1.35, 9.5, 28, 5 },
	feet = { 0.55, 7.2, 38, 14 },
	back = { 3.2, 19, 155, 6 },
	whole = { 2.8, 18, 20, 4 },
	air = { 2.6, 21, 62, 6 },
	hand = { 3.75, 14.6, 8, 3, -0.8 }, -- what she holds is higher than she is, and beside her
	friend = { 4.2, 14.8, 0, 2, 0.85 },
	moving = { 3.1, 22.5, 14, 3 }, -- with room for a jump and for arms in the air
}

local kept: { [string]: any } = {} -- key = template
local order: { string } = {} -- the one looked at last at the end
local later: { any } = {}
local waiting: { any } = {}
local working = false

local GO: { [string]: any } = {}
for _, way in Wear.Poses.Styles.OF.go do
	GO[way.id] = way
end

-- path: a piece, or "set/<id>" for a whole one, or "look/now" for all she wears.
local function trimmed(look: any, path: string): (any, string, string)
	local out = Look.copy(look)
	if path == "look/now" then
		return out, "whole", "stand"
	end
	local set = string.match(path, "^set/(%w+)$")
	if set then
		for id in table.clone(out.wear) do
			if Slots.ById[id].kind ~= "face" and not Slots.ById[id].must then
				out.wear[id] = nil
			end
		end
		for _, row in Rows.Set[set] or {} do
			out.wear[row.slot] = row.id
		end
		return out, "whole", "star"
	end
	local row = Rows.ById[path]
	local slot = Slots.ById[row.slot]
	if slot.page == "motion" then
		local way = slot.id == "go" and GO[row.id]
		return out,
			if slot.id == "fly" then "air" elseif slot.id == "pose" then "whole" else "moving",
			way and way.run or row.id
	end
	local keep = {}
	for _, id in BESIDE[slot.page] or {} do
		keep[id] = true
	end
	for id in table.clone(out.wear) do
		if not keep[id] and Slots.ById[id].kind ~= "face" then
			out.wear[id] = nil
		end
	end
	out.wear[row.slot] = row.id
	return out, slot.view, "stand"
end

function Portrait.key(look: any, path: string): string
	return Look.shape((trimmed(look, path)))
end

local function rest(): () -> ()
	local began = os.clock()
	return function()
		if os.clock() - began > Portrait.Budget then
			RunService.Heartbeat:Wait()
			began = os.clock()
		end
	end
end

local function bend(template: any, parts: { any }, out: any, sway: any)
	local now = {}
	for i = 1, #Figure.JOINTS do
		now[i] = Figure.warp(out, CFrame.identity, i)
	end
	for i, group in template.groups do
		local home = now[Figure.INDEX[group.home]]
		parts[i].CFrame = home * CFrame.new(group.centre)
		local back = home:Inverse()
		for n, id in group.bones do
			local bone = parts[i]:FindFirstChild("b" .. id)
			if bone then
				bone.Transform = CFrame.new(-group.at[n])
					* back
					* (now[id] or sway.warps[id])
					* CFrame.new(group.at[n])
			end
		end
	end
end

-- Her bones as in a pose: the same sums as Core/Hero, without anything that moves by itself. What comes back goes on with it.
local function stand(template: any, parts: { any }, pose: string): any
	local mover = Wear.Poses.new("stand")
	mover.Hold = template.holds
	local act = Wear.Poses.ACTS[pose]
	mover:Set(pose)
	for _ = 1, 20 do
		mover:Step(1 / 20)
	end
	local out = Figure.rest()
	Figure.solve(mover:Root(CFrame.new()), mover.angles, out)
	local sway = Wear.Sway.new(template.chains)
	for _ = 1, if template.holds then 16 else 4 do -- a thing in her hand swings a while
		sway:Step(1 / 20, out, { wings = mover.wings, hands = mover.hands, wind = Vector3.zero, lift = 0 })
	end
	bend(template, parts, out, sway)
	mover.plain = true
	return {
		template = template,
		parts = parts,
		mover = mover,
		out = out,
		sway = sway,
		act = act,
		pose = pose,
		late = 0,
	}
end

local alive: { any } = {} -- pictures that move, the one that waited longest first
function Portrait.Step(dt: number, clock: number)
	for _, one in alive do
		one.late += dt
	end
	local began = os.clock()
	for _ = 1, #alive do
		local one = table.remove(alive, 1) :: any
		if not one.frame.Parent then
			continue -- it hangs no longer
		end
		table.insert(alive, one)
		if one.late > 1 / 24 then
			local mover, step = one.mover, math.min(one.late, 0.1)
			one.late = 0
			mover.Clock = if one.act and one.act.beat then clock else nil
			mover:Step(step)
			if one.act and mover.name ~= one.pose then
				mover:Set(one.pose) -- a scene that has ended begins again
			end
			Figure.solve(mover:Root(CFrame.new()), mover.angles, one.out)
			one.sway:Step(
				step,
				one.out,
				{ wings = mover.wings, hands = mover.hands, wind = Vector3.zero, lift = 0 }
			)
			bend(one.template, one.parts, one.out, one.sway)
		end
		if os.clock() - began > Portrait.Move then
			break
		end
	end
end

function Portrait.moving(): number
	return #alive
end

local function show(frame: ViewportFrame, template: any, view: string, pose: string, moves: boolean?)
	if not frame.Parent then
		return
	end
	frame:ClearAllChildren()
	local model, parts = Instance.new("Model"), {}
	for i, group in template.groups do
		local part = template.parts[i]:Clone()
		if group.name == "face" and template.faces.happy then
			part.TextureContent = template.faces.happy
		end
		part.Anchored = true
		part.Parent = model
		parts[i] = part
	end
	local one = stand(template, parts, pose)
	if moves then
		for i = #alive, 1, -1 do
			if alive[i].frame == frame then
				table.remove(alive, i)
			end
		end
		one.frame = frame
		table.insert(alive, one)
	end
	model.Parent = frame
	local v = VIEWS[view] or VIEWS.whole
	local camera = Instance.new("Camera")
	camera.FieldOfView = 20
	camera.CFrame = CFrame.new(0, v[1], 0)
		* CFrame.Angles(0, math.pi + math.rad(v[3]), 0)
		* CFrame.Angles(math.rad(-v[4]), 0, 0)
		* CFrame.new(v[5] or 0, 0, v[2])
	camera.Parent = frame
	frame.CurrentCamera = camera
end

-- Looked at just now. A frame that shows a picture holds it by itself, so letting go of it here takes nothing off the screen.
local function touch(key: string, template: any)
	local at = table.find(order, key)
	if at then
		table.remove(order, at)
	end
	table.insert(order, key)
	kept[key] = template
	while #order > Portrait.KEEP do
		kept[table.remove(order, 1) :: string] = nil
	end
end

local function moves(path: string): boolean
	local row = Rows.ById[path]
	return row ~= nil and Slots.ById[row.slot].page == "motion"
end

local function work()
	local Make = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero.Make)
	while #waiting + #later > 0 do
		local job = table.remove(waiting, 1) or table.remove(later, 1)
		if job.frame and not job.frame.Parent then
			continue
		end
		-- Whatever is wrong with one piece, the next photo is still taken.
		local fine, problem = pcall(function()
			local template = kept[job.key]
			if not template then
				local pause = rest()
				template = Make.get(Look.dress(job.look), pause, { far = "card", side = 256 }) -- far, with her near hair: thinned braids are blades
				Make.face(template, "happy", pause)
			end
			touch(job.key, template)
			if job.frame then
				show(job.frame, template, job.view, job.pose, moves(job.path))
			end
		end)
		if not fine then
			warn("[HeroStudio] no picture of " .. job.path .. ": " .. tostring(problem))
		end
		if job.done then
			job.done(fine)
		end
	end
	working = false
end

local function start()
	if not working then
		working = true -- before it starts: it may be done before spawn comes back
		task.spawn(work)
	end
end

function Portrait.into(frame: ViewportFrame, look: any, path: string, done: ((boolean) -> ())?)
	local wanted, view, pose = trimmed(look, path)
	local key = Look.shape(wanted)
	if kept[key] then
		touch(key, kept[key])
		show(frame, kept[key], view, pose, moves(path))
		if done then
			done(true)
		end
		return
	end
	table.insert(
		waiting,
		{ frame = frame, look = wanted, path = path, key = key, view = view, pose = pose, done = done }
	)
	start()
end

function Portrait.ahead(list: { any })
	table.clear(later)
	for _, one in list do
		local wanted = trimmed(one[1], one[2])
		local key = Look.shape(wanted)
		if not kept[key] then
			table.insert(later, { look = wanted, path = one[2], key = key })
		end
	end
	if #later > 0 then
		start()
	end
end

function Portrait.waiting(): number
	return #waiting + #later + (if working then 1 else 0)
end

function Portrait.kept(): number
	return #order
end

function Portrait.clear()
	table.clear(waiting)
	table.clear(later)
	table.clear(alive)
	table.clear(kept)
	table.clear(order)
end

return Portrait
