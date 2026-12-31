local NewMainClassicTheme = class("NewMainClassicTheme", import(".NewMainSceneBaseTheme"))

function NewMainClassicTheme:getUIName()
	return "NewMainClassicTheme"
end

function NewMainClassicTheme:OnLoaded()
	NewMainClassicTheme.super.OnLoaded(self)

	self.adapterView = MainAdpterView.New(self._tf:Find("top_bg"), self._tf:Find("bottom_bg"), self._tf:Find("bg/right"))

	self.changeView:SetAsmrTurnningParent(self._tf:Find("frame/right/asmrToggleContainer"))
end

function NewMainClassicTheme:PlayEnterAnimation(arg_3_1, arg_3_2)
	self.adapterView:Init()
	NewMainClassicTheme.super.PlayEnterAnimation(self, arg_3_1, arg_3_2)
end

function NewMainClassicTheme:_FoldPanels(arg_4_1, arg_4_2, arg_4_3)
	NewMainClassicTheme.super._FoldPanels(self, arg_4_1, arg_4_2)
	self.adapterView:Fold(arg_4_1, arg_4_2)
end

function NewMainClassicTheme:OnDestroy()
	NewMainClassicTheme.super.OnDestroy(self)

	if self.adapterView then
		self.adapterView:Dispose()

		self.adapterView = nil
	end
end

function NewMainClassicTheme:SetEffectPanelVisible(arg_6_1)
	for iter_6_0, iter_6_1 in ipairs(self.panels) do
		if isa(iter_6_1, MainRightPanel) then
			iter_6_1:SetEffectVisible(arg_6_1)
		end
	end
end

function NewMainClassicTheme:GetCalibrationBG()
	return "mainui_calibration"
end

function NewMainClassicTheme:GetPbList()
	return {
		self._tf:Find("frame/chatPreview"),
		self._tf:Find("frame/eventPanel")
	}
end

function NewMainClassicTheme:GetPaintingOffset(arg_9_1)
	return MainPaintingShift.New({
		-600,
		-10,
		170,
		0,
		170,
		0,
		1,
		1,
		1
	})
end

function NewMainClassicTheme:GetWordView()
	return MainWordView.New(self._tf:Find("chat"), self.event)
end

function NewMainClassicTheme:GetTagView()
	return MainTagsView.New(self._tf:Find("frame/bottom/tags"), self.event)
end

function NewMainClassicTheme:GetTopPanel()
	return MainTopPanel.New(self._tf:Find("frame/top"), self.event, self.contextData)
end

function NewMainClassicTheme:GetRightPanel()
	return MainRightPanel.New(self._tf:Find("frame/right"), self.event, self.contextData)
end

function NewMainClassicTheme:GetLeftPanel()
	return MainLeftPanel.New(self._tf:Find("frame/left"), self.event, self.contextData)
end

function NewMainClassicTheme:GetBottomPanel()
	return MainBottomPanel.New(self._tf:Find("frame/bottom"), self.event, self.contextData)
end

function NewMainClassicTheme:GetIconView()
	return MainIconView.New(self._tf:Find("frame/char"))
end

function NewMainClassicTheme:GetChatRoomView()
	return MainChatRoomView.New(self._tf:Find("frame/chatPreview"), self.event)
end

function NewMainClassicTheme:GetBannerView()
	return MainBannerView.New(self._tf:Find("frame/eventPanel"), self.event)
end

function NewMainClassicTheme:GetActBtnView()
	return MainActivityBtnView.New(self._tf:Find("frame/linkBtns"), self.event)
end

function NewMainClassicTheme:GetBuffView()
	return MainBuffView.New(self._tf:Find("frame/buffs"), self.event)
end

function NewMainClassicTheme:GetCalibrationView()
	return MainCalibrationPage.New(self._tf, self.event)
end

function NewMainClassicTheme:GetChangeSkinView()
	return MainChangeSkinView.New(self._tf:Find("frame/bottom/change_skin"), self.event)
end

function NewMainClassicTheme:GetAsmrChatView()
	return MainAsmrChatView.New(self._tf:Find("frame/bottom/asmr_chat"), self.event)
end

function NewMainClassicTheme:GetNpcFlag()
	return self._tf:Find("frame/top/npc")
end

function NewMainClassicTheme:RegisterRedDots()
	local var_25_0 = pg.EasyRedDotMgr.GetInstance()
	local var_25_1 = {}

	local function var_25_2(arg_26_0, arg_26_1, arg_26_2)
		var_25_0:RegisterRedDot(arg_26_0, arg_26_1, arg_26_2)
		table.insert(var_25_1, arg_26_0)
	end

	var_25_2(self._tf:Find("frame/bottom/taskButton/tip"), {
		"TASK"
	}, function(arg_27_0)
		local var_27_0 = arg_27_0
		local var_27_1

		if getProxy(TaskProxy):getCanReceiveCount() <= 0 then
			if getProxy(AvatarFrameProxy):getCanReceiveCount() <= 0 then
				var_27_1 = false

				goto label_27_0
			end
		end

		::label_27_0::

		setActive(var_27_0, true)
	end)

	local var_25_3 = self._tf:Find("frame/right/mailButton")
	local var_25_4 = findTF(var_25_3, "unread")
	local var_25_5 = findTF(var_25_3, "read")
	local var_25_6 = findTF(var_25_3, "attachmentLabel")
	local var_25_7 = findTF(var_25_6, "attachmentCountText"):GetComponent(typeof(Text))
	local var_25_8 = getProxy(MailProxy)

	if var_25_8.total == math.clamp(var_25_8.total, MAIL_COUNT_LIMIT * 0.9, MAIL_COUNT_LIMIT) then
		pg.TipsMgr.GetInstance():ShowTips(i18n("warning_mail_max_1", var_25_8.total, MAIL_COUNT_LIMIT))
	end

	var_25_2(var_25_3, {
		"MAIL"
	}, function(arg_28_0)
		local var_28_0 = getProxy(MailProxy):GetUnreadCount()

		if var_28_0 > 0 then
			SetActive(var_25_6, true)
			SetActive(var_25_5, false)
			SetActive(var_25_4, true)

			arg_28_0:GetComponent(typeof(Button)).targetGraphic = var_25_4:GetComponent(typeof(Image))

			if 99 < var_28_0 then
				var_25_7.text = 99 .. "+" or tostring(var_28_0)
			end
		else
			SetActive(var_25_5, true)
			SetActive(var_25_4, false)
			SetActive(var_25_6, false)

			arg_28_0:GetComponent(typeof(Button)).targetGraphic = var_25_5:GetComponent(typeof(Image))
		end
	end)
	var_25_2(self._tf:Find("frame/bottom/buildButton/tip"), {
		"BUILD"
	}, function(arg_29_0)
		local var_29_0 = arg_29_0

		setActive(var_29_0, getProxy(BuildShipProxy):getFinishCount() <= 0 and tobool(getProxy(ActivityProxy):IsShowFreeBuildMark(true)) or true)
	end)
	var_25_2(self._tf:Find("frame/bottom/guildButton/tip"), {
		"GUILD"
	}, function(arg_30_0)
		setActive(arg_30_0, getProxy(GuildProxy):ShouldShowTip())
	end)
	var_25_2(self._tf:Find("frame/top/tip"), {
		"ATTIRE"
	}, function(arg_31_0)
		local var_31_0 = getProxy(AttireProxy):IsShowRedDot()

		if not var_31_0 then
			var_31_0 = getProxy(SettingsProxy):ShouldEducateCharTip()
			var_31_0 = var_31_0 or getProxy(ActivityProxy):IsTipLoveLetterMail()
		end

		setActive(arg_31_0, var_31_0)
	end)
	var_25_2(self._tf:Find("frame/right/memoryButton/tip"), {
		"MEMORY_REVIEW"
	}, function(arg_32_0)
		local var_32_0 = getProxy(PlayerProxy):getRawData()
		local var_32_1 = var_32_0 and _.any(pg.memory_group.all, function(arg_33_0)
			return PlayerPrefs.GetInt("MEMORY_GROUP_NOTIFICATION" .. var_32_0.id .. " " .. arg_33_0, 0) == 1
		end)

		if not var_32_1 then
			if getProxy(LoveLetterProxy):getRawData() then
				if getProxy(LoveLetterProxy):IsTipUnlockLetter() then
					var_32_1 = true
				end
			end
		end

		setActive(arg_32_0, tobool(var_32_1))
	end)
	var_25_2(self._tf:Find("frame/right/collectionButton/tip"), {
		"COLLECTION"
	}, function(arg_34_0)
		local var_34_0 = getProxy(CollectionProxy):hasFinish()

		if not var_34_0 then
			var_34_0 = getProxy(AppreciateProxy):isGalleryHaveNewRes()

			if not var_34_0 then
				var_34_0 = getProxy(AppreciateProxy):isMusicHaveNewRes()
				var_34_0 = var_34_0 or getProxy(AppreciateProxy):isMangaHaveNewRes()
			end
		end

		setActive(arg_34_0, var_34_0)
	end)
	var_25_2(self._tf:Find("frame/right/friendButton/tip"), {
		"FRIEND"
	}, function(arg_35_0)
		local var_35_0 = arg_35_0
		local var_35_1

		if getProxy(NotificationProxy):getRequestCount() <= 0 then
			if getProxy(FriendProxy):getNewMsgCount() <= 0 then
				var_35_1 = false

				goto label_35_0
			end
		end

		::label_35_0::

		setActive(var_35_0, true)
	end)
	var_25_2(self._tf:Find("frame/left/commissionButton/tip"), {
		"COMMISSION"
	}, function(arg_36_0)
		setActive(arg_36_0, getProxy(PlayerProxy):IsShowCommssionTip())
	end)
	var_25_2(self._tf:Find("frame/right/settingButton/tip"), {
		"SETTING"
	}, function(arg_37_0)
		setActive(arg_37_0, PlayerPrefs.GetInt("firstIntoOtherPanel", 0) == 0)
	end)
	var_25_2(self._tf:Find("frame/right/noticeButton/tip"), {
		"SERVER"
	}, function(arg_38_0)
		setActive(arg_38_0, #getProxy(ServerNoticeProxy):getServerNotices(false) > 0 and getProxy(ServerNoticeProxy):hasNewNotice())
	end)
	var_25_2(self._tf:Find("frame/bottom/technologyButton/tip"), {
		"BLUEPRINT"
	}, function(arg_39_0)
		setActive(arg_39_0, getProxy(TechnologyProxy):IsShowTip())
	end)
	var_25_2(self._tf:Find("frame/right/combatBtn/tip"), {
		"EVENT"
	}, function(arg_40_0)
		local var_40_0 = getProxy(EventProxy):hasFinishState()

		if not var_40_0 then
			var_40_0 = LimitChallengeConst.IsShowRedPoint()

			if not var_40_0 then
				var_40_0 = getProxy(ChapterAutoProxy):IsAllCommissionFinish(ChapterAutoProxy.TYPE.WORLD)
				var_40_0 = var_40_0 or getProxy(ChapterAutoProxy):IsShowTipInBattleUI()
			end
		end

		setActive(arg_40_0, var_40_0)
	end)
	var_25_2(self._tf:Find("frame/bottom/liveButton/tip"), {
		"COURTYARD",
		"SCHOOL",
		"COMMANDER",
		"DORM3D_SHOP_TIMELIMIT",
		"EDUCATE_NEW_CHILD",
		"ISLAND_3D"
	}, function(arg_41_0)
		local var_41_0 = getProxy(PlayerProxy):getRawData()
		local var_41_1 = false

		if var_41_0.level >= 40 then
			local var_41_2 = getProxy(CommanderProxy):IsFinishAllBox()

			if not LOCK_CATTERY then
				if not var_41_2 then
					::label_41_0::

					var_41_1 = getProxy(CommanderProxy):AnyCatteryExistOP() or getProxy(CommanderProxy):AnyCatteryCanUse()
				end
			else
				var_41_1 = var_41_2
			end
		end

		local var_41_3 = pg.SystemOpenMgr.GetInstance():isOpenSystem(var_41_0.level, "SelectDorm3DMediator")
		local var_41_4 = getProxy(DormProxy):IsShowRedDot()

		if not var_41_4 then
			var_41_4 = getProxy(NavalAcademyProxy):IsShowTip()

			if not var_41_4 and not var_41_1 then
				::label_41_1::

				if var_41_3 then
					var_41_4 = Dorm3dShopUI.ShouldShowAllTip()

					if not var_41_4 then
						var_41_4 = NewEducateHelper.IsShowNewChildTip()
						var_41_4 = var_41_4 or getProxy(SystemTipProxy):IsIslandRedDotTip()
					end
				end
			end
		end

		setActive(arg_41_0, var_41_4)
	end)

	return var_25_1
end

function NewMainClassicTheme:OnAsmrTurnning(arg_42_1)
	NewMainClassicTheme.super.OnAsmrTurnning(self, arg_42_1)
	setActive(findTF(self._tf, "top_bg"), not arg_42_1)
	setActive(findTF(self._tf, "bottom_bg"), not arg_42_1)
	setActive(findTF(self._tf, "bg"), not arg_42_1)

	GetOrAddComponent(findTF(self._tf, "frame"), typeof(CanvasGroup)).alpha = arg_42_1 ~= true and 1 or 0
	GetOrAddComponent(findTF(self._tf, "frame"), typeof(CanvasGroup)).interactable = arg_42_1 ~= true
end

return NewMainClassicTheme
