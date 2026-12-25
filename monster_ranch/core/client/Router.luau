--[[
	Router: opens and closes screens. One modal screen is open at a time. It owns no look.

	A screen is a file, systems/<id>/src/client/Screens/<Name>.luau, listed in the client module's
	Screens and addressed as "Seesaw.Team" (a system writes its own without the prefix). It returns:
	  {
	    Build = function(ctx) -> screen   -- called once, on first open; ctx is the system's own
	  }
	where `screen` is:
	  {
	    Root = GuiObject,                 -- parented by the Router into Router.Layer
	    Open = function(params) end?,     -- every time it opens
	    Close = function() end?,          -- every time it closes
	    Modal = boolean?,                 -- default true (closes the other modal)
	  }

	The look belongs to the interface kit, through two optional settings on kernel.Router:
	  Router.Layer = Instance             where roots go (default: a plain ScreenGui "Screens")
	  Router.Presenter = {
	    Show = function(root, info) end,  -- root is already Visible: dim, animate, play the sound
	    Hide = function(root, info, done) end, -- animate out, then call done() (it hides the root)
	  }
	  info = { name, modal, params?, swap }  swap: one modal is replacing another right now
	Without a presenter, or when it fails, the root's Visible does the work.
]]

local Signal = require(game:GetService("ReplicatedStorage").Packages.Signal)
local Trace = require(game:GetService("ReplicatedStorage").Packages.Trace)

local Router = {}
Router.__index = Router

function Router.new(kernel)
	return setmetatable({
		_kernel = kernel,
		_entries = {}, -- [name] = { load, ctx }
		_screens = {}, -- [name] = the built screen
		_open = {}, -- [name] = true
		_turn = {}, -- [name] = how often it opened or closed: an old Hide may not hide a new Show
		_current = nil,
		_small = {}, -- names of the open ones that are not modal, in the order they opened
		Layer = nil,
		Presenter = nil,
		Opened = Signal.new(), -- (name, params)
		Closed = Signal.new(), -- (name)
	}, Router)
end

-- `load` returns the screen module; it runs on the first open.
function Router:Register(name: string, load: () -> any, ctx: any)
	assert(self._entries[name] == nil, "screen registered twice: " .. name)
	self._entries[name] = { load = load, ctx = ctx }
end

function Router:Has(name: string): boolean
	return self._entries[name] ~= nil
end

function Router:_layer()
	if not self.Layer then
		local gui = Instance.new("ScreenGui")
		gui.Name = "Screens"
		gui.ResetOnSpawn = false
		gui.Parent = self._kernel.Player:WaitForChild("PlayerGui")
		self.Layer = gui
	end
	return self.Layer
end

function Router:_get(name: string)
	local screen = self._screens[name]
	if screen then
		return screen
	end
	local entry = self._entries[name]
	if not entry then
		warn("[Router] no screen registered named " .. name)
		return nil
	end
	local ok, result = xpcall(function()
		return entry.load().Build(entry.ctx)
	end, Trace)
	if not ok or type(result) ~= "table" or not result.Root then
		warn(string.format("[Router] %s.Build failed: %s", name, tostring(result)))
		return nil
	end
	result.Root.Visible = false
	result.Root.Parent = self:_layer()
	self._screens[name] = result
	return result
end

-- Calls the presenter's Show or Hide; false when there is none or it failed.
function Router:_present(method: string, ...: any): boolean
	local presenter = self.Presenter
	local fn = presenter and presenter[method]
	if not fn then
		return false
	end
	local ok, err = xpcall(fn, Trace, ...)
	if not ok then
		warn(string.format("[Router] Presenter.%s failed: %s", method, tostring(err)))
	end
	return ok
end

function Router:_nextTurn(name: string): number
	local turn = (self._turn[name] or 0) + 1
	self._turn[name] = turn
	return turn
end

function Router:Open(name: string, params: any?)
	local screen = self:_get(name)
	if not screen then
		return
	end
	local modal = screen.Modal ~= false
	local swap = modal and self._current ~= nil and self._current ~= name
	if swap then
		self:_close(self._current, true)
	end
	if modal then
		self._current = name
	end
	-- Re-opening an open screen (e.g. a world prompt while its menu is up) closes it
	-- first so its Open-time timers and watchers are not started twice.
	if self._open[name] and screen.Close then
		screen.Close()
	end
	self._open[name] = true
	if not modal and not table.find(self._small, name) then
		table.insert(self._small, name)
	end
	self:_nextTurn(name)
	screen.Root.Visible = true
	self:_present("Show", screen.Root, { name = name, modal = modal, params = params, swap = swap })
	if screen.Open then
		task.spawn(screen.Open, params)
	end
	self.Opened:Fire(name, params)
end

function Router:_close(name: string, swap: boolean)
	local screen = self._screens[name]
	if not screen or not self._open[name] then
		return
	end
	self._open[name] = nil
	local small = table.find(self._small, name)
	if small then
		table.remove(self._small, small)
	end
	local turn = self:_nextTurn(name)
	local function done()
		if self._turn[name] == turn then
			screen.Root.Visible = false
		end
	end
	local info = { name = name, modal = screen.Modal ~= false, swap = swap }
	if not self:_present("Hide", screen.Root, info, done) then
		done()
	end
	if screen.Close then
		task.spawn(screen.Close)
	end
	if self._current == name then
		self._current = nil
	end
	self.Closed:Fire(name)
end

-- Closes a screen, or the open modal when no name is given.
function Router:Close(name: string?)
	local target = name or self._current
	if target then
		self:_close(target, false)
	end
end

-- One step back: the open modal, else what opened last. False when nothing was open.
function Router:Back(): boolean
	local target = self._current or self._small[#self._small]
	if target then
		self:_close(target, false)
	end
	return target ~= nil
end

function Router:Toggle(name: string, params: any?)
	if self:IsOpen(name) then
		self:Close(name)
	else
		self:Open(name, params)
	end
end

function Router:IsOpen(name: string): boolean
	return self._open[name] == true
end

-- The open modal screen's full name.
function Router:Current(): string?
	return self._current
end

-- The root of a screen that has been built (nil before its first open).
function Router:Root(name: string): GuiObject?
	local screen = self._screens[name]
	return screen and screen.Root
end

return Router
