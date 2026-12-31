local SettingsOtherPanel = class("SettingsOtherPanel", import(".SettingsBasePanel"))

function SettingsOtherPanel:GetUIName()
	return "SettingsOther"
end

function SettingsOtherPanel:GetTitle()
	return i18n("Settings_title_Other")
end

function SettingsOtherPanel:GetTitleEn()
	return "  / OTHER SETTINGS"
end

function SettingsOtherPanel:OnInit(...)
	self.uilist = UIItemList.New(self._tf:Find("options"), self._tf:Find("options/notify_tpl"))

	self.uilist:make(function(arg_5_0, arg_5_1, arg_5_2)
		if arg_5_0 == UIItemList.EventUpdate then
			self:UpdateItem(arg_5_1 + 1, arg_5_2)
		end
	end)
end

function SettingsOtherPanel:OnUpdate()
	self.list = self:GetList()

	self.uilist:align(#self.list)
end

function SettingsOtherPanel:UpdateItem(arg_7_1, arg_7_2)
	local var_7_0 = self.list[arg_7_1]

	arg_7_2:Find("mask/Text"):GetComponent("ScrollText"):SetText(self.list[arg_7_1].title)
	onButton(self, arg_7_2:Find("mask/Text"), function()
		pg.m02:sendNotification(NewSettingsMediator.SHOW_DESC, var_7_0)
	end, SFX_PANEL)
	onToggle(self, arg_7_2:Find("on"), function(arg_9_0)
		self:OnItemSwitch(var_7_0, arg_9_0)
		self:OnUpdateItem(var_7_0)
	end, SFX_UI_TAG, SFX_UI_CANCEL)

	if SettingsConst.GetConfigSettingsActivate(var_7_0.id) then
		triggerToggle(arg_7_2:Find("on"), true)
	else
		triggerToggle(arg_7_2:Find("off"), true)
	end

	self:OnUpdateItemWithTr(var_7_0, arg_7_2)
end

function SettingsOtherPanel:OnItemSwitch(arg_10_1, arg_10_2)
	if arg_10_2 == SettingsConst.GetConfigSettingsActivate(arg_10_1.id) then
		return
	end

	local var_10_0 = {}

	switch(arg_10_1.id, {
		[SettingsConst.AutoFightBatterySaveMode] = function()
			if arg_10_2 then
				if not pg.BrightnessMgr.GetInstance():IsPermissionGranted() then
					table.insert(var_10_0, function(arg_12_0)
						pg.MsgboxMgr.GetInstance():ShowMsgBox({
							content = i18n("words_autoFight_right"),
							onYes = function()
								pg.BrightnessMgr.GetInstance():RequestPremission(function(arg_14_0)
									if arg_14_0 then
										arg_12_0()
									else
										triggerToggle(self.uilist.container:GetChild(table.indexof(self.list, arg_10_1) - 1):Find("off"), true)
									end
								end)
							end,
							onNo = function()
								triggerToggle(self.uilist.container:GetChild(table.indexof(self.list, arg_10_1) - 1):Find("off"), true)
							end
						})
					end)
				end
			end
		end,
		[SettingsConst.AutoFightDownFrame] = function()
			table.insert(var_10_0, function(arg_17_0)
				if arg_10_2 and not SettingsConst.GetConfigSettingsActivate(SettingsConst.AutoFightBatterySaveMode) then
					pg.TipsMgr.GetInstance():ShowTips(i18n("words_autoFight_tips"))
					triggerToggle(self.uilist.container:GetChild(table.indexof(self.list, arg_10_1) - 1):Find("off"), true)

					return
				end

				arg_17_0()
			end)
		end,
		[SettingsConst.SwitchGraphicApi] = function()
			table.insert(var_10_0, function(arg_19_0)
				pg.MsgboxMgr.GetInstance():ShowMsgBox({
					content = i18n(arg_10_2 and "graphi_api_switch_vulkan" or "graphi_api_switch_opengl"),
					onYes = arg_19_0
				})
			end)
		end
	})
	seriesAsync(var_10_0, function()
		if arg_10_1.id == SettingsConst.UseNewMainUI then
			pg.GameTrackerMgr.GetInstance():Record(GameTrackerBuilder.BuildNewMainUI({
				isLogin = 0,
				isNewMainUI = arg_10_2 and 1 or 0
			}))
		end

		SettingsConst.SetConfigSettingsActivate(arg_10_1.id, arg_10_2)
	end)
end

function SettingsOtherPanel:SetGrayOption(arg_21_1)
	setGray(self:Find("on"), not arg_21_1)
	setGray(self:Find("off"), not arg_21_1)
end

function SettingsOtherPanel:OnUpdateItem(arg_22_1)
	if arg_22_1.id == SettingsConst.AutoFightBatterySaveMode then
		SettingsOtherPanel.SetGrayOption(self.uilist.container:GetChild(table.getIndex(self.list, function(arg_23_0)
			return arg_23_0.id == SettingsConst.AutoFightDownFrame
		end) - 1), SettingsConst.GetConfigSettingsActivate(SettingsConst.AutoFightBatterySaveMode))
	end
end

function SettingsOtherPanel:OnUpdateItemWithTr(arg_24_1, arg_24_2)
	local var_24_0 = findTF(arg_24_2, "mask/tip")

	onButton(self, var_24_0, function()
		assert(arg_24_1.id == SettingsConst.SaveL2dState, "helpTip only support SaveL2dState")
		pg.m02:sendNotification(NewSettingsMediator.SHOW_DESC, arg_24_1)
	end, SFX_PANEL)
	setActive(var_24_0, arg_24_1.id == SettingsConst.SaveL2dState)
end

function SettingsOtherPanel:GetList()
	local var_26_0 = {}

	for iter_26_0, iter_26_1 in ipairs(pg.settings_other_template.all) do
		if SettingsConst.GetConfigSettingsEnable(iter_26_1) then
			table.insert(var_26_0, pg.settings_other_template[iter_26_1])
		end
	end

	table.sort(var_26_0, CompareFuncs({
		function(arg_27_0)
			return arg_27_0.type == SettingsConst.TypeGraphicApi and 1 or 0
		end,
		function(arg_28_0)
			return arg_28_0.id
		end
	}))

	return var_26_0
end

return SettingsOtherPanel
