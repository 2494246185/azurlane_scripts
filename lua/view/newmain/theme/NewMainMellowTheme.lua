local NewMainMellowTheme = class("NewMainMellowTheme", import(".NewMainSceneBaseTheme"))

function NewMainMellowTheme:getUIName()
	return "NewMainMellowTheme"
end

function NewMainMellowTheme:OnLoaded()
	NewMainMellowTheme.super.OnLoaded(self)

	self.switcherAnimationPlayer = self._tf:Find("frame/right"):GetComponent(typeof(Animation))
	self.animationPlayer = self._tf:GetComponent(typeof(Animation))
	self.dftAniEvent = self._tf:GetComponent(typeof(DftAniEvent))
	self.switcher = self._tf:Find("frame/right/switch")

	onToggle(self, self.switcher, function(arg_3_0)
		self.switcherAnimationPlayer:Play(arg_3_0 and "anim_newmain_switch_1to2" or "anim_newmain_switch_2to1")
		pg.EasyRedDotMgr.GetInstance():TriggerMarks("COLLECTION", "FRIEND", "MEMORY_REVIEW", "EVENT")
	end, SFX_PANEL)
	self:Register()
end

function NewMainMellowTheme:Register()
	return
end

function NewMainMellowTheme:PlayEnterAnimation(arg_5_1, arg_5_2)
	self.bannerView:Init()
	self.actBtnView:Init()
	self.dftAniEvent:SetStartEvent(nil)
	self.dftAniEvent:SetStartEvent(function()
		self.dftAniEvent:SetStartEvent(nil)

		self.mainCG.alpha = 1
	end)
	self.animationPlayer:Play("anim_newmain_open")
	onDelayTick(arg_5_2, 0.51)
end

function NewMainMellowTheme:Refresh(arg_7_1)
	NewMainMellowTheme.super.Refresh(self, arg_7_1)
	originalPrint(" >>>>>>>>>> run in play open anim")
	self.animationPlayer:Play("anim_newmain_open")
end

function NewMainMellowTheme:OnFoldPanels(arg_8_1, arg_8_2)
	if arg_8_1 then
		if arg_8_2 and arg_8_2.chat then
			self.animationPlayer:Play("anim_newmain_hide_chat")
		else
			self.animationPlayer:Play("anim_newmain_hide")
		end
	else
		self.animationPlayer:Play("anim_newmain_show")
	end
end

function NewMainMellowTheme:Disable()
	NewMainMellowTheme.super.Disable(self)
	self.dftAniEvent:SetStartEvent(nil)
	triggerToggle(self.switcher, false)
end

function NewMainMellowTheme:OnDestroy()
	NewMainMellowTheme.super.OnDestroy(self)
	self.dftAniEvent:SetStartEvent(nil)
end

function NewMainMellowTheme:SetEffectPanelVisible(arg_11_1)
	for iter_11_0, iter_11_1 in ipairs(self.panels) do
		if isa(iter_11_1, MainRightPanel4Mellow) then
			iter_11_1:SetEffectVisible(arg_11_1)
		end
	end
end

function NewMainMellowTheme:ApplyDefaultResUI()
	return false
end

function NewMainMellowTheme:GetCalibrationBG()
	return "mainui_calibration_mellow"
end

function NewMainMellowTheme:GetPbList()
	return {
		self._tf:Find("frame/bottom/frame")
	}
end

function NewMainMellowTheme:GetPaintingOffset(arg_15_1)
	local var_15_0 = pg.ship_skin_newmainui_shift[arg_15_1:getSkinId()]

	if var_15_0 then
		return MainPaintingShift.New(self:GetConfigShift(var_15_0), Vector3(-MainPaintingView.MESH_POSITION_X_OFFSET, -10, 0))
	else
		return MainPaintingShift.New({
			-MainPaintingView.MESH_POSITION_X_OFFSET,
			-10,
			MainPaintingView.MESH_POSITION_X_OFFSET,
			0,
			MainPaintingView.MESH_POSITION_X_OFFSET,
			0,
			1,
			1,
			1
		})
	end
end

function NewMainMellowTheme:GetConfigShift(arg_16_1)
	return {
		arg_16_1.skin_shift[1],
		arg_16_1.skin_shift[2],
		arg_16_1.l2d_shift[1] - arg_16_1.skin_shift[1],
		arg_16_1.l2d_shift[2] - arg_16_1.skin_shift[2],
		arg_16_1.spine_shift[1] - arg_16_1.skin_shift[1],
		arg_16_1.spine_shift[2] - arg_16_1.skin_shift[2],
		arg_16_1.skin_shift[4],
		arg_16_1.l2d_shift[4],
		arg_16_1.spine_shift[4]
	}
end

function NewMainMellowTheme:GetWordView()
	return MainWordView4Mellow.New(self._tf:Find("chat"), self.event)
end

function NewMainMellowTheme:GetTagView()
	return MainTagsView.New(self._tf:Find("frame/bottom/tags"), self.event)
end

function NewMainMellowTheme:GetTopPanel()
	return MainTopPanel4Mellow.New(self._tf:Find("frame/top"), self.event, self.contextData)
end

function NewMainMellowTheme:GetRightPanel()
	return MainRightPanel4Mellow.New(self._tf:Find("frame/right"), self.event, self.contextData)
end

function NewMainMellowTheme:GetLeftPanel()
	return MainLeftPanel4Mellow.New(self._tf:Find("frame/left"), self.event, self.contextData)
end

function NewMainMellowTheme:GetBottomPanel()
	return MainBottomPanel4Mellow.New(self._tf:Find("frame/bottom"), self.event, self.contextData)
end

function NewMainMellowTheme:GetIconView()
	return MainIconView4Mellow.New(self._tf:Find("frame/top/icon"), self.event)
end

function NewMainMellowTheme:GetChatRoomView()
	return MainChatRoomView4Mellow.New(self._tf:Find("frame/right/chat_room"), self.event)
end

function NewMainMellowTheme:GetBannerView()
	return MainBannerView4Mellow.New(self._tf:Find("frame/left/banner"), self.event)
end

function NewMainMellowTheme:GetActBtnView()
	return MainActivityBtnView4Mellow.New(self._tf:Find("frame"), self.event)
end

function NewMainMellowTheme:GetBuffView()
	return MainBuffView4Mellow.New(self._tf:Find("frame/top/buff_list"), self.event)
end

function NewMainMellowTheme:GetChangeSkinView()
	return MainChangeSkinView.New(self._tf:Find("frame/right/change_skin"), self.event)
end

function NewMainMellowTheme:GetAsmrChatView()
	return MainAsmrChatView.New(self._tf:Find("frame/bottom/asmr_chat"), self.event)
end

function NewMainMellowTheme:GetNpcFlag()
	return self._tf:Find("frame/top/npc")
end

function NewMainMellowTheme:OnAsmrTurnning(arg_31_1)
	NewMainMellowTheme.super.OnAsmrTurnning(self, arg_31_1)
	setActive(findTF(self._tf, "s"), not arg_31_1)
end

function NewMainMellowTheme:RegisterRedDots()
	local var_32_0 = pg.EasyRedDotMgr.GetInstance()
	local var_32_1 = {}

	local function var_32_2(arg_33_0, arg_33_1, arg_33_2)
		var_32_0:RegisterRedDot(arg_33_0, arg_33_1, arg_33_2)
		table.insert(var_32_1, arg_33_0)
	end

	var_32_2(self._tf:Find("frame/bottom/frame/task/tip"), {
		"TASK"
	}, function(arg_34_0)
		local var_34_0 = arg_34_0
		local var_34_1

		if getProxy(TaskProxy):getCanReceiveCount() <= 0 then
			if getProxy(AvatarFrameProxy):getCanReceiveCount() <= 0 then
				var_34_1 = false

				goto label_34_0
			end
		end

		::label_34_0::

		setActive(var_34_0, true)
	end)

	local var_32_3 = self._tf:Find("frame/top/btns/mail")
	local var_32_4 = findTF(var_32_3, "tip")
	local var_32_5 = findTF(var_32_3, "Text"):GetComponent(typeof(Text))
	local var_32_6 = getProxy(MailProxy)

	if var_32_6.total >= MAIL_COUNT_LIMIT then
		pg.TipsMgr.GetInstance():ShowTips(i18n("warning_mail_max_2"))
	elseif var_32_6.total > MAIL_COUNT_LIMIT * 0.9 then
		pg.TipsMgr.GetInstance():ShowTips(i18n("warning_mail_max_1", var_32_6.total, MAIL_COUNT_LIMIT))
	end

	var_32_2(var_32_3, {
		"MAIL"
	}, function(arg_35_0)
		local var_35_0 = getProxy(MailProxy):GetUnreadCount()

		if var_35_0 > 0 then
			SetActive(var_32_4, true)

			if 99 < var_35_0 then
				var_32_5.text = 99 .. "+" or tostring(var_35_0)
			end
		else
			SetActive(var_32_4, false)

			var_32_5.text = ""
		end
	end)
	var_32_2(self._tf:Find("frame/bottom/frame/build/tip"), {
		"BUILD"
	}, function(arg_36_0)
		local var_36_0 = arg_36_0

		setActive(var_36_0, getProxy(BuildShipProxy):getFinishCount() <= 0 and tobool(getProxy(ActivityProxy):IsShowFreeBuildMark(true)) or true)
	end)
	var_32_2(self._tf:Find("frame/bottom/frame/guild/tip"), {
		"GUILD"
	}, function(arg_37_0)
		setActive(arg_37_0, getProxy(GuildProxy):ShouldShowTip())
	end)
	var_32_2(self._tf:Find("frame/top/icon_front/tip"), {
		"ATTIRE"
	}, function(arg_38_0)
		local var_38_0 = getProxy(AttireProxy):IsShowRedDot()

		if not var_38_0 then
			var_38_0 = getProxy(SettingsProxy):ShouldEducateCharTip()
			var_38_0 = var_38_0 or getProxy(ActivityProxy):IsTipLoveLetterMail()
		end

		setActive(arg_38_0, var_38_0)
	end)
	var_32_2(self._tf:Find("frame/right/2/menor/root/tip"), {
		"MEMORY_REVIEW"
	}, function(arg_39_0)
		local var_39_0 = getProxy(PlayerProxy):getRawData()
		local var_39_1 = var_39_0 and _.any(pg.memory_group.all, function(arg_40_0)
			return PlayerPrefs.GetInt("MEMORY_GROUP_NOTIFICATION" .. var_39_0.id .. " " .. arg_40_0, 0) == 1
		end)

		if not var_39_1 then
			if getProxy(LoveLetterProxy):getRawData() then
				if getProxy(LoveLetterProxy):IsTipUnlockLetter() then
					var_39_1 = true
				end
			end
		end

		setActive(arg_39_0, tobool(var_39_1))
	end)
	var_32_2(self._tf:Find("frame/right/2/collection/root/tip"), {
		"COLLECTION"
	}, function(arg_41_0)
		local var_41_0 = getProxy(CollectionProxy):hasFinish()

		if not var_41_0 then
			var_41_0 = getProxy(AppreciateProxy):isGalleryHaveNewRes()

			if not var_41_0 then
				var_41_0 = getProxy(AppreciateProxy):isMusicHaveNewRes()
				var_41_0 = var_41_0 or getProxy(AppreciateProxy):isMangaHaveNewRes()
			end
		end

		setActive(arg_41_0, var_41_0)
	end)
	var_32_2(self._tf:Find("frame/right/2/friend/root/tip"), {
		"FRIEND"
	}, function(arg_42_0)
		local var_42_0 = arg_42_0
		local var_42_1

		if getProxy(NotificationProxy):getRequestCount() <= 0 then
			if getProxy(FriendProxy):getNewMsgCount() <= 0 then
				var_42_1 = false

				goto label_42_0
			end
		end

		::label_42_0::

		setActive(var_42_0, true)
	end)
	var_32_2(self._tf:Find("frame/left/extend/tip"), {
		"COMMISSION"
	}, function(arg_43_0)
		setActive(arg_43_0, getProxy(PlayerProxy):IsShowCommssionTip())
	end)
	var_32_2(self._tf:Find("frame/top/btns/settings/tip"), {
		"SETTING"
	}, function(arg_44_0)
		setActive(arg_44_0, PlayerPrefs.GetInt("firstIntoOtherPanel", 0) == 0)
	end)
	var_32_2(self._tf:Find("frame/top/btns/noti/tip"), {
		"SERVER"
	}, function(arg_45_0)
		setActive(arg_45_0, #getProxy(ServerNoticeProxy):getServerNotices(false) > 0 and getProxy(ServerNoticeProxy):hasNewNotice())
	end)
	var_32_2(self._tf:Find("frame/bottom/frame/tech/tip"), {
		"BLUEPRINT"
	}, function(arg_46_0)
		setActive(arg_46_0, getProxy(TechnologyProxy):IsShowTip())
	end)
	var_32_2(self._tf:Find("frame/right/1/battle/root/tip"), {
		"EVENT"
	}, function(arg_47_0)
		local var_47_0 = getProxy(EventProxy):hasFinishState()

		if not var_47_0 then
			var_47_0 = LimitChallengeConst.IsShowRedPoint()

			if not var_47_0 then
				var_47_0 = getProxy(ChapterAutoProxy):IsAllCommissionFinish(ChapterAutoProxy.TYPE.WORLD)
				var_47_0 = var_47_0 or getProxy(ChapterAutoProxy):IsShowTipInBattleUI()
			end
		end

		setActive(arg_47_0, var_47_0)
	end)
	var_32_2(self._tf:Find("frame/bottom/frame/live/tip"), {
		"COURTYARD",
		"SCHOOL",
		"COMMANDER",
		"DORM3D_SHOP_TIMELIMIT",
		"EDUCATE_NEW_CHILD",
		"ISLAND_3D"
	}, function(arg_48_0)
		local var_48_0 = getProxy(PlayerProxy):getRawData()
		local var_48_1 = false

		if var_48_0.level >= 40 then
			local var_48_2 = getProxy(CommanderProxy):IsFinishAllBox()

			if not LOCK_CATTERY then
				if not var_48_2 then
					::label_48_0::

					var_48_1 = getProxy(CommanderProxy):AnyCatteryExistOP() or getProxy(CommanderProxy):AnyCatteryCanUse()
				end
			else
				var_48_1 = var_48_2
			end
		end

		local var_48_3 = pg.SystemOpenMgr.GetInstance():isOpenSystem(var_48_0.level, "SelectDorm3DMediator")
		local var_48_4 = getProxy(DormProxy):IsShowRedDot()

		if not var_48_4 then
			var_48_4 = getProxy(NavalAcademyProxy):IsShowTip()

			if not var_48_4 and not var_48_1 then
				::label_48_1::

				if var_48_3 then
					var_48_4 = Dorm3dShopUI.ShouldShowAllTip()

					if not var_48_4 then
						var_48_4 = NewEducateHelper.IsShowNewChildTip()
						var_48_4 = var_48_4 or getProxy(SystemTipProxy):IsIslandRedDotTip()
					end
				end
			end
		end

		setActive(arg_48_0, var_48_4)
	end)

	local var_32_7 = self._tf:Find("frame/right/switch")
	local var_32_8 = var_32_7:GetComponent(typeof(Toggle))

	var_32_2(var_32_7:Find("on"), {
		"COLLECTION",
		"FRIEND",
		"MEMORY_REVIEW"
	}, function(arg_49_0)
		local var_49_0 = getProxy(CollectionProxy):hasFinish()

		if not var_49_0 then
			var_49_0 = getProxy(AppreciateProxy):isGalleryHaveNewRes()

			if not var_49_0 then
				var_49_0 = getProxy(AppreciateProxy):isMusicHaveNewRes()

				if not var_49_0 then
					var_49_0 = getProxy(AppreciateProxy):isMangaHaveNewRes()

					if not var_49_0 then
						if getProxy(NotificationProxy):getRequestCount() <= 0 then
							if getProxy(FriendProxy):getNewMsgCount() <= 0 then
								var_49_0 = (function()
									local var_50_0 = getProxy(PlayerProxy):getRawData()

									if var_50_0 and _.any(pg.memory_group.all, function(arg_51_0)
										return PlayerPrefs.GetInt("MEMORY_GROUP_NOTIFICATION" .. var_50_0.id .. " " .. arg_51_0, 0) == 1
									end) then
										return true
									end

									local var_50_1 = tobool
									local var_50_2 = getProxy(LoveLetterProxy):getRawData()

									var_50_2 = var_50_2 and getProxy(LoveLetterProxy):IsTipUnlockLetter()

									return var_50_1(var_50_2)
								end)()

								goto label_49_0
							end
						end

						var_49_0 = true
					end
				end
			end
		end

		::label_49_0::

		setActive(arg_49_0, var_49_0 and not var_32_8.isOn)
	end)
	var_32_2(var_32_7:Find("off"), {
		"EVENT"
	}, function(arg_52_0)
		setActive(arg_52_0, (getProxy(EventProxy):hasFinishState() or LimitChallengeConst.IsShowRedPoint()) and var_32_8.isOn)
	end)

	return var_32_1
end

function NewMainMellowTheme:ShowOrHideBtnEffect(arg_53_1)
	for iter_53_0, iter_53_1 in ipairs(self.panels) do
		iter_53_1:ShowOrHideBtnEffect(arg_53_1)
	end
end

return NewMainMellowTheme
