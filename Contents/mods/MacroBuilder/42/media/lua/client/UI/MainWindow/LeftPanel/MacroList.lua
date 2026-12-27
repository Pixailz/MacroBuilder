function MBMainWindow.isCorrectMacroNameInput(input)
	return #input >= 3 and
		not MB.MainWindow.MacroList:contains(input)
end

function MBMainWindow.OnTextChangeMacroNameInput()
	local str = MB.MainWindow.MacroNameInput:getInternalText()

	if MB.MainWindow.MacroListAddItem then
		MB.MainWindow.MacroList:removeItemByIndex(
			MB.MainWindow.MacroListAddItem.itemindex
		)
		MB.MainWindow.MacroListAddItem = nil
	end

	if MBMainWindow.isCorrectMacroNameInput(str) then
		MB.MainWindow.MacroList:addAddCurrentMacro(str)
	else
		MB.MainWindow.MacroList:removeAddCurrentMacro()
	end
end

function MBMainWindow.OnClickMacroList()
	local item = MB.MainWindow.MacroList:getItem(
		MB.MainWindow.MacroList.selected
	)

	if item.item.isAddButton then
		local current_input = MB.MainWindow
			.MacroNameInput:getInternalText()
		MB.MainWindow.MacroList:removeAddCurrentMacro()
		if MBMainWindow.isCorrectMacroNameInput(current_input) then
			MB.MainWindow.MacroList:addItem(
				current_input, {},
				getText("UI_MacroBuilder_Tooltip") .. ": " .. current_input
			)
			MB.Storage:addMacro(current_input)
		end
	else
		MB.MainWindow.current_item = item
		MB.MainWindow:openRightPanel()
	end
end

function MBMainWindow.OnMouseDoubleClickMacroList()
	MBMainWindow.OnClickMacroList()
end

function MBMainWindow.OnMouseClickMacroList()
	if MB.MainWindow.MacroList:getItem(
		MB.MainWindow.MacroList.selected
	).item.isAddButton then
		return
	end
	MBMainWindow.OnClickMacroList()
end

function MBMainWindow.OnReorderMacroList(from, to)
	MB.Storage:moveMacro(from, to)
end
