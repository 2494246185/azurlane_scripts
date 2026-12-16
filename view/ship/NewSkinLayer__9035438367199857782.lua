local NewSkinLayer = class("NewSkinLayer", import("..base.BaseUI"))

NewSkinLayer.PAINT_DURATION = 0.35
NewSkinLayer.STAR_DURATION = 0.5

function NewSkinLayer:getUIName()
	return "NewSkinUI"
end

function NewSkinLayer:getResource()
	return table.insertto({
		ShipSkin.GetBgPrint(self.contextData.skinId)
	}, NewSkinLayer.super.getResource(self))
end

function NewSkinLayer:preload(arg_3_1)
	LoadSpriteAsync(ShipSkin.GetBgPrint(self.contextData.skinId), "", arg_3_1)
end

function NewSkinLayer:init()
	self._shake = self._tf:Find("shake_panel")
	self._shade = self._tf:Find("shade")
	self._bg = self._shake:Find("bg")
	self._staticBg = self._bg:Find("static_bg")
	self._paintingTF = self._shake:Find("paint")
	self._dialogue = self._shake:Find("dialogue")
	self._skinName = self._dialogue:Find("name"):GetComponent(typeof(Text))
	self._left = self._shake:Find("left_panel")
	self._viewBtn = self._left:Find("view_btn")
	self._shareBtn = self._left:Find("share_btn")
	self.clickTF = self._shake:Find("click")
	self.newTF = self._shake:Find("New")
	self.timelimit = self._shake:Find("timelimit")

	setActive(self.newTF, false)

	self.changeSkinBtn = self._shake:Find("set_skin_btn")
	self.selectPanel = self._tf:Find("select_ship_panel")
	self.isTimeLimit = self.contextData.timeLimit

	setActive(self.timelimit, self.isTimeLimit)
	pg.UIMgr.GetInstance():OverlayPanel(self._tf)

	self.isLoadBg = false
	self.selectShipPage = ChangeShipSkinPage.New(self._parentTf, self.event)
	self.selectShipPage.isNew = true

	function self.selectShipPage.hideCallback()
		self:closeView()
	end
end

function NewSkinLayer:voice(arg_6_1)
	if not arg_6_1 then
		return
	end

	self:stopVoice()

	self._currentVoice = arg_6_1

	pg.CriMgr.GetInstance():PlaySoundEffect_V3(arg_6_1)
end

function NewSkinLayer:stopVoice()
	if self._currentVoice then
		pg.CriMgr.GetInstance():UnloadSoundEffect_V3(self._currentVoice)
	end

	self._currentVoice = nil
end

function NewSkinLayer:setSkin(arg_8_1)
	self.cg = GetOrAddComponent(self._tf, typeof(CanvasGroup))
	self.cg.alpha = 0

	setActive(self._shade, true)

	self._shade:GetComponent(typeof(Image)).color = Color.New(0, 0, 0, 1)

	if checkABExist("ui/skinunlockanim/" .. "star_level_unlock_anim_" .. arg_8_1) then
		self:playOpening(function()
			self:setSkinPri(arg_8_1)
		end, "star_level_unlock_anim_" .. arg_8_1)
	else
		self:setSkinPri(arg_8_1)
	end
end

function NewSkinLayer:setSkinPri(arg_10_1)
	self._loader:GetPrefab("ui/getrole", "", false, function(arg_11_0)
		arg_11_0.layer = LayerMask.NameToLayer("UI")
		arg_11_0.transform.localPosition = Vector3(0, 0, -10)

		setParent(arg_11_0, self._tf, false)
		setActive(arg_11_0, false)
		onNextTick(function()
			setActive(arg_11_0, true)
		end)
		pg.CriMgr.GetInstance():PlaySoundEffect_V3(SFX_UI_DOCKYARD_CHARGET)
	end)

	self.cg.alpha = 1
	self._shade:GetComponent(typeof(Image)).color = Color.New(0, 0, 0, 0)
	self._skinConfig = pg.ship_skin_template[arg_10_1]

	local var_10_0 = pg.ship_skin_template[arg_10_1].ship_group
	local var_10_1 = pg.ship_data_statistics[self._skinConfig.ship_group * 10 + 1]
	local var_10_2 = self._skinConfig.bg_sp and self._skinConfig.bg_sp ~= "" and self._skinConfig.bg_sp or self._skinConfig.bg and #self._skinConfig.bg > 0 and self._skinConfig.bg or self._skinConfig.rarity_bg and #self._skinConfig.rarity_bg > 0 and self._skinConfig.rarity_bg

	if var_10_2 then
		pg.DynamicBgMgr.GetInstance():LoadBg(self, var_10_2, self._bg, self._staticBg, function(arg_13_0)
			self.isLoadBg = true
		end, function(arg_14_0)
			self.isLoadBg = true
		end)
	else
		LoadSpriteAsync("newshipbg/bg_" .. shipRarity2bgPrint(var_10_1.rarity, ShipGroup.IsBluePrintGroup(var_10_0), ShipGroup.IsMetaGroup(var_10_0)), "", function(arg_15_0)
			setImageSprite(self._staticBg, arg_15_0, true)

			self.isLoadBg = true
		end)
	end

	self._loader:GetPaintingPrefab({
		self._paintingTF,
		self._skinConfig.painting,
		"huode"
	}, true, nil)

	self._skinName.text = i18n("ship_newSkin_name", self._skinConfig.name)

	local var_10_5
	local var_10_6 = ShipWordHelper.RawGetWord(arg_10_1, ShipWordHelper.WORD_TYPE_UNLOCK)

	if "" == "" then
		local var_10_7

		var_10_7, var_10_5, var_10_6 = ShipWordHelper.GetWordAndCV(arg_10_1, ShipWordHelper.WORD_TYPE_DROP)
	else
		local var_10_8

		var_10_8, var_10_5, var_10_6 = ShipWordHelper.GetWordAndCV(arg_10_1, ShipWordHelper.WORD_TYPE_UNLOCK)
	end

	setWidgetText(self._dialogue, SwitchSpecialChar(var_10_6, true), "desc/Text")

	self._dialogue.transform.localScale = Vector3(0, 1, 1)

	SetActive(self._dialogue, false)
	SetActive(self._dialogue, true)
	LeanTween.scale(self._dialogue, Vector3(1, 1, 1), 0.1):setOnComplete(System.Action(function()
		setActive(self._shade, false)
		setActive(self.clickTF, true)
		self:voice(var_10_5)
	end))
end

function NewSkinLayer:showExitTip()
	pg.MsgboxMgr.GetInstance():ShowMsgBox({
		content = i18n("give_up_cloth_change"),
		onYes = function()
			self:emit(NewSkinLayer.ON_CLOSE)
		end
	})
end

function NewSkinLayer:didEnter()
	self.shipName = pg.ship_skin_template[ShipWordHelper.GetDefaultSkin(self.contextData.skinId)].name

	onButton(self, self._viewBtn, function()
		self.isInView = true

		self:paintView()
		setActive(self.clickTF, false)
	end, SFX_PANEL)
	onButton(self, self._shareBtn, function()
		pg.ShareMgr.GetInstance():Share(pg.ShareMgr.TypeNewSkin)
	end, SFX_PANEL)
	onButton(self, self.clickTF, function()
		if self.isInView or not self.isLoadBg then
			return
		end

		self:showExitTip()
	end, SFX_CANCEL)

	self.sameShipVOs = self:GetShips(self.contextData.skinId)

	self:onSwitch(self.changeSkinBtn, #self.sameShipVOs > 0)
	self:DoNpcSkinTip(self.contextData.skinId)
end

function NewSkinLayer:DoNpcSkinTip(arg_23_1)
	local var_23_0, var_23_1 = ShipSkin.New({
		id = arg_23_1
	}):AvailableForNpc()

	if var_23_0 then
		local var_23_2 = getProxy(ActivityProxy):RawGetActivityById(var_23_1.activityNpc)

		if not var_23_2 or var_23_2:isEnd() then
			return
		end

		MainNpcFlagShipExpirationReminder.New():ShowMsgBox(var_23_2.id, var_23_2:GetLeftDay(), function()
			return
		end)
	end
end

function NewSkinLayer:GetShips(arg_25_1)
	local var_25_0 = getProxy(BayProxy):CanUseShareSkinPhantoms(arg_25_1)

	table.sort(var_25_0, CompareFuncs({
		function(arg_26_0)
			return arg_26_0:getSkinId() == arg_25_1 and 1 or 0
		end,
		function(arg_27_0)
			return -arg_27_0.level
		end,
		function(arg_28_0)
			return -arg_28_0:getStar()
		end,
		function(arg_29_0)
			return arg_29_0.inFleet and 0 or 1
		end,
		function(arg_30_0)
			return arg_30_0.createTime
		end
	}))

	return var_25_0
end

function NewSkinLayer:onBackPressed()
	pg.CriMgr.GetInstance():PlaySoundEffect_V3(SFX_CANCEL)

	if self.isInView then
		self:hidePaintView(true)

		return
	end

	if self.selectShipPage:isShowing() then
		self.selectShipPage:Hide()

		return
	end

	if isActive(self.clickTF) then
		triggerButton(self.clickTF)
	end
end

function NewSkinLayer:onSwitch(arg_32_1, arg_32_2)
	onButton(self, arg_32_1, function()
		if arg_32_2 then
			self:openSelectPanel()
		else
			pg.TipsMgr.GetInstance():ShowTips(i18n("err_cloth_change_noship", self.shipName))
		end
	end)
end

function NewSkinLayer:paintView()
	local var_34_0 = {}

	while 0 < self._shake.childCount do
		local var_34_1 = self._shake:GetChild(0)

		if var_34_1.gameObject.activeSelf and var_34_1 ~= self._paintingTF and var_34_1 ~= self._bg then
			var_34_0[#var_34_0 + 1] = var_34_1

			setActive(var_34_1, false)
		end
	end

	openPortrait()

	local var_34_3 = self._paintingTF.anchoredPosition.x
	local var_34_4 = self._paintingTF.anchoredPosition.y
	local var_34_5 = self._tf.rect.width / UnityEngine.Screen.width
	local var_34_6 = self._tf.rect.height / UnityEngine.Screen.height
	local var_34_7 = self._paintingTF.rect.width / 2
	local var_34_8 = self._paintingTF.rect.height / 2
	local var_34_9
	local var_34_10

	if not LeanTween.isTweening(go(self._paintingTF)) then
		LeanTween.moveX(rtf(self._paintingTF), 150, 0.5):setEase(LeanTweenType.easeInOutSine)
	end

	local var_34_11 = GetOrAddComponent(self._bg, "MultiTouchZoom")

	var_34_11:SetZoomTarget(self._paintingTF)

	local var_34_12 = GetOrAddComponent(self._bg, "EventTriggerListener")
	local var_34_13 = true

	var_34_11.enabled = true
	var_34_12.enabled = true

	local var_34_14 = false

	var_34_12:AddPointDownFunc(function(arg_35_0)
		if Input.touchCount == 1 or IsUnityEditor then
			var_34_14 = true
			var_34_13 = true
		elseif Input.touchCount >= 2 then
			var_34_13 = false
			var_34_14 = false
		end
	end)
	var_34_12:AddPointUpFunc(function(arg_36_0)
		if Input.touchCount <= 2 then
			var_34_13 = true
		end
	end)
	var_34_12:AddBeginDragFunc(function(arg_37_0, arg_37_1)
		var_34_14 = false
		var_34_9 = arg_37_1.position.x * var_34_5 - var_34_7 - tf(self._paintingTF).localPosition.x
		var_34_10 = arg_37_1.position.y * var_34_6 - var_34_8 - tf(self._paintingTF).localPosition.y
	end)
	var_34_12:AddDragFunc(function(arg_38_0, arg_38_1)
		if var_34_13 then
			local var_38_0 = tf(self._paintingTF).localPosition

			tf(self._paintingTF).localPosition = Vector3(arg_38_1.position.x * var_34_5 - var_34_7 - var_34_9, arg_38_1.position.y * var_34_6 - var_34_8 - var_34_10, -22)
		end
	end)
	onButton(self, self._bg, function()
		self:hidePaintView()
	end, SFX_CANCEL)

	function NewSkinLayer:hidePaintView(arg_40_1)
		if not arg_40_1 and not var_34_14 then
			return
		end

		var_34_12.enabled = false
		var_34_11.enabled = false

		RemoveComponent(self._bg, "Button")

		for iter_40_0, iter_40_1 in ipairs(var_34_0) do
			setActive(iter_40_1, true)
		end

		closePortrait()
		LeanTween.cancel(go(self._paintingTF))

		self._paintingTF.localScale = Vector3(1, 1, 1)

		setAnchoredPosition(self._paintingTF, {
			x = var_34_3,
			y = var_34_4
		})

		self.isInView = false

		setActive(self.clickTF, true)
	end
end

function NewSkinLayer:openSelectPanel()
	self.selectShipPage:ExecuteAction("Show", ShipSkin.New({
		id = self.contextData.skinId
	}))
end

function NewSkinLayer:updateShipCards()
	for iter_42_0, iter_42_1 in pairs(self.shipCards or {}) do
		if self.sameShipVOs[iter_42_0] then
			iter_42_1:update(self.sameShipVOs[iter_42_0], self.contextData.skinId)
		end
	end
end

function NewSkinLayer:playOpening(arg_43_1, arg_43_2)
	pg.CpkPlayMgr.GetInstance():PlayCpkMovie(function()
		return
	end, function()
		if arg_43_1 then
			arg_43_1()
		end
	end, "ui/skinunlockanim", arg_43_2, false, false)
end

function NewSkinLayer:willExit()
	pg.CpkPlayMgr.GetInstance():DisposeCpkMovie()
	pg.TipsMgr.GetInstance():ShowTips(i18n("ship_newSkinLayer_get", pg.ship_data_statistics[self._skinConfig.ship_group * 10 + 1].name, self._skinConfig.name), COLOR_GREEN)
	pg.UIMgr.GetInstance():UnOverlayPanel(self._tf)
	self:stopVoice()

	if self.loadedCVBankName then
		pg.CriMgr.UnloadCVBank(self.loadedCVBankName)

		self.loadedCVBankName = nil
	end

	self.selectShipPage:Destroy()
	cameraPaintViewAdjust(false)
end

return NewSkinLayer
