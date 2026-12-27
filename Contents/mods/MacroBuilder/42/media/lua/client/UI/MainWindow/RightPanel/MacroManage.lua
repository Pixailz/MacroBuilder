function MBMainWindow.OnClickMacroRename()
	if not MB.MainWindow.current_item then return end
	PGetInputWindow.openInputWindow(
		getText(
			"UI_MacroBuilder_RenamePrompt",
			MB.MainWindow.current_item.text
		),
		MBMainWindow.OnCloseMacroRename,
		MB.MainWindow.current_item.text
	)
end

function MBMainWindow.OnCloseMacroRename(value)
	if not MB.MainWindow.current_item or
		not MBMainWindow.isCorrectMacroNameInput(value)
	then
		return
	end
	local current_id = MB.MainWindow.current_item.text
	MB.L:debug(string.format(
		"Current: %s, New: %s", current_id, value
	))
	MB.MainWindow.current_item.text = value
	MB.MainWindow.current_item.tooltip =
		getText("UI_MacroBuilder_Tooltip") .. ": " .. value
	MB.Storage:renameMacro(current_id, value)
end

function MBMainWindow.OnClickMacroDuplicate()
	print("MacroDuplicateOnButtonClick not implemented yeet")
end

function MBMainWindow.OnClickMacroMacroDelete()
	if not MB.MainWindow.current_item then return end
	MB.MainWindow.MacroList:removeItem(
		MB.MainWindow.current_item.text
	)
	MB.MainWindow.RightPanel:setVisible(false)
	MB.Storage:removeMacro(MB.MainWindow.current_item.text)
end
