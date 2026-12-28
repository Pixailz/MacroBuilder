function MBMainWindow.isCorrectMacroNameInput(input)
	local value, message = PGetInputWindow.check(input, "string", 3, 50)
	if value == nil then return nil, message end
	if MB.MainWindow.MacroList:contains(value) then
		return nil, getText("UI_MacroBuilder_MacroNameExists")
	end
	return value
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
			MB.MainWindow.MacroList:addMacro(current_input)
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
