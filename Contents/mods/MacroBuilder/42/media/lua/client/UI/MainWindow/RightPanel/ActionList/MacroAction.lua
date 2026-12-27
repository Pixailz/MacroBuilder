require "ui/PGetInputWindow"

function MBMainWindow.OnDoubleClickMacroActionList()
	MB.ActionWindow:clear()
	MBActionWindow.queueAction(MB.MainWindow.MacroActionList)
end

function MBMainWindow.OnReorderMacroActionList()
	MBMainWindow.MacroActionSetDirty()
end

function MBMainWindow.OnClickMacroActionDeleteOne()
	local list = MB.MainWindow.MacroActionList
	list:removeItemByIndex(list.selected)
	MBMainWindow.MacroActionSetDirty()
end

function MBMainWindow.OnClickMacroActionClear()
	MB.MainWindow.MacroActionList:clear()
	MBMainWindow.MacroActionSetDirty()
end

function MBMainWindow.MacroActionSetClean()
	MB.MainWindow.MacroActionFunctionSave:setTitle(
		getText("UI_MacroBuilder_Save")
	)
end
function MBMainWindow.MacroActionSetDirty()
	MB.MainWindow.MacroActionFunctionSave:setTitle(
		getText("UI_MacroBuilder_Save") .. " *"
	)
end

function MBMainWindow.OnClickMacroActionSave()
	if not MB.MainWindow.current_item then return end

	local actions = {}
	for _, row in ipairs(MB.MainWindow.MacroActionList.items) do
		table.insert(actions, row.item:getSerialized())
	end

	MB.Storage:updateMacroActions(
		MB.MainWindow.current_item.text,
		actions
	)
	for _, row in ipairs(MB.MainWindow.MacroActionList.items) do
		if row.isDirty then
			MBActionWindow.setActionDirty(row, false)
		end
	end
	MBMainWindow.MacroActionSetClean()
end

function MBMainWindow.OnClickMacroActionRestore()
	if not MB.MainWindow.current_item then return end

	MB.MainWindow:updateCurrentMacroActions()
	MBMainWindow.MacroActionSetClean()
end

function MBMainWindow.OnClickMacroActionOpenActionWindow()
	MB.ActionWindow:_open()
end

local function addSpecialActionFromInput(prompt, createAction)
	PGetInputWindow.openInputWindow(prompt, function(input)
		if not MB.MainWindow.current_item then
			MB.Notify:warn(getText("UI_MacroBuilder_NoMacroSelected"))
			return
		end
		local value = tonumber(input)
		if not value or value <= 0 or value >= math.huge or value % 1 ~= 0 then
			MB.Notify:warn(
				getText("UI_MacroBuilder_SpecialActionPositiveInteger")
			)
			return
		end

		MBActionWindow.addNewActionItem(
			MB.MainWindow.MacroActionList,
			createAction(value)
		)
		MBMainWindow.MacroActionSetDirty()
	end)
end

function MBMainWindow.OnClickMacroActionAddSpecial()
	if not MB.MainWindow.current_item then
		MB.Notify:warn(getText("UI_MacroBuilder_NoMacroSelected"))
		return
	end
	local button = MB.MainWindow.MacroActionFunctionAddSpecial
	local context = ISContextMenu.get(
		MB.MainWindow.player:getPlayerNum(),
		button:getAbsoluteX(),
		button:getAbsoluteY() + button:getHeight()
	)
	context:addOption(
		getText("UI_PLib_SpecialActionWait"),
		MBMainWindow,
		MBMainWindow.OnClickAddSpecialType,
		"Wait"
	)
	context:addOption(
		getText("UI_PLib_SpecialActionRepeat"),
		MBMainWindow,
		MBMainWindow.OnClickAddSpecialType,
		"Repeat"
	)
	context:addOption(
		getText("UI_PLib_SpecialActionPathFind"),
		MBMainWindow,
		MBMainWindow.OnClickAddSpecialType,
		"PathFind"
	)
end

function MBMainWindow.OnClickAddSpecialType(_, actionType)
	if actionType == "Wait" then
		addSpecialActionFromInput(
			getText("UI_MacroBuilder_SpecialActionWaitPrompt"),
			PSpecialAction.wait
		)
	elseif actionType == "Repeat" then
		addSpecialActionFromInput(
			getText("UI_MacroBuilder_SpecialActionRepeatPrompt"),
			PSpecialAction.repeatPrevious
		)
	elseif actionType == "PathFind" then
		addSpecialActionFromInput(
			getText("UI_MacroBuilder_SpecialActionPathFindPrompt"),
			PSpecialAction.pathFind
		)
	end
end

function MBMainWindow.OnCloseSettings(status)
	if not status then return end
	local selected_item = MB.MainWindow.MacroActionList:getItem()
	if not selected_item then return end
	MBActionWindow.setActionDirty(selected_item, true)
	MBMainWindow.MacroActionSetDirty()
end

function MBMainWindow.OnClickMacroActionEditAction()
	local selected_item = MB.MainWindow.MacroActionList:getItem()
	if not selected_item then
		MB.Notify:warn(getText("UI_MacroBuilder_NoActionSelected"))
		return
	end
	if selected_item.item.Kind == "Special" or selected_item.item.Kind == "Batched" then
		MB.Notify:warn(getText("UI_MacroBuilder_OnlySingleActionSupported"))
		return
	end
	MB.EditActionWindow:loadAction(
		selected_item.item,
		MBMainWindow.OnCloseSettings
	)
	MB.EditActionWindow:_open()
end


function MBMainWindow.OnClickMacroActionPlayButton()
	local playButton = MB.MainWindow.MacroActionPlayButton

	if playButton.status == "play" then
		MB.setButtonStatus(playButton, "stop")
		MB.ActionWindow:_open()
		MB.ActionWindow.ActionList:clear()
		MB.ActionWindow.action_queue:clear()
		if MB.ActionWindow.action_queue:addMacro(
			MB.MainWindow.current_item.text
		) then
			MB.ActionWindow.action_queue:start()
		else
			MB.setButtonStatus(playButton, "play")
		end
	elseif playButton.status == "stop" then
		MB.setButtonStatus(playButton, "play")
		MB.ActionWindow.action_queue:stop()
	end
end


function MBMainWindow.OnClickMacroActionModeSelection()
	local current_macro = MB.Storage:getMacro(MB.MainWindow.current_item.text)

	MB.RunningModeWindow:openWithSettings(
		current_macro.setting
	)
end
