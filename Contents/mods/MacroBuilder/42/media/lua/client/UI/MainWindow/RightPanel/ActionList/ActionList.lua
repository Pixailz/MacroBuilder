function MBMainWindow:updateCurrentMacroActions()
    self.MacroActionList:clear()

    for _, serialized in ipairs(
        MB.Storage:getMacroActions(self.current_item.text)
    ) do
    	if serialized.Kind == "Batched" then
            MBActionWindow.addActionBatched(
                self.MacroActionList,
                PActionBatch.newFromSerialized(serialized)
            )
        elseif serialized.Kind == "Special" then
            local action = PSpecialAction.newFromSerialized(serialized)
            if action then
                MBActionWindow.addNewActionItem(
                    self.MacroActionList,
                    action
                )
            end
		else
			MBActionWindow.addNewActionItem(
                self.MacroActionList,
                PAction.newFromSerialized(serialized)
            )
        end
    end
end

require "UI/MainWindow/RightPanel/ActionList/MacroAction"
