local SettingsConst = class("SettingsConst")

SettingsConst.TypeLocal = 0
SettingsConst.TypeServer = 1
SettingsConst.TypeOther = 2
SettingsConst.TypeGraphicApi = 3
SettingsConst.DisplayCustomShipName = 1
SettingsConst.VibrateOnAutoBattle = 2
SettingsConst.VibrateOnNewShip = 3
SettingsConst.ShowOnRepeatShip = 4
SettingsConst.ShowTouchEffect = 5
SettingsConst.LoadingBgAdapt = 6
SettingsConst.HidePaintingBgInBattle = 7
SettingsConst.ShowBattleExposeLine = 8
SettingsConst.AutoFightBatterySaveMode = 9
SettingsConst.AutoFightDownFrame = 10
SettingsConst.AllowFriendVisitBackyard = 11
SettingsConst.ShowFriendBackyardVisit = 12
SettingsConst.ShowMyBackyardVisit = 13
SettingsConst.ConfirmOnQuickChangeEquip = 14
SettingsConst.EnableL2dGyro = 15
SettingsConst.ShowProposeNameColor = 16
SettingsConst.DisplayBattleResultPainting = 17
SettingsConst.SaveL2dState = 18
SettingsConst.UseNewMainUI = 19
SettingsConst.NeverSleepInMainUI = 20
SettingsConst.ShowL2dResetInMainScene = 21
SettingsConst.AutoLockNewShip = 22
SettingsConst.NotificationIslandVisiter = 23
SettingsConst.SwitchGraphicApi = 24
SettingsConst.FilterLowEnegyShipInFleet = 25

function SettingsConst:GetConfigSettingsNameKey()
	if pg.settings_other_template[self].type == SettingsConst.TypeServer then
		return tonumber(pg.settings_other_template[self].name)
	else
		return pg.settings_other_template[self].name
	end
end

function SettingsConst:GetConfigSettingsEnable()
	if pg.settings_other_template[self].type == SettingsConst.TypeGraphicApi and not PermissionHelper.IsAndroid() then
		return false
	end

	return switch(self, {
		[SettingsConst.AutoFightBatterySaveMode] = function()
			return not LOCK_BATTERY_SAVEMODE
		end,
		[SettingsConst.AutoFightDownFrame] = function()
			return not LOCK_BATTERY_SAVEMODE
		end,
		[SettingsConst.EnableL2dGyro] = function()
			return not LOCK_L2D_GYRO
		end
	}, function()
		return true
	end)
end

function SettingsConst:GetConfigSettingsActivate()
	if not SettingsConst.GetConfigSettingsEnable(self) then
		return false
	end

	local var_7_0 = pg.settings_other_template[self]
	local var_7_1 = SettingsConst.GetConfigSettingsNameKey(self)
	local var_7_2 = defaultValue(defaultValue(defaultValue(nil, switch(self, {
		[SettingsConst.SwitchGraphicApi] = function()
			return GraphApiHelper.IsUsingVulkan()
		end,
		[SettingsConst.DisplayBattleResultPainting] = function()
			if PlayerPrefs.HasKey("BATTLERESULT_SKIP_DISPAY_PAINTING") then
				PlayerPrefs.SetInt(var_7_1, PlayerPrefs.GetInt("BATTLERESULT_SKIP_DISPAY_PAINTING"))
				PlayerPrefs.DeleteKey("BATTLERESULT_SKIP_DISPAY_PAINTING")
				PlayerPrefs.Save()
			end

			return nil
		end,
		[SettingsConst.AutoFightBatterySaveMode] = function()
			if not pg.BrightnessMgr.GetInstance():IsPermissionGranted() then
				return false
			end

			return nil
		end,
		[SettingsConst.UseNewMainUI] = function()
			local var_11_0 = getProxy(PlayerProxy):getRawData()

			if PlayerPrefs.HasKey("USAGE_NEW_MAINUI" .. var_11_0.id) then
				PlayerPrefs.SetInt("USAGE_NEW_MAINUI", PlayerPrefs.GetInt("USAGE_NEW_MAINUI" .. var_11_0.id))
				PlayerPrefs.DeleteKey("USAGE_NEW_MAINUI" .. var_11_0.id)
				PlayerPrefs.Save()
			end

			return nil
		end
	})), switch(pg.settings_other_template[self].type, {
		[SettingsConst.TypeLocal] = function()
			return PlayerPrefs.GetInt(var_7_1, var_7_0.default) > 0
		end,
		[SettingsConst.TypeServer] = function()
			local var_13_0 = var_7_0.default == 1

			if getProxy(PlayerProxy):getRawData():GetCommonFlag(var_7_1) then
				return not var_13_0
			else
				return var_13_0
			end
		end,
		[SettingsConst.TypeOther] = function()
			return nil
		end,
		[SettingsConst.TypeGraphicApi] = function()
			return nil
		end
	})), pg.settings_other_template[self].default)

	if type(var_7_2) == "number" then
		return var_7_2 > 0
	end

	return var_7_2 == true
end

function SettingsConst:SetConfigSettingsActivate(arg_16_1)
	local var_16_0 = pg.settings_other_template[self]
	local var_16_1 = pg.settings_other_template[self].name

	switch(pg.settings_other_template[self].type, {
		[SettingsConst.TypeLocal] = function()
			PlayerPrefs.SetInt(var_16_1, arg_16_1 and 1 or 0)
			PlayerPrefs.Save()
		end,
		[SettingsConst.TypeServer] = function()
			if arg_16_1 == (var_16_0.default == 1) then
				pg.m02:sendNotification(GAME.CANCEL_COMMON_FLAG, {
					flagID = var_16_1
				})
			else
				pg.m02:sendNotification(GAME.COMMON_FLAG, {
					flagID = var_16_1
				})
			end
		end,
		[SettingsConst.TypeOther] = function()
			return
		end,
		[SettingsConst.TypeGraphicApi] = function()
			return
		end
	})
	switch(self, {
		[SettingsConst.ShowTouchEffect] = function()
			pg.ClickEffectMgr.GetInstance():UpdateTouchEffect()
		end,
		[SettingsConst.SwitchGraphicApi] = function()
			GraphApiHelper.SetForceGraphApi((arg_16_1 or nil) and (GraphApiHelper.Api.Force_Vulkan or GraphApiHelper.Api.Force_OpenGLES))
			Application.Quit()
		end
	})
end

SettingsConst.OtherSettingsDefaultValue = {
	setFlagRandom = 0,
	collection_Help = 0,
	maxLevelHelp = 0,
	setFlagShip = 0,
	main_scene_word_toggle = 1,
	setFlagShipforskinatlas = 0,
	ShipSkinBGM = 1
}

function SettingsConst:GetOtherSettingsActivate()
	return PlayerPrefs.GetInt(self, SettingsConst.OtherSettingsDefaultValue[self]) > 0
end

function SettingsConst:SetOtherSettingsActivate(arg_24_1)
	PlayerPrefs.SetInt(self, arg_24_1 and 1 or 0)
	PlayerPrefs.Save()
end

return SettingsConst
