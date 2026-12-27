require "ui/PGetInputWindow"

function MBActionWindow.OnClickActionRecordButton()
	local record_btn = MB.ActionWindow.RecordButton
	if record_btn.status == "stop" then
		MB.ActionWindow.Header:setName(
			getText("UI_MacroBuilder_ActionRecording")
		)
		PHook.addHookOnTimedAction(MB.ActionWindow.ActionList)
		MB.setButtonStatus(record_btn, "pause")
	elseif record_btn.status == "pause" then
		PHook.disableHookOnTimedAction()
		MB.setButtonStatus(record_btn, "stop")
		MB.ActionWindow.Header:setName(getText("UI_MacroBuilder_ActionIdle"))
	end
end

function MBActionWindow.OnClickActionClear()
	MB.ActionWindow.ActionList:clear()
	MB.ActionWindow.Header:setName(getText("UI_MacroBuilder_ActionIdle"))
	PActionRecorder.reset()
	MB.L:info("Cleared Action list")
end

function MBActionWindow.addToMainAction(item)
	if not item:isSupported() then return end
	if item.Kind == "Batched" then
		MBActionWindow.addActionBatched(
			MB.MainWindow.MacroActionList, item
		)
	else
		MBActionWindow.addNewActionItem(
			MB.MainWindow.MacroActionList, item
		)
	end
end

function MBActionWindow.OnClickActionAddSelected()
	local selected_item = MB.ActionWindow.ActionList:getItem()
	if not selected_item then return end
	MBActionWindow.addToMainAction(selected_item.item)
	MB.ActionWindow.ActionList:removeItem(selected_item.text)
	MBMainWindow.MacroActionSetDirty()
end

function MBActionWindow.OnClickActionAddAll()
	if #MB.ActionWindow.ActionList.items == 0 then return end
	for _, row in ipairs(MB.ActionWindow.ActionList.items) do
		MBActionWindow.addToMainAction(row.item)
	end
	MB.ActionWindow.ActionList:clear()
	MBMainWindow.MacroActionSetDirty()
end


function MBActionWindow:loadMacro(macro_id)
	local macro = MB.Storage:getMacro(macro_id)
	if not macro then
		local message = getText("UI_MacroBuilder_MacroNotFound", macro_id)
		MB.L:error(message)
		MB.Notify:bad(message)
		return nil
	end
	local setting = macro.setting
	if setting.mode == "Once" then
		self.Header:setName(macro_id)
	elseif setting.mode == "Loop" then
		self.Header:setName(
			getText(
				"UI_MacroBuilder_LoopedHeader",
				macro_id
			)
		)
	elseif setting.mode == "Macro" then
		self.Header:setName(
			getText(
				"UI_MacroBuilder_MacroChainHeader",
				macro_id,
				setting.modeArg
			)
		)
	end
	return macro
end
