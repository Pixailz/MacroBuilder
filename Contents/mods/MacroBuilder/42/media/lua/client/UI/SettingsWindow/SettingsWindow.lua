MBSettingsWindow = MBSettingsWindow or PCollapsableWindow:derive("MBSettingsWindow")

function MBSettingsWindow:new(player)
	local o = PCollapsableWindow.new(self,
		PDefine.ScreenCenterX - (MBDefine.SettingsWidth / 2),
		PDefine.ScreenCenterY,
		MBDefine.SettingsWidth, 0
	)
	o.player = player
	o.title = getText("UI_MacroBuilder_SettingsWindowTitle", MBDefine.Version)
	o:setResizable(false)

	o.backgroundColor = MBDefine.BackgroundColor
	o.borderColor = MBDefine.PrimaryColor1
	return o
end

function MBSettingsWindow:addLabel(y, titleKey)
	local label = ISLabel:new(
		MBDefine.Margin, y, MBDefine.ItemHeight,
		getText(titleKey),
		1, 1, 1, 1, UIFont.Small, true
	)
	self:addChild(label)
	return label
end

function MBSettingsWindow:addButton(x, y, width, titleKey, target, onClick)
	local button = ISButton:new(
		x, y, width, MBDefine.ItemHeight,
		getText(titleKey), target, onClick
	)
	button.borderColor = MBDefine.PrimaryColor2
	self:addChild(button)
	return button
end

function MBSettingsWindow:OnChangeTheme(combo)
	MBOptions.set(MBOptions.theme, combo:getSelected())
end

function MBSettingsWindow:OnChangeOpacity(value)
	if value == MBOptions.opacity:getValue() then return end
	MBOptions.set(MBOptions.opacity, value)
	self:updateOpacityLabel()
end

function MBSettingsWindow:updateOpacityLabel()
	self.OpacityLabel:setName(getText(
		"UI_MacroBuilder_OpacityValue",
		MBOptions.opacity:getValue() .. "%"
	))
end

function MBSettingsWindow:OnClickExport()
	if MB.Storage:exportMacros() then
		MB.Notify:good(getText("UI_MacroBuilder_ExportDone"))
	else
		MB.Notify:bad(getText("UI_MacroBuilder_ExportFailed"))
	end
end

function MBSettingsWindow:OnClickImport()
	local text = getText("UI_MacroBuilder_ImportConfirm")
	local width, height = ISModalDialog.CalcSize(0, 0, text)
	local modal = ISModalDialog:new(
		PDefine.ScreenCenterX - width / 2,
		PDefine.ScreenCenterY - height / 2,
		width, height, text, true,
		self, MBSettingsWindow.OnConfirmImport
	)
	modal.backgroundColor = MBDefine.BackgroundColor
	modal.borderColor = MBDefine.PrimaryColor1
	modal:initialise()
	modal:addToUIManager()
	modal:bringToTop()
end

function MBSettingsWindow:OnConfirmImport(button)
	if button.internal ~= "YES" then return end
	if MB.Storage:importMacros() then
		MB.MainWindow:reloadMacros()
		MB.Notify:good(getText("UI_MacroBuilder_ImportDone"))
	else
		MB.Notify:bad(getText("UI_MacroBuilder_ImportFailed"))
	end
end

function MBSettingsWindow:_open()
	self.ThemeCombo:setSelected(MBOptions.theme:getValue())
	self.OpacitySlider:setCurrentValue(MBOptions.opacity:getValue(), true)
	self:updateOpacityLabel()
	PCollapsableWindow._open(self)
end

function MBSettingsWindow:initialise()
	local rowHeight = MBDefine.ItemHeight + MBDefine.Padding
	local y = self:titleBarHeight() + MBDefine.Margin
	local fullWidth = self.width - MBDefine.Margin * 2
	local halfWidth = fullWidth / 2
	local buttonWidth = (fullWidth - MBDefine.Padding) / 2

	self.ThemeLabel = self:addLabel(y, "UI_MacroBuilder_Theme")

	self.ThemeCombo = ISComboBox:new(
		MBDefine.Margin + halfWidth, y,
		halfWidth, MBDefine.ItemHeight,
		self, MBSettingsWindow.OnChangeTheme
	)
	self.ThemeCombo.borderColor = MBDefine.PrimaryColor2
	for _, theme in ipairs(PTheme.List) do
		self.ThemeCombo:addOption(getText("UI_PLib_Theme" .. theme.id))
	end
	self:addChild(self.ThemeCombo)

	y = y + rowHeight

	self.OpacityLabel = self:addLabel(y, "UI_MacroBuilder_Opacity")

	self.OpacitySlider = ISSliderPanel:new(
		MBDefine.Margin + halfWidth, y,
		halfWidth, MBDefine.ItemHeight,
		self, MBSettingsWindow.OnChangeOpacity
	)
	self.OpacitySlider:setValues(0, 100, 1, 5, true)
	self.OpacitySlider:setCurrentValue(MBOptions.opacity:getValue(), true)
	self:addChild(self.OpacitySlider)

	y = y + rowHeight + MBDefine.Margin

	self.ResetLabel = self:addLabel(y, "UI_MacroBuilder_ResetLayout")

	y = y + rowHeight

	self.ResetMainWindow = self:addButton(
		MBDefine.Margin, y, fullWidth,
		"UI_MacroBuilder_ResetMainWindow",
		MB.MainWindow, PCollapsableWindow.resetLayout
	)

	y = y + rowHeight

	self.ResetActionWindow = self:addButton(
		MBDefine.Margin, y, fullWidth,
		"UI_MacroBuilder_ResetActionWindow",
		MB.ActionWindow, PCollapsableWindow.resetLayout
	)

	y = y + rowHeight + MBDefine.Margin

	self.MacrosLabel = self:addLabel(y, "UI_MacroBuilder_Macros")

	y = y + rowHeight

	self.ExportButton = self:addButton(
		MBDefine.Margin, y, buttonWidth,
		"UI_MacroBuilder_Export",
		self, MBSettingsWindow.OnClickExport
	)
	self.ImportButton = self:addButton(
		MBDefine.Margin + buttonWidth + MBDefine.Padding, y, buttonWidth,
		"UI_MacroBuilder_Import",
		self, MBSettingsWindow.OnClickImport
	)

	self:setHeight(y + MBDefine.ItemHeight + MBDefine.Margin)
	self:setY(PDefine.ScreenCenterY - self.height / 2)

	PCollapsableWindow.initialise(self)
end
