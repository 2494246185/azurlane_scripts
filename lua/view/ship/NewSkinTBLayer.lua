local NewSkinTBLayer = class("NewSkinTBLayer", import("view.ship.NewSkinLayer"))

function NewSkinTBLayer:getUIName()
	return "NewSkinUI"
end

function NewSkinTBLayer:getResource()
	local var_2_0 = {}

	var_2_0[1] = self.contextData.skinId and ShipSkin.GetBgPrint(self.contextData.skinId, true) or nil

	return table.insertto(var_2_0, NewSkinTBLayer.super.getResource(self))
end

function NewSkinTBLayer:preload(arg_3_1)
	local var_3_0 = ShipSkin.GetBgPrint(self.contextData.skinId, true)

	if var_3_0 then
		LoadSpriteAsync(var_3_0, "", arg_3_1)
	else
		existCall(arg_3_1)
	end
end

function NewSkinTBLayer:setSkinPri(arg_4_1)
	self._loader:GetPrefab("ui/getrole", "", false, function(arg_5_0)
		arg_5_0.layer = LayerMask.NameToLayer("UI")
		arg_5_0.transform.localPosition = Vector3(0, 0, -10)

		setParent(arg_5_0, self._tf, false)
		setActive(arg_5_0, false)
		onNextTick(function()
			setActive(arg_5_0, true)
		end)
		pg.CriMgr.GetInstance():PlaySoundEffect_V3(SFX_UI_DOCKYARD_CHARGET)
	end)

	self.cg.alpha = 1
	self._shade:GetComponent(typeof(Image)).color = Color.New(0, 0, 0, 0)

	self:recyclePainting()

	self._skinConfig = pg.ship_skin_template[arg_4_1]

	local var_4_0 = self._skinConfig.bg_sp and self._skinConfig.bg_sp ~= "" and self._skinConfig.bg_sp or self._skinConfig.bg and #self._skinConfig.bg > 0 and self._skinConfig.bg or self._skinConfig.rarity_bg and #self._skinConfig.rarity_bg > 0 and self._skinConfig.rarity_bg

	if var_4_0 then
		pg.DynamicBgMgr.GetInstance():LoadBg(self, var_4_0, self._bg, self._staticBg, function(arg_7_0)
			self.isLoadBg = true
		end, function(arg_8_0)
			self.isLoadBg = true
		end)
	end

	self._loader:GetPaintingPrefab({
		self._paintingTF,
		self._skinConfig.painting,
		"huode"
	}, true, nil)

	self._skinName.text = i18n("ship_newSkin_name", self._skinConfig.name)

	local var_4_4, var_4_5, var_4_6 = EducateCharWordHelper.GetWordAndCV(NewEducateHelper.GetSecIdBySkinId(arg_4_1), "login")
	local var_4_7 = var_4_5

	setWidgetText(self._dialogue, SwitchSpecialChar(var_4_6, true), "desc/Text")

	self._dialogue.transform.localScale = Vector3(0, 1, 1)

	SetActive(self._dialogue, false)
	SetActive(self._dialogue, true)
	LeanTween.scale(self._dialogue, Vector3(1, 1, 1), 0.1):setOnComplete(System.Action(function()
		setActive(self._shade, false)
		setActive(self.clickTF, true)
		self:voice(var_4_7)
	end))
end

function NewSkinTBLayer:didEnter()
	self.shipName = NewEducateHelper.GetShipNameBySecId(self.contextData.secId)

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
	onButton(self, self.changeSkinBtn, function()
		if NewEducateHelper.IsUnlockDefaultShip(NewEducateHelper.GetSecIdBySkinId(self.contextData.skinId)) then
			self.hideExitTip = true

			self:emit(NewSkinTBMediator.GO_SET_TB_SKIN)
		else
			pg.TipsMgr.GetInstance():ShowTips(i18n("secretary_special_character_buy_unlock"))
		end
	end)

	if self.contextData.isClose then
		onNextTick(function()
			self:closeView()
		end)
	end
end

function NewSkinTBLayer:willExit()
	pg.CpkPlayMgr.GetInstance():DisposeCpkMovie()

	if not self.hideExitTip then
		pg.TipsMgr.GetInstance():ShowTips(i18n("ship_newSkinLayer_get", NewEducateHelper.GetShipNameBySecId(self.contextData.secId), pg.ship_skin_template[self.contextData.skinId].name), COLOR_GREEN)
	end

	self:recyclePainting()
	pg.UIMgr.GetInstance():UnOverlayPanel(self._tf)
	self:stopVoice()

	if self.loadedCVBankName then
		pg.CriMgr.UnloadCVBank(self.loadedCVBankName)

		self.loadedCVBankName = nil
	end

	self.selectShipPage:Destroy()
	cameraPaintViewAdjust(false)
end

function NewSkinTBLayer:recyclePainting()
	self._loader:RemoveInst(self._paintingTF)
end

return NewSkinTBLayer
