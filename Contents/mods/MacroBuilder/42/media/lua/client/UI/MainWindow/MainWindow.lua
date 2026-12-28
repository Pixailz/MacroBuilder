MBMainWindow = MBMainWindow or PCollapsableWindow:derive("MBMainWindow")

require "UI/MainWindow/LeftPanel/MacroList"
require "UI/MainWindow/RightPanel/MacroManage"
require "UI/MainWindow/RightPanel/ActionList/ActionList"

function MBMainWindow:new(player)
	local o = PCollapsableWindow.new(self,
		PDefine.ScreenCenterX - (MBDefine.MainWidth / 2),
		PDefine.ScreenCenterY - (MBDefine.MainHeight / 2),
		MBDefine.MainWidth, MBDefine.MainHeight
	)
	o.player = player
	o.title = getText("UI_MacroBuilder_MainWindowTitle", MBDefine.Version)
	o.resizable = true

	o.minimumWidth = MBDefine.MainWidth - 1
	o.minimumHeight = MBDefine.MainHeight - 1

	o.backgroundColor = MBDefine.BackgroundColor
	o.borderColor = MBDefine.PrimaryColor1
	return o
end

function MBMainWindow:createChildren()
	PCollapsableWindow.createChildren(self)

	local collapse = self.collapseButton
	local gap = self.infoButton.x - self.closeButton.x - self.closeButton.width
	self.settingsButton = ISButton:new(
		collapse.x - gap - collapse.width, collapse.y,
		collapse.width, collapse.height,
		"", self, MBMainWindow.OnClickSettings
	)
	self.settingsButton.anchorLeft = false
	self.settingsButton.anchorRight = true
	self.settingsButton:initialise()
	self.settingsButton.borderColor.a = 0
	self.settingsButton.backgroundColor.a = 0
	self.settingsButton.backgroundColorMouseOver.a = 0
	self.settingsButton:setImage(
		getTexture("media/ui/inventoryPanes/Button_Gear.png")
	)
	self:addChild(self.settingsButton)
end

function MBMainWindow:OnClickSettings()
	MB.SettingsWindow:toggle()
end

local MacroActionButtonOrder = {
	"MacroActionFunctionSave",
	"MacroActionFunctionRestore",
	"MacroActionFunctionAddSpecial",
	"MacroActionFunctionDeleteOne",
	"MacroActionFunctionDeleteAll",
	"MacroActionFunctionEditAction",
	"MacroActionFunctionOpenActionWindow",
}

function MBMainWindow:initialise()
	self.LeftPanel = PPanel:new(0, 0, 0, 0)
	if MBDefine.Debug == 2 then
		self.LeftPanel.backgroundColor = PColor.Red:toTable()
	end
	self:addChild(self.LeftPanel)

	self.MacroNameInput = ISTextEntryBox:new(
		"", 0, 0, 0, 0
	)
	self.MacroNameInput:setPlaceholderText(
		getText("UI_MacroBuilder_DefaultMacroName")
	)
	self.MacroNameInput.onTextChange = MBMainWindow.OnTextChangeMacroNameInput
	self.LeftPanel:addChild(self.MacroNameInput)

	self.MacroList = MBScrollingListName:new()
	self.MacroList:setFont("Small", 3)
	self.MacroList:setOnMouseDoubleClick(self, MBMainWindow.OnMouseDoubleClickMacroList)
	self.MacroList:setOnMouseDownFunction(self, MBMainWindow.OnMouseClickMacroList)
	self.MacroList:setOnReorder(MBMainWindow.OnReorderMacroList)
	self.MacroList.drawBorder = true
	self.LeftPanel:addChild(self.MacroList)

	self:loadMacroList()

	self.RightPanel = PPanel:new(0, 0, 0, 0)
	if MBDefine.Debug == 2 then
		self.RightPanel.backgroundColor = PColor.Red:toTable()
	end
	self.RightPanel:setVisible(false)
	self:addChild(self.RightPanel)

	self.MacroManagePanel = PPanel:new(0, 0, 0, 0)
	if MBDefine.Debug == 2 then
		self.MacroManagePanel.backgroundColor = PColor.Orange:toTable()
	end
	self.RightPanel:addChild(self.MacroManagePanel)
	self.MacroManageRename = ISButton:new(
		0, 0, 0, 0, getText("UI_MacroBuilder_Rename")
	)
	self.MacroManageRename.borderColor = MBDefine.PrimaryColor2
	self.MacroManageRename:setOnClick(MBMainWindow.OnClickMacroRename)
	self.MacroManagePanel:addChild(self.MacroManageRename)
	self.MacroManageDuplicate = ISButton:new(
		0, 0, 0, 0, getText("UI_MacroBuilder_Duplicate")
	)
	self.MacroManageDuplicate.borderColor = MBDefine.PrimaryColor2
	self.MacroManageDuplicate:setOnClick(MBMainWindow.OnClickMacroDuplicate)
	self.MacroManagePanel:addChild(self.MacroManageDuplicate)
	self.MacroManageDelete = ISButton:new(
		0, 0, 0, 0, getText("UI_MacroBuilder_Delete")
	)
	self.MacroManageDelete.borderColor = MBDefine.PrimaryColor2
	self.MacroManageDelete:setOnClick(MBMainWindow.OnClickMacroMacroDelete)
	self.MacroManagePanel:addChild(self.MacroManageDelete)

	self.InfoPanel = PPanel:new(0, 0, 0, 0)
	if MBDefine.Debug == 2 then
		self.InfoPanel.backgroundColor = PColor.Purple:toTable()
	end
	self.RightPanel:addChild(self.InfoPanel)
	self.InfoNameText = PFakeButton:new(
		0, 0, 0, 0, getText("UI_MacroBuilder_InfoName")
	)
	self.InfoNameText.titleLeft = true
	self.InfoPanel:addChild(self.InfoNameText)
	self.InfoNameValueText = PFakeButton:new(0, 0, 0, 0, "")
	self.InfoPanel:addChild(self.InfoNameValueText)

	self.MacroActionPanel = PPanel:new(0, 0, 0, 0)
	if MBDefine.Debug == 2 then
		self.MacroActionPanel.backgroundColor = PColor.Violet:toTable()
	end
	self.RightPanel:addChild(self.MacroActionPanel)
	self.MacroActionTitle = ISLabel:new(
		0, 0, MBDefine.ItemHeight, getText("UI_MacroBuilder_MacroActions"),
		1, 1, 1, 1, UIFont.Small, true
	)
	self.MacroActionPanel:addChild(self.MacroActionTitle)
	self.MacroActionPlayButton = ISButton:new(
		0, 0, MBDefine.ItemHeight, MBDefine.ItemHeight, ""
	)
	self.MacroActionPlayButton.isBorderVisible = false
	MB.setButtonStatus(self.MacroActionPlayButton, "play")
	self.MacroActionPlayButton:setOnClick(
		MBMainWindow.OnClickMacroActionPlayButton
	)
	self.MacroActionPanel:addChild(self.MacroActionPlayButton)
	self.MacroActionList = PReorderableScrollingListBox:new()
	self.MacroActionList:setFont("Small", 3)
	self.MacroActionList.drawBorder = true
	self.MacroActionList.borderColor = MBDefine.PrimaryColor2
	self.MacroActionList.selectionColor = MBDefine.PrimaryColor4
	self.MacroActionList:setOnMouseDoubleClick(
		self, MBMainWindow.OnDoubleClickMacroActionList
	)
	self.MacroActionList:setOnReorder(MBMainWindow.OnReorderMacroActionList)
	self.MacroActionPanel:addChild(self.MacroActionList)
	self.MacroActionFunctionPanel = PPanel:new(0, 0, 0, 0)
	if MBDefine.Debug == 2 then
		self.MacroActionFunctionPanel.backgroundColor = PColor.Emerald:toTable()
	end
	self.MacroActionPanel:addChild(self.MacroActionFunctionPanel)
	self.MacroActionFunctionSave = ISButton:new(
		0, 0, MBDefine.ItemHeight, MBDefine.ItemHeight,
		""
	)
	MBMainWindow.MacroActionSetClean()
	self.MacroActionFunctionSave.borderColor = MBDefine.PrimaryColor3
	self.MacroActionFunctionSave:setOnClick(MBMainWindow.OnClickMacroActionSave)
	self.MacroActionFunctionPanel:addChild(self.MacroActionFunctionSave)
	self.MacroActionFunctionRestore = ISButton:new(
		0, 0, MBDefine.ItemHeight, MBDefine.ItemHeight,
		getText("UI_MacroBuilder_Restore")
	)
	self.MacroActionFunctionRestore.borderColor = MBDefine.PrimaryColor3
	self.MacroActionFunctionRestore:setOnClick(
		MBMainWindow.OnClickMacroActionRestore
	)
	self.MacroActionFunctionPanel:addChild(self.MacroActionFunctionRestore)
	self.MacroActionFunctionAddSpecial = ISButton:new(
		0, 0, MBDefine.ItemHeight, MBDefine.ItemHeight,
		getText("UI_MacroBuilder_AddSpecialAction")
	)
	self.MacroActionFunctionAddSpecial.borderColor = MBDefine.PrimaryColor3
	self.MacroActionFunctionAddSpecial:setOnClick(
		MBMainWindow.OnClickMacroActionAddSpecial
	)
	self.MacroActionFunctionPanel:addChild(self.MacroActionFunctionAddSpecial)
	self.MacroActionFunctionDeleteOne = ISButton:new(
		0, 0, MBDefine.ItemHeight, MBDefine.ItemHeight,
		getText("UI_MacroBuilder_DeleteOne")
	)
	self.MacroActionFunctionDeleteOne.borderColor = MBDefine.PrimaryColor3
	self.MacroActionFunctionDeleteOne:setOnClick(MBMainWindow.OnClickMacroActionDeleteOne)
	self.MacroActionFunctionPanel:addChild(self.MacroActionFunctionDeleteOne)
	self.MacroActionFunctionDeleteAll = ISButton:new(
		0, 0, MBDefine.ItemHeight, MBDefine.ItemHeight,
		getText("UI_MacroBuilder_DeleteAll")
	)
	self.MacroActionFunctionDeleteAll.borderColor = MBDefine.PrimaryColor3
	self.MacroActionFunctionDeleteAll:setOnClick(
		MBMainWindow.OnClickMacroActionClear
	)
	self.MacroActionFunctionPanel:addChild(self.MacroActionFunctionDeleteAll)
	self.MacroActionFunctionOpenActionWindow = ISButton:new(
		0, 0, MBDefine.ItemHeight, MBDefine.ItemHeight,
		 getText("UI_MacroBuilder_Record")
	)
	self.MacroActionFunctionOpenActionWindow.borderColor = MBDefine.PrimaryColor3
	self.MacroActionFunctionOpenActionWindow:setOnClick(
		MBMainWindow.OnClickMacroActionOpenActionWindow
	)
	self.MacroActionFunctionPanel:addChild(
		self.MacroActionFunctionOpenActionWindow
	)
	self.MacroActionFunctionEditAction = ISButton:new(
		0, 0, MBDefine.ItemHeight, MBDefine.ItemHeight,
		getText("UI_MacroBuilder_EditAction")
	)
	self.MacroActionFunctionEditAction.borderColor = MBDefine.PrimaryColor3
	self.MacroActionFunctionEditAction:setOnClick(
		MBMainWindow.OnClickMacroActionEditAction
	)
	self.MacroActionFunctionPanel:addChild(
		self.MacroActionFunctionEditAction
	)


	self.MacroActionFunctionRunningModeSelection = ISButton:new(
		0, 0, MBDefine.ItemHeight, MBDefine.ItemHeight,
		getText("UI_MacroBuilder_RunningMode")
	)
	self.MacroActionFunctionRunningModeSelection.borderColor = MBDefine.PrimaryColor3
	self.MacroActionFunctionRunningModeSelection:setOnClick(
		MBMainWindow.OnClickMacroActionModeSelection
	)
	self.MacroActionFunctionPanel:addChild(
		self.MacroActionFunctionRunningModeSelection
	)

	self.LeftPanel:setX(MBDefine.Margin)
	self.LeftPanel:setY(MBDefine.Margin + self:titleBarHeight())
	self.LeftPanel:setWidth(MBDefine.MainLeftPanelSize)
	self.MacroNameInput:setX(MBDefine.Padding)
	self.MacroNameInput:setY(MBDefine.Padding)
	self.MacroNameInput:setWidth(self.LeftPanel.width - MBDefine.Padding * 2)
	self.MacroNameInput:setHeight(MBDefine.ItemHeight)
	self.MacroList:setX(MBDefine.Padding)
	self.MacroList:setY(self.MacroNameInput.y + self.MacroNameInput.height + MBDefine.Padding)
	self.MacroList:setWidth(self.LeftPanel.width - MBDefine.Padding * 2)

	self.RightPanel:setX(MBDefine.MainLeftPanelSize + (MBDefine.Margin * 2))
	self.RightPanel:setY(MBDefine.Margin + self:titleBarHeight())
	self.MacroManagePanel:setX(MBDefine.Padding)
	self.MacroManagePanel:setY(MBDefine.Padding)
	self.MacroManagePanel:setHeight(MBDefine.ItemHeight + MBDefine.Padding * 2)
	self.MacroManageRename:setX(MBDefine.Padding)
	self.MacroManageRename:setY(MBDefine.Padding)
	self.MacroManageRename:setHeight(MBDefine.ItemHeight)
	self.MacroManageDuplicate:setY(MBDefine.Padding)
	self.MacroManageDuplicate:setHeight(MBDefine.ItemHeight)
	self.MacroManageDelete:setY(MBDefine.Padding)
	self.MacroManageDelete:setHeight(MBDefine.ItemHeight)

	self.InfoPanel:setX(MBDefine.Padding)
	self.InfoPanel:setY(
		self.MacroManagePanel.height + MBDefine.Padding
	)
	self.InfoPanel:setHeight(MBDefine.ItemHeight + MBDefine.Padding * 2)
	self.InfoNameText:setX(MBDefine.Padding)
	self.InfoNameText:setY(MBDefine.Padding)
	self.InfoNameText:setHeight(MBDefine.ItemHeight)
	self.InfoNameValueText:setY(MBDefine.Padding)
	self.InfoNameValueText:setHeight(MBDefine.ItemHeight)

	self.MacroActionPanel:setWidth(self.InfoPanel.width - MBDefine.Padding)
	self.MacroActionPanel:setX(MBDefine.Padding)
	self.MacroActionPanel:setY(self.InfoPanel.y + self.InfoPanel.height)
	self.MacroActionTitle:setX(MBDefine.Padding)
	self.MacroActionTitle:setY(MBDefine.Padding)
	self.MacroActionPlayButton:setY(MBDefine.Padding)
	self.MacroActionList:setX(MBDefine.Padding)
	self.MacroActionList:setY(MBDefine.ItemHeight + MBDefine.Padding * 2)

	self.MacroActionFunctionPanel:setX(MBDefine.Padding)
	self.MacroActionFunctionPanel:setY(self.MacroActionList.y)

	for i, v in ipairs(MacroActionButtonOrder) do
		self[v]:setX(MBDefine.Padding)
		self[v]:setY((i - 1) * (MBDefine.ItemHeight + MBDefine.Padding) + MBDefine.Padding)
		self[v]:setHeight(MBDefine.ItemHeight)
	end

	self.MacroActionFunctionRunningModeSelection:setX(MBDefine.Padding)
	self.MacroActionFunctionRunningModeSelection:setHeight(MBDefine.ItemHeight)

	self:resizeWindow()
	PCollapsableWindow.initialise(self)
	MBMainWindow.OnTextChangeMacroNameInput()
end

function MBMainWindow:onResize()
	ISUIElement.onResize(self)
	self:resizeWindow()
end

function MBMainWindow:resizeWindow()
	self.LeftPanel:setHeight(
		self.height - self.LeftPanel.y - self:resizeWidgetHeight() - MBDefine.Margin
	)
	self.RightPanel:setWidth(self.width - self.RightPanel.x - MBDefine.Margin)
	self.RightPanel:setHeight(self.LeftPanel.height)
	self.MacroList:setHeight(self.LeftPanel.height - self.MacroList.y - MBDefine.Padding)

	self.MacroManagePanel:setWidth(self.RightPanel.width - MBDefine.Padding * 2)
	self.MacroManageRename:setWidth(
		(self.MacroManagePanel.width - MBDefine.Padding * 4) / 3
	)
	self.MacroManageDuplicate:setX(
		self.MacroManageRename.x + self.MacroManageRename.width + MBDefine.Padding
	)
	self.MacroManageDuplicate:setWidth(self.MacroManageRename.width)
	self.MacroManageDelete:setX(
		self.MacroManageDuplicate.x + self.MacroManageDuplicate.width + MBDefine.Padding
	)
	self.MacroManageDelete:setWidth(self.MacroManageRename.width)

	self.InfoPanel:setWidth(self.MacroManagePanel.width)
	self.InfoNameText:setWidth((self.InfoPanel.width - MBDefine.Padding * 2) * 0.75)
	self.InfoNameValueText:setX(
		self.InfoNameText.x + self.InfoNameText.width
	)
	self.InfoNameValueText:setWidth((self.InfoPanel.width - MBDefine.Padding * 2) * 0.25)

	self.MacroActionPanel:setWidth(self.InfoPanel.width)
	self.MacroActionPanel:setHeight(
		self.RightPanel.height - self.MacroActionPanel.y - MBDefine.Padding
	)
	self.MacroActionPlayButton:setX(
		self.MacroActionPanel.width - self.MacroActionPlayButton.width - MBDefine.Padding
	)
	local functionPanelWidth = 150

	self.MacroActionList:setX(MBDefine.Padding)
	self.MacroActionList:setWidth(
		self.MacroActionPanel.width - functionPanelWidth - MBDefine.Padding * 3
	)
	self.MacroActionList:setHeight(
		self.MacroActionPanel.height - self.MacroActionList.y - MBDefine.Padding
	)

	self.MacroActionFunctionPanel:setX(
		self.MacroActionList.x + self.MacroActionList.width + MBDefine.Padding
	)
	self.MacroActionFunctionPanel:setY(self.MacroActionList.y)
	self.MacroActionFunctionPanel:setWidth(functionPanelWidth)
	self.MacroActionFunctionPanel:setHeight(self.MacroActionList.height)

	local macroActionFunctionWidth = self.MacroActionFunctionPanel.width - MBDefine.Padding * 2
	for _, v in ipairs(MacroActionButtonOrder) do
		self[v]:setWidth(macroActionFunctionWidth)
	end

	self.MacroActionFunctionRunningModeSelection:setY(
		self.MacroActionFunctionPanel.height -
			(MBDefine.ItemHeight + MBDefine.Padding)
	)
	self.MacroActionFunctionRunningModeSelection:setWidth(macroActionFunctionWidth)

end

function MBMainWindow:loadMacroList()
	self.MacroList:clear()
	self.MacroList.AddCurrentMacroButton = nil

	for _, id in ipairs(MB.Storage:getMacrosOrder()) do
		self.MacroList:addMacro(id)
	end
end

function MBMainWindow:reloadMacros()
	if MB.ActionWindow.action_queue.running_macro then
		MB.ActionWindow.action_queue:stop()
	end
	MB.setButtonStatus(self.MacroActionPlayButton, "play")

	MB.EditActionWindow:close(false)
	MB.RunningModeWindow:close(false)

	self.current_item = nil
	self.RightPanel:setVisible(false)
	self:loadMacroList()
	MBMainWindow.OnTextChangeMacroNameInput()
end

function MBMainWindow:openRightPanel()
	self.RightPanel:setVisible(true)
	self.MacroActionSetClean()
	self:updateCurrentMacroActions()
	self.InfoNameValueText:setTitle(self.current_item.text)
end
