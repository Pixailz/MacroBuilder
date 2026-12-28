MBScrollingListName = MBScrollingListName or PReorderableScrollingListBox:derive("MBScrollingListName")

function MBScrollingListName:addMacro(id)
	self:addItem(id, {}, getText("UI_MacroBuilder_Tooltip") .. ": " .. id)
end

function MBScrollingListName:addAddCurrentMacro(current_name)
	if self.AddCurrentMacroButton then return end

	self.AddCurrentMacroButton = self:insertItem(
		1,
		getText("UI_MacroBuilder_AddMacro"),
		{isAddButton = true},
		getText("UI_MacroBuilder_AddMacroTooltip") .. ": " .. current_name
	)

	self:setItemTextColorRGBA(
		1, 0, 1, 0, 1
	)
end

function MBScrollingListName:removeAddCurrentMacro()
	if not self.AddCurrentMacroButton then return end

	self:removeItemByIndex(self.AddCurrentMacroButton.itemindex)
	self.AddCurrentMacroButton = nil
end
