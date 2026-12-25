--[[
	Answer: what stands on the glass and wants an answer can be answered without a finger. One mend for all trays.
	  A pad in the hand: the first button of the place is chosen by itself (Places: asks, first), again when it is gone.
	  Keys: left, right or Enter choose it in the place "ring", where she is held anyway.
	  B or Backspace: the way out of whatever is on top: Hud:Put(.., { Back = fn }), else the button Places names as `back`
	  (the kind answer: nobody loses a friend by it). Where it would cost something (Places: twice) the first one only
	  pulls the ribbon half out, the second one all the way. It is never chosen: A may be the leap of what is being played.
	  While she builds, A belongs to the lawn: nothing in the tray is chosen, the cross walks there when it is pressed.
	In a fight the cross of a pad belongs to the sizes: nothing is chosen there.
]]

local GuiService = game:GetService("GuiService")

local WAIT = 3 -- looks (8 a second) until it is chosen: the A that ended what was before is up again
local AGAIN = 3 -- seconds a ribbon hangs half out

return function(tools: any): any
	local Env, Kit, Places, puts = tools.Env, tools.Kit, tools.Places, tools.puts
	local Answer = {}
	local ORDER = { "feel", "ring", "tray", "wake" }
	local half: any = nil -- the ribbon that hangs half out
	local left = false -- something has just closed itself with the same press

	local function seen(gui: any, root: any): boolean
		local at = gui
		while at and at ~= root do
			if at:IsA("GuiObject") and not at.Visible then
				return false
			end
			at = at.Parent
		end
		return at == root and root.Parent ~= nil and root.Visible
	end

	local function open(id: string): any
		local put = puts[id]
		return if put and put.root and put.out < 0.5 and not tools.hushed(id) then put else nil
	end

	local function named(put: any, names: { string }?): any
		for _, name in names or {} do
			local gui = if put.root.Name == name then put.root else put.root:FindFirstChild(name, true)
			if gui and seen(gui, put.root) then
				return gui
			end
		end
		return nil
	end

	local function first(put: any): any
		local best, least = named(put, Places[put.id].first), math.huge
		if best then
			return best
		end
		for _, gui in put.root:GetDescendants() do
			if gui:IsA("GuiButton") and gui.Selectable and seen(gui, put.root) then
				local at = gui.AbsolutePosition.Y * 3 + gui.AbsolutePosition.X
				if at < least then
					best, least = gui, at
				end
			end
		end
		return best
	end

	-- The cross moves among its buttons and does not wander off to the map.
	local function fence(root: any)
		if root:IsA("GuiObject") and not root.SelectionGroup then
			root.SelectionGroup = true
			for _, side in { "Up", "Down", "Left", "Right" } do
				(root :: any)["SelectionBehavior" .. side] = Enum.SelectionBehavior.Stop
			end
		end
	end

	local function choose(put: any)
		fence(put.root)
		put.chose = first(put)
		GuiService.SelectedObject = put.chose
	end

	function Answer.step()
		local top = false
		for _, id in ORDER do
			local put = puts[id]
			if put and Places[id].asks then
				if top or tools.busy() or not open(id) or not Env.peek(Env.Pad) then
					put.chose, put.looks = nil, 0
				else
					top = true
					local at = GuiService.SelectedObject
					put.looks = (put.looks or 0) + 1
					if at and at:IsDescendantOf(put.root) then
						put.chose = at
					elseif tools.building() then
						fence(put.root)
					elseif put.looks > WAIT and not (put.chose and seen(put.chose, put.root)) then
						choose(put)
					end
				end
			end
		end
	end

	-- A place is taken away: nothing stays chosen that is no longer there.
	function Answer.gone(put: any)
		local at = GuiService.SelectedObject
		if at and put.root and (at == put.root or at:IsDescendantOf(put.root)) then
			GuiService.SelectedObject = nil
		end
		if Places[put.id].asks then
			left = true
			task.defer(function()
				left = false
			end)
		end
	end

	-- The arrows and Enter, when nothing is chosen yet.
	function Answer.arrow(): boolean
		local put = open("ring")
		if put and not tools.busy() and not GuiService.SelectedObject then
			choose(put)
			return true
		end
		return false
	end

	function Answer.back(): boolean
		if left or tools.busy() then
			return false
		end
		for _, id in ORDER do
			local put, place = open(id), Places[id]
			if put then
				local way = named(put, place.back) or (place.twice and first(put) or nil)
				if place.twice and way == nil and put.root:IsA("GuiButton") then
					way = put.root
				end
				if place.twice and way and half ~= way and GuiService.SelectedObject ~= way then
					half = way
					Kit.Pull(way, true)
					task.delay(AGAIN, function()
						if half == way then
							half = nil
							Kit.Pull(way, false)
						end
					end)
				elseif put.back then
					half = nil
					put.back()
				elseif way then
					half = nil
					Kit.Press(way, true)
					Kit.Press(way, false)
				end
				return true
			end
		end
		return false
	end

	return Answer
end
