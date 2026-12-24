local NewSkinShowLayer = class("NewSkinShowLayer", import("...base.BaseUI"))
local var_0_1 = 1
local var_0_2 = 2
local var_0_3 = 3

function NewSkinShowLayer:getUIName()
	return "NewSkinShowUI"
end

function NewSkinShowLayer:init()
	self.backBtn = self._tf:Find("adapt/top/closeBtn")
	self.homeBtn = self._tf:Find("adapt/top/homeBtn")
	self.bgs = self._tf:Find("bgs")
	self.resources = self._tf:Find("adapt/top/resources")
	self.limitTime = self._tf:Find("adapt/top/skinTitle/limit_time")
	self.skinName = self._tf:Find("adapt/top/skinTitle/skin_name_mask/skin_name")
	self.shipName = self._tf:Find("adapt/top/skinTitle/name_mask/name")
	self.changeSkin = self._tf:Find("adapt/top/change_skin")
	self.sdTg = self._tf:Find("adapt/right/sdTg")
	self.hideUITg = self._tf:Find("adapt/right/hideUITg")
	self.charContainer = self._tf:Find("adapt/right/char_container")
	self.backChara = self.charContainer:Find("bg/back/chara")
	self.charTf = self.charContainer:Find("char")
	self.furnitureContainer = self.charContainer:Find("fur")
	self.dynamicToggle = self._tf:Find("adapt/right/functionsAndTags/dynamic")
	self.showBgToggle = self._tf:Find("adapt/right/functionsAndTags/showBg")
	self.dynamicResToggle = self._tf:Find("adapt/right/functionsAndTags/dynamic/l2d_res_state")
	self.tagList = UIItemList.New(self._tf:Find("adapt/right/functionsAndTags/tags"), self._tf:Find("adapt/right/functionsAndTags/tags/tag"))
	self.switchPreviewBtn = self.charContainer:Find("switch")
	self.painting = self._tf:Find("painting")
	self.paintingTF = self._tf:Find("painting/paint")
	self.defaultPaintingPosition = self.paintingTF.anchoredPosition
	self.defaultPaintingScale = self.paintingTF.localScale
	self.live2dContainer = self._tf:Find("painting/paint/live2d")
	self.spTF = self._tf:Find("painting/paint/spinePainting")
	self.spBg = self._tf:Find("painting/paintBg/spinePainting")
	self.equipBtn = self._tf:Find("adapt/equipBtn")
	self.noShipBtn = self._tf:Find("adapt/noShipBtn")

	setText(self._tf:Find("bgs/empty/Text"), i18n("shop_new_unfound"))
	setText(self._tf:Find("adapt/top/title/Text"), i18n("shop_new_shop"))
	setText(self.equipBtn:Find("Text"), i18n("shop_new_wear"))
	setText(self.noShipBtn:Find("Text"), i18n("common_not_get_ship"))
	setActive(self.switchPreviewBtn, false)
	setActive(self.limitTime, false)

	self.changeSkinToggle = ChangeSkinToggle.New(self.changeSkin:Find("toggle_ui"))
	self.downloads = {}
	self.isToggleDynamic = false
	self.isToggleShowBg = true
	self.selectShipPage = ChangeShipSkinPage.New(self._parentTf, self.event)

	pg.UIMgr.GetInstance():OverlayPanel(self._tf)
end

function NewSkinShowLayer:didEnter()
	self.shipSkin = self.contextData.skin
	self.skinId = self.shipSkin.id

	self:SetResource()
	self:UpdateMainView()
	onButton(self, self.backBtn, function()
		self:closeView()
	end, SFX_CANCEL)
	onButton(self, self.homeBtn, function()
		self:emit(NewSkinShowLayer.ON_HOME)
	end, SFX_CANCEL)

	local var_3_0 = getProxy(PlayerProxy):getRawData().id

	onToggle(self, self.sdTg, function(arg_6_0)
		setActive(self.charContainer, arg_6_0)
		PlayerPrefs.SetInt("LatestSkinShopLayerSdTg" .. var_3_0, arg_6_0 and 1 or 0)
		PlayerPrefs.Save()
	end, SFX_PANEL)
	triggerToggle(self.sdTg, PlayerPrefs.GetInt("LatestSkinShopLayerSdTg" .. var_3_0, 0) == 1)
	onToggle(self, self.sdTg, function(arg_7_0)
		setActive(self.charContainer, arg_7_0)
	end, SFX_PANEL)
	onToggle(self, self.hideUITg, function(arg_8_0)
		setActive(self._tf:Find("adapt/top"), not arg_8_0)
	end, SFX_PANEL)
	onButton(self, self.equipBtn, function()
		if self.shipSkin:CantUse() then
			pg.TipsMgr.GetInstance():ShowTips(i18n("without_ship_to_wear"))

			return
		end

		self.selectShipPage:ExecuteAction("Show", self.shipSkin)
	end, SFX_PANEL)
	onButton(self, self.noShipBtn, function()
		pg.TipsMgr.GetInstance():ShowTips(i18n("without_ship_to_wear"))
	end, SFX_PANEL)
	onButton(self, self.changeSkin, function()
		if ShipSkin.IsChangeSkin(self.skinId) then
			self.changeSkinId = ShipSkin.GetChangeSkinNextId(self.skinId)

			self:UpdateMainView()
		end
	end, SFX_PANEL)
end

function NewSkinShowLayer:SetResource()
	setText(self.resources:Find("gem/Text"), getProxy(PlayerProxy):getRawData():getTotalGem())
	onButton(self, self.resources:Find("gem"), function()
		pg.playerResUI:ClickGem()
	end, SFX_PANEL)
end

function NewSkinShowLayer:UpdateMainView()
	local var_14_0 = ShipSkin.IsChangeSkin(self.skinId)

	setActive(self.changeSkin, var_14_0)

	if var_14_0 then
		self:FlushChangeSkin()
	end

	self:FlushName()
	self:FlushSkin()
	self:FlushPaintingToggle()
	self:FlushTag()
	self:FlushBG()
	self:FlushPainting()

	local var_14_1 = self.shipSkin:CantUse()

	setActive(self.equipBtn, not var_14_1)
	setActive(self.noShipBtn, var_14_1)
end

function NewSkinShowLayer:FlushChangeSkin()
	if not self.changeSkinId then
		self.changeSkinId = self.skinId
	elseif ShipSkin.GetChangeSkinGroupId(self.changeSkinId) == ShipSkin.GetChangeSkinGroupId(self.skinId) then
		self.skinId = self.changeSkinId
		self.shipSkin = ShipSkin.New({
			id = self.skinId
		})
	else
		self.changeSkinId = self.skinId
	end

	self._toggleIndex = ShipSkin.GetChangeSkinIndex(self.skinId)

	self.changeSkinToggle:setSkinData(self.skinId)
	setActive(self.changeSkin, not self.changeSkinToggle:IsAsmrSkin())
end

function NewSkinShowLayer:FlushName()
	setScrollText(self.skinName, SwitchSpecialChar(pg.ship_skin_template[self.skinId].name, true))

	if pg.ship_skin_template[self.skinId].skin_type == ShipSkin.SKIN_TYPE_TB then
		setScrollText(self.shipName, NewEducateHelper.GetShipNameBySecId(NewEducateHelper.GetSecIdBySkinId(self.skinId)))
	else
		setScrollText(self.shipName, ShipGroup.getDefaultShipConfig(pg.ship_skin_template[self.skinId].ship_group).name)
	end
end

function NewSkinShowLayer:FlushSkin()
	if pg.ship_skin_template[self.skinId].skin_type == ShipSkin.SKIN_TYPE_TB then
		setActive(self.charContainer, false)

		return
	end

	setActive(self.charContainer, true)
	self:FlushChar(pg.ship_skin_template[self.skinId].prefab, pg.ship_skin_template[self.skinId].id)
	GetImageSpriteFromAtlasAsync("qicon/" .. pg.ship_skin_template[self.skinId].painting, "", self.backChara)
end

function NewSkinShowLayer:FlushChar(arg_18_1, arg_18_2)
	if self.prefabName and self.prefabName == arg_18_1 then
		return
	end

	self:ReturnChar()

	self.prefabName = arg_18_1
	self.requestChar = self._loader:GetSpineChar(arg_18_1, true, function(arg_19_0)
		self.spineChar = tf(arg_19_0)
		self.spineChar.localScale = pg.skinshop_spine_scale[arg_18_2] and Vector3(pg.skinshop_spine_scale[arg_18_2].skinshop_scale, pg.skinshop_spine_scale[arg_18_2].skinshop_scale, 1) or Vector3(0.9, 0.9, 1)
		self.spineChar.localPosition = Vector3(0, 0, 0)

		pg.ViewUtils.SetLayer(self.spineChar, Layer.UI)
		setParent(self.spineChar, self.charTf)
		arg_19_0:GetComponent("SpineAnimUI"):SetAction("normal", 0)
	end)
end

function NewSkinShowLayer:FlushPaintingToggle()
	removeOnToggle(self.dynamicToggle)
	removeOnToggle(self.showBgToggle)

	local var_20_0 = checkABExist("painting/" .. self.shipSkin:getConfig("painting") .. "_n")

	if self.isToggleShowBg and not var_20_0 then
		triggerToggle(self.showBgToggle, false)

		self.isToggleShowBg = false
	elseif var_20_0 then
		triggerToggle(self.showBgToggle, true)

		self.isToggleShowBg = true
	end

	local var_20_1 = self.shipSkin:IsSpine() or self.shipSkin:IsLive2d() or self.shipSkin:IsSpinePlus() or self.shipSkin:IsLive2dPlus()

	if var_20_1 then
		if PlayerPrefs.GetInt("skinShop#l2dPreViewToggle" .. getProxy(PlayerProxy):getRawData().id, 0) == 1 then
			self.isToggleDynamic = true
		end
	end

	if var_20_1 then
		local var_20_2 = 0

		if self.shipSkin:IsSpine() then
			var_20_2 = 6
		elseif self.shipSkin:IsLive2d() then
			var_20_2 = 1
		elseif self.shipSkin:IsSpinePlus() then
			var_20_2 = 7
		elseif self.shipSkin:IsLive2dPlus() then
			var_20_2 = 9
		end

		LoadImageSpriteAsync("SkinIcon", "type_" .. ShipSkin.Tag2Name(var_20_2) .. "_off", self.dynamicToggle)
		LoadImageSpriteAsync("SkinIcon", "type_" .. ShipSkin.Tag2Name(var_20_2), self.dynamicToggle:Find("select"))
	end

	if self.isToggleDynamic and not var_20_1 then
		triggerToggle(self.dynamicToggle, false)

		self.isToggleDynamic = false
	elseif self.isToggleDynamic and not self.dynamicToggle:GetComponent(typeof(Toggle)).isOn then
		if (self.shipSkin:IsLive2d() or self.shipSkin:IsLive2dPlus()) and Live2dConst.GetLive2DArm32MatchAble() then
			self.isToggleDynamic = false

			PlayerPrefs.SetInt("skinShop#l2dPreViewToggle" .. getProxy(PlayerProxy):getRawData().id, 0)
			PlayerPrefs.Save()
			triggerToggle(self.dynamicToggle, false)
		else
			triggerToggle(self.dynamicToggle, true)

			self.isToggleDynamic = true
		end
	end

	if var_20_0 then
		onToggle(self, self.showBgToggle, function(arg_21_0)
			self.isToggleShowBg = arg_21_0

			self:FlushPainting()
			self:FlushBG()
		end, SFX_PANEL)
	end

	if self.shipSkin:IsSpine() or self.shipSkin:IsLive2d() or self.shipSkin:IsSpinePlus() or self.shipSkin:IsLive2dPlus() then
		onToggle(self, self.dynamicToggle, function(arg_22_0)
			if arg_22_0 and Live2dConst.GetLive2DArm32MatchAble() and (self.shipSkin:IsLive2d() or self.shipSkin:IsLive2dPlus()) then
				Live2dConst.ShowLive2DArm32Tips()
				triggerToggle(self.dynamicToggle, false)

				return
			end

			self.isToggleDynamic = arg_22_0

			setActive(self.showBgToggle, not arg_22_0 and var_20_0)
			self:FlushPainting()
			self:FlushDynamicPaintingResState()
			self:RecordFlag(arg_22_0)
		end, SFX_PANEL)
	end

	if self.isToggleDynamic then
		self:FlushDynamicPaintingResState()
	end

	setActive(self.dynamicToggle, var_20_1)
	setActive(self.showBgToggle, not self.isToggleDynamic and var_20_0)
end

function NewSkinShowLayer:FlushPainting()
	local var_23_0 = self:GetPaintingState()
	local var_23_1 = pg.ship_skin_template[self.skinId].painting
	local var_23_2 = not not ShipSkin.GetChangeSkinData(self.skinId)

	if var_23_0 == var_0_2 and not self:ExistL2dRes(var_23_1) or var_23_0 == var_0_3 and not self:ExistSpineRes(var_23_1) then
		var_23_0 = var_0_1
	end

	if self.paintingState and self.paintingState.state == var_23_0 and self.paintingState.id == self.skinId and self.paintingState.showBg == self.isToggleShowBg and not var_23_2 then
		return
	end

	self:ClearPainting()

	if var_23_0 == var_0_1 then
		self:LoadMeshPainting(self.isToggleShowBg)
	elseif var_23_0 == var_0_2 then
		self:LoadL2dPainting()
	elseif var_23_0 == var_0_3 then
		self:LoadSpinePainting()
	end

	self.paintingState = {
		state = var_23_0,
		id = self.skinId,
		showBg = self.isToggleShowBg
	}

	self:AdjustPainting(false)
end

function NewSkinShowLayer:GetPaintingState()
	if self.isToggleDynamic and (self.shipSkin:IsLive2d() or self.shipSkin:IsLive2dPlus()) then
		return var_0_2
	elseif self.isToggleDynamic and (self.shipSkin:IsSpine() or self.shipSkin:IsSpinePlus()) then
		if self.shipSkin:getConfig("spine_use_live2d") == 1 then
			return var_0_2
		end

		return var_0_3
	else
		return var_0_1
	end
end

function NewSkinShowLayer:ExistL2dRes(arg_25_1)
	local var_25_0 = HXSet.autoHxShiftPath("live2d/" .. string.lower(arg_25_1), nil, true)

	return checkABExist(var_25_0), var_25_0
end

function NewSkinShowLayer:ExistSpineRes(arg_26_1)
	local var_26_0 = HXSet.autoHxShiftPath("SpinePainting/" .. string.lower(arg_26_1), nil, true)

	return checkABExist(var_26_0), var_26_0
end

function NewSkinShowLayer:FlushBG(arg_27_1)
	local var_27_0 = pg.ship_skin_template[self.skinId]
	local var_27_1

	if pg.ship_skin_template[self.skinId].skin_type == ShipSkin.SKIN_TYPE_TB then
		var_27_1 = VirtualEducateCharShip.New(NewEducateHelper.GetSecIdBySkinId(self.skinId))
	else
		local var_27_2 = {
			id = 999
		}

		var_27_2.configId = ShipGroup.getDefaultShipConfig(var_27_0.ship_group).id
		var_27_2.skin_id = self.skinId
		var_27_1 = Ship.New(var_27_2)
	end

	local var_27_3 = var_27_1:getShipBgPrint(true)

	if (self.isToggleShowBg or not checkABExist("painting/" .. pg.ship_skin_template[self.skinId].painting .. "_n")) and var_27_0.bg_sp ~= "" then
		var_27_3 = var_27_0.bg_sp
	end

	local var_27_4 = var_27_3 ~= var_27_1:rarity2bgPrintForGet()

	if var_27_4 then
		pg.DynamicBgMgr.GetInstance():LoadBg(self, var_27_3, self.bgs:Find("diffBg"), self.bgs:Find("diffBg/bg"), function(arg_28_0)
			if arg_27_1 then
				arg_27_1()
			end
		end, function(arg_29_0)
			if arg_27_1 then
				arg_27_1()
			end
		end)
	else
		pg.DynamicBgMgr.GetInstance():ClearBg(self:getUIName())

		if arg_27_1 then
			arg_27_1()
		end
	end

	setActive(self.bgs:Find("diffBg"), var_27_4)
	setActive(self.bgs:Find("default"), not var_27_4)
end

function NewSkinShowLayer:FlushDynamicPaintingResState()
	if not self.isToggleDynamic then
		return
	end

	local var_30_0 = self:GetPaintingState()
	local var_30_1 = false
	local var_30_2 = ""

	if var_0_2 == var_30_0 then
		var_30_1, var_30_2 = self:ExistL2dRes(pg.ship_skin_template[self.skinId].painting)
	elseif var_0_3 == var_30_0 then
		var_30_1, var_30_2 = self:ExistSpineRes(pg.ship_skin_template[self.skinId].painting)
	end

	setActive(self.dynamicResToggle, not var_30_1)
	removeOnButton(self.dynamicResToggle)

	if not var_30_1 and var_30_2 ~= "" then
		onButton(self, self.dynamicResToggle, function()
			self:DownloadDynamicPainting(var_30_2)
		end, SFX_PANEL)
	end
end

function NewSkinShowLayer:DownloadDynamicPainting(arg_32_1)
	local var_32_0 = self.skinId

	if self.downloads[self.skinId] then
		return
	end

	local var_32_1 = SkinShopDownloadRequest.New()

	self.downloads[self.skinId] = var_32_1

	var_32_1:Start(arg_32_1, function(arg_33_0)
		if arg_33_0 and self.paintingState and self.paintingState.id == self.skinId then
			self:FlushPainting()
			self:FlushDynamicPaintingResState()
		end

		var_32_1:Dispose()

		self.downloads[var_32_0] = nil
	end)
end

function NewSkinShowLayer:RecordFlag(arg_34_1)
	PlayerPrefs.SetInt("skinShop#l2dPreViewToggle" .. getProxy(PlayerProxy):getRawData().id, arg_34_1 and 1 or 0)
	PlayerPrefs.Save()
	self:emit(LatestSkinShopMediator.ON_RECORD_ANIM_PREVIEW_BTN, arg_34_1)
end

function NewSkinShowLayer:LoadMeshPainting(arg_35_1)
	local var_35_0 = findTF(self.paintingTF, "fitter")
	local var_35_1 = GetOrAddComponent(var_35_0, "PaintingScaler")

	var_35_1.FrameName = "chuanwu"
	var_35_1.Tween = 1

	local var_35_2 = pg.ship_skin_template[self.skinId].painting
	local var_35_3 = pg.ship_skin_template[self.skinId].painting

	if not arg_35_1 and checkABExist("painting/" .. var_35_2 .. "_n") then
		var_35_2 = var_35_2 .. "_n"
	end

	if not checkABExist("painting/" .. var_35_2) then
		return
	end

	pg.UIMgr.GetInstance():LoadingOn()
	assert(not self.requestPaint)

	self.requestPaint = self._loader:GetPainting(var_35_2, true, function(arg_36_0)
		pg.UIMgr.GetInstance():LoadingOff()
		setParent(arg_36_0, var_35_0, false)
		ShipExpressionHelper.SetExpression(var_35_0:GetChild(0), var_35_3)

		self.paintingName = var_35_2

		if self.paintingState and self.paintingState.id ~= self.skinId then
			self:ClearMeshPainting()
		end
	end)
end

function NewSkinShowLayer:ClearMeshPainting()
	local var_37_0 = self.paintingTF:Find("fitter")

	if self.paintingName and var_37_0.childCount > 0 then
		local var_37_1 = var_37_0:GetChild(0).gameObject
	end

	self.paintingName = nil

	if self.requestPaint then
		self._loader:CancelRequest(self.requestPaint)

		self.requestPaint = nil
	end
end

function NewSkinShowLayer:LoadL2dPainting()
	local var_38_0

	if pg.ship_skin_template[self.skinId].skin_type == ShipSkin.SKIN_TYPE_TB then
		var_38_0 = VirtualEducateCharShip.New(NewEducateHelper.GetSecIdBySkinId(self.skinId))
	else
		local var_38_1 = {
			noChangeSkin = true
		}

		var_38_1.configId = ShipGroup.getDefaultShipConfig(pg.ship_skin_template[self.skinId].ship_group).id
		var_38_1.skin_id = self.skinId
		var_38_0 = Ship.New(var_38_1)
	end

	local var_38_2 = Live2DPainting.GenerateData({
		ship = var_38_0,
		position = Vector3(0, 0, -1),
		parent = self.live2dContainer,
		offset = var_38_0:GetSkinConfig().shop_offset
	})

	pg.UIMgr.GetInstance():LoadingOn()

	self.live2dChar = Live2DPainting.New(var_38_2, function(arg_39_0)
		arg_39_0:IgonreReactPos(true)

		if self.paintingState and self.paintingState.id ~= self.skinId then
			self:ClearL2dPainting()
		end

		arg_39_0:setSortingLayer(LayerWeightConst.L2D_DEFAULT_LAYER)
		pg.UIMgr.GetInstance():LoadingOff()
	end)
end

function NewSkinShowLayer:ClearL2dPainting()
	if self.live2dChar then
		self.live2dChar:Dispose()

		self.live2dChar = nil
	end
end

function NewSkinShowLayer:LoadSpinePainting()
	local var_41_0

	if pg.ship_skin_template[self.skinId].skin_type == ShipSkin.SKIN_TYPE_TB then
		var_41_0 = VirtualEducateCharShip.New(NewEducateHelper.GetSecIdBySkinId(self.skinId))
	else
		local var_41_1 = {
			noChangeSkin = true
		}

		var_41_1.configId = ShipGroup.getDefaultShipConfig(pg.ship_skin_template[self.skinId].ship_group).id
		var_41_1.skin_id = self.skinId
		var_41_0 = Ship.New(var_41_1)
	end

	local var_41_2 = SpinePainting.GenerateData({
		ship = var_41_0,
		position = Vector3(0, 0, 0),
		parent = self.spTF,
		effectParent = self.spBg,
		offset = var_41_0:GetSkinConfig().shop_offset
	})

	pg.UIMgr.GetInstance():LoadingOn()

	self.spinePainting = SpinePainting.New(var_41_2, function(arg_42_0)
		if self.paintingState and self.paintingState.id ~= self.skinId then
			self:ClearSpinePainting()
		end

		self:InitSpecialTouch(var_41_0, self.spTF)
		pg.UIMgr.GetInstance():LoadingOff()
	end)
end

function NewSkinShowLayer:ClearSpinePainting()
	if self.spinePainting and self.spinePainting._tf then
		local var_43_0 = self.spinePainting._tf:Find("shop_hx")

		self.spinePainting:Dispose()

		self.spinePainting = nil

		if self.dragEvent then
			ClearEventTrigger(self.dragEvent)
		end
	end
end

function NewSkinShowLayer:InitSpecialTouch(arg_44_1, arg_44_2)
	local var_44_0 = arg_44_1:getPainting()
	local var_44_1 = findTF(arg_44_2:GetChild(0), "hitArea")

	if not var_44_1 then
		return
	end

	eachChild(var_44_1, function(arg_45_0)
		if self:getDragTouchAble(arg_45_0.name, var_44_0, false) then
			self.dragEvent = GetOrAddComponent(arg_45_0, typeof(EventTriggerListener))

			self.dragEvent:AddPointDownFunc(function(arg_46_0, arg_46_1)
				self.dragActive = true
				self.dragStart = arg_46_1.position
			end)
			self.dragEvent:AddPointUpFunc(function(arg_47_0, arg_47_1)
				if self.dragActive then
					self.dragActive = false
					self.dragOffset = Vector2(self.dragStart.x - arg_47_1.position.x, self.dragStart.y - arg_47_1.position.y)

					if math.abs(self.dragOffset.x) < 200 or math.abs(self.dragOffset.y) < 200 then
						self.dragUp = arg_47_1.position

						if self.spinePainting:isInAction() then
							return
						end

						if self:getDragTouchAble(arg_45_0.name, var_44_0, true) then
							local var_47_1 = self.spinePainting:readyDragAction(arg_45_0.name)
						end
					end
				end
			end)
			self.dragEvent:AddDragFunc(function(arg_48_0, arg_48_1)
				if self.dragActive then
					self.dragOffset = Vector2(self.dragStart.x - arg_48_1.position.x, self.dragStart.y - arg_48_1.position.y)

					if math.abs(self.dragOffset.x) > 200 or math.abs(self.dragOffset.y) > 200 then
						self.dragActive = false

						self.spinePainting:readyDragAction(arg_45_0.name)
					end
				end
			end)
		else
			onButton(self, arg_45_0, function()
				if self.spinePainting:isInAction() then
					return
				end

				local var_49_0 = pg.AssistantInfo.getPaintingTouchEvents(arg_45_0.name)

				if self:getDragTouchAble(arg_45_0.name, var_44_0, true) then
					self.spinePainting:readyDragAction(arg_45_0.name)
				end
			end)
		end
	end)
end

function NewSkinShowLayer:getDragTouchAble(arg_50_1, arg_50_2, arg_50_3)
	if not SpinePaintingConst.ship_drag_datas[arg_50_2] then
		return false
	end

	if SpinePaintingConst.ship_drag_datas[arg_50_2].drag_data and SpinePaintingConst.ship_drag_datas[arg_50_2].click_trigger ~= arg_50_3 then
		return false
	end

	if SpinePaintingConst.ship_drag_datas[arg_50_2].hit_area then
		return table.contains(SpinePaintingConst.ship_drag_datas[arg_50_2].hit_area, arg_50_1)
	end

	return false
end

function NewSkinShowLayer:AdjustPainting(arg_51_1)
	if pg.ship_skin_newmainui_shift[self.skinId] then
		local var_51_0 = pg.ship_skin_newmainui_shift[self.skinId].skin_shop_shift

		self.paintingTF.anchoredPosition = arg_51_1 and Vector2(var_51_0[1] - 440, var_51_0[2] + self.defaultPaintingPosition.y) or Vector2(var_51_0[1] + self.defaultPaintingPosition.x, var_51_0[2] + self.defaultPaintingPosition.y)
		self.paintingTF.localScale = Vector3(var_51_0[4], var_51_0[4], 1)
	else
		self.paintingTF.anchoredPosition = Vector2(self.defaultPaintingPosition.x, self.defaultPaintingPosition.y)
		self.paintingTF.localScale = self.defaultPaintingScale
	end
end

function NewSkinShowLayer:ReturnChar()
	if not IsNil(self.spineChar) then
		self.spineChar.gameObject:GetComponent("SpineAnimUI"):SetActionCallBack(nil)

		self.spineChar = nil
		self.prefabName = nil
	end

	if self.requestChar then
		self._loader:CancelRequest(self.requestChar)

		self.requestChar = nil
	end
end

function NewSkinShowLayer:FlushTag()
	local var_53_0 = Clone(pg.ship_skin_template[self.skinId].tag)

	for iter_53_0 = #var_53_0, 1, -1 do
		if var_53_0[iter_53_0] == 1 or var_53_0[iter_53_0] == 6 or var_53_0[iter_53_0] == 7 or var_53_0[iter_53_0] == 9 then
			table.remove(var_53_0, iter_53_0)
		end
	end

	local var_53_3 = checkABExist("painting/" .. self.shipSkin:getConfig("painting") .. "_n")

	self.tagList:make(function(arg_54_0, arg_54_1, arg_54_2)
		if arg_54_0 == UIItemList.EventUpdate then
			LoadSpriteAsync("SkinIcon", "type_" .. ShipSkin.Tag2Name(var_53_0[arg_54_1 + 1]), function(arg_55_0)
				if self.exited then
					return
				end

				arg_54_2:GetComponent(typeof(Image)).sprite = arg_55_0
			end)
		end
	end)
	self.tagList:align(#var_53_0)
end

function NewSkinShowLayer:ClearPainting()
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

function NewSkinShowLayer:IsShowSelectShipView()
	local var_57_0 = self.selectShipPage

	if self.selectShipPage then
		var_57_0 = self.selectShipPage:GetLoaded()
		var_57_0 = var_57_0 and self.selectShipPage:isShowing()
	end

	return var_57_0
end

function NewSkinShowLayer:CloseSelectShipView()
	self.selectShipPage:Hide()
end

function NewSkinShowLayer:willExit()
	pg.DynamicBgMgr.GetInstance():ClearBg(self:getUIName())

	if self.live2dChar then
		self.live2dChar:Dispose()

		self.live2dChar = nil
	end

	for iter_59_0, iter_59_1 in pairs(self.downloads) do
		iter_59_1:Dispose()
	end

	self.downloads = {}

	self:ClearPainting()
	self:ReturnChar()
	self.selectShipPage:Destroy()

	self.selectShipPage = nil

	pg.UIMgr.GetInstance():UnOverlayPanel(self._tf)
end

function NewSkinShowLayer:onBackPressed()
	if self:IsShowSelectShipView() then
		self:CloseSelectShipView()

		return
	end

	NewSkinShowLayer.super.onBackPressed(self)
end

return NewSkinShowLayer
