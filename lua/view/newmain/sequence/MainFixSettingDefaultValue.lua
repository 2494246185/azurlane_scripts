local MainFixSettingDefaultValue = class("MainFixSettingDefaultValue")

function MainFixSettingDefaultValue:Ctor()
	self.isExecute = false
end

function MainFixSettingDefaultValue:Execute(arg_2_1)
	if self.isExecute then
		arg_2_1()

		return
	end

	self.isExecute = true

	self:FixMainSceneSettings()
	PlayerPrefs.Save()
	pg.GameTrackerMgr.GetInstance():Record(GameTrackerBuilder.BuildNewMainUI({
		isLogin = 1,
		isNewMainUI = SettingsConst.GetConfigSettingsActivate(SettingsConst.UseNewMainUI) and 1 or 0
	}))
	arg_2_1()
end

function MainFixSettingDefaultValue:FixMainSceneSettings()
	for iter_3_0, iter_3_1 in ipairs({
		SettingsMainScenePanel.STANDBY_MODE_KEY,
		SettingsMainScenePanel.FLAGSHIP_INTERACTION_KEY
	}) do
		local var_3_0 = iter_3_1 .. "_" .. getProxy(PlayerProxy):getRawData().id

		if not PlayerPrefs.HasKey(var_3_0) then
			PlayerPrefs.SetInt(var_3_0, 1)
		end
	end
end

function MainFixSettingDefaultValue:Dispose()
	self.isExecute = false
end

return MainFixSettingDefaultValue
