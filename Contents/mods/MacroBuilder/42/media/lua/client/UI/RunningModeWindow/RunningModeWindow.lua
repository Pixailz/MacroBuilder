MBRunningModeWindow = MBRunningModeWindow or PCollapsableWindow:derive("MBRunningModeWindow")

function MBRunningModeWindow:new(player)
	local o = PCollapsableWindow.new(self,
		PDefine.ScreenCenterX - (MBDefine.RunningModeWidth / 2),
		PDefine.ScreenCenterY - (MBDefine.RunningModeHeight / 2),
		MBDefine.RunningModeWidth, MBDefine.RunningModeHeight
	)
	o.title = getText(
		"UI_MacroBuilder_RunningModeWindowTitle",
		getText("UI_MacroBuilder_RunningMode"),
		MBDefine.Version
	)
	o.resizable = true
	o.player = player

	o.minimumWidth = MBDefine.RunningModeWidth - 1
	o.minimumHeight = MBDefine.RunningModeHeight - 1

	o.backgroundColor = MBDefine.BackgroundColor
	o.borderColor = MBDefine.PrimaryColor1
	o.ref_settings = {}

	return o
end

function MBRunningModeWindow:initialise()
	self.MainPanel = ISPanel:new(0, 0, 0, 0)
	if MBDefine.Debug then
		self.MainPanel.backgroundColor = PColor.Red:toTable()
	end
	self:addChild(self.MainPanel)

	self.RunningModeFunction = ISPanel:new(0, 0, 0, 0)
	self.MainPanel:addChild(self.RunningModeFunction)

	self.RunningModeFunctionSave = ISButton:new(
		0, 0, 0, MBDefine.ItemHeight, getText("UI_MacroBuilder_Save")
	)
	self.RunningModeFunctionSave:setOnClick(
		MBRunningModeWindow.OnClickSaveRunningMode
	)
	self.RunningModeFunctionSave:enableAcceptColor()
	self.RunningModeFunction:addChild(self.RunningModeFunctionSave)

	self.RunningModeFunctionCancel = ISButton:new(
		0, 0, 0, MBDefine.ItemHeight, getText("UI_Cancel")
	)
	self.RunningModeFunctionCancel:enableCancelColor()
	self.RunningModeFunctionCancel:setOnClick(
		MBRunningModeWindow.OnClickCancelRunningMode
	)
	self.RunningModeFunction:addChild(self.RunningModeFunctionCancel)


	self.RunningModeLabel = ISLabel:new(
		0, 0, 0, getText("UI_MacroBuilder_RunningMode"),
		1, 1, 1, 1, UIFont.Small, true, true
	)
	self.MainPanel:addChild(self.RunningModeLabel)

	self.RunningModeCombo = ISComboBox:new(0, 0, 0, 0)
	self.RunningModeCombo:addOption(
		getText("UI_MacroBuilder_RunningModeOnce")
	)
	self.RunningModeCombo:addOption(
		getText("UI_MacroBuilder_RunningModeLoop")
	)
	self.RunningModeCombo:addOptionWithData(
		getText("UI_MacroBuilder_RunningModeMacro"), {}
	)
	self.RunningModeCombo:setOnChange(
		self, MBRunningModeWindow.OnChangeComboRunningMode
	)
	self.MainPanel:addChild(self.RunningModeCombo)

	self.RunningModeMacroNameLabel = ISLabel:new(
		0, 0, 0,
		getText("UI_MacroBuilder_RunningModeMacroName"),
		1, 1, 1, 1, UIFont.Small, true
	)
	self.RunningModeMacroNameLabel:setVisible(false)
	self.MainPanel:addChild(self.RunningModeMacroNameLabel)

	self.RunningModeMacroCombo = ISComboBox:new(0, 0, 0, 0)
	self.RunningModeMacroCombo:setVisible(false)
	self.MainPanel:addChild(self.RunningModeMacroCombo)

	self.disableMacro()

	self.MainPanel:setX(MBDefine.Margin)
	self.MainPanel:setY(MBDefine.Margin + self:titleBarHeight())

	self.RunningModeFunction:setX(MBDefine.Padding)
	self.RunningModeFunction:setHeight(
		MBDefine.ItemHeight + MBDefine.Padding * 2
	)

	self.RunningModeFunctionSave:setX(MBDefine.Padding)
	self.RunningModeFunctionSave:setY(MBDefine.Padding)
	self.RunningModeFunctionSave:setHeight(MBDefine.ItemHeight)

	self.RunningModeFunctionCancel:setY(MBDefine.Padding)
	self.RunningModeFunctionCancel:setHeight(MBDefine.ItemHeight)

	self.RunningModeLabel:setY(MBDefine.Padding)
	self.RunningModeLabel:setHeight(MBDefine.ItemHeight)
	self.RunningModeCombo:setY(MBDefine.Padding)
	self.RunningModeCombo:setHeight(MBDefine.ItemHeight)

	self.RunningModeMacroNameLabel:setY(
		(MBDefine.Padding + MBDefine.ItemHeight) * 1 + MBDefine.Padding
	)
	self.RunningModeMacroNameLabel:setHeight(MBDefine.ItemHeight)
	self.RunningModeMacroCombo:setY(
		(MBDefine.Padding + MBDefine.ItemHeight) * 1 + MBDefine.Padding
	)
	self.RunningModeMacroCombo:setHeight(MBDefine.ItemHeight)

	self:resizeWindow()
	PCollapsableWindow.initialise(self)
end

function MBRunningModeWindow:onResize()
	ISUIElement.onResize(self)
	self:resizeWindow()
end

function MBRunningModeWindow:resizeWindow()
	local footerHeight = MBDefine.ItemHeight + MBDefine.Padding * 2
	self.MainPanel:setWidth(self.width - MBDefine.Margin * 2)
	self.MainPanel:setHeight(
		self.height - self.MainPanel.y
			- self:resizeWidgetHeight() - MBDefine.Margin
	)
	self.RunningModeFunction:setY(
		self.MainPanel.height - footerHeight - MBDefine.Padding
	)
	self.RunningModeFunction:setWidth(
		self.MainPanel.width - MBDefine.Padding * 2
	)

	local buttonWidth =
		(self.RunningModeFunction.width - MBDefine.Padding * 3) / 2
	self.RunningModeFunctionSave:setWidth(buttonWidth)
	self.RunningModeFunctionCancel:setX(MBDefine.Padding * 2 + buttonWidth)
	self.RunningModeFunctionCancel:setWidth(buttonWidth)

	local totalWidth = (self.RunningModeFunction.width - MBDefine.Padding * 2)
	local labelWidth = totalWidth * 0.60
	local buttonWidth = totalWidth * 0.40

	self.RunningModeLabel:setWidth(labelWidth)
	self.RunningModeCombo:setX(labelWidth + MBDefine.Padding * 2)
	self.RunningModeCombo:setWidth(buttonWidth)

	self.RunningModeMacroNameLabel:setWidth(labelWidth)
	self.RunningModeMacroCombo:setX(labelWidth + MBDefine.Padding * 2)
	self.RunningModeMacroCombo:setWidth(buttonWidth)
end

function MBRunningModeWindow:close(status)
	self:_close()
end
