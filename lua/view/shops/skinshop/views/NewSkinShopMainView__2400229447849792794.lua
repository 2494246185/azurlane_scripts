local NewSkinShopMainView = class("NewSkinShopMainView", import("view.base.BaseEventLogic"))

NewSkinShopMainView.EVT_SHOW_OR_HIDE_PURCHASE_VIEW = "NewSkinShopMainView:EVT_SHOW_OR_HIDE_PURCHASE_VIEW"
NewSkinShopMainView.EVT_ON_PURCHASE = "NewSkinShopMainView:EVT_ON_PURCHASE"

local var_0_1 = 1
local var_0_2 = 2
local var_0_3 = 3
local var_0_4 = 1
local var_0_5 = 2
local var_0_6 = 3
local var_0_7 = 4
local var_0_8 = 5
local var_0_9 = 6
local var_0_10 = 7
local var_0_11 = 8

local function var_0_12(arg_1_0)
	NewSkinShopMainView.obtainBtnSpriteNames = NewSkinShopMainView.obtainBtnSpriteNames or {
		[var_0_4] = "yigoumai_butten",
		[var_0_5] = "goumai_butten",
		[var_0_6] = "qianwanghuoqu_butten",
		[var_0_7] = "item_buy",
		[var_0_8] = "furniture_shop",
		[var_0_9] = "tiyan_btn",
		[var_0_10] = "item_buy",
		[var_0_11] = "buy_with_gift"
	}

	return NewSkinShopMainView.obtainBtnSpriteNames[arg_1_0]
end

function NewSkinShopMainView:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function NewSkinShopMainView:Ctor(arg_3_1, arg_3_2, arg_3_3)
	pg.DelegateInfo.New(self)
	NewSkinShopMainView.super.Ctor(self, arg_3_2)

	self.contextData = arg_3_3
	self._go = arg_3_1.gameObject
	self._tf = arg_3_1
	self.overlay = self._tf:Find("overlay")
	self.titleTr = self._tf:Find("overlay/title")
	self.skinNameTxt = self._tf:Find("overlay/title/skin_name"):GetComponent(typeof(Text))
	self.shipNameTxt = self._tf:Find("overlay/title/name"):GetComponent(typeof(Text))
	self.timeLimitTr = self._tf:Find("overlay/title/limit_time")
	self.timeLimitTxt = self.timeLimitTr:Find("Text"):GetComponent(typeof(Text))
	self.changeSkinUI = self._tf:Find("overlay/left/change_skin")
	self.changeSkinToggle = ChangeSkinToggle.New(findTF(self.changeSkinUI, "toggle_ui"))
	self.rightTr = self._tf:Find("overlay/right")
	self.uiTagList = UIItemList.New(self._tf:Find("overlay/right/container/tags_container/tags"), self._tf:Find("overlay/right/container/tags_container/tags/tpl"))
	self.charContainer = self._tf:Find("overlay/right/container/char_container")
	self.charTf = self._tf:Find("overlay/right/container/char_container/char")
	self.furnitureContainer = self._tf:Find("overlay/right/fur")
	self.charBg = self._tf:Find("overlay/right/container/char_container/bg/char")
	self.furnitureBg = self._tf:Find("overlay/right/container/char_container/bg/furn")
	self.switchPreviewBtn = self._tf:Find("overlay/right/switch")
	self.obtainBtn = self._tf:Find("overlay/right/price/btn")
	self.obtainBtnImg = self.obtainBtn:GetComponent(typeof(Image))
	self.giftTag = self.obtainBtn:Find("tag")
	self.giftItem = self.obtainBtn:Find("item")
	self.giftText = self._tf:Find("overlay/right/price/btn/Text"):GetComponent(typeof(Text))
	self.consumeTr = self._tf:Find("overlay/right/price/consume")
	self.consumeRealPriceTxt = self.consumeTr:Find("Text"):GetComponent(typeof(Text))
	self.consumePriceTxt = self.consumeTr:Find("originalprice/Text"):GetComponent(typeof(Text))
	self.experienceTr = self._tf:Find("overlay/right/price/timelimt")
	self.experienceTxt = self.experienceTr:Find("consume/Text"):GetComponent(typeof(Text))

	setText(self.consumeTr:Find("originalprice/label"), i18n("skin_original_price"))

	self.dynamicToggle = self._tf:Find("overlay/right/toggles/l2d_preview")
	self.showBgToggle = self._tf:Find("overlay/right/toggles/hideObjToggle")
	self.dynamicResToggle = self._tf:Find("overlay/right/toggles/l2d_res_state")
	self.dynamicResDownaload = self._tf:Find("overlay/right/toggles/l2d_res_state/downloaded")
	self.dynamicResUnDownaload = self._tf:Find("overlay/right/toggles/l2d_res_state/undownload")
	self.paintingTF = self._tf:Find("painting/paint")
	self.defaultPaintingPosition = self.paintingTF.anchoredPosition
	self.defaultPaintingScale = self.paintingTF.localScale
	self.live2dContainer = self._tf:Find("painting/paint/live2d")
	self.spTF = self._tf:Find("painting/paint/spinePainting")
	self.spBg = self._tf:Find("painting/paintBg/spinePainting")
	self.bgsGo = self._tf:Find("bgs").gameObject
	self.diffBg = self._tf:Find("bgs/diffBg/bg")
	self.defaultBg = self._tf:Find("bgs/default")
	self.downloads = {}
	self.obtainBtnSprites = {}
	self.isToggleDynamic = false
	self.isToggleShowBg = true
	self.isPreviewFurniture = false
	self.interactionPreview = BackYardInteractionPreview.New(self.furnitureContainer, Vector3(0, 0, 0))
	self.voucherMsgBox = SkinVoucherMsgBox.New(pg.UIMgr.GetInstance().OverlayMain)
	self.purchaseView = NewSkinShopPurchaseView.New(self._tf, arg_3_2)

	self:RegisterEvent()
end

function NewSkinShopMainView:RegisterEvent()
	self:bind(NewSkinShopMainView.EVT_SHOW_OR_HIDE_PURCHASE_VIEW, function(arg_5_0, arg_5_1)
		self:AdjustPainting(arg_5_1)
		setActive(self.overlay, not arg_5_1)

		if self.live2dChar then
			self.live2dChar:setPurchaseOffset(arg_5_1)
		end

		if self.spineChar then
			if arg_5_1 then
				if pg.ship_skin_template[self.skinId].purchase_offset and #pg.ship_skin_template[self.skinId].purchase_offset >= 3 then
					self.spineChar:SetLocalPosition(Vector3(pg.ship_skin_template[self.skinId].purchase_offset[1], pg.ship_skin_template[self.skinId].purchase_offset[2], pg.ship_skin_template[self.skinId].purchase_offset[3]))
				end

				if pg.ship_skin_template[self.skinId].purchase_offset and #pg.ship_skin_template[self.skinId].purchase_offset >= 4 then
					self.spineChar:SetLocalScale(Vector3(pg.ship_skin_template[self.skinId].purchase_offset[4], pg.ship_skin_template[self.skinId].purchase_offset[4], pg.ship_skin_template[self.skinId].purchase_offset[4]))
				end
			else
				self.spineChar:SetLocalPosition(Vector3(0, 0, 0))
				self.spineChar:SetLocalScale(Vector3(0.9, 0.9, 1))
			end
		end
	end)
	self:bind(NewSkinShopMainView.EVT_ON_PURCHASE, function(arg_6_0, arg_6_1)
		self:OnClickBtn(self:GetObtainBtnState(arg_6_1), arg_6_1)
	end)
	onButton(self, self.changeSkinUI, function()
		if ShipSkin.IsChangeSkin(self.skinId) then
			self.changeSkinId = ShipSkin.GetChangeSkinNextId(self.skinId)

			self:Flush(self.commodity)
		end
	end, SFX_PANEL)
end

function NewSkinShopMainView:Flush(arg_8_1)
	if not arg_8_1 then
		self:FlushStyle(true)

		return
	end

	self:FlushStyle(false)

	local var_8_0 = self.commodity and self.commodity.id == arg_8_1.id

	self.skinId = arg_8_1:getSkinId()

	self:FlushChangeSkin(arg_8_1)

	if not var_8_0 then
		self:FlushName(arg_8_1)
		self:FlushPreviewBtn(arg_8_1)
		self:FlushTimeline(arg_8_1)
		self:FlushTag(arg_8_1)
		self:SwitchPreview(arg_8_1, self.isPreviewFurniture, false)
		self:FlushPaintingToggle(arg_8_1)
		self:FlushBG(arg_8_1)
		self:FlushPainting(arg_8_1)
	elseif ShipSkin.IsChangeSkin(self.skinId) then
		self:FlushBG(arg_8_1)
		self:FlushPainting(arg_8_1)
		self:FlushTag(arg_8_1)
		self:SwitchPreview(arg_8_1, self.isPreviewFurniture, false)
	else
		self:FlushBG(arg_8_1)
		self:FlushPainting(arg_8_1)
	end

	self:FlushPrice(arg_8_1)
	self:FlushObtainBtn(arg_8_1)

	self.commodity = arg_8_1
end

function NewSkinShopMainView:FlushChangeSkin(arg_9_1)
	local var_9_0 = ShipSkin.IsChangeSkin(self.skinId)

	setActive(self.changeSkinUI, var_9_0 and true or false)

	if var_9_0 then
		if not self.changeSkinId then
			self.changeSkinId = self.skinId
		elseif ShipSkin.GetChangeSkinGroupId(self.changeSkinId) == ShipSkin.GetChangeSkinGroupId(self.skinId) then
			self.skinId = self.changeSkinId
		else
			self.changeSkinId = self.skinId
		end

		self.changeSkinToggle:setSkinData(self.skinId)
		setActive(self.changeSkinUI, not self.changeSkinToggle:IsAsmrSkin())
	end
end

function NewSkinShopMainView:FlushStyle(arg_10_1)
	setActive(self.paintingTF.parent, not arg_10_1)
	setActive(self.defaultBg, arg_10_1)
	setActive(self.diffBg.parent, not arg_10_1)
	setActive(self.titleTr, not arg_10_1)
	setActive(self.rightTr, not arg_10_1)
end

function NewSkinShopMainView:getUIName()
	return "NewSkinShopMainView"
end

function NewSkinShopMainView:FlushBgWithAnim(arg_12_1)
	local var_12_0 = self._tf:GetComponent(typeof(CanvasGroup))

	var_12_0.blocksRaycasts = false

	parallelAsync({
		function(arg_13_0)
			self:DoSwitchBgAnim(1, 0.3, 0.8, LeanTweenType.linear, arg_13_0)
		end,
		function(arg_14_0)
			self:FlushBG(arg_12_1, arg_14_0)
		end
	}, function()
		self:DoSwitchBgAnim(1, 1, 0.01, LeanTweenType.linear, function()
			var_12_0.blocksRaycasts = true
		end)
	end)
end

function NewSkinShopMainView:DoSwitchBgAnim(arg_17_1, arg_17_2, arg_17_3, arg_17_4, arg_17_5)
	self:ClearSwitchBgAnim()

	local var_17_0 = GetOrAddComponent(self.bgsGo, typeof(CanvasGroup))

	var_17_0.alpha = arg_17_1

	LeanTween.value(self.bgsGo, arg_17_1, arg_17_2, arg_17_3):setOnUpdate(System.Action_float(function(arg_18_0)
		var_17_0.alpha = arg_18_0
	end)):setEase(arg_17_4):setOnComplete(System.Action(arg_17_5))
end

function NewSkinShopMainView:ClearSwitchBgAnim()
	if LeanTween.isTweening(self.bgsGo) then
		LeanTween.cancel(self.bgsGo)
	end

	GetOrAddComponent(self.bgsGo, typeof(CanvasGroup)).alpha = 1
end

function NewSkinShopMainView:FlushBG(arg_20_1, arg_20_2)
	local var_20_0 = pg.ship_skin_template[self.skinId]
	local var_20_1

	if pg.ship_skin_template[self.skinId].skin_type == ShipSkin.SKIN_TYPE_TB then
		var_20_1 = VirtualEducateCharShip.New(NewEducateHelper.GetSecIdBySkinId(self.skinId))
	else
		local var_20_2 = {
			id = 999
		}

		var_20_2.configId = ShipGroup.getDefaultShipConfig(var_20_0.ship_group).id
		var_20_2.skin_id = self.skinId
		var_20_1 = Ship.New(var_20_2)
	end

	local var_20_3 = var_20_1:getShipBgPrint(true)

	if (self.isToggleShowBg or not checkABExist("painting/" .. pg.ship_skin_template[self.skinId].painting .. "_n")) and var_20_0.bg_sp ~= "" then
		var_20_3 = var_20_0.bg_sp
	end

	local var_20_4 = var_20_3 ~= var_20_1:rarity2bgPrintForGet()

	if var_20_4 then
		pg.DynamicBgMgr.GetInstance():LoadBg(self, var_20_3, self.diffBg.parent, self.diffBg, function(arg_21_0)
			if arg_20_2 then
				arg_20_2()
			end
		end, function(arg_22_0)
			if arg_20_2 then
				arg_20_2()
			end
		end)
	else
		pg.DynamicBgMgr.GetInstance():ClearBg(self:getUIName())

		if arg_20_2 then
			arg_20_2()
		end
	end

	setActive(self.diffBg, var_20_4)
	setActive(self.defaultBg, not var_20_4)
end

function NewSkinShopMainView:FlushName(arg_23_1)
	self.skinNameTxt.text = SwitchSpecialChar(pg.ship_skin_template[self.skinId].name, true)
	self.shipNameTxt.text = pg.ship_skin_template[self.skinId].skin_type == ShipSkin.SKIN_TYPE_TB and NewEducateHelper.GetShipNameBySecId(NewEducateHelper.GetSecIdBySkinId(self.skinId)) or ShipGroup.getDefaultShipConfig(pg.ship_skin_template[self.skinId].ship_group).name
end

function NewSkinShopMainView:FlushPaintingToggle(arg_24_1)
	removeOnToggle(self.dynamicToggle)
	removeOnToggle(self.showBgToggle)

	local var_24_0 = ShipSkin.New({
		id = self.skinId
	})
	local var_24_1 = checkABExist("painting/" .. var_24_0:getConfig("painting") .. "_n")

	if self.isToggleShowBg and not var_24_1 then
		triggerToggle(self.showBgToggle, false)

		self.isToggleShowBg = false
	elseif var_24_1 then
		triggerToggle(self.showBgToggle, true)

		self.isToggleShowBg = true
	end

	local var_24_2 = var_24_0:IsSpine() or var_24_0:IsLive2d()

	if var_24_2 then
		if PlayerPrefs.GetInt("skinShop#l2dPreViewToggle" .. getProxy(PlayerProxy):getRawData().id, 0) == 1 then
			self.isToggleDynamic = true
		end
	end

	if self.isToggleDynamic and not var_24_2 then
		triggerToggle(self.dynamicToggle, false)

		self.isToggleDynamic = false
	elseif self.isToggleDynamic and not self.dynamicToggle:GetComponent(typeof(Toggle)).isOn then
		if var_24_0:IsLive2d() and Live2dConst.GetLive2DArm32MatchAble() then
			self.isToggleDynamic = false

			PlayerPrefs.SetInt("skinShop#l2dPreViewToggle" .. getProxy(PlayerProxy):getRawData().id, 0)
			PlayerPrefs.Save()
			triggerToggle(self.dynamicToggle, false)
		else
			triggerToggle(self.dynamicToggle, true)

			self.isToggleDynamic = true
		end
	end

	if var_24_1 then
		onToggle(self, self.showBgToggle, function(arg_25_0)
			self.isToggleShowBg = arg_25_0

			self:FlushPainting(arg_24_1)
			self:FlushBG(arg_24_1)
		end, SFX_PANEL)
	end

	if var_24_0:IsSpine() or var_24_0:IsLive2d() then
		onToggle(self, self.dynamicToggle, function(arg_26_0)
			if arg_26_0 and Live2dConst.GetLive2DArm32MatchAble() and var_24_0:IsLive2d() then
				Live2dConst.ShowLive2DArm32Tips()
				triggerToggle(self.dynamicToggle, false)

				return
			end

			self.isToggleDynamic = arg_26_0

			setActive(self.dynamicResToggle, arg_26_0)
			setActive(self.showBgToggle, not arg_26_0 and var_24_1)
			self:FlushPainting(arg_24_1)
			self:FlushDynamicPaintingResState(arg_24_1)
			self:RecordFlag(arg_26_0)
		end, SFX_PANEL)
	end

	if self.isToggleDynamic then
		self:FlushDynamicPaintingResState(arg_24_1)
	end

	setActive(self.dynamicToggle, var_24_2)
	setActive(self.dynamicResToggle, self.isToggleDynamic)
	setActive(self.showBgToggle, not self.isToggleDynamic and var_24_1)
end

function NewSkinShopMainView:RecordFlag(arg_27_1)
	PlayerPrefs.SetInt("skinShop#l2dPreViewToggle" .. getProxy(PlayerProxy):getRawData().id, arg_27_1 and 1 or 0)
	PlayerPrefs.Save()
	self:emit(NewSkinShopMediator.ON_RECORD_ANIM_PREVIEW_BTN, arg_27_1)
end

function NewSkinShopMainView:ExistL2dRes(arg_28_1)
	local var_28_0 = HXSet.autoHxShiftPath("live2d/" .. string.lower(arg_28_1), nil, true)

	return checkABExist(var_28_0), var_28_0
end

function NewSkinShopMainView:ExistSpineRes(arg_29_1)
	local var_29_0 = HXSet.autoHxShiftPath("SpinePainting/" .. string.lower(arg_29_1), nil, true)

	return checkABExist(var_29_0), var_29_0
end

function NewSkinShopMainView:FlushDynamicPaintingResState(arg_30_1)
	if not self.isToggleDynamic then
		return
	end

	local var_30_0 = self:GetPaintingState(arg_30_1)
	local var_30_1 = false
	local var_30_2 = ""

	if var_0_2 == var_30_0 then
		var_30_1, var_30_2 = self:ExistL2dRes(pg.ship_skin_template[self.skinId].painting)
	elseif var_0_3 == var_30_0 then
		var_30_1, var_30_2 = self:ExistSpineRes(pg.ship_skin_template[self.skinId].painting)
	end

	setActive(self.dynamicResDownaload, var_30_1)
	setActive(self.dynamicResUnDownaload, not var_30_1)
	removeOnButton(self.dynamicResUnDownaload)

	if not var_30_1 and var_30_2 ~= "" then
		onButton(self, self.dynamicResUnDownaload, function()
			self:DownloadDynamicPainting(var_30_2, arg_30_1)
		end, SFX_PANEL)
	end
end

function NewSkinShopMainView:DownloadDynamicPainting(arg_32_1, arg_32_2)
	local var_32_0 = self.skinId

	if self.downloads[self.skinId] then
		return
	end

	local var_32_1 = SkinShopDownloadRequest.New()

	self.downloads[self.skinId] = var_32_1

	var_32_1:Start(arg_32_1, function(arg_33_0)
		if arg_33_0 and self.paintingState and self.paintingState.id == arg_32_2.id then
			self:FlushPainting(arg_32_2)
			self:FlushDynamicPaintingResState(arg_32_2)
		end

		var_32_1:Dispose()

		self.downloads[var_32_0] = nil
	end)
end

function NewSkinShopMainView:GetPaintingState(arg_34_1)
	local var_34_0 = ShipSkin.New({
		id = self.skinId
	})

	if self.isToggleDynamic and var_34_0:IsLive2d() then
		return var_0_2
	elseif self.isToggleDynamic and var_34_0:IsSpine() then
		if var_34_0:getConfig("spine_use_live2d") == 1 then
			return var_0_2
		end

		return var_0_3
	else
		return var_0_1
	end
end

function NewSkinShopMainView:FlushPainting(arg_35_1)
	local var_35_0 = self:GetPaintingState(arg_35_1)
	local var_35_1 = pg.ship_skin_template[self.skinId].painting
	local var_35_2 = not not ShipSkin.GetChangeSkinData(self.skinId)

	if var_35_0 == var_0_2 and not self:ExistL2dRes(var_35_1) or var_35_0 == var_0_3 and not self:ExistSpineRes(var_35_1) then
		var_35_0 = var_0_1
	end

	if self.paintingState and self.paintingState.state == var_35_0 and self.paintingState.id == arg_35_1.id and self.paintingState.showBg == self.isToggleShowBg and self.paintingState.purchaseFlag == arg_35_1.buyCount and not var_35_2 then
		return
	end

	self:ClearPainting()

	if var_35_0 == var_0_1 then
		self:LoadMeshPainting(arg_35_1, self.isToggleShowBg)
	elseif var_35_0 == var_0_2 then
		self:LoadL2dPainting(arg_35_1)
	elseif var_35_0 == var_0_3 then
		self:LoadSpinePainting(arg_35_1)
	end

	self.paintingState = {
		state = var_35_0,
		id = arg_35_1.id,
		showBg = self.isToggleShowBg,
		purchaseFlag = arg_35_1.buyCount
	}

	self:AdjustPainting(false)
end

function NewSkinShopMainView:ClearPainting()
	if not self.paintingState then
		return
	end

	if self.paintingState.state == var_0_1 then
		self:ClearMeshPainting()
	elseif self.paintingState.state == var_0_2 then
		self:ClearL2dPainting()
	elseif self.paintingState.state == var_0_3 then
		self:ClearSpinePainting()
	end

	self.paintingState = nil
end

function NewSkinShopMainView:LoadMeshPainting(arg_37_1, arg_37_2)
	local var_37_0 = findTF(self.paintingTF, "fitter")
	local var_37_1 = GetOrAddComponent(var_37_0, "PaintingScaler")

	var_37_1.FrameName = "chuanwu"
	var_37_1.Tween = 1

	local var_37_2 = pg.ship_skin_template[self.skinId].painting
	local var_37_3 = pg.ship_skin_template[self.skinId].painting

	if not arg_37_2 and checkABExist("painting/" .. var_37_2 .. "_n") then
		var_37_2 = var_37_2 .. "_n"
	end

	if not checkABExist("painting/" .. var_37_2) then
		return
	end

	pg.UIMgr.GetInstance():LoadingOn()
	assert(not self.requestPaint)

	self.requestPaint = self:GetLoader():GetPainting(var_37_2, true, function(arg_38_0)
		pg.UIMgr.GetInstance():LoadingOff()
		setParent(arg_38_0, var_37_0, false)
		ShipExpressionHelper.SetExpression(var_37_0:GetChild(0), var_37_3)

		self.paintingName = var_37_2

		if self.paintingState and self.paintingState.id ~= arg_37_1.id then
			self:ClearMeshPainting()
		end

		self:CheckShowShopHx(arg_38_0.transform:Find("shop_hx"), arg_37_1)
	end)
end

function NewSkinShopMainView:ClearMeshPainting()
	local var_39_0 = self.paintingTF:Find("fitter")

	if self.paintingName and var_39_0.childCount > 0 then
		self:RevertShopHx((var_39_0:GetChild(0).gameObject.transform:Find("shop_hx")))
	end

	self.paintingName = nil

	if self.requestPaint then
		self:GetLoader():Cancel(self.requestPaint)

		self.requestPaint = nil
	end
end

function NewSkinShopMainView:LoadL2dPainting(arg_40_1)
	local var_40_0

	if pg.ship_skin_template[self.skinId].skin_type == ShipSkin.SKIN_TYPE_TB then
		var_40_0 = VirtualEducateCharShip.New(NewEducateHelper.GetSecIdBySkinId(self.skinId))
	else
		local var_40_1 = {
			noChangeSkin = true
		}

		var_40_1.configId = ShipGroup.getDefaultShipConfig(pg.ship_skin_template[self.skinId].ship_group).id
		var_40_1.skin_id = self.skinId
		var_40_0 = Ship.New(var_40_1)
	end

	local var_40_2 = Live2DPainting.GenerateData({
		ship = var_40_0,
		position = Vector3(0, 0, -1),
		parent = self.live2dContainer,
		offset = var_40_0:GetSkinConfig().shop_offset
	})

	var_40_2.shopPreView = true

	pg.UIMgr.GetInstance():LoadingOn()

	self.live2dChar = Live2DPainting.New(var_40_2, function(arg_41_0)
		arg_41_0:IgonreReactPos(true)
		self:CheckShowShopHxForL2d(arg_41_0, arg_40_1)

		if self.paintingState and self.paintingState.id ~= arg_40_1.id then
			self:ClearL2dPainting()
		end

		arg_41_0:setSortingLayer(LayerWeightConst.L2D_DEFAULT_LAYER)
		pg.UIMgr.GetInstance():LoadingOff()
	end)
end

function NewSkinShopMainView:ClearL2dPainting()
	if self.live2dChar then
		self:RevertShopHxForL2d(self.live2dChar)
		self.live2dChar:Dispose()

		self.live2dChar = nil
	end
end

function NewSkinShopMainView:LoadSpinePainting(arg_43_1)
	local var_43_0

	if pg.ship_skin_template[self.skinId].skin_type == ShipSkin.SKIN_TYPE_TB then
		var_43_0 = VirtualEducateCharShip.New(NewEducateHelper.GetSecIdBySkinId(self.skinId))
	else
		local var_43_1 = {
			noChangeSkin = true
		}

		var_43_1.configId = ShipGroup.getDefaultShipConfig(pg.ship_skin_template[self.skinId].ship_group).id
		var_43_1.skin_id = self.skinId
		var_43_0 = Ship.New(var_43_1)
	end

	local var_43_2 = SpinePainting.GenerateData({
		ship = var_43_0,
		position = Vector3(0, 0, 0),
		parent = self.spTF,
		effectParent = self.spBg,
		offset = var_43_0:GetSkinConfig().shop_offset
	})

	pg.UIMgr.GetInstance():LoadingOn()

	self.spinePainting = SpinePainting.New(var_43_2, function(arg_44_0)
		if self.paintingState and self.paintingState.id ~= arg_43_1.id then
			self:ClearSpinePainting()
		end

		self:CheckShowShopHx(arg_44_0._tf:Find("shop_hx"), arg_43_1)
		pg.UIMgr.GetInstance():LoadingOff()
		arg_44_0:SetShopHx()
	end)
end

function NewSkinShopMainView:ClearSpinePainting()
	if self.spinePainting and self.spinePainting._tf then
		local var_45_0 = self.spinePainting._tf:Find("shop_hx")

		self:RevertShopHx(self.shopHx)
		self.spinePainting:Dispose()

		self.spinePainting = nil
	end
end

function NewSkinShopMainView:CheckShowShopHxForL2d(arg_46_1, arg_46_2)
	if PLATFORM_CODE ~= PLATFORM_CH then
		return
	end

	if not HXSet.isHx() then
		return
	end

	arg_46_1:changeParamaterValue("shophx", arg_46_2.buyCount <= 0 and 1 or 0)
end

function NewSkinShopMainView:RevertShopHxForL2d(arg_47_1)
	arg_47_1:changeParamaterValue("shophx", 0)
end

function NewSkinShopMainView:CheckShowShopHx(arg_48_1, arg_48_2)
	if PLATFORM_CODE ~= PLATFORM_CH then
		return
	end

	if not HXSet.isHx() then
		return
	end

	if not IsNil(arg_48_1) and arg_48_2.buyCount <= 0 then
		setActive(arg_48_1, true)
	end
end

function NewSkinShopMainView:RevertShopHx(arg_49_1)
	if not IsNil(arg_49_1) then
		setActive(arg_49_1, false)
	end
end

function NewSkinShopMainView:FlushPreviewBtn(arg_50_1)
	local var_50_0 = Goods.ExistFurniture(arg_50_1.id)

	removeOnButton(self.switchPreviewBtn)

	if not var_50_0 and self.isPreviewFurniture then
		self.isPreviewFurniture = false
	end

	setActive(self.switchPreviewBtn, var_50_0)

	if var_50_0 then
		onButton(self, self.switchPreviewBtn, function()
			if self:IsSwitchTweening() then
				return
			end

			self.isPreviewFurniture = not self.isPreviewFurniture

			self:SwitchPreview(arg_50_1, self.isPreviewFurniture, true)
			self:FlushPrice(arg_50_1)
			self:FlushObtainBtn(arg_50_1)
		end, SFX_PANEL)
	end
end

function NewSkinShopMainView:IsSwitchTweening()
	return LeanTween.isTweening(go(self.furnitureBg)) or LeanTween.isTweening(go(self.charBg))
end

function NewSkinShopMainView:ClearSwitchTween()
	if self:IsSwitchTweening() then
		LeanTween.cancel(go(self.furnitureBg))
		LeanTween.cancel(go(self.charBg))
	end
end

function NewSkinShopMainView:StartSwitchAnim(arg_54_1, arg_54_2, arg_54_3, arg_54_4)
	self:ClearSwitchTween()

	local var_54_0 = arg_54_1:GetComponent(typeof(CanvasGroup))
	local var_54_1 = arg_54_2:GetComponent(typeof(CanvasGroup))
	local var_54_2 = var_54_0.alpha
	local var_54_3 = var_54_1.alpha

	LeanTween.moveLocal(go(arg_54_1), arg_54_2.anchoredPosition3D, arg_54_3):setOnComplete(System.Action(function()
		var_54_0.alpha = var_54_3
	end))
	LeanTween.moveLocal(go(arg_54_2), arg_54_1.anchoredPosition3D, arg_54_3):setOnComplete(System.Action(function()
		var_54_1.alpha = var_54_2

		arg_54_4()
	end))
end

function NewSkinShopMainView:SwitchPreview(arg_57_1, arg_57_2, arg_57_3)
	if pg.ship_skin_template[self.skinId].skin_type == ShipSkin.SKIN_TYPE_TB then
		setActive(self.charContainer, false)

		return
	end

	setActive(self.charContainer, true)

	local var_57_0 = self.furnitureBg
	local var_57_1 = self.charBg

	self:StartSwitchAnim(self.furnitureBg, self.charBg, arg_57_3 and 0.3 or 0, function()
		setActive(self.charTf, not arg_57_2)
		setActive(self.furnitureContainer, arg_57_2)
	end)

	if not arg_57_2 then
		var_57_0:SetAsFirstSibling()
		var_57_1:SetSiblingIndex(2)
		self:FlushChar(pg.ship_skin_template[self.skinId].prefab, pg.ship_skin_template[self.skinId].id)
	else
		var_57_1:SetAsFirstSibling()
		var_57_0:SetSiblingIndex(2)

		local var_57_2 = Goods.GetFurnitureConfig(arg_57_1.id)

		self.interactionPreview:Flush(self.skinId, Goods.Id2FurnitureId(arg_57_1.id), var_57_2.scale[2] or 1, var_57_2.position[2])
	end
end

function NewSkinShopMainView:GetObtainBtnState(arg_59_1)
	if arg_59_1:getConfig("genre") == ShopArgs.SkinShopTimeLimit then
		return var_0_9
	elseif self.isPreviewFurniture then
		if getProxy(DormProxy):getRawData():HasFurniture(Goods.Id2FurnitureId(arg_59_1.id)) then
			return var_0_4
		else
			return var_0_8
		end
	elseif arg_59_1.type == Goods.TYPE_ACTIVITY or arg_59_1.type == Goods.TYPE_ACTIVITY_EXTRA then
		return var_0_6
	elseif arg_59_1.buyCount > 0 then
		return var_0_4
	elseif arg_59_1:isDisCount() and arg_59_1:IsItemDiscountType() then
		return var_0_7
	elseif arg_59_1:CanUseVoucherType() or arg_59_1:ExistExclusiveDiscountItem() then
		return var_0_10
	elseif #arg_59_1:GetGiftList() > 0 then
		return var_0_11
	else
		return var_0_5
	end
end

function NewSkinShopMainView:GetMode()
	return self.contextData.mode or NewSkinShopScene.MODE_OVERVIEW
end

function NewSkinShopMainView:FlushPrice(arg_61_1)
	local var_61_0 = arg_61_1:getConfig("genre") == ShopArgs.SkinShopTimeLimit
	local var_61_1 = arg_61_1.type == Goods.TYPE_ACTIVITY or arg_61_1.type == Goods.TYPE_ACTIVITY_EXTRA

	if var_61_0 then
		if self:GetMode() == NewSkinShopScene.MODE_EXPERIENCE_FOR_ITEM then
			self:UpdateExperiencePrice4Item(arg_61_1)
		else
			self:UpdateExperiencePrice(arg_61_1)
		end
	elseif self.isPreviewFurniture then
		self:UpdateFurniturePrice(arg_61_1)
	elseif var_61_1 then
		-- block empty
	else
		self:UpdateCommodityPrice(arg_61_1)
	end

	local var_61_2 = arg_61_1.type == Goods.TYPE_SKIN

	setActive(self.experienceTr, var_61_0 and not var_61_1)
	setActive(self.consumeTr, var_61_2 and not var_61_0 and not var_61_1)
end

function NewSkinShopMainView:UpdateExperiencePrice4Item(arg_62_1)
	local var_62_0 = arg_62_1:getConfig("resource_num")
	local var_62_1 = _.detect(getProxy(BagProxy):GetSkinExperienceItems(), function(arg_63_0)
		return arg_63_0:CanUseForShop(arg_62_1.id)
	end)
	local var_62_2

	if var_62_1 then
		var_62_2 = var_62_1.count or 0

		local var_62_3

		if var_62_2 < var_62_0 then
			var_62_3 = "<color=" .. COLOR_RED .. ">" or ""
		end
	end

	self.experienceTxt.text = (var_62_3 .. var_62_2 .. (var_62_2 < var_62_0 and "</color>" or "")) .. "/" .. var_62_0
end

function NewSkinShopMainView:UpdateExperiencePrice(arg_64_1)
	local var_64_0 = arg_64_1:getConfig("resource_num")
	local var_64_1 = getProxy(PlayerProxy):getRawData():getSkinTicket()

	self.experienceTxt.text = (((var_64_1 < var_64_0 or nil) and ("<color=" .. COLOR_RED .. ">" or "")) .. var_64_1 .. (var_64_1 < var_64_0 and "</color>" or "")) .. "/" .. var_64_0
end

function NewSkinShopMainView:UpdateCommodityPrice(arg_65_1)
	local var_65_0 = arg_65_1:GetPrice()
	local var_65_1 = arg_65_1:getConfig("resource_num")

	self.consumeRealPriceTxt.text = var_65_0
	self.consumePriceTxt.text = var_65_1

	setActive(tf(go(self.consumePriceTxt)).parent, var_65_0 ~= var_65_1)
end

function NewSkinShopMainView:UpdateFurniturePrice(arg_66_1)
	local var_66_0 = Furniture.New({
		id = Goods.Id2FurnitureId(arg_66_1.id)
	})
	local var_66_1 = var_66_0:getConfig("gem_price")

	self.consumePriceTxt.text = var_66_1

	local var_66_2 = var_66_0:getPrice(PlayerConst.ResDiamond)

	self.consumeRealPriceTxt.text = var_66_2

	setActive(tf(go(self.consumePriceTxt)).parent, var_66_1 ~= var_66_2)
end

function NewSkinShopMainView:FlushObtainBtn(arg_67_1)
	local var_67_0 = self:GetObtainBtnState(arg_67_1)
	local var_67_1 = self.obtainBtnSprites[var_67_0]

	if not self.obtainBtnSprites[var_67_0] then
		var_67_1 = LoadSprite("ui/skinshopui_atlas", var_0_12(var_67_0))
		self.obtainBtnSprites[var_67_0] = var_67_1
	end

	self.obtainBtnImg.sprite = var_67_1

	self.obtainBtnImg:SetNativeSize()
	setActive(self.giftTag, var_67_0 == var_0_11)
	setActive(self.giftItem, var_67_0 == var_0_11)

	if var_67_0 == var_0_11 then
		self:FlushGift(arg_67_1)
	else
		self.giftText.text = ""
	end

	onButton(self, self.obtainBtn, function()
		local var_68_0 = {}
		local var_68_1 = SkinCouponActivity.StaticEncoreActTip(arg_67_1.id)

		if tobool(var_68_1) then
			table.insert(var_68_0, function(arg_69_0)
				pg.MsgboxMgr.GetInstance():ShowMsgBox({
					content = i18n("SkinDiscount_Hint"),
					onYes = function()
						if var_68_1 and not var_68_1:isEnd() then
							self:emit(NewSkinShopMediator.OPEN_ACTIVITY, var_68_1.id)
						end
					end,
					onNo = function()
						arg_69_0()
					end
				})
			end)
		end

		seriesAsync(var_68_0, function()
			if var_67_0 == var_0_5 or var_67_0 == var_0_7 or var_67_0 == var_0_11 then
				self.purchaseView:ExecuteAction("Show", arg_67_1)
			else
				self:OnClickBtn(var_67_0, arg_67_1)
			end
		end)
	end, SFX_PANEL)
end

function NewSkinShopMainView:OnClickBtn(arg_73_1, arg_73_2)
	if arg_73_1 == var_0_5 or arg_73_1 == var_0_7 or arg_73_1 == var_0_11 then
		self:OnPurchase(arg_73_2)
	elseif arg_73_1 == var_0_10 then
		self:OnItemPurchase(arg_73_2)
	elseif arg_73_1 == var_0_6 then
		self:OnActivity(arg_73_2)
	elseif arg_73_1 == var_0_8 then
		self:OnBackyard(arg_73_2)
	elseif arg_73_1 == var_0_9 then
		if self:GetMode() == NewSkinShopScene.MODE_EXPERIENCE_FOR_ITEM then
			self:OnExperience4Item(arg_73_2)
		else
			self:OnExperience(arg_73_2)
		end
	end
end

function NewSkinShopMainView:FlushGift(arg_74_1)
	local var_74_0 = arg_74_1:GetGiftList()

	updateDrop(self.giftItem, {
		type = var_74_0[1].type,
		id = var_74_0[1].id,
		count = var_74_0[1].count
	})

	if #var_74_0 > 1 then
		self.giftText.text = "+" .. #var_74_0 - 1 .. "..." or ""
	end
end

function NewSkinShopMainView:OnItemPurchase(arg_75_1)
	if arg_75_1.type ~= Goods.TYPE_SKIN then
		return
	end

	local var_75_0 = arg_75_1:GetVoucherIdList()
	local var_75_1 = getProxy(BagProxy):GetExclusiveDiscountItem4Shop(arg_75_1.id)

	if #var_75_0 <= 0 and #var_75_1 <= 0 then
		return
	end

	local var_75_2 = {}

	for iter_75_0, iter_75_1 in ipairs(var_75_0) do
		table.insert(var_75_2, iter_75_1)
	end

	for iter_75_2, iter_75_3 in ipairs(var_75_1) do
		table.insert(var_75_2, iter_75_3.id)
	end

	self.voucherMsgBox:ExecuteAction("Show", {
		itemList = var_75_2,
		meshImageItemList = {},
		skinId = self.skinId,
		skinName = SwitchSpecialChar(pg.ship_skin_template[self.skinId].name, true),
		price = arg_75_1:GetPrice(),
		onYes = function(arg_76_0)
			if arg_76_0 then
				self:emit(NewSkinShopMediator.ON_ITEM_PURCHASE, arg_76_0, arg_75_1.id)
			else
				self:emit(NewSkinShopMediator.ON_SHOPPING, arg_75_1.id, 1)
			end
		end
	})
end

function NewSkinShopMainView:OnPurchase(arg_77_1)
	if arg_77_1.type ~= Goods.TYPE_SKIN then
		return
	end

	if arg_77_1:isDisCount() and arg_77_1:IsItemDiscountType() then
		self:emit(NewSkinShopMediator.ON_SHOPPING_BY_ACT, arg_77_1.id, 1)
	else
		self:emit(NewSkinShopMediator.ON_SHOPPING, arg_77_1.id, 1)
	end
end

function NewSkinShopMainView:OnActivity(arg_78_1)
	local var_78_0 = arg_78_1:getConfig("activity")
	local var_78_1 = getProxy(ActivityProxy):getActivityById(var_78_0)

	if var_78_0 == 0 then
		if not pg.TimeMgr.GetInstance():inTime((arg_78_1:getConfig("time"))) then
			if var_78_1 and not var_78_1:isEnd() then
				if arg_78_1.type == Goods.TYPE_ACTIVITY then
					self:emit(NewSkinShopMediator.GO_SHOPS_LAYER, arg_78_1:getConfig("activity"))
				elseif arg_78_1.type == Goods.TYPE_ACTIVITY_EXTRA then
					local var_78_2 = arg_78_1:getConfig("scene")

					if var_78_2 and #var_78_2 > 0 then
						self:emit(NewSkinShopMediator.OPEN_SCENE, var_78_2)
					else
						self:emit(NewSkinShopMediator.OPEN_ACTIVITY, var_78_0)
					end
				end

				goto label_78_0
			end
		end
	end

	pg.TipsMgr.GetInstance():ShowTips(i18n("common_activity_not_start"))

	::label_78_0::
end

function NewSkinShopMainView:OnBackyard(arg_79_1)
	if not pg.SystemOpenMgr.GetInstance():isOpenSystem(getProxy(PlayerProxy):getRawData().level, "BackYardMediator") then
		pg.TipsMgr.GetInstance():ShowTips(i18n("no_open_system_tip", pg.open_systems_limited[1].name, pg.open_systems_limited[1].level))

		return
	end

	self:emit(NewSkinShopMediator.ON_BACKYARD_SHOP)
end

function NewSkinShopMainView:OnExperience(arg_80_1)
	local var_80_0 = getProxy(ShipSkinProxy):getSkinById(self.skinId)

	if var_80_0 and not var_80_0:isExpireType() then
		pg.TipsMgr.GetInstance():ShowTips(i18n("already_have_the_skin"))

		return
	end

	local var_80_1 = arg_80_1:getConfig("resource_num")
	local var_80_2, var_80_3, var_80_4, var_80_5 = pg.TimeMgr.GetInstance():parseTimeFrom(arg_80_1:getConfig("time_second") * var_80_1)

	pg.MsgboxMgr.GetInstance():ShowMsgBox({
		content = i18n("exchange_limit_skin_tip", var_80_1, pg.ship_skin_template[self.skinId].name, var_80_2, var_80_3),
		onYes = function()
			if getProxy(PlayerProxy):getRawData():getSkinTicket() < var_80_1 then
				pg.TipsMgr.GetInstance():ShowTips(i18n("common_no_item_1"))

				return
			end

			self:emit(NewSkinShopMediator.ON_SHOPPING, arg_80_1.id, 1)
		end
	})
end

function NewSkinShopMainView:OnExperience4Item(arg_82_1)
	local var_82_0 = getProxy(ShipSkinProxy):getSkinById(self.skinId)

	if var_82_0 and not var_82_0:isExpireType() then
		pg.TipsMgr.GetInstance():ShowTips(i18n("already_have_the_skin"))

		return
	end

	local var_82_1 = arg_82_1:getConfig("resource_num")
	local var_82_2, var_82_3, var_82_4, var_82_5 = pg.TimeMgr.GetInstance():parseTimeFrom(arg_82_1:getConfig("time_second") * var_82_1)
	local var_82_6 = _.detect(getProxy(BagProxy):GetSkinExperienceItems(), function(arg_83_0)
		return arg_83_0:CanUseForShop(arg_82_1.id)
	end)

	pg.MsgboxMgr.GetInstance():ShowMsgBox({
		content = i18n("exchange_limit_skin_tip", var_82_1, pg.ship_skin_template[self.skinId].name, var_82_2, var_82_3),
		onYes = function()
			if not var_82_6 or var_82_6.count < var_82_1 then
				pg.TipsMgr.GetInstance():ShowTips(i18n("common_no_item_1"))

				return
			end

			self:emit(NewSkinShopMediator.ON_ITEM_EXPERIENCE, var_82_6.id, arg_82_1.id, 1)
		end
	})
end

function NewSkinShopMainView:FlushTag(arg_85_1)
	local var_85_0 = pg.ship_skin_template[self.skinId].tag

	self.uiTagList:make(function(arg_86_0, arg_86_1, arg_86_2)
		if arg_86_0 == UIItemList.EventUpdate then
			LoadSpriteAsync("SkinIcon", "type_" .. ShipSkin.Tag2Name(var_85_0[arg_86_1 + 1]), function(arg_87_0)
				if self.exited then
					return
				end

				local var_87_0 = arg_86_2:Find("icon"):GetComponent(typeof(Image))

				var_87_0.sprite = arg_87_0

				var_87_0:SetNativeSize()
			end)
		end
	end)
	self.uiTagList:align(#pg.ship_skin_template[self.skinId].tag)
end

function NewSkinShopMainView:FlushChar(arg_88_1, arg_88_2)
	if self.prefabName and self.prefabName == arg_88_1 then
		return
	end

	self:ReturnChar()

	self.spineChar = SpineAnimChar.New()

	self.spineChar:SetPaint(arg_88_1)
	self.spineChar:Load(true, function(arg_89_0)
		self.prefabName = arg_88_1

		if pg.skinshop_spine_scale[arg_88_2] then
			self.spineChar:SetLocalScale(Vector3(pg.skinshop_spine_scale[arg_88_2].skinshop_scale, pg.skinshop_spine_scale[arg_88_2].skinshop_scale, 1))
		else
			self.spineChar:SetLocalScale(Vector3(0.9, 0.9, 1))
		end

		self.spineChar:SetLocalPosition(Vector3(0, 0, 0))
		self.spineChar:SetLayer(Layer.UI)
		self.spineChar:SetParent(self.charTf)
		self.spineChar:SetAction("normal", 0)
	end)
end

function NewSkinShopMainView:FlushTimeline(arg_90_1)
	local var_90_0 = false
	local var_90_1

	if arg_90_1:IsActivityExtra() and arg_90_1:ShowMaintenanceTime() then
		local var_90_2, var_90_3 = arg_90_1:GetMaintenanceMonthAndDay()

		function var_90_1()
			return i18n("limit_skin_time_before_maintenance", var_90_2, var_90_3)
		end

		var_90_0 = true
	elseif arg_90_1:getConfig("genre") == ShopArgs.SkinShopTimeLimit then
		local var_90_4 = getProxy(ShipSkinProxy):getSkinById(self.skinId)

		var_90_0 = var_90_4 and var_90_4:isExpireType() and not var_90_4:isExpired()

		if var_90_0 then
			function var_90_1()
				return skinTimeStamp(var_90_4:getRemainTime())
			end
		end
	else
		local var_90_5, var_90_6 = pg.TimeMgr.GetInstance():inTime(arg_90_1:getConfig("time"))

		var_90_0 = var_90_6

		if var_90_6 then
			local var_90_7 = pg.TimeMgr.GetInstance():Table2ServerTime(var_90_6)

			function var_90_1()
				return skinCommdityTimeStamp(var_90_7)
			end
		end
	end

	setActive(self.timeLimitTr, var_90_0)
	self:ClearTimer()

	if var_90_0 then
		self:AddTimer(var_90_1)
	end
end

function NewSkinShopMainView:AddTimer(arg_94_1)
	self.timer = Timer.New(function()
		self.timeLimitTxt.text = arg_94_1()
	end, 1, -1)

	self.timer.func()
	self.timer:Start()
end

function NewSkinShopMainView:ClearTimer()
	if self.timer then
		self.timer:Stop()

		self.timer = nil
	end
end

function NewSkinShopMainView:ReturnChar()
	if self.spineChar then
		self.spineChar:Dispose()

		self.spineChar = nil
		self.prefabName = nil
	end
end

function NewSkinShopMainView:ClosePurchaseView()
	if self.purchaseView and self.purchaseView:GetLoaded() then
		self.purchaseView:Hide()
	end
end

function NewSkinShopMainView:AdjustPainting(arg_99_1)
	if pg.ship_skin_newmainui_shift[self.skinId] then
		local var_99_0 = pg.ship_skin_newmainui_shift[self.skinId].skin_shop_shift

		self.paintingTF.anchoredPosition = arg_99_1 and Vector2(var_99_0[1] - 440, var_99_0[2] + self.defaultPaintingPosition.y) or Vector2(var_99_0[1] + self.defaultPaintingPosition.x, var_99_0[2] + self.defaultPaintingPosition.y)
		self.paintingTF.localScale = Vector3(var_99_0[4], var_99_0[4], 1)
	else
		self.paintingTF.anchoredPosition = Vector2(self.defaultPaintingPosition.x, self.defaultPaintingPosition.y)
		self.paintingTF.localScale = self.defaultPaintingScale
	end
end

function NewSkinShopMainView:Dispose()
	self.exited = true

	pg.DelegateInfo.Dispose(self)
	self:ClearSwitchBgAnim()
	pg.DynamicBgMgr.GetInstance():ClearBg(self:getUIName())

	if self.live2dChar then
		self.live2dChar:Dispose()

		self.live2dChar = nil
	end

	if self.voucherMsgBox then
		self.voucherMsgBox:Destroy()

		self.voucherMsgBox = nil
	end

	if self.purchaseView then
		self.purchaseView:Destroy()

		self.purchaseView = nil
	end

	for iter_100_0, iter_100_1 in pairs(self.downloads) do
		iter_100_1:Dispose()
	end

	self.downloads = {}

	self:ClearPainting()

	for iter_100_2, iter_100_3 in pairs(self.obtainBtnSprites) do
		self.obtainBtnSprites[iter_100_3] = nil
	end

	self.obtainBtnSprites = nil

	if self.interactionPreview then
		self.interactionPreview:Dispose()

		self.interactionPreview = nil
	end

	self:ClearSwitchTween()
	self:disposeEvent()
	self:ClearTimer()
	self:ReturnChar()
end

return NewSkinShopMainView
