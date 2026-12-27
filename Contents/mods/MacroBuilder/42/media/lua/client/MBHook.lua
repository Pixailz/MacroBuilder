MBHook = MBHook or ISBaseObject:derive("MBHook")

MBHook.RecordList = nil

function MBHook.OnGameStart()
	MBStorage.instantiateStorage()

	local player = getPlayer()
	MB.MainWindow = MBMainWindow:new(player)
	MB.MainWindow:initialise()

	MB.ActionWindow = MBActionWindow:new(player)
	MB.ActionWindow:initialise()

	MB.EditActionWindow = MBEditActionWindow:new(player)
	MB.EditActionWindow:initialise()

	MB.RunningModeWindow = MBRunningModeWindow:new(player)
	MB.RunningModeWindow:initialise()

	MB.Notify = PNotify:new()

	MBHook.addKeyPress()
end

function MBHook.OnMainMenuEnter()
	PHook.disableHookOnTimedAction()
	MBHook.removeKeyPress()
	MBStorage.releaseStorage()
end

function MBHook.OnKeyPress(key)
	if key == MBOptions.toggle_main_window:getValue() then
		MB.MainWindow:toggle()
	elseif key == MBOptions.toggle_action_window:getValue() then
		MB.ActionWindow:toggle()
	end
end

function MBHook.addKeyPress()
	if not MBHook.KeyPressInstalled then
		Events.OnKeyPressed.Add(MBHook.OnKeyPress)
		MBHook.KeyPressInstalled = true
		MB.L:debug("Added hook")
	end
end

function MBHook.removeKeyPress()
	if MBHook.KeyPressInstalled then
		Events.OnKeyPressed.Remove(MBHook.OnKeyPress)
		MBHook.KeyPressInstalled = false
		MB.L:debug("Removed hook")
	end
end

if not MBHook.HookInstalled then
	Events.OnGameStart.Add(MBHook.OnGameStart)
	Events.OnMainMenuEnter.Add(MBHook.OnMainMenuEnter)
	MBHook.HookInstalled = true
	MB.L:debug("Added Menu hook")
end

