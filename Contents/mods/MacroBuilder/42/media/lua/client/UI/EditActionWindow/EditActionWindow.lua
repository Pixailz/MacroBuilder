MBEditActionWindow = MBEditActionWindow or PCollapsableWindow:derive("MBEditActionWindow")

function MBEditActionWindow:new(player)
    local o = PCollapsableWindow.new(self,
        PDefine.ScreenCenterX - (MBDefine.EditActionWidth / 2),
        PDefine.ScreenCenterY - (MBDefine.EditActionHeight / 2),
        MBDefine.EditActionWidth, MBDefine.EditActionHeight
    )
    o.title = getText("UI_MacroBuilder_EditActionTitle")
    o.resizable = true
	o.player = player

    o.minimumWidth = MBDefine.EditActionWidth - 1
    o.minimumHeight = MBDefine.EditActionHeight - 1

    o.backgroundColor = MBDefine.BackgroundColor
    o.borderColor = MBDefine.PrimaryColor1

	o.Ref = nil
	o.SettingsItem = {}
    return o
end

function MBEditActionWindow:initialise()
    self.MainPanel = ISPanel:new(0, 0, 0, 0)
    if MBDefine.Debug then
        self.MainPanel.backgroundColor = PColor.Red:toTable()
    end
    self:addChild(self.MainPanel)

    self.MainPanel:setX(MBDefine.Margin)
    self.MainPanel:setY(MBDefine.Margin + self:titleBarHeight())
	self.SettingsPanel = ISPanel:new(0, 0, 0, 0)
	self.MainPanel:addChild(self.SettingsPanel)
	self.EditSettingsFunction = ISPanel:new(0, 0, 0, 0)
	self.MainPanel:addChild(self.EditSettingsFunction)

	self.EditSettingsFunctionSave = ISButton:new(
		0, 0, 0, MBDefine.ItemHeight, getText("UI_MacroBuilder_Save")
	)
	self.EditSettingsFunctionSave:setOnClick(
		MBEditActionWindow.OnClickSettingsSave
	)
	self.EditSettingsFunctionSave:enableAcceptColor()
	self.EditSettingsFunction:addChild(self.EditSettingsFunctionSave)

	self.EditSettingsFunctionRestore = ISButton:new(
		0, 0, 0, MBDefine.ItemHeight, getText("UI_MacroBuilder_Restore")
	)
	self.EditSettingsFunctionRestore:setOnClick(
		MBEditActionWindow.OnClickSettingsRestore
	)
	self.EditSettingsFunction:addChild(self.EditSettingsFunctionRestore)

	self.EditSettingsFunctionCancel = ISButton:new(
		0, 0, 0, MBDefine.ItemHeight, getText("UI_Cancel")
	)
	self.EditSettingsFunctionCancel:enableCancelColor()
	self.EditSettingsFunctionCancel:setOnClick(
		MBEditActionWindow.OnClickSettingsCancel
	)
	self.EditSettingsFunction:addChild(self.EditSettingsFunctionCancel)

    self.SettingsPanel:setX(MBDefine.Padding)
    self.SettingsPanel:setY(MBDefine.Padding)

    self.EditSettingsFunction:setX(MBDefine.Padding)

    self.EditSettingsFunctionSave:setX(MBDefine.Padding)
    self.EditSettingsFunctionSave:setY(MBDefine.Padding)
    self.EditSettingsFunctionSave:setHeight(MBDefine.ItemHeight)

    self.EditSettingsFunctionRestore:setY(MBDefine.Padding)
    self.EditSettingsFunctionRestore:setHeight(MBDefine.ItemHeight)

    self.EditSettingsFunctionCancel:setY(MBDefine.Padding)
    self.EditSettingsFunctionCancel:setHeight(MBDefine.ItemHeight)

    self:resizeWindow()
    PCollapsableWindow.initialise(self)
end

function MBEditActionWindow:onResize()
    ISUIElement.onResize(self)
    self:resizeWindow()
end

function MBEditActionWindow:resizeWindow()
    local footerHeight = MBDefine.ItemHeight + MBDefine.Padding * 2

    self.MainPanel:setWidth(self.width - MBDefine.Margin * 2)
    self.MainPanel:setHeight(
        self.height - self.MainPanel.y
            - self:resizeWidgetHeight() - MBDefine.Margin
    )

    self.SettingsPanel:setWidth(self.MainPanel.width - MBDefine.Padding * 2)

    self.EditSettingsFunction:setY(
        self.MainPanel.height - footerHeight - MBDefine.Padding
    )
    self.EditSettingsFunction:setWidth(
		self.MainPanel.width - MBDefine.Padding * 2
	)
    self.EditSettingsFunction:setHeight(footerHeight)

    local buttonWidth =
		(self.EditSettingsFunction.width - MBDefine.Padding * 4) / 3

    self.EditSettingsFunctionSave:setWidth(buttonWidth)

    self.EditSettingsFunctionRestore:setX(MBDefine.Padding * 2 + buttonWidth)
    self.EditSettingsFunctionRestore:setWidth(buttonWidth)

    self.EditSettingsFunctionCancel:setX(
		MBDefine.Padding * 3 + buttonWidth * 2
	)
    self.EditSettingsFunctionCancel:setWidth(buttonWidth)

    self.SettingsPanel:setHeight(
        self.EditSettingsFunction.y - self.SettingsPanel.y - MBDefine.Padding
    )

	local totalWidth = (self.SettingsPanel.width - MBDefine.Padding * 2)
    local labelWidth = totalWidth * 0.50
    local controlWidth = totalWidth * 0.45

	for i, setting in ipairs(self.SettingsItem) do
		setting.label:setWidth(labelWidth)
		setting.control:setX(labelWidth + MBDefine.Padding)
		setting.control:setWidth(controlWidth)
	end
end

function MBEditActionWindow:close(status)
	if self.onFinish then
		self.onFinish(status)
	end
	self.onFinish = nil
	self:_close()
end