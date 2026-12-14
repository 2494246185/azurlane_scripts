local StoryPlayer = class("StoryPlayer", import("..animation.StoryAnimtion"))
local var_0_1 = 0
local var_0_2 = 1
local var_0_3 = 2
local var_0_4 = 3
local var_0_5 = 4
local var_0_6 = 5
local var_0_7 = 6
local var_0_8 = 7
local var_0_9 = 0
local var_0_10 = 1
local var_0_11 = 2

function StoryPlayer:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function StoryPlayer:Ctor(arg_2_1)
	StoryPlayer.super.Ctor(self)
	pg.DelegateInfo.New(self)

	self._go = arg_2_1
	self._tf = arg_2_1.transform
	self.animationPlayer = self._tf:GetComponent(typeof(Animation))
	self.front = self._tf:Find("front")
	self.actorTr = self._tf:Find("actor")
	self.frontTr = self._tf:Find("front")
	self.backPanel = self._tf:Find("back")
	self.goCG = GetOrAddComponent(self._tf, typeof(CanvasGroup))
	self.asidePanel = self._tf:Find("front/aside_panel")
	self.bgGlitch = self._tf:Find("back/bg_glitch")
	self.oldPhoto = self._tf:Find("front/oldphoto"):GetComponent(typeof(Image))
	self.bgPanel = self._tf:Find("back/bg")
	self.bgPanelCg = self.bgPanel:GetComponent(typeof(CanvasGroup))

	setActive(self._tf:Find("back/bg/sub"), false)

	self.bgImage = self.bgPanel:Find("image"):GetComponent(typeof(Image))
	self.mainImg = self._tf:GetComponent(typeof(Image))
	self.castPanel = self._tf:Find("front/cast_panel")
	self.spAnimPanel = self._tf:Find("front/sp_anim_panel")
	self.centerPanel = self._tf:Find("center")
	self.actorPanel = self._tf:Find("actor")
	self.dialoguePanel = self._tf:Find("front/dialogue")
	self.effectPanel = self._tf:Find("front/effect")
	self.movePanel = self._tf:Find("front/move_layer")
	self.curtain = self._tf:Find("back/curtain")
	self.curtainCg = self.curtain:GetComponent(typeof(CanvasGroup))
	self.flash = self._tf:Find("front/flash")
	self.flashImg = self.flash:GetComponent(typeof(Image))
	self.flashCg = self.flash:GetComponent(typeof(CanvasGroup))
	self.curtainF = self._tf:Find("back/curtain_front")
	self.curtainFCg = self.curtainF:GetComponent(typeof(CanvasGroup))
	self.locationTr = self._tf:Find("front/location")
	self.locationTxt = self._tf:Find("front/location/Text"):GetComponent(typeof(Text))
	self.locationTrPos = self.locationTr.localPosition
	self.locationAnim = self.locationTr:GetComponent(typeof(Animation))
	self.locationAniEvent = self.locationTr:GetComponent(typeof(DftAniEvent))
	self.iconImage = self._tf:Find("front/icon"):GetComponent(typeof(Image))
	self.topEffectTr = self._tf:Find("top/effect")
	self.dialogueWin = nil
	self.bgs = {}
	self.branchCodeList = {}
	self.stop = false
	self.pause = false
	self.spineChars = {}
end

function StoryPlayer:Disable()
	setActive(self._tf, false)
end

function StoryPlayer:Enable()
	setActive(self._tf, true)
end

function StoryPlayer:StoryStart(arg_5_1)
	self.branchCodeList = {}

	eachChild(self.dialoguePanel, function(arg_6_0)
		setActive(arg_6_0, false)
	end)

	self.dialogueWin = self.dialoguePanel:Find(arg_5_1:GetDialogueStyleName())

	setActive(self.dialogueWin, true)

	self.optionLUIlist = UIItemList.New(self.dialogueWin:Find("options_panel/options_l"), self.dialogueWin:Find("options_panel/options_l/option_tpl"))
	self.optionCUIlist = UIItemList.New(self.dialogueWin:Find("options_panel/options_c"), self.dialogueWin:Find("options_panel/options_c/option_tpl"))
	self.optionsCg = self.dialogueWin:Find("options_panel"):GetComponent(typeof(CanvasGroup))

	self:OnStart(arg_5_1)
end

function StoryPlayer:GetOptionContainer(arg_7_1)
	if self.script:IsDialogueStyle2() then
		setActive(self.optionLUIlist.container, true)
		setActive(self.optionCUIlist.container, false)

		return self.optionLUIlist, true
	end

	if arg_7_1:GetOptionCnt() <= 3 or arg_7_1:IsOptionForceCenter() then
		setActive(self.optionLUIlist.container, false)
		setActive(self.optionCUIlist.container, true)

		return self.optionCUIlist, false
	else
		setActive(self.optionLUIlist.container, true)
		setActive(self.optionCUIlist.container, false)

		return self.optionLUIlist, true
	end
end

function StoryPlayer:Pause()
	self.pause = true

	self:PauseAllAnimation()
	pg.ViewUtils.SetLayer(self.effectPanel, Layer.UIHidden)
end

function StoryPlayer:Resume()
	self.pause = false

	self:ResumeAllAnimation()
	pg.ViewUtils.SetLayer(self.effectPanel, Layer.UI)
end

function StoryPlayer:Stop()
	self.stop = true

	self:NextOneImmediately()
end

function StoryPlayer:Play(arg_11_1, arg_11_2, arg_11_3)
	if not arg_11_1 then
		arg_11_3()

		return
	end

	if arg_11_1:GetNextScriptName() or self.stop then
		arg_11_3()

		return
	end

	local var_11_0 = arg_11_1:GetStepByIndex(arg_11_2)

	if not var_11_0 then
		arg_11_3()

		return
	end

	if var_11_0:GetMode() == Story.MODE_SUBPAGE and not var_11_0:ShouldShowSubPage() then
		arg_11_3()

		return
	end

	pg.NewStoryMgr.GetInstance():AddRecord(var_11_0)

	if var_11_0:ShouldJumpToNextScript() then
		arg_11_1:SetNextScriptName(var_11_0:GetNextScriptName())
		arg_11_3()

		return
	end

	local var_11_1 = arg_11_1:ShouldSkipAll()

	if var_11_1 then
		self:ClearEffects()
	end

	local var_11_2 = false

	if var_11_1 and var_11_0:IsImport() then
		if not pg.NewStoryMgr.GetInstance():IsReView() then
			var_11_2 = true

			goto label_11_0
		end
	end

	if var_11_1 then
		arg_11_3()

		return
	end

	::label_11_0::

	self.script = arg_11_1
	self.callback = arg_11_3
	self.step = var_11_0
	self.autoNext = arg_11_1:GetAutoPlayFlag()
	self.stage = var_0_1

	local var_11_3 = arg_11_1:GetTriggerDelayTime()

	var_11_0:MarkIsExecuted()

	if self.autoNext and var_11_0:IsImport() and not var_11_0.optionSelCode then
		self.autoNext = nil
	end

	self:SetTimeScale(1 - arg_11_1:GetPlaySpeed() * 0.1)

	local var_11_4 = arg_11_1:GetPrevStep(arg_11_2)

	seriesAsync({
		function(arg_12_0)
			if not self:NextStage(var_0_2) then
				return
			end

			parallelAsync({
				function(arg_13_0)
					self:Reset(var_11_0, var_11_4, arg_13_0)
					self:UpdateBg(var_11_0)
					self:PlayBgm(var_11_0)
				end,
				function(arg_14_0)
					self:LoadEffects(var_11_0, arg_14_0)
				end,
				function(arg_15_0)
					self:ApplyEffects(var_11_0, arg_15_0)
				end,
				function(arg_16_0)
					self:flashin(var_11_0, arg_16_0)
				end
			}, arg_12_0)
		end,
		function(arg_17_0)
			if var_11_2 then
				arg_11_1:StopSkip()
			end

			var_11_2 = false

			arg_17_0()
		end,
		function(arg_18_0)
			if not self:NextStage(var_0_3) then
				return
			end

			parallelAsync({
				function(arg_19_0)
					self:OnInit(var_11_0, var_11_4, arg_19_0)
				end,
				function(arg_20_0)
					self:PlaySoundEffect(var_11_0)
					self:StartUIAnimations(var_11_0, arg_20_0)
				end,
				function(arg_21_0)
					self:OnEnter(var_11_0, var_11_4, arg_21_0)
				end,
				function(arg_22_0)
					self:StartMoveNode(var_11_0, arg_22_0)
				end,
				function(arg_23_0)
					self:UpdateIcon(var_11_0, arg_23_0)
				end,
				function(arg_24_0)
					self:SetLocation(var_11_0, arg_24_0)
				end,
				function(arg_25_0)
					if self:DispatcherEvent(var_11_0, arg_25_0) then
						self.autoNext = true
						var_11_3 = 0
					end
				end
			}, arg_18_0)
		end,
		function(arg_26_0)
			self:ClearCheckDispatcher()

			if not self:NextStage(var_0_4) then
				return
			end

			if not var_11_0:ShouldDelayEvent() then
				arg_26_0()

				return
			end

			self:DelayCall(var_11_0:GetEventDelayTime(), arg_26_0)
		end,
		function(arg_27_0)
			if not self:NextStage(var_0_5) then
				return
			end

			if self.skipOption then
				arg_27_0()

				return
			end

			if var_11_0:SkipEventForOption() then
				arg_27_0()

				return
			end

			if self:ShouldAutoTrigger() then
				self:UnscaleDelayCall(var_11_3, arg_27_0)

				return
			end

			self:RegisetEvent(var_11_0, arg_27_0)
			self:TriggerEventIfAuto(var_11_3)
		end,
		function(arg_28_0)
			if not self:NextStage(var_0_6) then
				return
			end

			if not var_11_0:ExistOption() then
				arg_28_0()

				return
			end

			if self.skipOption then
				self.skipOption = false

				arg_28_0()

				return
			end

			self:InitBranches(arg_11_1, var_11_0, function(arg_29_0)
				arg_28_0()
			end, function()
				self:TriggerOptionIfAuto(var_11_3, var_11_0)
			end)
		end,
		function(arg_31_0)
			if not self:NextStage(var_0_7) then
				return
			end

			self.autoNext = nil

			local var_31_0 = arg_11_1:GetNextStep(arg_11_2)

			seriesAsync({
				function(arg_32_0)
					self:ClearAnimation()
					self:ClearApplyEffect()
					self:OnWillExit(var_11_0, var_31_0, arg_32_0)
				end,
				function(arg_33_0)
					parallelAsync({
						function(arg_34_0)
							if not var_31_0 then
								arg_34_0()

								return
							end

							self:Flashout(var_31_0, arg_34_0)
						end,
						function(arg_35_0)
							if var_31_0 then
								arg_35_0()

								return
							end

							self:FadeOutStory(self.script, arg_35_0)
						end
					}, arg_33_0)
				end
			}, arg_31_0)
		end,
		function(arg_36_0)
			if not self:NextStage(var_0_8) then
				return
			end

			self:OnWillClear(var_11_0)
			self:Clear(arg_36_0)
		end
	}, arg_11_3)
end

function StoryPlayer:NextStage(arg_37_1)
	if self.stage == arg_37_1 - 1 then
		self.stage = arg_37_1

		return true
	end

	return false
end

function StoryPlayer:ApplyEffects(arg_38_1, arg_38_2)
	if arg_38_1:ShouldShake() then
		self:ApplyShakeEffect(arg_38_1)
	end

	arg_38_2()
end

function StoryPlayer:ApplyShakeEffect(arg_39_1)
	if not arg_39_1:ShouldShake() then
		return
	end

	self.animationPlayer:Play("anim_storyrecordUI_shake_loop")

	self.playingShakeAnim = true

	self:DelayCall(arg_39_1:GetShakeTime(), function()
		self:ClearShakeEffect()
	end)
end

function StoryPlayer:ClearShakeEffect()
	if self.playingShakeAnim then
		self.animationPlayer:Play("anim_storyrecordUI_shake_reset")

		self.playingShakeAnim = nil
	end
end

function StoryPlayer:ClearApplyEffect()
	self:ClearShakeEffect()
end

function StoryPlayer:DispatcherEvent(arg_43_1, arg_43_2)
	if not arg_43_1:ExistDispatcher() then
		arg_43_2()

		return
	end

	local var_43_0 = arg_43_1:GetDispatcher()

	pg.NewStoryMgr.GetInstance():ClearStoryEvent()

	local var_43_1 = {
		data = var_43_0.data,
		callbackData = var_43_0.callbackData
	}

	var_43_1.flags = self.branchCodeList[arg_43_1:GetId()] or {}

	pg.m02:sendNotification(var_43_0.name, var_43_1)

	if arg_43_1:ShouldHideUI() then
		setActive(self._tf, false)
	end

	if arg_43_1:IsRecallDispatcher() then
		self:CheckDispatcher(arg_43_1, arg_43_2)
	else
		arg_43_2()
	end

	return var_43_0.nextOne
end

function StoryPlayer:WaitForEvent()
	return self.checkTimer ~= nil
end

function StoryPlayer:CheckDispatcher(arg_45_1, arg_45_2)
	local var_45_0 = arg_45_1:GetDispatcherRecallName()

	self:ClearCheckDispatcher()

	self.checkTimer = Timer.New(function()
		if pg.NewStoryMgr.GetInstance():CheckStoryEvent(var_45_0) then
			local var_46_0 = pg.NewStoryMgr.GetInstance():GetStoryEventArg(var_45_0)

			if var_46_0 then
				existCall(var_46_0.notifiCallback)
			end

			if var_46_0 and var_46_0.optionIndex then
				self:SetBranchCode(self.script, arg_45_1, var_46_0.optionIndex)

				self.skipOption = true
			end

			if arg_45_1:ShouldHideUI() then
				setActive(self._tf, true)
			end

			self:ClearCheckDispatcher()
			arg_45_2()
		end
	end, 1, -1)

	self.checkTimer:Start()
	self.checkTimer.func()
end

function StoryPlayer:ClearCheckDispatcher()
	if self.checkTimer then
		self.checkTimer:Stop()

		self.checkTimer = nil
	end
end

function StoryPlayer:TriggerEventIfAuto(arg_48_1)
	if not self:ShouldAutoTrigger() then
		return
	end

	self:UnscaleDelayCall(arg_48_1, function()
		if not self.autoNext then
			setButtonEnabled(self._go, true)

			return
		end

		triggerButton(self._go)
	end)
end

function StoryPlayer:TriggerOptionIfAuto(arg_50_1, arg_50_2)
	if not self:ShouldAutoTrigger() then
		return
	end

	if not arg_50_2 or not arg_50_2:ExistOption() then
		return
	end

	self:UnscaleDelayCall(arg_50_1, function()
		if not self.autoNext then
			return
		end

		local var_51_0 = arg_50_2:GetOptionIndexByAutoSel()

		if var_51_0 ~= nil then
			triggerButton((self:GetOptionContainer(arg_50_2).container:GetChild(var_51_0 - 1)))
		end
	end)
end

function StoryPlayer:ShouldAutoTrigger()
	if self.pause or self.stop then
		return false
	end

	return self.autoNext
end

function StoryPlayer:CanSkip()
	return self.step and not self.step:IsImport()
end

function StoryPlayer:CancelAuto()
	self.autoNext = false
end

function StoryPlayer:NextOne()
	self.timeScale = 0.0001

	if self.stage == var_0_1 then
		self.autoNext = true
	elseif self.stage == var_0_5 then
		self.autoNext = true

		self:TriggerEventIfAuto(0)
	elseif self.stage == var_0_6 then
		self:TriggerOptionIfAuto(0, self.step)
	end
end

function StoryPlayer:NextOneImmediately()
	if self.callback then
		self:ClearAnimation()
		self:Clear()
		self.callback()
	end
end

function StoryPlayer:SetLocation(arg_57_1, arg_57_2)
	if not arg_57_1:ExistLocation() then
		self.locationAniEvent:SetEndEvent(nil)
		arg_57_2()

		return
	end

	setActive(self.locationTr, true)

	local var_57_0 = arg_57_1:GetLocation()

	self.locationTxt.text = var_57_0.text

	local function var_57_1()
		self:DelayCall(var_57_0.time, function()
			self.locationAnim:Play("anim_newstoryUI_iocation_out")

			self.locationStatus = var_0_11
		end)
	end

	self.locationAniEvent:SetEndEvent(function()
		if self.locationStatus == var_0_10 then
			var_57_1()
			arg_57_2()
		elseif self.locationStatus == var_0_11 then
			setActive(self.locationTr, false)

			self.locationStatus = var_0_9
		end
	end)
	self.locationAnim:Play("anim_newstoryUI_iocation_in")

	self.locationStatus = var_0_10
end

function StoryPlayer:UpdateIcon(arg_61_1, arg_61_2)
	if not arg_61_1:ExistIcon() then
		setActive(self.iconImage.gameObject, false)
		arg_61_2()

		return
	end

	local var_61_0 = arg_61_1:GetIconData()

	self.iconImage.sprite = LoadSprite(var_61_0.image)

	self.iconImage:SetNativeSize()

	local var_61_1 = self.iconImage.gameObject.transform

	var_61_1.localPosition = var_61_0.pos and Vector3(var_61_0.pos[1], var_61_0.pos[2], 0) or Vector3.one
	var_61_1.localScale = Vector3(var_61_0.scale or 1, var_61_0.scale or 1, 1)

	setActive(self.iconImage.gameObject, true)
	arg_61_2()
end

function StoryPlayer:UpdateOptionTxt(arg_62_1, arg_62_2, arg_62_3, arg_62_4)
	local var_62_0 = arg_62_2:GetComponent(typeof(LayoutElement))
	local var_62_1 = arg_62_2:Find("content")

	if arg_62_1 then
		local var_62_2 = arg_62_2:Find("content_max")
		local var_62_3 = GetPerceptualSize(arg_62_3) >= 17
		local var_62_4 = var_62_3 and var_62_2 or var_62_1

		setActive(var_62_1, not var_62_3)
		setActive(var_62_2, var_62_3)
		setText(var_62_4:Find("Text"), arg_62_3)

		var_62_0.preferredHeight = var_62_4.rect.height
	else
		setText(var_62_1:Find("Text"), arg_62_3)

		var_62_0.preferredHeight = var_62_1.rect.height
	end

	self:UpdateOptionBGWithTB(var_62_1, arg_62_4)
end

function StoryPlayer:UpdateOptionBGWithTB(arg_63_1, arg_63_2)
	local var_63_0 = getProxy(NewEducateProxy):GetCurChar()
	local var_63_1 = arg_63_1:Find("type1")
	local var_63_2 = arg_63_1:Find("type2")

	if var_63_1 then
		setActive(var_63_1, false)
	end

	if var_63_2 then
		setActive(var_63_2, false)
	end

	if var_63_0 and var_63_1 then
		local var_63_3 = arg_63_2 and arg_63_2 == 1

		if arg_63_2 and arg_63_2 == 1 then
			LoadImageSpriteAsync("neweducateicon/" .. var_63_0:GetPersonalityTagOptionBg(arg_63_2), "", var_63_1)
		end

		setActive(var_63_1, var_63_3)
	end

	if var_63_0 and var_63_2 then
		local var_63_4 = arg_63_2 and arg_63_2 == 2

		if arg_63_2 and arg_63_2 == 2 then
			LoadImageSpriteAsync("neweducateicon/" .. var_63_0:GetPersonalityTagOptionBg(arg_63_2), "", var_63_2)
		end

		setActive(var_63_2, var_63_4)
	end

	if arg_63_1:Find("type3") then
		if arg_63_2 and arg_63_2 == 3 then
			arg_63_1:Find("Text").localPosition = Vector2(20, 0)

			setActive(arg_63_1:Find("type3"), true)
		else
			arg_63_1:Find("Text").localPosition = Vector2.zero

			setActive(arg_63_1:Find("type3"), false)
		end
	end

	if arg_63_2 and arg_63_2 == 3 and arg_63_1:Find("icon") then
		setActive(arg_63_1:Find("icon"), false)
		setImageSprite(arg_63_1, (LoadSprite("ui/story_atlas", "option_bg_left_global")))
	end
end

function StoryPlayer:InitBranches(arg_64_1, arg_64_2, arg_64_3, arg_64_4)
	local var_64_0 = false
	local var_64_1 = arg_64_2:GetOptions()
	local var_64_2, var_64_3 = self:GetOptionContainer(arg_64_2)
	local var_64_4 = self.branchCodeList[arg_64_2:GetId()] or {}
	local var_64_5 = GetOrAddComponent(var_64_2.container, typeof(CanvasGroup))

	var_64_5.blocksRaycasts = true
	self.selectedBranchID = nil

	var_64_2:make(function(arg_65_0, arg_65_1, arg_65_2)
		if arg_65_0 == UIItemList.EventUpdate then
			local var_65_0 = arg_65_2
			local var_65_1 = var_64_1[arg_65_1 + 1][1]
			local var_65_2 = var_64_1[arg_65_1 + 1][2]
			local var_65_4 = var_64_1[arg_65_1 + 1][4]
			local var_65_5 = table.contains(var_64_4, var_64_1[arg_65_1 + 1][2])

			onButton(self, arg_65_2, function()
				if self.pause or self.stop then
					return
				end

				if not var_64_0 then
					return
				end

				var_64_0 = false

				seriesAsync({
					function(arg_67_0)
						self:PlayOptionEffect(arg_64_1, arg_64_2, arg_65_1, arg_65_2, var_65_1, var_65_2, var_65_4, var_64_5, var_64_0, arg_67_0)
					end
				}, function()
					pg.m02:sendNotification(STORY_EVENT.OPTION_SELECTED, {
						optionalFlag = var_65_2
					})
					arg_64_3(var_65_1)
				end)
			end, SFX_PANEL)
			setButtonEnabled(var_65_0, not var_65_5)

			GetOrAddComponent(arg_65_2, typeof(CanvasGroup)).alpha = var_65_5 and 0.5 or 1

			self:UpdateOptionTxt(var_64_3, var_65_0, var_65_1, (var_65_4 or nil) and 3)

			if self.script:IsDialogueStyle2() then
				setActive(var_65_0, arg_65_1 == 0)

				if arg_65_1 > 0 then
					LeanTween.delayedCall(0.066 * arg_65_1, System.Action(function()
						setActive(var_65_0, true)
					end))
				end
			end
		end
	end)
	var_64_2:align(#var_64_1)
	self:ShowBranches(arg_64_2, function()
		var_64_0 = true

		if arg_64_4 then
			arg_64_4()
		end
	end)
end

function StoryPlayer:PlayOptionEffect(arg_71_1, arg_71_2, arg_71_3, arg_71_4, arg_71_5, arg_71_6, arg_71_7, arg_71_8, arg_71_9, arg_71_10)
	local var_71_0, var_71_1 = arg_71_2:GetOptionEffects()

	if not var_71_0 or #var_71_0 <= 0 then
		self:OnBranchSelected(arg_71_1, arg_71_2, arg_71_3, arg_71_4, arg_71_5, arg_71_6, arg_71_7, arg_71_8, arg_71_9, arg_71_10)

		return
	end

	local var_71_2 = var_71_0[1]
	local var_71_3 = var_71_0[2]
	local var_71_4 = var_71_1 == StoryStep.OPTION_ANIM_ONLY_ICON or var_71_1 == StoryStep.OPTION_ANIM_BOTH
	local var_71_5 = pg.PoolMgr.GetInstance()

	local function var_71_6(arg_72_0, arg_72_1, arg_72_2)
		var_71_5:LoadPoolAssetAsync("ui/" .. arg_72_0, "", typeof(GameObject), function(arg_73_0)
			setParent(arg_73_0.transform, arg_72_1, false)

			local var_73_0 = arg_73_0.transform:GetComponent(typeof(DftAniEvent))

			var_73_0:SetEndEvent(function()
				var_73_0:SetEndEvent(nil)
				var_71_5:ReturnPoolAsset(arg_72_0, "", arg_73_0)
				arg_72_2()
			end)
			setActive(arg_73_0.transform, true)
		end)
	end

	local var_71_7 = {}

	if var_71_1 == StoryStep.OPTION_ANIM_ONLY_BTN or var_71_1 == StoryStep.OPTION_ANIM_BOTH then
		table.insert(var_71_7, function(arg_75_0)
			var_71_6(var_71_2, arg_71_4, arg_75_0)
		end)
	end

	table.insert(var_71_7, function(arg_76_0)
		self:OnBranchSelected(arg_71_1, arg_71_2, arg_71_3, arg_71_4, arg_71_5, arg_71_6, arg_71_7, arg_71_8, arg_71_9, arg_76_0)
	end)

	local var_71_8 = {
		function(arg_77_0)
			seriesAsync(var_71_7, arg_77_0)
		end
	}

	if var_71_4 then
		table.insert(var_71_8, function(arg_78_0)
			var_71_6(var_71_3, self.frontTr, arg_78_0)
		end)
	end

	arg_71_8.blocksRaycasts = false

	parallelAsync(var_71_8, function()
		arg_71_8.blocksRaycasts = true

		arg_71_10()
	end)
end

function StoryPlayer:OnBranchSelected(arg_80_1, arg_80_2, arg_80_3, arg_80_4, arg_80_5, arg_80_6, arg_80_7, arg_80_8, arg_80_9, arg_80_10)
	self.selectedBranchID = arg_80_3

	self:SetBranchCode(arg_80_1, arg_80_2, arg_80_6)

	if arg_80_7 then
		self:SetGlobalOptionFlag(arg_80_7)
	end

	pg.NewStoryMgr.GetInstance():TrackingOption(arg_80_2:GetOptionIndex(), arg_80_6)

	local var_80_0 = arg_80_4:GetComponent(typeof(Animation))

	if var_80_0 then
		arg_80_8.blocksRaycasts = false

		var_80_0:Play(self.script:GetAnimPrefix() .. "confirm")
		arg_80_4:GetComponent(typeof(DftAniEvent)):SetEndEvent(function()
			setActive(self.optionsCg.gameObject, false)

			arg_80_8.blocksRaycasts = true

			self:HideBranchesWithoutSelected(arg_80_2)
			arg_80_10()
		end)
	else
		setActive(self.optionsCg.gameObject, false)
		self:HideBranchesWithoutSelected(arg_80_2)
		arg_80_10()
	end
end

function StoryPlayer:SetBranchCode(arg_82_1, arg_82_2, arg_82_3)
	arg_82_2:SetBranchCode(arg_82_3)
	arg_82_1:SetBranchCode(arg_82_3)

	local var_82_0 = arg_82_2:GetId()

	self.branchCodeList[var_82_0] = self.branchCodeList[var_82_0] or {}

	table.insert(self.branchCodeList[var_82_0], arg_82_3)
end

function StoryPlayer:SetGlobalOptionFlag(arg_83_1)
	PlayerPrefs.SetInt(StoryStep.GetGlobalFlagKey(arg_83_1.flagID) .. arg_83_1.flagIndex, arg_83_1.flagValue)
end

function StoryPlayer:ShowBranches(arg_84_1, arg_84_2)
	setActive(self.optionsCg.gameObject, true)

	local var_84_0 = self:GetOptionContainer(arg_84_1)

	for iter_84_0 = 0, var_84_0.container.childCount - 1 do
		local var_84_1 = var_84_0.container:GetChild(iter_84_0):GetComponent(typeof(Animation))

		if var_84_1 then
			var_84_1:Play(self.script:GetAnimPrefix() .. "in")
		end
	end

	arg_84_2()
end

function StoryPlayer:HideBranchesWithoutSelected(arg_85_1)
	local var_85_0 = self:GetOptionContainer(arg_85_1)

	for iter_85_0 = 0, var_85_0.container.childCount - 1 do
		if iter_85_0 ~= self.selectedBranchID then
			local var_85_1 = var_85_0.container:GetChild(iter_85_0):GetComponent(typeof(Animation))

			if var_85_1 then
				var_85_1:Play(self.script:GetAnimPrefix() .. "unselected")
			end
		end
	end
end

function StoryPlayer:StartMoveNode(arg_86_1, arg_86_2)
	if not arg_86_1:ExistMovableNode() then
		arg_86_2()

		return
	end

	local var_86_0 = arg_86_1:GetMovableNode()
	local var_86_1 = {}
	local var_86_2 = {}

	for iter_86_0, iter_86_1 in pairs(var_86_0) do
		table.insert(var_86_1, function(arg_87_0)
			self:LoadMovableNode(iter_86_1, function(arg_88_0)
				var_86_2[iter_86_0] = arg_88_0

				arg_87_0()
			end)
		end)
	end

	parallelAsync(var_86_1, function()
		self:MoveAllNode(arg_86_1, var_86_2, var_86_0)
		arg_86_2()
	end)
end

function StoryPlayer:MoveAllNode(arg_90_1, arg_90_2, arg_90_3)
	local var_90_0 = {}

	for iter_90_0, iter_90_1 in pairs(arg_90_2) do
		table.insert(var_90_0, function(arg_91_0)
			self:moveLocalPath(iter_90_1, arg_90_3[iter_90_0].path, arg_90_3[iter_90_0].time, arg_90_3[iter_90_0].delay, arg_90_3[iter_90_0].easeType, arg_91_0)
		end)
	end

	self.moveTargets = arg_90_2

	parallelAsync(var_90_0, function()
		self:ClearMoveNodes(arg_90_1)
	end)
end

local function var_0_12(arg_93_0, arg_93_1, arg_93_2, arg_93_3, arg_93_4)
	local var_93_0 = SpineAnimChar.New()

	var_93_0:SetPaint(arg_93_1)
	var_93_0:Load(true, function(arg_94_0)
		arg_94_0:SetParent(arg_93_0.movePanel)
		arg_94_0:SetLocalScale(Vector3(arg_93_2.scale, arg_93_2.scale, 0))
		arg_94_0:SetLocalPosition(arg_93_3)
		arg_94_0:SetAction(arg_93_2.action, 0)
		arg_94_0:SetName(arg_93_1)

		arg_93_0.spineChars[var_93_0:GetModel()] = var_93_0

		if arg_93_4 then
			arg_93_4(var_93_0:GetModel())
		end
	end)
end

local function var_0_13(arg_95_0, arg_95_1, arg_95_2, arg_95_3)
	local var_95_0 = GameObject.New("movable")

	var_95_0.transform:SetParent(arg_95_0.movePanel)

	var_95_0.transform.localScale = Vector3.zero

	local var_95_1 = GetOrAddComponent(var_95_0, typeof(RectTransform))
	local var_95_2 = GetOrAddComponent(var_95_0, typeof(Image))

	LoadSpriteAsync(arg_95_1, "", function(arg_96_0)
		var_95_2.sprite = arg_96_0

		var_95_2:SetNativeSize()

		var_95_1.localScale = Vector3.one
		var_95_1.localPosition = arg_95_2

		arg_95_3(var_95_1.gameObject)
	end)
end

function StoryPlayer:LoadMovableNode(arg_97_1, arg_97_2)
	local var_97_0 = arg_97_1.path[1] or Vector3.zero

	if arg_97_1.isSpine then
		var_0_12(self, arg_97_1.name, arg_97_1.spineData, var_97_0, arg_97_2)
	else
		var_0_13(self, arg_97_1.name, var_97_0, arg_97_2)
	end
end

function StoryPlayer:ClearMoveNodes(arg_98_1)
	if not arg_98_1:ExistMovableNode() then
		return
	end

	if self.movePanel.childCount <= 0 then
		return
	end

	for iter_98_0, iter_98_1 in ipairs(self.moveTargets or {}) do
		if iter_98_1:GetComponent(typeof(SpineAnimUI)) == nil then
			Destroy(self.movePanel:GetChild(iter_98_0 - 1))
		end
	end

	self.moveTargets = {}

	for iter_98_2, iter_98_3 in pairs(self.spineChars) do
		iter_98_3:Dispose()

		self.spineChars[iter_98_2] = nil
	end

	self.spineChars = {}
end

function StoryPlayer:FadeOutStory(arg_99_1, arg_99_2)
	if not arg_99_1:ShouldFadeout() then
		arg_99_2()

		return
	end

	local var_99_0 = arg_99_1:GetFadeoutTime()

	if not arg_99_1:ShouldWaitFadeout() then
		self:fadeTransform(self._go, 1, 0.3, var_99_0, true)
		arg_99_2()
	else
		self:fadeTransform(self._go, 1, 0.3, var_99_0, true, arg_99_2)
	end
end

function StoryPlayer:GetFadeColor(arg_100_1)
	local var_100_0 = {}
	local var_100_1 = {}

	for iter_100_0, iter_100_1 in ipairs((arg_100_1:GetComponentsInChildren(typeof(Image)):ToTable())) do
		local var_100_2 = {
			name = "_Color",
			color = Color.white
		}

		if iter_100_1.material.shader.name == "UI/GrayScale" then
			var_100_2 = {
				name = "_GrayScale",
				color = Color.New(0.21176470588235294, 0.7137254901960784, 0.07058823529411765)
			}
		elseif iter_100_1.material.shader.name == "UI/Line_Add_Blue" then
			var_100_2 = {
				name = "_GrayScale",
				color = Color.New(1, 1, 1, 0.5882352941176471)
			}
		end

		table.insert(var_100_1, var_100_2)

		if iter_100_1.material == iter_100_1.defaultGraphicMaterial then
			iter_100_1.material = Material.Instantiate(iter_100_1.defaultGraphicMaterial)
		end

		table.insert(var_100_0, iter_100_1.material)
	end

	return var_100_0, var_100_1
end

function StoryPlayer:_SetFadeColor(arg_101_1, arg_101_2, arg_101_3)
	for iter_101_0, iter_101_1 in ipairs(arg_101_1) do
		if not IsNil(iter_101_1) then
			iter_101_1:SetColor(arg_101_2[iter_101_0].name, arg_101_2[iter_101_0].color * Color.New(arg_101_3, arg_101_3, arg_101_3))
		end
	end
end

function StoryPlayer:SetFadeColor(arg_102_1, arg_102_2)
	local var_102_0, var_102_1 = self:GetFadeColor(arg_102_1)

	self:_SetFadeColor(var_102_0, var_102_1, arg_102_2)
end

function StoryPlayer:_RevertFadeColor(arg_103_1, arg_103_2)
	self:_SetFadeColor(arg_103_1, arg_103_2, 1)
end

function StoryPlayer:RevertFadeColor(arg_104_1)
	local var_104_0, var_104_1 = self:GetFadeColor(arg_104_1)

	self:_RevertFadeColor(var_104_0, var_104_1)
end

function StoryPlayer:fadeTransform(arg_105_1, arg_105_2, arg_105_3, arg_105_4, arg_105_5, arg_105_6)
	if arg_105_4 <= 0 then
		if arg_105_6 then
			arg_105_6()
		end

		return
	end

	local var_105_0, var_105_1 = self:GetFadeColor(arg_105_1)

	LeanTween.value(go(arg_105_1), arg_105_2, arg_105_3, arg_105_4):setOnUpdate(System.Action_float(function(arg_106_0)
		self:_SetFadeColor(var_105_0, var_105_1, arg_106_0)
	end)):setOnComplete(System.Action(function()
		if arg_105_5 then
			self:_RevertFadeColor(var_105_0, var_105_1)
		end

		if arg_105_6 then
			arg_105_6()
		end
	end))
end

function StoryPlayer:setPaintingAlpha(arg_108_1, arg_108_2)
	local var_108_0 = {}
	local var_108_1 = {}

	for iter_108_0, iter_108_1 in ipairs((arg_108_1:GetComponentsInChildren(typeof(Image)):ToTable())) do
		local var_108_2 = {
			name = "_Color",
			color = Color.white
		}

		if iter_108_1.material.shader.name == "UI/GrayScale" then
			var_108_2 = {
				name = "_GrayScale",
				color = Color.New(0.21176470588235294, 0.7137254901960784, 0.07058823529411765)
			}
		elseif iter_108_1.material.shader.name == "UI/Line_Add_Blue" then
			var_108_2 = {
				name = "_GrayScale",
				color = Color.New(1, 1, 1, 0.5882352941176471)
			}
		end

		table.insert(var_108_1, var_108_2)

		if iter_108_1.material == iter_108_1.defaultGraphicMaterial then
			iter_108_1.material = Material.Instantiate(iter_108_1.defaultGraphicMaterial)
		end

		table.insert(var_108_0, iter_108_1.material)
	end

	for iter_108_2, iter_108_3 in ipairs(var_108_0) do
		if not IsNil(iter_108_3) then
			iter_108_3:SetColor(var_108_1[iter_108_2].name, var_108_1[iter_108_2].color * Color.New(arg_108_2, arg_108_2, arg_108_2))
		end
	end
end

function StoryPlayer:RegisetEvent(arg_109_1, arg_109_2)
	setButtonEnabled(self._go, not self.autoNext)
	onButton(self, self._go, function()
		if self.pause or self.stop then
			return
		end

		removeOnButton(self._go)
		arg_109_2()
	end, SFX_PANEL)
end

function StoryPlayer:flashEffect(arg_111_1, arg_111_2, arg_111_3, arg_111_4, arg_111_5, arg_111_6)
	self.flashImg.color = arg_111_4 and Color(0, 0, 0) or Color(1, 1, 1)
	self.flashCg.alpha = arg_111_1

	setActive(self.flash, true)
	self:TweenValueForcanvasGroup(self.flashCg, arg_111_1, arg_111_2, arg_111_3, arg_111_5, arg_111_6)
end

function StoryPlayer:Flashout(arg_112_1, arg_112_2)
	local var_112_0, var_112_1, var_112_2, var_112_3 = arg_112_1:GetFlashoutData()

	if not var_112_0 then
		arg_112_2()

		return
	end

	self:flashEffect(var_112_0, var_112_1, var_112_2, var_112_3, 0, arg_112_2)
end

function StoryPlayer:flashin(arg_113_1, arg_113_2)
	local var_113_0, var_113_1, var_113_2, var_113_3, var_113_4 = arg_113_1:GetFlashinData()

	if not var_113_0 then
		arg_113_2()

		return
	end

	self:flashEffect(var_113_0, var_113_1, var_113_2, var_113_3, var_113_4, arg_113_2)
end

function StoryPlayer:UpdateBg(arg_114_1)
	if arg_114_1:ShouldBgGlitchArt() then
		self:SetBgGlitchArt(arg_114_1)
	else
		local var_114_0 = arg_114_1:GetBgName()

		if var_114_0 then
			setActive(self.bgPanel, true)

			self.bgPanelCg.alpha = 1
			self.bgImage.color = Color.New(1, 1, 1)
			self.bgImage.sprite = self:GetBg(var_114_0)
		end

		local var_114_1 = arg_114_1:GetBgShadow()

		if var_114_1 then
			local var_114_2 = self.bgImage

			self:TweenValue(self.bgImage, var_114_1[1], var_114_1[2], var_114_1[3], 0, function(arg_115_0)
				var_114_2.color = Color.New(arg_115_0, arg_115_0, arg_115_0)
			end, nil)
		end

		if arg_114_1:IsBlackBg() then
			setActive(self.curtain, true)

			self.curtainCg.alpha = 1
		end

		local var_114_3, var_114_4 = arg_114_1:IsBlackFrontGround()

		if var_114_3 then
			self.curtainFCg.alpha = var_114_4
		end

		setActive(self.curtainF, var_114_3)
	end

	self:ApplyOldPhotoEffect(arg_114_1)
	self:OnBgUpdate(arg_114_1)

	self.curtain:GetComponent(typeof(Image)).color = arg_114_1:GetBgColor()
end

function StoryPlayer:ApplyOldPhotoEffect(arg_116_1)
	local var_116_0 = arg_116_1:OldPhotoEffect()
	local var_116_1 = var_116_0 ~= nil

	setActive(self.oldPhoto.gameObject, var_116_0 ~= nil)

	if var_116_1 then
		self.oldPhoto.color = type(var_116_0) == "table" and Color.New(var_116_0[1], var_116_0[2], var_116_0[3], var_116_0[4]) or Color.New(0.62, 0.58, 0.14, 0.36)
	end
end

function StoryPlayer:SetBgGlitchArt(arg_117_1)
	setActive(self.bgPanel, false)
	setActive(self.bgGlitch, true)
end

function StoryPlayer:GetBg(arg_118_1)
	self.bgs[arg_118_1] = self.bgs[arg_118_1] or LoadSprite("bg/" .. arg_118_1)

	return self.bgs[arg_118_1]
end

function StoryPlayer:LoadEffects(arg_119_1, arg_119_2)
	local var_119_0 = arg_119_1:GetEffects()

	if #var_119_0 <= 0 then
		arg_119_2()

		return
	end

	local var_119_1 = {}

	for iter_119_0, iter_119_1 in ipairs(var_119_0) do
		local var_119_2 = iter_119_1.name
		local var_119_3 = iter_119_1.active
		local var_119_4 = iter_119_1.interlayer
		local var_119_5 = iter_119_1.center
		local var_119_6 = iter_119_1.adapt
		local var_119_7 = self.effectPanel:Find(iter_119_1.name) or self.centerPanel:Find(var_119_2)

		if var_119_7 then
			setActive(var_119_7, var_119_3)
			setParent(var_119_7, (iter_119_1.center or nil) and (self.centerPanel or self.effectPanel.transform))

			if var_119_4 then
				self:UpdateEffectInterLayer(var_119_2, var_119_7)
			end

			if not var_119_3 then
				self:ClearEffectInterlayer(var_119_2)
			elseif isActive(var_119_7) then
				setActive(var_119_7, false)
				setActive(var_119_7, true)
			end

			if var_119_6 then
				self:AdaptEffect(var_119_7)
			end
		else
			local var_119_8 = ""

			if checkABExist("ui/" .. var_119_2) then
				var_119_8 = "ui"
			elseif checkABExist("effect/" .. var_119_2) then
				var_119_8 = "effect"
			end

			if var_119_8 and var_119_8 ~= "" then
				table.insert(var_119_1, function(arg_120_0)
					LoadAnyAsync(var_119_8 .. "/" .. var_119_2, "", typeof(GameObject), function(arg_121_0)
						setParent(arg_121_0, (var_119_5 or nil) and (self.centerPanel or self.effectPanel.transform))

						arg_121_0.transform.localScale = Vector3.one

						setActive(arg_121_0, var_119_3)

						arg_121_0.name = var_119_2

						if var_119_4 then
							self:UpdateEffectInterLayer(var_119_2, arg_121_0)
						end

						if var_119_3 == false then
							self:ClearEffectInterlayer(var_119_2)
						end

						if var_119_6 then
							self:AdaptEffect(arg_121_0)
						end

						arg_120_0()
					end)
				end)
			else
				originalPrint("not found effect", var_119_2)
			end
		end
	end

	parallelAsync(var_119_1, arg_119_2)
end

function StoryPlayer:AdaptEffect(arg_122_1)
	local var_122_0 = pg.UIMgr.GetInstance().OverlayMain.parent.sizeDelta
	local var_122_1 = 1

	var_122_1 = 1.7777777777777777 < var_122_0.x / var_122_0.y and var_122_0.x / var_122_0.y / 1.7777777777777777 or 1.7777777777777777 / (var_122_0.x / var_122_0.y)
	tf(arg_122_1).localScale = Vector3(var_122_1, var_122_1, var_122_1)
end

function StoryPlayer:UpdateEffectInterLayer(arg_123_1, arg_123_2)
	local var_123_0 = self._go:GetComponent(typeof(Canvas)).sortingOrder

	for iter_123_0, iter_123_1 in ipairs((arg_123_2:GetComponentsInChildren(typeof("UnityEngine.ParticleSystemRenderer")):ToTable())) do
		if var_123_0 < iter_123_1.sortingOrder then
			var_123_0 = iter_123_1.sortingOrder
		end
	end

	local var_123_1 = GetOrAddComponent(self.actorTr, typeof(Canvas))

	var_123_1.overrideSorting = true
	var_123_1.sortingOrder = var_123_0 + 1

	local var_123_2 = GetOrAddComponent(self.frontTr, typeof(Canvas))

	var_123_2.overrideSorting = true
	var_123_2.sortingOrder = var_123_0 + 1 + 10
	self.activeInterLayer = arg_123_1

	GetOrAddComponent(self.frontTr, typeof(GraphicRaycaster))
end

function StoryPlayer:ClearEffectInterlayer(arg_124_1)
	if self.activeInterLayer == arg_124_1 then
		RemoveComponent(self.frontTr, "GraphicRaycaster")
		RemoveComponent(self.actorTr, "Canvas")
		RemoveComponent(self.frontTr, "Canvas")

		self.activeInterLayer = nil
	end
end

function StoryPlayer:ClearEffects()
	removeAllChildren(self.effectPanel)
	removeAllChildren(self.centerPanel)

	if self.activeInterLayer ~= nil then
		self:ClearEffectInterlayer(self.activeInterLayer)
	end
end

function StoryPlayer:PlaySoundEffect(arg_126_1)
	if arg_126_1:ShouldPlaySoundEffect() then
		local var_126_0, var_126_1 = arg_126_1:GetSoundeffect()

		self:DelayCall(var_126_1, function()
			pg.CriMgr.GetInstance():PlaySoundEffect_V3(var_126_0)
		end)
	end

	if arg_126_1:ShouldPlayVoice() then
		self:PlayVoice(arg_126_1)
	elseif arg_126_1:ShouldStopVoice() then
		self:StopVoice()
	end
end

function StoryPlayer:StopVoice()
	if self.currentVoice then
		self.currentVoice:Stop(true)

		self.currentVoice = nil
	end
end

function StoryPlayer:PlayVoice(arg_129_1)
	if self.voiceDelayTimer then
		self.voiceDelayTimer:Stop()

		self.voiceDelayTimer = nil
	end

	self:StopVoice()

	local var_129_0, var_129_1 = arg_129_1:GetVoice()
	local var_129_2

	var_129_2 = self:CreateDelayTimer(var_129_1, function()
		if var_129_2 then
			var_129_2:Stop()
		end

		if self.voiceDelayTimer then
			self.voiceDelayTimer = nil
		end

		pg.CriMgr.GetInstance():PlaySoundEffect_V3(var_129_0, function(arg_131_0)
			if arg_131_0 then
				self.currentVoice = arg_131_0.playback
			end
		end)
	end)
	self.voiceDelayTimer = nil
end

function StoryPlayer:Reset(arg_132_1, arg_132_2, arg_132_3)
	setActive(self.spAnimPanel, false)
	setActive(self.castPanel, false)
	setActive(self.bgPanel, false)
	setActive(self.frontTr, true)

	if arg_132_1 and arg_132_1:IsDialogueMode() and arg_132_2 and arg_132_2:IsDialogueMode() then
		-- block empty
	else
		setActive(self.dialoguePanel, false)
	end

	setActive(self.asidePanel, false)
	setActive(self.curtain, false)
	setActive(self.flash, false)
	setActive(self.optionsCg.gameObject, false)
	setActive(self.bgGlitch, false)
	setActive(self.locationTr, false)

	self.locationTr.localPosition = self.locationTrPos
	self.locationStatus = var_0_9
	self.flashCg.alpha = 1
	self.goCG.alpha = 1

	self.animationPlayer:Stop()
	self:OnReset(arg_132_1, arg_132_2, arg_132_3)
end

function StoryPlayer:Clear(arg_133_1)
	if self.step then
		self:ClearMoveNodes(self.step)
	end

	self.bgs = {}
	self.skipOption = nil
	self.step = nil
	self.goCG.alpha = 1
	self.callback = nil
	self.autoNext = nil
	self.script = nil
	self.bgImage.sprite = nil

	self:OnClear()

	if arg_133_1 then
		arg_133_1()
	end

	pg.DelegateInfo.New(self)
end

function StoryPlayer:StoryEnd(arg_134_1)
	setActive(self.iconImage.gameObject, false)

	self.iconImage.sprite = nil
	self.branchCodeList = {}
	self.stop = false
	self.pause = false

	if self.voiceDelayTimer then
		self.voiceDelayTimer:Stop()

		self.voiceDelayTimer = nil
	end

	if self.currentVoice then
		self.currentVoice:Stop(true)

		self.currentVoice = nil
	end

	self:ClearCheckDispatcher()
	self:ClearEffects()
	self:Clear()
	self:OnEnd(arg_134_1)
end

function StoryPlayer:PlayBgm(arg_135_1)
	if arg_135_1:ShouldStopBgm() then
		self:StopBgm()
	end

	if arg_135_1:ShoulePlayBgm() then
		local var_135_0, var_135_1, var_135_2 = arg_135_1:GetBgmData()

		self:DelayCall(var_135_1, function()
			self:RevertBgmVolume()
			pg.BgmMgr.GetInstance():TempPlay(var_135_0)
		end)

		if var_135_2 and var_135_2 > 0 then
			self.defaultBgmVolume = pg.CriMgr.GetInstance():getBGMVolume()

			pg.CriMgr.GetInstance():setBGMVolume(var_135_2)
		end
	end
end

function StoryPlayer:StopBgm(arg_137_1)
	self:RevertBgmVolume()
	pg.BgmMgr.GetInstance():StopPlay()
end

function StoryPlayer:RevertBgmVolume()
	if self.defaultBgmVolume then
		pg.CriMgr.GetInstance():setBGMVolume(self.defaultBgmVolume)

		self.defaultBgmVolume = nil
	end
end

function StoryPlayer:StartUIAnimations(arg_139_1, arg_139_2)
	parallelAsync({
		function(arg_140_0)
			self:StartBlinkAnimation(arg_139_1, arg_140_0)
		end,
		function(arg_141_0)
			self:StartBlinkWithColorAnimation(arg_139_1, arg_141_0)
		end,
		function(arg_142_0)
			self:OnStartUIAnimations(arg_139_1, arg_142_0)
		end
	}, arg_139_2)
end

function StoryPlayer:StartBlinkAnimation(arg_143_1, arg_143_2)
	if arg_143_1:ShouldBlink() then
		local var_143_0 = arg_143_1:GetBlinkData()
		local var_143_1 = var_143_0.number
		local var_143_2 = var_143_0.dur
		local var_143_4 = var_143_0.alpha[1]
		local var_143_5 = var_143_0.alpha[2]
		local var_143_6 = var_143_0.wait

		self.flashImg.color = var_143_0.black and Color(0, 0, 0) or Color(1, 1, 1)

		setActive(self.flash, true)

		local var_143_8 = {}

		for iter_143_0 = 1, var_143_1 do
			table.insert(var_143_8, function(arg_144_0)
				self:TweenAlpha(self.flash, var_143_4, var_143_5, var_143_2 / 2, 0, function()
					self:TweenAlpha(self.flash, var_143_5, var_143_4, var_143_2 / 2, var_143_6, arg_144_0)
				end)
			end)
		end

		seriesAsync(var_143_8, function()
			setActive(self.flash, false)
		end)
	end

	arg_143_2()
end

function StoryPlayer:StartBlinkWithColorAnimation(arg_147_1, arg_147_2)
	if arg_147_1:ShouldBlinkWithColor() then
		local var_147_0 = arg_147_1:GetBlinkWithColorData()

		self.flashImg.color = Color(var_147_0.color[1], var_147_0.color[2], var_147_0.color[3], var_147_0.color[4])

		setActive(self.flash, true)

		local var_147_1 = {}

		for iter_147_0, iter_147_1 in ipairs(var_147_0.alpha) do
			local var_147_2 = iter_147_1[1]
			local var_147_3 = iter_147_1[2]
			local var_147_4 = iter_147_1[3]
			local var_147_5 = iter_147_1[4]

			table.insert(var_147_1, function(arg_148_0)
				self:TweenValue(self.flash, var_147_2, var_147_3, var_147_4, var_147_5, function(arg_149_0)
					self.flashCg.alpha = arg_149_0
				end, arg_148_0)
			end)
		end

		parallelAsync(var_147_1, function()
			setActive(self.flash, false)
		end)
	end

	arg_147_2()
end

function StoryPlayer:OnStart(arg_151_1)
	return
end

function StoryPlayer:OnReset(arg_152_1, arg_152_2, arg_152_3)
	arg_152_3()
end

function StoryPlayer:OnBgUpdate(arg_153_1)
	return
end

function StoryPlayer:OnInit(arg_154_1, arg_154_2, arg_154_3)
	if arg_154_3 then
		arg_154_3()
	end
end

function StoryPlayer:OnStartUIAnimations(arg_155_1, arg_155_2)
	if arg_155_2 then
		arg_155_2()
	end
end

function StoryPlayer:OnEnter(arg_156_1, arg_156_2, arg_156_3)
	if arg_156_3 then
		arg_156_3()
	end
end

function StoryPlayer:OnWillExit(arg_157_1, arg_157_2, arg_157_3)
	arg_157_3()
end

function StoryPlayer:OnWillClear(arg_158_1)
	return
end

function StoryPlayer:OnClear()
	return
end

function StoryPlayer:OnEnd(arg_160_1)
	return
end

return StoryPlayer
