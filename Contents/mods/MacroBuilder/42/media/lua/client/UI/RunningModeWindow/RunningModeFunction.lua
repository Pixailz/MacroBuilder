function MBRunningModeWindow.OnClickCancelRunningMode()
	MB.RunningModeWindow:close(false)
end

function MBRunningModeWindow.OnClickSaveRunningMode()
	local raw_mode =
		MB.RunningModeWindow.RunningModeCombo:getSelected()
	local macro_name =
		MB.RunningModeWindow.RunningModeMacroCombo:getSelectedText()
	if raw_mode == 3 then
		if macro_name == MB.MainWindow.current_item.text then
			MB.Notify:warn(getText("UI_MacroBuilder_UseLoopMode"))
			return
		else
			MB.RunningModeWindow.ref_setting.modeArg = macro_name
		end
	end
	MB.RunningModeWindow.ref_setting.mode = MBRunningModeWindow.fromIntToMode(
		raw_mode
	)
	MB.RunningModeWindow:close(true)
end

function MBRunningModeWindow.enableMacro()
	MB.RunningModeWindow.RunningModeMacroNameLabel:setVisible(true)
	MB.RunningModeWindow.RunningModeMacroCombo:setVisible(true)
end

function MBRunningModeWindow.disableMacro()
	MB.RunningModeWindow.RunningModeMacroNameLabel:setVisible(false)
	MB.RunningModeWindow.RunningModeMacroCombo:setVisible(false)
end

function MBRunningModeWindow.OnChangeComboRunningMode()
	local selected = MB.RunningModeWindow.RunningModeCombo:getSelected()
	if selected == 3 then
		MBRunningModeWindow.enableMacro()
	else
		MBRunningModeWindow.disableMacro()
	end
end

function MBRunningModeWindow.fromIntToMode(int)
	if int == 1 then
		return "Once"
	elseif int == 2 then
		return "Loop"
	elseif int == 3 then
		return "Macro"
	end
end

function MBRunningModeWindow.fromModeToInt(mode)
	if mode == "Once" then
		return 1
	elseif mode == "Loop" then
		return 2
	elseif mode == "Macro" then
		return 3
	end
end

function MBRunningModeWindow:openWithSettings(setting)
	self.ref_setting = setting
	self:populateMacroCombo(setting.modeArg)
	self.RunningModeCombo:setSelected(
		MBRunningModeWindow.fromModeToInt(setting.mode)
	)
	MBRunningModeWindow.disableMacro()
	if setting.mode == "Macro" then
		MBRunningModeWindow.enableMacro()
	end
	self:_open()
end

function MBRunningModeWindow:populateMacroCombo(selectedName)
	local combo = self.RunningModeMacroCombo
	combo:clear()
	combo:setSelected(1)
	local index = 1
	for i, key in ipairs(MB.Storage:getMacrosOrder()) do
		combo:addOption(key)
		if key == selectedName then
			combo:setSelected(i)
		end
	end
end
