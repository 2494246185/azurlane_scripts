local SettingsProxy = class("SettingsProxy", pm.Proxy)

function SettingsProxy:onRegister()
	self._screenRatio = PlayerPrefs.GetFloat("SetScreenRatio", ADAPT_TARGET)
	NotchAdapt.CheckNotchRatio = self._screenRatio
	self._nextTipActBossTime = PlayerPrefs.GetInt("ActBossTipLastTime", 0)

	if GetZeroTime() <= self._nextTipActBossTime then
		self.nextTipActBossExchangeTicket = PlayerPrefs.GetInt("ActBossTip", 0)
	end

	self:resetEquipSceneIndex()

	self.lastRequestVersionTime = nil
	self.newVersionKickFlag = nil
	self.worldBossFlag = {}
	self.worldFlag = {}
end

function SettingsProxy:SetWorldBossFlag(arg_2_1, arg_2_2)
	if self.worldBossFlag[arg_2_1] ~= arg_2_2 then
		self.worldBossFlag[arg_2_1] = arg_2_2

		PlayerPrefs.SetInt("worldBossFlag" .. arg_2_1, arg_2_2 and 1 or 0)
		PlayerPrefs.Save()
	end
end

function SettingsProxy:GetWorldBossFlag(arg_3_1)
	self.worldBossFlag[arg_3_1] = self.worldBossFlag[arg_3_1] or PlayerPrefs.GetInt("worldBossFlag" .. arg_3_1, 1) > 0

	return self.worldBossFlag[arg_3_1]
end

function SettingsProxy:SetWorldFlag(arg_4_1, arg_4_2)
	if self.worldFlag[arg_4_1] ~= arg_4_2 then
		self.worldFlag[arg_4_1] = arg_4_2

		PlayerPrefs.SetInt("world_flag_" .. arg_4_1, arg_4_2 and 1 or 0)
		PlayerPrefs.Save()
	end
end

function SettingsProxy:GetWorldFlag(arg_5_1)
	self.worldFlag[arg_5_1] = self.worldFlag[arg_5_1] or PlayerPrefs.GetInt("world_flag_" .. arg_5_1, 0) > 0

	return self.worldFlag[arg_5_1]
end

function SettingsProxy:GetDockYardLockBtnFlag()
	self.dockYardLockFlag = self.dockYardLockFlag or PlayerPrefs.GetInt("DockYardLockFlag" .. getProxy(PlayerProxy):getRawData().id, 0) > 0

	return self.dockYardLockFlag
end

function SettingsProxy:SetDockYardLockBtnFlag(arg_7_1)
	if self.dockYardLockFlag ~= arg_7_1 then
		PlayerPrefs.SetInt("DockYardLockFlag" .. getProxy(PlayerProxy):getRawData().id, arg_7_1 and 1 or 0)
		PlayerPrefs.Save()

		self.dockYardLockFlag = arg_7_1
	end
end

function SettingsProxy:GetDockYardLevelBtnFlag()
	self.dockYardLevelFlag = self.dockYardLevelFlag or PlayerPrefs.GetInt("DockYardLevelFlag" .. getProxy(PlayerProxy):getRawData().id, 0) > 0

	return self.dockYardLevelFlag
end

function SettingsProxy:SetDockYardLevelBtnFlag(arg_9_1)
	if self.dockYardLevelFlag ~= arg_9_1 then
		PlayerPrefs.SetInt("DockYardLevelFlag" .. getProxy(PlayerProxy):getRawData().id, arg_9_1 and 1 or 0)
		PlayerPrefs.Save()

		self.dockYardLevelFlag = arg_9_1
	end
end

function SettingsProxy:IsShowCollectionHelp()
	return SettingsConst.GetOtherSettingsActivate("collection_Help")
end

function SettingsProxy:SetCollectionHelpFlag(arg_11_1)
	if self:IsShowCollectionHelp() ~= arg_11_1 then
		SettingsConst.SetOtherSettingsActivate("collection_Help", arg_11_1)
	end
end

function SettingsProxy:IsBGMEnable()
	return SettingsConst.GetOtherSettingsActivate("ShipSkinBGM")
end

function SettingsProxy:SetBgmFlag(arg_13_1)
	if self:IsBGMEnable() ~= arg_13_1 then
		SettingsConst.SetOtherSettingsActivate("ShipSkinBGM", arg_13_1)
	end
end

function SettingsProxy:IsEnableMainMusicPlayer()
	return true
end

function SettingsProxy:getSkinPosSetting(arg_15_1)
	local var_15_0 = arg_15_1:GetRecordPosKey()
	local var_15_1 = self:GetCurrMainUIStyleKeyForSkinShop()

	if PlayerPrefs.HasKey(var_15_1 .. tostring(var_15_0) .. "_scale") then
		return PlayerPrefs.GetFloat(var_15_1 .. tostring(var_15_0) .. "_x", 0), PlayerPrefs.GetFloat(var_15_1 .. tostring(var_15_0) .. "_y", 0), (PlayerPrefs.GetFloat(var_15_1 .. tostring(var_15_0) .. "_scale", 1))
	else
		return nil
	end
end

function SettingsProxy:setSkinPosSetting(arg_16_1, arg_16_2, arg_16_3, arg_16_4)
	local var_16_0 = arg_16_1:GetRecordPosKey()
	local var_16_1 = self:GetCurrMainUIStyleKeyForSkinShop()

	PlayerPrefs.SetFloat(var_16_1 .. tostring(var_16_0) .. "_x", arg_16_2)
	PlayerPrefs.SetFloat(var_16_1 .. tostring(var_16_0) .. "_y", arg_16_3)
	PlayerPrefs.SetFloat(var_16_1 .. tostring(var_16_0) .. "_scale", arg_16_4)
	PlayerPrefs.Save()
end

function SettingsProxy:setSkinScaleSetting(arg_17_1, arg_17_2, arg_17_3, arg_17_4)
	local var_17_0 = arg_17_1:GetRecordPosKey()
	local var_17_1 = tostring(var_17_0) .. arg_17_2 .. "_" .. arg_17_3 .. "_part_scale"

	PlayerPrefs.SetFloat(tostring(var_17_0) .. arg_17_2 .. "_" .. arg_17_3 .. "_part_scale", arg_17_4)
end

function SettingsProxy:getSkinScaleSetting(arg_18_1, arg_18_2, arg_18_3)
	local var_18_0
	local var_18_1 = tostring((arg_18_1:GetRecordPosKey())) .. arg_18_2 .. "_" .. arg_18_3 .. "_part_scale"

	if PlayerPrefs.HasKey(var_18_1) then
		var_18_0 = PlayerPrefs.GetFloat(var_18_1, 1)
	else
		return 1
	end

	return var_18_0
end

function SettingsProxy:GetCurrMainUIStyleKeyForSkinShop()
	local var_19_0 = self:GetMainSceneThemeStyle()

	if var_19_0 == NewMainScene.THEME_CLASSIC then
		return ""
	else
		return var_19_0
	end
end

function SettingsProxy:resetSkinPosSetting(arg_20_1)
	local var_20_0 = arg_20_1:GetRecordPosKey()

	PlayerPrefs.DeleteKey(tostring(var_20_0) .. "_x")
	PlayerPrefs.DeleteKey(tostring(var_20_0) .. "_y")
	PlayerPrefs.DeleteKey(tostring(var_20_0) .. "_scale")
	PlayerPrefs.Save()
end

function SettingsProxy:getCharacterSetting(arg_21_1, arg_21_2)
	return PlayerPrefs.GetInt(tostring(arg_21_1) .. "_" .. arg_21_2, 1) > 0
end

function SettingsProxy:setCharacterSetting(arg_22_1, arg_22_2, arg_22_3)
	PlayerPrefs.SetInt(tostring(arg_22_1) .. "_" .. arg_22_2, arg_22_3 and 1 or 0)
	PlayerPrefs.Save()
end

function SettingsProxy:getCurrentSecretaryIndex()
	local var_23_0 = PlayerPrefs.GetInt("currentSecretaryIndex", 1)

	if var_23_0 > PlayerVitaeShipsPage.GetAllUnlockSlotCnt() then
		self:setCurrentSecretaryIndex(1)

		return 1
	else
		return PlayerVitaeShipsPage.GetSlotIndexList()[var_23_0]
	end
end

function SettingsProxy:rotateCurrentSecretaryIndex()
	local function var_24_0()
		local var_26_0 = getProxy(PlayerProxy):getRawData():ExistCgChar()

		if var_26_0 then
			var_26_0 = getProxy(SettingsProxy):GetFlagCgShipDisplayMode() ~= FlAG_SHIP_DISPLAY_NO_CG
		end

		return var_26_0
	end

	local var_24_1 = PlayerPrefs.GetInt("currentSecretaryIndex", 1)
	local var_24_2, var_24_3 = PlayerVitaeShipsPage.GetSlotMaxCnt()

	self:setCurrentSecretaryIndex((var_24_3 + ((function()
		local var_25_0 = getProxy(PlayerProxy):getRawData():ExistEducateChar()

		if var_25_0 then
			var_25_0 = getProxy(SettingsProxy):GetFlagShipDisplayMode() ~= FlAG_SHIP_DISPLAY_NO_EDUCATECHAR
		end

		return var_25_0
	end)() and 1 or 0) + (var_24_0() and 1 or 0) < var_24_1 + 1 or nil) and 1)
	pg.m02:sendNotification(GAME.ROTATE_PAINTING_INDEX)
end

function SettingsProxy:setCurrentSecretaryIndex(arg_27_1)
	PlayerPrefs.SetInt("currentSecretaryIndex", arg_27_1)
	PlayerPrefs.Save()
end

function SettingsProxy:SetFlagShip(arg_28_1)
	if self:GetSetFlagShip() ~= arg_28_1 then
		SettingsConst.SetOtherSettingsActivate("setFlagShip", arg_28_1)
	end
end

function SettingsProxy:GetSetFlagShip()
	return SettingsConst.GetOtherSettingsActivate("setFlagShip")
end

function SettingsProxy:SetFlagShipForSkinAtlas(arg_30_1)
	if self:GetSetFlagShipForSkinAtlas() ~= arg_30_1 then
		SettingsConst.SetOtherSettingsActivate("setFlagShipforskinatlas", arg_30_1)
	end
end

function SettingsProxy:GetSetFlagShipForSkinAtlas()
	return SettingsConst.GetOtherSettingsActivate("setFlagShipforskinatlas")
end

function SettingsProxy:SetFlagRandom(arg_32_1)
	if self:GetFlagRandom() ~= arg_32_1 then
		SettingsConst.SetOtherSettingsActivate("setFlagRandom", arg_32_1)
	end
end

function SettingsProxy:GetFlagRandom()
	return SettingsConst.GetOtherSettingsActivate("setFlagRandom")
end

function SettingsProxy:CheckNeedUserAgreement()
	if PLATFORM_CODE == PLATFORM_KR then
		return false
	elseif PLATFORM_CODE == PLATFORM_CH then
		return false
	elseif PLATFORM_CODE == PLATFORM_JP then
		return false
	else
		return self:GetUserAgreementFlag() > PlayerPrefs.GetInt("userAgreement", 0)
	end
end

function SettingsProxy:GetUserAgreementFlag()
	return (PLATFORM_CODE == PLATFORM_CHT or nil) and USER_AGREEMENT_FLAG_TW
end

function SettingsProxy:SetUserAgreement()
	if self:CheckNeedUserAgreement() then
		PlayerPrefs.SetInt("userAgreement", (self:GetUserAgreementFlag()))
		PlayerPrefs.Save()
	end
end

function SettingsProxy:setEquipSceneIndex(arg_37_1)
	self._equipSceneIndex = arg_37_1
end

function SettingsProxy:getEquipSceneIndex()
	return self._equipSceneIndex
end

function SettingsProxy:resetEquipSceneIndex()
	self._equipSceneIndex = StoreHouseConst.WARP_TO_MATERIAL
end

function SettingsProxy:setActivityLayerIndex(arg_40_1)
	self._activityLayerIndex = arg_40_1
end

function SettingsProxy:getActivityLayerIndex()
	return self._activityLayerIndex
end

function SettingsProxy:resetActivityLayerIndex()
	self._activityLayerIndex = 1
end

function SettingsProxy:setBackyardRemind()
	local var_43_0 = tostring(GetZeroTime())

	if PlayerPrefs.GetString("backyardRemind", "") ~= var_43_0 then
		PlayerPrefs.SetString("backyardRemind", var_43_0)
		PlayerPrefs.Save()
	end
end

function SettingsProxy:getBackyardRemind()
	local var_44_0 = PlayerPrefs.GetString("backyardRemind", "")

	if noEmptyStr(var_44_0) then
		return tonumber(var_44_0)
	else
		return 0
	end
end

function SettingsProxy:getMaxLevelHelp()
	return SettingsConst.GetOtherSettingsActivate("maxLevelHelp")
end

function SettingsProxy:setMaxLevelHelp(arg_46_1)
	if self:getMaxLevelHelp() ~= arg_46_1 then
		SettingsConst.SetOtherSettingsActivate("maxLevelHelp", arg_46_1)
	end
end

function SettingsProxy:setStopBuildSpeedupRemind()
	self.isStopBuildSpeedupReamind = true
end

function SettingsProxy:getStopBuildSpeedupRemind()
	return self.isStopBuildSpeedupReamind
end

function SettingsProxy:checkReadHelp(arg_49_1)
	if not getProxy(PlayerProxy):getData() then
		return true
	end

	if arg_49_1 == "help_backyard" then
		return true
	elseif pg.SeriesGuideMgr.GetInstance():isEnd() then
		local var_49_0 = PlayerPrefs.GetInt(arg_49_1, 0)

		return PlayerPrefs.GetInt(arg_49_1, 0) > 0
	end

	return true
end

function SettingsProxy:recordReadHelp(arg_50_1)
	PlayerPrefs.SetInt(arg_50_1, 1)
	PlayerPrefs.Save()
end

function SettingsProxy:clearAllReadHelp()
	PlayerPrefs.DeleteKey("tactics_lesson_system_introduce")
	PlayerPrefs.DeleteKey("help_shipinfo_equip")
	PlayerPrefs.DeleteKey("help_shipinfo_detail")
	PlayerPrefs.DeleteKey("help_shipinfo_intensify")
	PlayerPrefs.DeleteKey("help_shipinfo_upgrate")
	PlayerPrefs.DeleteKey("help_backyard")
	PlayerPrefs.DeleteKey("has_entered_class")
	PlayerPrefs.DeleteKey("help_commander_info")
	PlayerPrefs.DeleteKey("help_commander_play")
	PlayerPrefs.DeleteKey("help_commander_ability")
	PlayerPrefs.DeleteKey("loveactivity_help_tips")
end

function SettingsProxy:setAutoBattleTip()
	PlayerPrefs.SetInt("AutoBattleTip", (GetZeroTime()))
	PlayerPrefs.Save()
end

function SettingsProxy:IsShowStickInCombat()
	return PlayerPrefs.GetInt("combat_ui_always_show_stick", 0) > 0
end

function SettingsProxy:SetShowStickInCombat(arg_54_1)
	PlayerPrefs.SetInt("combat_ui_always_show_stick", arg_54_1 and 1 or 0)
	PlayerPrefs.Save()
end

function SettingsProxy:isTipAutoBattle()
	return pg.TimeMgr.GetInstance():GetServerTime() > PlayerPrefs.GetInt("AutoBattleTip", 0)
end

function SettingsProxy:setActBossExchangeTicketTip(arg_56_1)
	if self.nextTipActBossExchangeTicket == arg_56_1 then
		return
	end

	self.nextTipActBossExchangeTicket = arg_56_1

	local var_56_0 = GetZeroTime()

	if var_56_0 > self._nextTipActBossTime then
		self._nextTipActBossTime = var_56_0

		PlayerPrefs.SetInt("ActBossTipLastTime", var_56_0)
	end

	PlayerPrefs.SetInt("ActBossTip", arg_56_1)
	PlayerPrefs.Save()
end

function SettingsProxy:isTipActBossExchangeTicket()
	if pg.TimeMgr.GetInstance():GetServerTime() > self._nextTipActBossTime then
		return nil
	end

	return self.nextTipActBossExchangeTicket
end

function SettingsProxy:SetScreenRatio(arg_58_1)
	if self._screenRatio ~= arg_58_1 then
		self._screenRatio = arg_58_1

		PlayerPrefs.SetFloat("SetScreenRatio", arg_58_1)
		PlayerPrefs.Save()
	end
end

function SettingsProxy:GetScreenRatio()
	return self._screenRatio
end

function SettingsProxy:CheckLargeScreen()
	return Screen.width / Screen.height > 2
end

function SettingsProxy:IsShowBeatMonseterNianCurtain()
	return pg.TimeMgr.GetInstance():GetServerTime() > tonumber(PlayerPrefs.GetString("HitMonsterNianLayer2020" .. getProxy(PlayerProxy):getRawData().id, "0"))
end

function SettingsProxy:SetBeatMonseterNianFlag()
	PlayerPrefs.SetString("HitMonsterNianLayer2020" .. getProxy(PlayerProxy):getRawData().id, GetZeroTime())
	PlayerPrefs.Save()
end

function SettingsProxy:ShouldShowEventActHelp()
	self.actEventFlag = self.actEventFlag or PlayerPrefs.GetInt("event_act_help1" .. getProxy(PlayerProxy):getRawData().id, 0) > 0

	return not self.actEventFlag
end

function SettingsProxy:MarkEventActHelpFlag()
	if not self.actEventFlag then
		self.actEventFlag = true

		PlayerPrefs.SetInt("event_act_help1" .. getProxy(PlayerProxy):getRawData().id, 1)
		PlayerPrefs.Save()
	end
end

function SettingsProxy:SetStorySpeed(arg_65_1)
	self.storySpeed = arg_65_1

	PlayerPrefs.SetInt("story_speed_flag" .. (getProxy(PlayerProxy) and getProxy(PlayerProxy):getRawData().id or 1), arg_65_1)
	PlayerPrefs.Save()
end

function SettingsProxy:GetStorySpeed()
	self.storySpeed = self.storySpeed or PlayerPrefs.GetInt("story_speed_flag" .. (getProxy(PlayerProxy) and getProxy(PlayerProxy):getRawData().id or 1), 0)

	return self.storySpeed
end

function SettingsProxy:GetStoryAutoPlayFlag()
	return PlayerPrefs.GetInt("story_autoplay_flag", 0) > 0
end

function SettingsProxy:SetStoryAutoPlayFlag(arg_68_1)
	if self:GetStoryAutoPlayFlag() ~= arg_68_1 then
		PlayerPrefs.SetInt("story_autoplay_flag", arg_68_1)
		PlayerPrefs.Save()
	end
end

function SettingsProxy:GetPaintingDownloadPrefs()
	return PlayerPrefs.GetInt("Painting_Download_Prefs", 0)
end

function SettingsProxy:SetPaintingDownloadPrefs(arg_70_1)
	PlayerPrefs.SetInt("Painting_Download_Prefs", arg_70_1)
end

function SettingsProxy:ShouldShipMainSceneWord()
	return SettingsConst.GetOtherSettingsActivate("main_scene_word_toggle")
end

function SettingsProxy:SaveMainSceneWordFlag(arg_72_1)
	if self:ShouldShipMainSceneWord() ~= arg_72_1 then
		SettingsConst.SetOtherSettingsActivate("main_scene_word_toggle", arg_72_1)
	end
end

function SettingsProxy:RecordFrameRate()
	self.originalFrameRate = self.originalFrameRate or Application.targetFrameRate
end

function SettingsProxy:RestoreFrameRate()
	if self.originalFrameRate then
		Application.targetFrameRate = self.originalFrameRate
		self.originalFrameRate = nil
	end
end

function SettingsProxy:ResetTimeLimitSkinShopTip()
	self.isTipLimitSkinShop = PlayerPrefs.GetInt("tipLimitSkinShopTime_", 0) <= pg.TimeMgr.GetInstance():GetServerTime()

	if self.isTipLimitSkinShop then
		self.nextTipLimitSkinShopTime = GetZeroTime()
	end
end

function SettingsProxy:ShouldTipTimeLimitSkinShop()
	return self.isTipLimitSkinShop
end

function SettingsProxy:SetNextTipTimeLimitSkinShop()
	if self.isTipLimitSkinShop and self.nextTipLimitSkinShopTime then
		PlayerPrefs.SetInt("tipLimitSkinShopTime_", self.nextTipLimitSkinShopTime)
		PlayerPrefs.Save()

		self.nextTipLimitSkinShopTime = nil
		self.isTipLimitSkinShop = false
	end
end

function SettingsProxy:WorldBossProgressTipFlag(arg_78_1)
	if self.WorldBossProgressTipValue ~= arg_78_1 then
		self.WorldBossProgressTipValue = arg_78_1

		PlayerPrefs.SetString("_WorldBossProgressTipFlag_", arg_78_1)
		PlayerPrefs.Save()
	end
end

function SettingsProxy:GetWorldBossProgressTipFlag()
	if not self.WorldBossProgressTipValue then
		local var_79_0 = PlayerPrefs.GetString("_WorldBossProgressTipFlag_", pg.gameset.joint_boss_ticket.description[1] .. "&" .. pg.gameset.joint_boss_ticket.description[1] + pg.gameset.joint_boss_ticket.description[2])

		self.WorldBossProgressTipValue = var_79_0

		return var_79_0
	else
		return self.WorldBossProgressTipValue
	end
end

function SettingsProxy:GetWorldBossProgressTipTable()
	local var_80_0 = self:GetWorldBossProgressTipFlag()

	if not var_80_0 or var_80_0 == "" then
		return {}
	end

	return string.split(var_80_0, "&")
end

function SettingsProxy:GetChatFlag()
	if not self.chatFlag then
		local var_81_0 = {
			ChatConst.ChannelWorld,
			ChatConst.ChannelPublic,
			ChatConst.ChannelFriend
		}

		if getProxy(GuildProxy):getRawData() then
			table.insert(var_81_0, ChatConst.ChannelGuild)
		end

		self.chatFlag = PlayerPrefs.GetInt("chat__setting", IndexConst.Flags2Bits(var_81_0))
	end

	return self.chatFlag
end

function SettingsProxy:SetChatFlag(arg_82_1)
	if self.chatFlag ~= arg_82_1 then
		self.chatFlag = arg_82_1

		PlayerPrefs.SetInt("chat__setting", arg_82_1)
		PlayerPrefs.Save()
	end
end

function SettingsProxy.IsShowActivityMapSPTip()
	return pg.TimeMgr.GetInstance():GetServerTime() > PlayerPrefs.GetInt("ActivityMapSPTip" .. getProxy(PlayerProxy):getRawData().id, 0)
end

function SettingsProxy.SetActivityMapSPTip()
	PlayerPrefs.SetInt("ActivityMapSPTip" .. getProxy(PlayerProxy):getRawData().id, GetZeroTime())
	PlayerPrefs.Save()
end

function SettingsProxy:IsTipNewTheme()
	local var_85_0 = pg.backyard_theme_template.all[#pg.backyard_theme_template.all]
	local var_85_1 = pg.furniture_shop_template[pg.backyard_theme_template[var_85_0].ids[1]]
	local var_85_2

	if pg.furniture_shop_template[pg.backyard_theme_template[var_85_0].ids[1]] then
		::label_85_0::

		if var_85_1.new == 1 then
			var_85_2 = pg.TimeMgr.GetInstance():inTime(var_85_1.time)

			if var_85_2 then
				var_85_2 = PlayerPrefs.GetInt(getProxy(PlayerProxy):getRawData().id .. "IsTipNewTheme" .. var_85_0, 0) == 0
			end
		else
			var_85_2 = false
		end
	else
		var_85_2 = true
	end

	self.lastThemeId = var_85_2 and var_85_0 or nil

	return self.lastThemeId ~= nil
end

function SettingsProxy:UpdateNewThemeValue()
	if self.lastThemeId then
		PlayerPrefs.SetInt(getProxy(PlayerProxy):getRawData().id .. "IsTipNewTheme" .. self.lastThemeId, 1)
		PlayerPrefs.Save()
	end
end

function SettingsProxy:GetNewGemFurnitureLocalCache()
	if not self.cacheGemFuruitures then
		self.cacheGemFuruitures = {}

		local var_87_0 = PlayerPrefs.GetString(getProxy(PlayerProxy):getRawData().id .. "IsTipNewGenFurniture")

		if var_87_0 ~= "" then
			for iter_87_0, iter_87_1 in ipairs((string.split(var_87_0, "#"))) do
				self.cacheGemFuruitures[tonumber(iter_87_1)] = true
			end
		end
	end

	return self.cacheGemFuruitures
end

function SettingsProxy:IsTipNewGemFurniture()
	local var_88_0 = self:GetNewGemFurnitureLocalCache()
	local var_88_1 = getProxy(DormProxy):GetTag7Furnitures()

	self.newGemFurniture = _.any(var_88_1, function(arg_89_0)
		return pg.furniture_shop_template[arg_89_0].new == 1 and not var_88_0[arg_89_0]
	end) and var_88_1 or nil

	return self.newGemFurniture ~= nil
end

function SettingsProxy:UpdateNewGemFurnitureValue()
	if self.newGemFurniture then
		for iter_90_0, iter_90_1 in pairs(self.newGemFurniture) do
			self.cacheGemFuruitures[iter_90_1] = true
		end

		PlayerPrefs.SetString(getProxy(PlayerProxy):getRawData().id .. "IsTipNewGenFurniture", (table.concat(self.newGemFurniture, "#")))
		PlayerPrefs.Save()
	end
end

function SettingsProxy:GetRandomFlagShipList()
	if self.randomFlagShipList then
		return self.randomFlagShipList
	end

	local var_91_0 = PlayerPrefs.GetString("RandomFlagShipList" .. getProxy(PlayerProxy):getRawData().id, "")

	self.randomFlagShipList = var_91_0 == "" and {} or string.split(var_91_0, "#")

	return self.randomFlagShipList
end

function SettingsProxy:IsRandomFlagShip(arg_92_1)
	if not self.randomFlagShipMap then
		self.randomFlagShipMap = {}

		for iter_92_0, iter_92_1 in ipairs(self:GetRandomFlagShipList()) do
			self.randomFlagShipMap[iter_92_1] = true
		end
	end

	return self.randomFlagShipMap[arg_92_1] == true
end

function SettingsProxy:IsOpenRandomFlagShip()
	local var_93_0 = self:GetRandomFlagShipList()
	local var_93_1 = getProxy(BayProxy)

	return #var_93_0 > 0 and _.any(var_93_0, function(arg_94_0)
		local var_94_0, var_94_1 = ShipPhantom.UnpackMark(arg_94_0)

		return var_93_1:RawGetShipById(var_94_0) ~= nil
	end)
end

function SettingsProxy:UpdateRandomFlagShipList(arg_95_1)
	self.randomFlagShipMap = nil
	self.randomFlagShipList = arg_95_1

	for iter_95_0, iter_95_1 in ipairs(arg_95_1) do
		local var_95_0 = getProxy(BayProxy):GetShipPhantom(iter_95_1)

		if var_95_0 and var_95_0.phantomId > 0 then
			pg.GameTrackerMgr.GetInstance():Record(GameTrackerBuilder.BuildPhantom(var_95_0:getSkinId()))
		end
	end

	PlayerPrefs.SetString("RandomFlagShipList" .. getProxy(PlayerProxy):getRawData().id, (table.concat(arg_95_1, "#")))
	PlayerPrefs.Save()
end

function SettingsProxy:GetPrevRandomFlagShipTime()
	if self.prevRandomFlagShipTime then
		return self.prevRandomFlagShipTime
	end

	self.prevRandomFlagShipTime = PlayerPrefs.GetInt("RandomFlagShipTime" .. getProxy(PlayerProxy):getRawData().id, 0)

	return self.prevRandomFlagShipTime
end

function SettingsProxy:SetPrevRandomFlagShipTime(arg_97_1)
	if self.prevRandomFlagShipTime == arg_97_1 then
		return
	end

	self.prevRandomFlagShipTime = arg_97_1

	PlayerPrefs.SetInt("RandomFlagShipTime" .. getProxy(PlayerProxy):getRawData().id, arg_97_1)
	PlayerPrefs.Save()
end

function SettingsProxy:GetFlagShipDisplayMode()
	self.flagShipDisplayMode = self.flagShipDisplayMode or PlayerPrefs.GetInt("flag-ship-display-mode" .. getProxy(PlayerProxy):getRawData().id, FlAG_SHIP_DISPLAY_ALL)

	return self.flagShipDisplayMode
end

function SettingsProxy:SetFlagShipDisplayMode(arg_99_1)
	if self.flagShipDisplayMode ~= arg_99_1 then
		self.flagShipDisplayMode = arg_99_1

		PlayerPrefs.SetInt("flag-ship-display-mode" .. getProxy(PlayerProxy):getRawData().id, arg_99_1)
		PlayerPrefs.Save()

		if arg_99_1 == FlAG_SHIP_DISPLAY_ONLY_EDUCATECHAR then
			self:SetFlagCgShipDisplayMode(FlAG_SHIP_DISPLAY_NO_CG)
		end

		if arg_99_1 == FlAG_SHIP_DISPLAY_ALL and self:GetFlagCgShipDisplayMode() == FlAG_SHIP_DISPLAY_ONLY_CG then
			self:SetFlagCgShipDisplayMode(FlAG_SHIP_DISPLAY_ALL_CG)
		end
	end
end

function SettingsProxy:SetFlagCgShipDisplayMode(arg_100_1)
	if self.flagCgShipDisplayMode ~= arg_100_1 then
		self.flagCgShipDisplayMode = arg_100_1

		PlayerPrefs.SetInt("flag-cg-ship-display-mode" .. getProxy(PlayerProxy):getRawData().id, arg_100_1)
		PlayerPrefs.Save()

		if arg_100_1 == FlAG_SHIP_DISPLAY_ONLY_CG then
			self:SetFlagShipDisplayMode(FlAG_SHIP_DISPLAY_NO_EDUCATECHAR)
		end

		if arg_100_1 == FlAG_SHIP_DISPLAY_ALL_CG and self:GetFlagShipDisplayMode() == FlAG_SHIP_DISPLAY_ONLY_EDUCATECHAR then
			self:SetFlagShipDisplayMode(FlAG_SHIP_DISPLAY_ALL)
		end
	end
end

function SettingsProxy:GetFlagCgShipDisplayMode()
	self.flagCgShipDisplayMode = self.flagCgShipDisplayMode or PlayerPrefs.GetInt("flag-cg-ship-display-mode" .. getProxy(PlayerProxy):getRawData().id, FlAG_SHIP_DISPLAY_ALL_CG)

	return self.flagCgShipDisplayMode
end

function SettingsProxy:RecordContinuousOperationAutoSubStatus(arg_102_1)
	if arg_102_1 then
		return
	end

	PlayerPrefs.SetInt("AutoBotCOFlag" .. getProxy(PlayerProxy):getRawData().id, 1)
	PlayerPrefs.Save()
end

function SettingsProxy:ResetContinuousOperationAutoSub()
	local var_103_0 = getProxy(PlayerProxy):getRawData().id

	if PlayerPrefs.GetInt("AutoBotCOFlag" .. var_103_0, 0) == 0 then
		return
	end

	pg.m02:sendNotification(GAME.AUTO_SUB, {
		isActiveSub = true,
		system = SYSTEM_ACT_BOSS
	})
	PlayerPrefs.SetInt("AutoBotCOFlag" .. var_103_0, 0)
	PlayerPrefs.Save()
end

function SettingsProxy:SetWorkbenchDailyTip()
	PlayerPrefs.SetInt("WorkbenchDailyTip" .. getProxy(PlayerProxy):getRawData().id, (GetZeroTime()))
	PlayerPrefs.Save()
end

function SettingsProxy:IsTipWorkbenchDaily()
	return pg.TimeMgr.GetInstance():GetServerTime() > PlayerPrefs.GetInt("WorkbenchDailyTip" .. getProxy(PlayerProxy):getRawData().id, 0)
end

function SettingsProxy:IsDisplayCommanderCatCustomName()
	self.customFlag = self.customFlag or PlayerPrefs.GetInt("DisplayCommanderCatCustomName" .. getProxy(PlayerProxy):getRawData().id, 0) == 0

	return self.customFlag
end

function SettingsProxy:SetDisplayCommanderCatCustomName(arg_107_1)
	if arg_107_1 == self.customFlag then
		return
	end

	self.customFlag = arg_107_1

	PlayerPrefs.SetInt("DisplayCommanderCatCustomName" .. getProxy(PlayerProxy):getRawData().id, self.customFlag and 0 or 1)
	PlayerPrefs.Save()
end

function SettingsProxy:GetCommanderQuicklyToolRarityConfig()
	self.quicklyToolRarityConfig = self.quicklyToolRarityConfig or _.map(string.split(PlayerPrefs.GetString("CommanderQuicklyToolRarityConfig" .. getProxy(PlayerProxy):getRawData().id, "1#1#1"), "#"), function(arg_109_0)
		return tonumber(arg_109_0) == 1
	end)

	return self.quicklyToolRarityConfig
end

function SettingsProxy:SaveCommanderQuicklyToolRarityConfig(arg_110_1)
	local var_110_0 = false

	for iter_110_0, iter_110_1 in ipairs(self.quicklyToolRarityConfig) do
		if arg_110_1[iter_110_0] ~= iter_110_1 then
			var_110_0 = true

			break
		end
	end

	if var_110_0 then
		self.quicklyToolRarityConfig = arg_110_1

		PlayerPrefs.SetString("CommanderQuicklyToolRarityConfig" .. getProxy(PlayerProxy):getRawData().id, (table.concat(_.map(self.quicklyToolRarityConfig, function(arg_111_0)
			return arg_111_0 and "1" or "0"
		end), "#")))
		PlayerPrefs.Save()
	end
end

function SettingsProxy:GetCommanderLockFlagRarityConfig()
	self.lockFlagRarityConfig = self.lockFlagRarityConfig or _.map(string.split(PlayerPrefs.GetString("CommanderLockFlagRarityConfig_" .. getProxy(PlayerProxy):getRawData().id, "1#0#0"), "#"), function(arg_113_0)
		return tonumber(arg_113_0) == 1
	end)

	return self.lockFlagRarityConfig
end

function SettingsProxy:SaveCommanderLockFlagRarityConfig(arg_114_1)
	local var_114_0 = false

	for iter_114_0, iter_114_1 in ipairs(self.lockFlagRarityConfig) do
		if arg_114_1[iter_114_0] ~= iter_114_1 then
			var_114_0 = true

			break
		end
	end

	if var_114_0 then
		self.lockFlagRarityConfig = arg_114_1

		PlayerPrefs.SetString("CommanderLockFlagRarityConfig_" .. getProxy(PlayerProxy):getRawData().id, (table.concat(_.map(self.lockFlagRarityConfig, function(arg_115_0)
			return arg_115_0 and "1" or "0"
		end), "#")))
		PlayerPrefs.Save()
	end
end

function SettingsProxy:GetCommanderLockFlagTalentConfig()
	if not self.lockFlagTalentConfig then
		local var_116_0 = PlayerPrefs.GetString("CommanderLockFlagTalentConfig" .. getProxy(PlayerProxy):getRawData().id, "")
		local var_116_1 = {}

		if var_116_0 == "" then
			for iter_116_0, iter_116_1 in ipairs(CommanderCatUtil.GetAllTalentNames()) do
				var_116_1[iter_116_1.id] = true
			end
		else
			for iter_116_2, iter_116_3 in ipairs(string.split(var_116_0, "#")) do
				local var_116_2 = string.split(iter_116_3, "*")

				if #var_116_2 == 2 then
					var_116_1[tonumber(var_116_2[1])] = tonumber(var_116_2[2]) == 1
				end
			end
		end

		self.lockFlagTalentConfig = var_116_1
	end

	return self.lockFlagTalentConfig
end

function SettingsProxy:SaveCommanderLockFlagTalentConfig(arg_117_1)
	self.lockFlagTalentConfig = arg_117_1

	local var_117_0 = {}

	for iter_117_0, iter_117_1 in pairs(arg_117_1) do
		table.insert(var_117_0, iter_117_0 .. "*" .. (iter_117_1 and "1" or "0"))
	end

	PlayerPrefs.SetString("CommanderLockFlagTalentConfig" .. getProxy(PlayerProxy):getRawData().id, (table.concat(var_117_0, "#")))
	PlayerPrefs.Save()
end

function SettingsProxy:GetMainPaintingVariantFlag(arg_118_1)
	self.mainPaintingVariantFlag = self.mainPaintingVariantFlag or {}
	self.mainPaintingVariantFlag[arg_118_1] = self.mainPaintingVariantFlag[arg_118_1] or PlayerPrefs.GetInt(arg_118_1 .. "_mainMeshImagePainting_ex_" .. getProxy(PlayerProxy):getRawData().id, 0)

	return self.mainPaintingVariantFlag[arg_118_1]
end

function SettingsProxy:SwitchMainPaintingVariantFlag(arg_119_1)
	local var_119_0 = 1 - self:GetMainPaintingVariantFlag(arg_119_1)

	self.mainPaintingVariantFlag[arg_119_1] = var_119_0

	PlayerPrefs.SetInt(arg_119_1 .. "_mainMeshImagePainting_ex_" .. getProxy(PlayerProxy):getRawData().id, var_119_0)
	PlayerPrefs.Save()
end

function SettingsProxy:IsTipDay(arg_120_1, arg_120_2, arg_120_3)
	return PlayerPrefs.GetInt(getProxy(PlayerProxy):getRawData().id .. "educate_char_" .. arg_120_1 .. arg_120_2 .. arg_120_3, 0) == 1
end

function SettingsProxy:RecordTipDay(arg_121_1, arg_121_2, arg_121_3)
	PlayerPrefs.SetInt(getProxy(PlayerProxy):getRawData().id .. "educate_char_" .. arg_121_1 .. arg_121_2 .. arg_121_3, 1)
	PlayerPrefs.Save()
end

function SettingsProxy:UpdateEducateCharTip(arg_122_1)
	local var_122_0 = getProxy(PlayerProxy):getRawData().id
	local var_122_1 = {}

	for iter_122_0, iter_122_1 in ipairs(arg_122_1 or {}) do
		var_122_1[iter_122_1] = true
	end

	for iter_122_2, iter_122_3 in ipairs(NewEducateHelper.GetAllUnlockSecretaryIds() or {}) do
		if var_122_1[iter_122_3] ~= true then
			PlayerPrefs.SetInt(var_122_0 .. "educate_char_tip" .. iter_122_3, 1)
			PlayerPrefs.Save()
		end
	end

	self:RefillEducateCharTipList()
end

function SettingsProxy:RefillEducateCharTipList()
	local var_123_0 = getProxy(PlayerProxy):getRawData().id

	self.educateCharTipList = {}

	if LOCK_EDUCATE_SYSTEM then
		return
	end

	for iter_123_0, iter_123_1 in ipairs(NewEducateHelper.GetAllUnlockSecretaryIds() or {}) do
		if PlayerPrefs.GetInt(var_123_0 .. "educate_char_tip" .. iter_123_1, 0) == 1 then
			table.insert(self.educateCharTipList, iter_123_1)
		end
	end
end

function SettingsProxy:ShouldEducateCharTip()
	if NewEducateHelper.GetEducateCharSlotMaxCnt() == 0 then
		return false
	end

	if not self.educateCharTipList or #self.educateCharTipList == 0 then
		self:RefillEducateCharTipList()
	end

	return _.any(self.educateCharTipList, function(arg_125_0)
		return NewEducateHelper.IsUnlockDefaultShip(arg_125_0)
	end)
end

function SettingsProxy:_ShouldEducateCharTip(arg_126_1)
	if not self.educateCharTipList or #self.educateCharTipList == 0 then
		self:RefillEducateCharTipList()
	end

	if table.contains(self.educateCharTipList, arg_126_1) and NewEducateHelper.IsUnlockDefaultShip(arg_126_1) then
		return true
	end

	return false
end

function SettingsProxy:ClearEducateCharTip(arg_127_1)
	if not self:_ShouldEducateCharTip(arg_127_1) then
		return false
	end

	table.removebyvalue(self.educateCharTipList, arg_127_1)

	if PlayerPrefs.HasKey(getProxy(PlayerProxy):getRawData().id .. "educate_char_tip" .. arg_127_1) then
		PlayerPrefs.DeleteKey(getProxy(PlayerProxy):getRawData().id .. "educate_char_tip" .. arg_127_1)
		PlayerPrefs.Save()
	end

	pg.m02:sendNotification(GAME.CLEAR_EDUCATE_TIP, {
		id = arg_127_1
	})

	return true
end

function SettingsProxy:GetMainSceneThemeStyle()
	if SettingsConst.GetConfigSettingsActivate(SettingsConst.UseNewMainUI) then
		return NewMainScene.THEME_MELLOW
	else
		return NewMainScene.THEME_CLASSIC
	end
end

function SettingsProxy:IsMellowStyle()
	return NewMainScene.THEME_MELLOW == self:GetMainSceneThemeStyle()
end

function SettingsProxy:GetMainSceneScreenSleepTime()
	if pg.NewGuideMgr.GetInstance():IsBusy() then
		return SleepTimeout.SystemSetting
	end

	if SettingsConst.GetConfigSettingsActivate(SettingsConst.NeverSleepInMainUI) then
		return SleepTimeout.NeverSleep
	else
		return SleepTimeout.SystemSetting
	end
end

local var_0_1 = "ISLAND_REST_EVENT"

function SettingsProxy:ShouldTipIslandRestEvet()
	local var_131_0 = getProxy(PlayerProxy)

	return PlayerPrefs.GetInt(var_0_1 .. var_131_0:getRawData().id, 0) < pg.TimeMgr.GetInstance().GetServerTime(var_131_0)
end

function SettingsProxy:RecordIslandRestEvet()
	PlayerPrefs.SetInt(var_0_1 .. getProxy(PlayerProxy):getRawData().id, (GetZeroTime()))
	PlayerPrefs.Save()
end

local var_0_2 = "NPC_FLAG_SHIP_EVENT"

function SettingsProxy:SetNpcFlagShipRecord(arg_133_1)
	local var_133_0 = _.map(_.select(arg_133_1, function(arg_134_0)
		local var_134_0 = getProxy(BayProxy):RawGetShipById(arg_134_0)

		return var_134_0 and var_134_0:isActivityNpc()
	end), function(arg_135_0)
		return arg_135_0 .. "@" .. getProxy(BayProxy):RawGetShipById(arg_135_0).configId
	end)
	local var_133_1 = ""

	if #var_133_0 > 0 then
		var_133_1 = table.concat(var_133_0, "#")
	end

	local var_133_2 = getProxy(PlayerProxy):getRawData().id

	PlayerPrefs.SetString(var_0_2 .. var_133_2, var_133_1)
	PlayerPrefs.SetInt("_" .. var_0_2 .. var_133_2, #arg_133_1)
	PlayerPrefs.Save()
end

function SettingsProxy:GetNpcFlagShipRecord()
	local var_136_0 = getProxy(PlayerProxy):getRawData().id
	local var_136_1 = {}

	for iter_136_0, iter_136_1 in ipairs((string.split(PlayerPrefs.GetString(var_0_2 .. var_136_0, ""), "#"))) do
		if iter_136_1 and iter_136_1 ~= "" then
			local var_136_2 = string.split(iter_136_1, "@")

			if #var_136_2 == 2 and tonumber(var_136_2[1]) and tonumber(var_136_2[2]) then
				table.insert(var_136_1, {
					tonumber(var_136_2[1]),
					tonumber(var_136_2[2])
				})
			end
		end
	end

	return var_136_1, (PlayerPrefs.GetInt("_" .. var_0_2 .. var_136_0, 0))
end

function SettingsProxy:Reset()
	self:resetEquipSceneIndex()
	self:resetActivityLayerIndex()

	self.isStopBuildSpeedupReamind = false

	self:RestoreFrameRate()

	self.randomFlagShipList = nil
	self.prevRandomFlagShipTime = nil
	self.randomFlagShipMap = nil
	self.educateCharTipList = {}
end

function SettingsProxy.IsExchangeCodeActive()
	return getGameset("exchangecode_ios_on")[1] == 1
end

return SettingsProxy
