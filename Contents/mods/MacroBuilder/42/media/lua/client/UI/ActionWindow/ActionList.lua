function MBActionWindow.canReorderActionList(fromIndex, targetIndex)
	return MB.ActionWindow.action_queue:canReorder(fromIndex, targetIndex)
end

function MBActionWindow.onReorderActionList(fromIndex, targetIndex)
	MB.ActionWindow.action_queue:reorder(fromIndex, targetIndex)
end

function MBActionWindow.addNewActionItem(list, action)
    return PActionDisplay.addToList(list, action)
end

function MBActionWindow.addActionBatched(list, batched)
    return PActionDisplay.addToList(list, batched)
end

function MBActionWindow.addNewActionBatched(list, batched)
    return PActionDisplay.replaceLastInList(list, batched)
end

function MBActionWindow.updateAction(item)
    local name, tooltip = PActionDisplay.get(item.item)
    item.text = name .. (item.isDirty and " *" or "")
    item.tooltip = tooltip
    -- item.textColor = PColor.Mint:toTable()
end

function MBActionWindow.setActionDirty(item, isDirty)
    item.isDirty = isDirty
    MBActionWindow.updateAction(item)
end

function MBActionWindow.updateActionBatched(list, batched)
    return PActionDisplay.updateLastInList(list, batched)
end

function MBActionWindow.queueAction(list)
	local selected = list:getItem()
	local action = selected and selected.item
	if not action then return end
	MB.ActionWindow:_open()
	local actionName
	if action.Kind == "Batched" then
		actionName = action.First.ActionName
	else
		actionName = action.ActionName
	end
	MB.ActionWindow.Header:setName(
		getText("UI_MacroBuilder_ActionHeader", actionName)
	)
	MBActionWindow.addNewActionItem(
		MB.ActionWindow.ActionList, action
	)
	MB.ActionWindow.action_queue:queueAction(action)
end

function MBActionWindow:clear()
	self.ActionList:clear()
	self.action_queue:clear()
	self.Header:setName("")
end
