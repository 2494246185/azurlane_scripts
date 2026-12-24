local LatestSkinShopLayer = class("LatestSkinShopLayer", import("...base.BaseUI"))

LatestSkinShopLayer.MODE_OVERVIEW = 1
LatestSkinShopLayer.MODE_EXPERIENCE = 2
LatestSkinShopLayer.MODE_EXPERIENCE_FOR_ITEM = 3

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
local var_0_12 = -1
local var_0_13 = -2
local var_0_14 = -3
local var_0_15 = -4
local var_0_16 = 9999
local var_0_17 = 9997
local var_0_18 = 9998

LatestSkinShopLayer.EVT_SHOW_OR_HIDE_PURCHASE_VIEW = "NewSkinShopMainView:EVT_SHOW_OR_HIDE_PURCHASE_VIEW"
LatestSkinShopLayer.EVT_ON_PURCHASE = "NewSkinShopMainView:EVT_ON_PURCHASE"

function LatestSkinShopLayer:Ctor()
	LatestSkinShopLayer.super.Ctor(self)
end

function LatestSkinShopLayer:OnOpenSkinCouponMultiMsgBox(arg_2_1)
	self.skinCouponMultiMsgBox = self.skinCouponMultiMsgBox or SkinCouponMultiMsgBox.New(pg.UIMgr.GetInstance().OverlayMain, self)
	arg_2_1 = arg_2_1 or {}
	arg_2_1.commodityID = self.selectedId

	self.skinCouponMultiMsgBox:ExecuteAction("Show", arg_2_1)
end

local function var_0_19(arg_3_0)
	LatestSkinShopLayer.obtainBtnSpriteNames = LatestSkinShopLayer.obtainBtnSpriteNames or {
		[var_0_4] = "yigoumai_button",
		[var_0_5] = "goumai_button",
		[var_0_6] = "qianwanghuoqu_button",
		[var_0_7] = "item_buy",
		[var_0_8] = "furniture_shop",
		[var_0_9] = "tiyan_btn",
		[var_0_10] = "item_buy",
		[var_0_11] = "buy_with_gift"
	}

	return LatestSkinShopLayer.obtainBtnSpriteNames[arg_3_0]
end

function LatestSkinShopLayer:getUIName()
	return "LatestSkinShopUI"
end

function LatestSkinShopLayer:getGroupName()
	return "NewShopMainScene"
end

function LatestSkinShopLayer:getResource()
	local var_6_0 = self.contextData
	local var_6_1 = pg.ship_skin_template

	local function var_6_2(arg_7_0)
		local var_7_0 = Goods.Create({
			shop_id = arg_7_0
		}, Goods.TYPE_CHARGE)
		local var_7_1 = getProxy(ShopsProxy):getChargedList()

		var_7_1 = var_7_1 or {}

		var_7_0:updateBuyCount((ChargeConst.getBuyCount(var_7_1, var_7_0.id)))

		return var_7_0
	end

	return ResPathSupport.UniqueLuaArr(ResPathSupport.MergeLuaArr(LatestSkinShopLayer.super.getResource(self, self.contextData), {
		"ui/LatestSkinShopUI",
		"ui/SkinShopUI_atlas",
		"skinicon"
	}, ((function(arg_10_0)
		local var_10_0 = {}

		for iter_10_0, iter_10_1 in ipairs(arg_10_0) do
			local var_10_1 = iter_10_1:getSkinId()

			table.insertto(var_10_0, ResPathSupport.GetPaintingShipYardIconListByPaintingName(var_6_1[var_10_1].prefab))
			table.insertto(var_10_0, ResPathSupport.GetSpineQIconListByPrefabName(var_6_1[var_10_1].painting))
			table.insertto(var_10_0, ResPathSupport.GetSpineCharListByPrefabName(var_6_1[var_10_1].prefab))
			table.insertto(var_10_0, ResPathSupport.GetShopPaintingListByPaintingName(var_6_1[var_10_1].painting))
			PaintingGroupConst.AddPaintingNameBySkinID(var_10_0, var_10_1)
			table.insertto(var_10_0, ResPathSupport.GetShipSkinLive2DList(var_10_1))
			table.insertto(var_10_0, ResPathSupport.GetShipSkinSpinePaintingList(var_10_1))
			table.insertto(var_10_0, ResPathSupport.GetShipSkinBgList(var_10_1))

			if iter_10_1.type == Goods.TYPE_SKIN then
				table.insert(var_10_0, Item.getConfigData(id2ItemId((iter_10_1:getConfig("resource_type")))).icon)
			end
		end

		return var_10_0
	end)((function()
		if var_6_0.skinCommodities then
			return var_6_0.skinCommodities
		end

		if var_6_0.commodityId or var_6_0.giftPackCommodity then
			return getProxy(ShipSkinProxy):GetProbabilitySkins(((var_6_0.giftPackCommodity or var_6_2(var_6_0.commodityId)):GetSkinProbability()))
		end

		local var_8_1 = var_6_0.type or LatestSkinShopLayer.TYPE_PERMANANT_SKIN
		local var_8_2 = var_6_0.mode or LatestSkinShopLayer.MODE_OVERVIEW
		local var_8_3 = {}

		if var_8_1 == LatestSkinShopLayer.TYPE_NEW_SKIN then
			var_8_3 = getProxy(ShipSkinProxy):GetInTimeSkins()
		elseif var_8_1 == LatestSkinShopLayer.TYPE_PERMANANT_SKIN then
			var_8_3 = getProxy(ShipSkinProxy):GetPermanentSkins()
		end

		if LOCK_SKIN_US then
			local var_8_4 = pg.gameset.levellimit_skintype.description

			if pg.gameset.levellimit_skintype.key_value >= getProxy(PlayerProxy):getData().level then
				var_8_3 = _.filter(var_8_3, function(arg_9_0)
					return table.contains(var_8_4, var_6_1[arg_9_0:getSkinId()].shop_type_id)
				end)
			end
		end

		if var_8_2 == LatestSkinShopLayer.MODE_OVERVIEW then
			for iter_8_0 = #var_8_3, 1, -1 do
				if var_8_3[iter_8_0]:getConfig("genre") == ShopArgs.SkinShopTimeLimit then
					table.remove(var_8_3, iter_8_0)
				end
			end
		end

		return var_8_3
	end)()))))
end

function LatestSkinShopLayer:init()
	self.bgs = self._tf:Find("bgs")
	self.adapt = self._tf:Find("adapt")
	self.top = self.adapt:Find("top")
	self.bottom = self.adapt:Find("bottom")
	self.right = self.adapt:Find("right")
	self.subPage = self.adapt:Find("subPage")
	self.resources = self.adapt:Find("top/resources")
	self.limitTime = self.adapt:Find("top/title/limit_time/Text")
	self.skinName = self.adapt:Find("top/title/skin_name_mask/skin_name")
	self.shipName = self.adapt:Find("top/title/name_mask/name")
	self.changeSkin = self.adapt:Find("top/change_skin")
	self.changeSkinToggle = ChangeSkinToggle.New(findTF(self.changeSkin, "toggle_ui"))
	self.showOwnBtn = self.adapt:Find("bottom/showOwnBtn")
	self.filterBtn = self.adapt:Find("bottom/filterBtn")
	self.search = self.adapt:Find("bottom/search")
	self.buySkinGiveGiftTag = self.adapt:Find("bottom/buy_skin_give_gift_tag")

	setActive(self.buySkinGiveGiftTag, false)

	self.scrollrect = self.adapt:Find("bottom/scroll/content"):GetComponent("LScrollRect")
	self.sdTg = self.adapt:Find("right/sdTg")
	self.hideUITg = self.adapt:Find("right/hideUITg")
	self.charContainer = self.adapt:Find("right/char_container")
	self.backChara = self.charContainer:Find("bg/back/chara")
	self.charTf = self.charContainer:Find("char")
	self.furnitureContainer = self.charContainer:Find("fur")
	self.switchPreviewBtn = self.charContainer:Find("switch")
	self.dynamicToggle = self.adapt:Find("right/functionsAndTags/dynamic")
	self.dynamicIcon = self.adapt:Find("right/functionsAndTags/dynamic/icon")
	self.showBgToggle = self.adapt:Find("right/functionsAndTags/showBg")
	self.dynamicResToggle = self.adapt:Find("right/functionsAndTags/dynamic/l2d_res_state")
	self.npcFlag = self.adapt:Find("top/title/npc")
	self.tagList = UIItemList.New(self.adapt:Find("right/functionsAndTags/tags"), self.adapt:Find("right/functionsAndTags/tags/tag"))
	self.giftPackBtn = self.adapt:Find("right/giftPackBtn")
	self.price = self.adapt:Find("right/price")
	self.btnsList = {
		self.price:Find("normal/btns"),
		self.price:Find("charge/btns")
	}
	self.filterUI = self.adapt:Find("subPage/filterUI")
	self.filterContent = self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content")
	self.painting = self._tf:Find("painting")
	self.paintingTF = self._tf:Find("painting/paint")
	self.defaultPaintingPosition = self.paintingTF.anchoredPosition
	self.defaultPaintingScale = self.paintingTF.localScale
	self.live2dContainer = self._tf:Find("painting/paint/live2d")
	self.spTF = self._tf:Find("painting/paint/spinePainting")
	self.spBg = self._tf:Find("painting/paintBg/spinePainting")

	setActive(self.charContainer, false)
	setActive(self.filterUI, false)

	self.mainTitle = self.adapt:Find("top/mainTitle")
	self.backBtn = self.adapt:Find("top/closeBtn")
	self.homeBtn = self.adapt:Find("top/homeBtn")
	self.giftPack = self.adapt:Find("giftPack")

	setActive(self.mainTitle, false)
	setActive(self.backBtn, false)
	setActive(self.homeBtn, false)
	setActive(self.giftPack, false)

	self.downloads = {}
	self.isToggleDynamic = false
	self.isToggleShowBg = true
	self.isPreviewFurniture = false
	self.interactionPreview = BackYardInteractionPreview.New(self.furnitureContainer, Vector3(0, 0, 0))
	self.voucherMsgBox = SkinVoucherMsgBox.New(pg.UIMgr.GetInstance().OverlayMain)
	self.voucherMulOpMsgBox = SkinVoucherMulOpMsgBox.New(pg.UIMgr.GetInstance().OverlayMain)
	self.purchaseView = NewSkinShopPurchaseView.New(self._tf, self.event)

	self:RegisterEvent()
	setText(self._tf:Find("bgs/empty/Text"), i18n("shop_new_unfound"))
	setText(self.adapt:Find("top/mainTitle/Text"), i18n("shop_new_shop"))
	setText(self.filterBtn:Find("Text"), i18n("shop_new_sort"))
	setText(self.search:Find("holder"), i18n("shop_new_search"))

	for iter_11_0, iter_11_1 in ipairs(self.btnsList) do
		setText(iter_11_1:Find("yigoumai_button/Text"), i18n("shop_new_purchased"))
		setText(iter_11_1:Find("goumai_button/Text"), i18n("shop_new_purchase"))
		setText(iter_11_1:Find("qianwanghuoqu_button/Text"), i18n("shop_new_claim"))
		setText(iter_11_1:Find("furniture_shop/Text"), i18n("shop_new_furniture"))
		setText(iter_11_1:Find("item_buy/Text"), i18n("shop_new_discount"))
		setText(iter_11_1:Find("tiyan_btn/Text"), i18n("shop_new_try"))
		setText(iter_11_1:Find("buy_with_gift/Text"), i18n("shop_new_purchase"))
	end

	setText(self.btnsList[2]:Find("buy_charge/Text"), i18n("shop_new_purchase"))
	setText(self.price:Find("btn/tag/Text"), i18n("shop_new_gift"))
	setText(self.giftPack:Find("panel/desc"), i18n("shop_new_gem_transform"))
	setText(self.giftPack:Find("price/btns/yigoumai_button/Text"), i18n("shop_new_purchased"))
	setText(self.filterUI:Find("panelMask/panel/title"), i18n("shop_new_sort"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/own/subTitleFrame/subTitle"), i18n("shop_new_review"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/own/options/0/Text"), i18n("shop_new_all"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/own/options/1/Text"), i18n("shop_new_owned"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/own/options/2/Text"), i18n("shop_new_havent_own"))
	setScrollText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/own/options/3/mask/Text"), i18n("shop_new_unused"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/type/subTitleFrame/subTitle"), i18n("shop_new_type"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/type/options/0/Text"), i18n("shop_new_all"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/type/options/2/Text"), i18n("shop_new_static"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/type/options/3/Text"), i18n("shop_new_dynamic"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/type/options/4/Text"), i18n("shop_new_static_bg"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/type/options/5/Text"), i18n("shop_new_dynamic_bg"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/type/options/6/Text"), i18n("shop_new_bgm"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/shipHave/subTitleFrame/subTitle"), i18n("shop_new_index"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/shipHave/options/0/Text"), i18n("shop_new_all"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/shipHave/options/1/Text"), i18n("shop_new_ship_owned"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/shipHave/options/2/Text"), i18n("shop_new_ship_havent_owned"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/camp/subTitleFrame/subTitle"), i18n("shop_new_nation"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/rarity/subTitleFrame/subTitle"), i18n("shop_new_rarity"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/shipType/subTitleFrame/subTitle"), i18n("shop_new_category"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/themeType/subTitleFrame/subTitle"), i18n("shop_new_skin_theme"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/tag/subTitleFrame/subTitle"), i18n("skin_shop_tag"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/tag/options/0/Text"), i18n("skin_shop_tag_0"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/tag/options/1/Text"), i18n("skin_shop_tag_1"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/tag/options/2/Text"), i18n("skin_shop_tag_2"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/tag/options/3/Text"), i18n("skin_shop_tag_3"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/tag/options/4/Text"), i18n("skin_shop_tag_4"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/tag/options/5/Text"), i18n("skin_shop_tag_5"))
	setText(self.filterUI:Find("panelMask/panel/filterScroll/Viewport/Content/tag/options/6/Text"), i18n("skin_shop_tag_6"))
	setText(self.filterUI:Find("panelMask/panel/bottom/ok/Text"), i18n("shop_new_confirm"))

	self.uiOwnOptions = self.filterContent:Find("own/options")
	self.uiTypeOptions = self.filterContent:Find("type/options")
	self.uiShipHaveOptions = self.filterContent:Find("shipHave/options")
	self.uiCampOptions = self.filterContent:Find("camp/options")
	self.uiRrarityOptions = self.filterContent:Find("rarity/options")
	self.uiShipTypeOptions = self.filterContent:Find("shipType/options")
	self.uiThemeTypeOptions = self.filterContent:Find("themeType/options")
	self.uiTagTypeOptions = self.filterContent:Find("tag/options")
	self._paintingManager = PaintingFadeManager.New()

	self._paintingManager:SetRawPaintingContainer(self.paintingTF)
	self:Overlay()
end

function LatestSkinShopLayer:Overlay()
	self:OverlayPanel(self.adapt, {
		pbList = {
			self.top:Find("title"),
			self.top:Find("title/limit_time"),
			self.top:Find("title/charaNameBg"),
			self.showOwnBtn,
			self.filterBtn,
			self.search,
			self.charContainer:Find("bg"),
			self.price:Find("normal/consume"),
			self.filterUI:Find("panelMask/panel")
		}
	})
end

function LatestSkinShopLayer:UnOverlay()
	self:UnOverlayPanel(self.adapt, self._tf)
end

function LatestSkinShopLayer:didEnter()
	self:InitData()
	self:SetFilterPanel()
	self:SetResource()

	if self.mode == LatestSkinShopLayer.MODE_EXPERIENCE or self.mode == LatestSkinShopLayer.MODE_EXPERIENCE_FOR_ITEM then
		pg.m02:sendNotification(NewShopMainScene.SHOW_OR_HIDE_UI_2, false)
		setActive(self.showOwnBtn, false)
		setActive(self.filterBtn, false)
		setActive(self.search, false)

		self.top:Find("title").anchoredPosition = Vector2(184.2, -208.3)
		self.top:Find("change_skin").anchoredPosition = Vector2(70.7, -337.8)
		self.right:Find("giftPackBtn").anchoredPosition = Vector2(-483, -446.4)
		self.right:Find("price").anchoredPosition = Vector2(-238.3, -140.7)
		self.bottom:Find("scroll").offsetMin = Vector2(17.7, 0)
		self.bottom:Find("scroll").offsetMax = Vector2(-718.7, 227.9)
	end

	self:SetGiftPackLayer()
	onDelayTick(function()
		if self.exited then
			return
		end

		local var_15_0 = {}

		table.insert(var_15_0, function(arg_16_0)
			self:CheckDownloadSkinList(arg_16_0)
		end)
		seriesAsync(var_15_0, function()
			self:SetSkinScroll()
			self:Refresh(true)
		end)
	end, 0.001)
	onButton(self, self.backBtn, function()
		self:closeView()
	end, SFX_CANCEL)
	onButton(self, self.homeBtn, function()
		self:emit(LatestSkinShopLayer.ON_HOME)
	end, SFX_CANCEL)
	onButton(self, self.filterBtn, function()
		self:OpenFilterPanel()
	end, SFX_PANEL)

	if self.mode == LatestSkinShopLayer.MODE_EXPERIENCE or self.mode == LatestSkinShopLayer.MODE_EXPERIENCE_FOR_ITEM then
		getProxy(SettingsProxy):SetNextTipTimeLimitSkinShop()
	end

	local var_14_0 = getProxy(PlayerProxy):getRawData().id

	onToggle(self, self.sdTg, function(arg_21_0)
		setActive(self.charContainer, arg_21_0)
		PlayerPrefs.SetInt("LatestSkinShopLayerSdTg" .. var_14_0, arg_21_0 and 1 or 0)
		PlayerPrefs.Save()
	end, SFX_PANEL)
	triggerToggle(self.sdTg, PlayerPrefs.GetInt("LatestSkinShopLayerSdTg" .. var_14_0, 0) == 1)
	onToggle(self, self.hideUITg, function(arg_22_0)
		setActive(self.top, not arg_22_0)
		setActive(self.bottom, not arg_22_0)
		pg.m02:sendNotification(NewShopMainScene.SHOW_OR_HIDE_UI, not arg_22_0)
	end, SFX_PANEL)
	onInputChanged(self, self.search, function()
		self:Refresh(true)
		setActive(self.search:Find("holder"), getInputText(self.search) == "")
	end)
	onButton(self, self.showOwnBtn, function()
		self:emit(LatestSkinShopMediator.OPEN_OWN_SKIN_LAYER)
	end, SFX_PANEL)
	getProxy(CommanderManualProxy):TaskProgressAdd(2021, 1)
end

function LatestSkinShopLayer:SetResource()
	setText(self.resources:Find("gem/Text"), getProxy(PlayerProxy):getRawData():getTotalGem())
	onButton(self, self.resources:Find("gem"), function()
		pg.playerResUI:ClickGem()
	end, SFX_PANEL)
end

function LatestSkinShopLayer:InitData()
	self.type = self.contextData.type or ShopConst.PERMANANT_SKIN_SHOP_ID
	self.mode = self.contextData.mode or LatestSkinShopLayer.MODE_OVERVIEW

	self:GetAllCommodities()
	self:GetGiftPackCommodities()

	self.returnSkins = getProxy(ShipSkinProxy):GetEncoreSkins()

	self:GetSkinClassify()

	self.filterValues = {
		shipHaveType = 0,
		ownType = 0,
		typeType = {
			0
		},
		campType = {
			0
		},
		rarityType = {
			0
		},
		shipType = {
			0
		},
		themeType = {
			(self.mode == LatestSkinShopLayer.MODE_EXPERIENCE or self.mode == LatestSkinShopLayer.MODE_EXPERIENCE_FOR_ITEM) and 1 or 0
		},
		tagType = {
			0
		}
	}
	self.filterValuesTemp = Clone(self.filterValues)
end

function LatestSkinShopLayer:GetAllCommodities()
	if self.type == ShopConst.NEW_SKIN_SHOP_ID then
		self.commodities = getProxy(ShipSkinProxy):GetInTimeSkins()
	elseif self.type == ShopConst.PERMANANT_SKIN_SHOP_ID then
		self.commodities = getProxy(ShipSkinProxy):GetPermanentSkins()
	else
		self.commodities = {}

		for iter_28_0, iter_28_1 in ipairs((getProxy(ShipSkinProxy):GetAllSkins())) do
			if table.keyof(pg.shop_skin_subsheet[self.type].param, iter_28_1.id) then
				table.insert(self.commodities, iter_28_1)
			end
		end
	end

	if LOCK_SKIN_US then
		local var_28_0 = pg.gameset.levellimit_skintype.description

		if pg.gameset.levellimit_skintype.key_value >= getProxy(PlayerProxy):getData().level then
			self.commodities = _.filter(self.commodities, function(arg_29_0)
				return table.contains(var_28_0, pg.ship_skin_template[arg_29_0:getSkinId()].shop_type_id)
			end)
		end
	end

	if self.mode == LatestSkinShopLayer.MODE_OVERVIEW then
		for iter_28_2 = #self.commodities, 1, -1 do
			if self.commodities[iter_28_2]:getConfig("genre") == ShopArgs.SkinShopTimeLimit then
				table.remove(self.commodities, iter_28_2)
			end
		end
	end
end

function LatestSkinShopLayer:GetGiftPackCommodities()
	self.giftPackCommodities = {}
	self.giftSkinCommodities = {}
	self.giftSkinProbabilitys = {}

	for iter_30_0, iter_30_1 in ipairs(pg.pay_data_display.all) do
		if pg.pay_data_display[iter_30_1].skin_inquire_relation ~= 0 then
			if pg.TimeMgr.GetInstance():inTime(pg.pay_data_display[iter_30_1].time) then
				local var_30_0 = getProxy(ShopsProxy):GetGiftCommodity(iter_30_1, Goods.TYPE_CHARGE)

				self.giftPackCommodities[iter_30_1] = var_30_0

				local var_30_1 = var_30_0:GetSkinProbability()

				self.giftSkinCommodities[iter_30_1] = getProxy(ShipSkinProxy):GetProbabilitySkins(var_30_1)
				self.giftSkinProbabilitys[iter_30_1] = getProxy(ShipSkinProxy):GetSkinProbabilitys(var_30_1)
			end
		end
	end
end

function LatestSkinShopLayer:SetSkinScroll()
	if not self.scrollrect then
		return
	end

	self.scrollrect.isNewLoadingMethod = true

	function self.scrollrect.onInitItem(arg_32_0)
		self:OnInitItem(arg_32_0)
	end

	function self.scrollrect.onUpdateItem(arg_33_0, arg_33_1)
		self:OnUpdateItem(arg_33_0, arg_33_1)
	end

	self.scrollrect.enabled = true
end

function LatestSkinShopLayer:Refresh(arg_34_1)
	if not self.commodities or #self.commodities == 0 then
		return
	end

	self:ClearCards()

	self.cards = {}
	self.displays = {}

	local var_34_0 = getInputText(self.search)

	for iter_34_0, iter_34_1 in ipairs(self.commodities) do
		if self:filterOk(iter_34_1) and self:IsSearchType(var_34_0, iter_34_1) then
			table.insert(self.displays, iter_34_1)
		end
	end

	local var_34_1 = {}

	for iter_34_2, iter_34_3 in ipairs(self.displays) do
		if not (iter_34_3.type == Goods.TYPE_ACTIVITY or iter_34_3.type == Goods.TYPE_ACTIVITY_EXTRA) then
			var_34_1[iter_34_3.id] = iter_34_3:GetPrice()
		end
	end

	table.sort(self.displays, function(arg_35_0, arg_35_1)
		return self:Sort(arg_35_0, arg_35_1, var_34_1)
	end)

	local var_34_3 = #self.displays == 0

	setActive(self.bgs:Find("default"), #self.displays == 0)
	setActive(self.bgs:Find("diffBg"), not var_34_3)
	setActive(self.bgs:Find("empty"), var_34_3)
	setActive(self._tf:Find("leftMask"), not var_34_3)
	setActive(self._tf:Find("bottomMask"), not var_34_3)
	setActive(self.painting, not var_34_3)
	setActive(self.top:Find("title"), not var_34_3)
	setActive(self.changeSkin, not var_34_3)
	setActive(self.right, not var_34_3)
	setActive(self.right, not var_34_3)
	setActive(self.bottom:Find("scroll"), not var_34_3)

	if not var_34_3 then
		if arg_34_1 then
			self.triggerFirstCard = true

			self.scrollrect:SetTotalCount(#self.displays, 0)
		else
			self.scrollrect:SetTotalCount(#self.displays)
		end
	end
end

function LatestSkinShopLayer:IsSearchType(arg_36_1, arg_36_2)
	local var_36_0

	if not arg_36_1 or arg_36_1 == "" then
		do return true end

		var_36_0 = {}
	end

	var_36_0.id = arg_36_2:getSkinId()

	return ShipSkin.New(var_36_0):IsMatchKey(arg_36_1)
end

local function var_0_20(arg_37_0, arg_37_1, arg_37_2)
	local var_37_0 = arg_37_2[arg_37_0.id]
	local var_37_1 = arg_37_2[arg_37_1.id]

	if arg_37_2[arg_37_0.id] == arg_37_2[arg_37_1.id] then
		return arg_37_0.id < arg_37_1.id
	else
		return var_37_1 < var_37_0
	end
end

function LatestSkinShopLayer:Sort(arg_38_1, arg_38_2, arg_38_3)
	local var_38_0 = arg_38_1.buyCount == 0 and 1 or 0
	local var_38_1 = arg_38_2.buyCount == 0 and 1 or 0

	if (arg_38_1.buyCount == 0 and 1 or 0) == (arg_38_2.buyCount == 0 and 1 or 0) then
		local var_38_2 = arg_38_1:getConfig("order")
		local var_38_3 = arg_38_2:getConfig("order")

		if var_38_2 == var_38_3 then
			return var_0_20(arg_38_1, arg_38_2, arg_38_3)
		else
			return var_38_2 < var_38_3
		end
	else
		return var_38_1 < var_38_0
	end
end

function LatestSkinShopLayer:filterOk(arg_39_1)
	local var_39_0 = arg_39_1:getSkinId()
	local var_39_1 = ShipSkin.New({
		id = var_39_0
	})
	local var_39_2 = var_39_1:GetDefaultShipConfig()
	local var_39_3 = self:ToVShip(var_39_2)

	if self.filterValues.ownType ~= 0 then
		local var_39_4 = false
		local var_39_5 = getProxy(ShipSkinProxy):hasSkin(var_39_0)

		if self.filterValues.ownType == 1 and var_39_5 then
			var_39_4 = true
		end

		if self.filterValues.ownType == 2 and not var_39_5 then
			var_39_4 = true
		end

		if not ((self.filterValues.ownType == 3 and var_39_5 and var_39_1:NoUse() or nil) and true) then
			return false
		end
	end

	if self.filterValues.typeType[1] ~= 0 then
		local var_39_6 = false

		for iter_39_0, iter_39_1 in ipairs(self.filterValues.typeType) do
			if iter_39_1 == 1 and (var_39_1:IsLive2d() or var_39_1:IsLive2dPlus()) then
				var_39_6 = true
			end

			if iter_39_1 == 2 and not var_39_1:IsLive2d() and not var_39_1:IsLive2dPlus() and not var_39_1:IsSpine() and not var_39_1:IsSpinePlus() then
				var_39_6 = true
			end

			if iter_39_1 == 3 and (var_39_1:IsSpine() or var_39_1:IsSpinePlus()) then
				var_39_6 = true
			end

			if iter_39_1 == 4 and var_39_1:IsBG() then
				var_39_6 = true
			end

			if iter_39_1 == 5 and var_39_1:IsDbg() then
				var_39_6 = true
			end

			if iter_39_1 == 6 and var_39_1:isBgm() then
				var_39_6 = true
			end

			if var_39_6 then
				break
			end
		end

		if not var_39_6 then
			return false
		end
	end

	if self.filterValues.shipHaveType ~= 0 then
		local var_39_7 = false
		local var_39_8 = var_39_1:CantUse()

		if self.filterValues.shipHaveType == 1 and not var_39_8 then
			var_39_7 = true
		end

		if not ((self.filterValues.shipHaveType == 2 and var_39_8 or nil) and true) then
			return false
		end
	end

	if self.filterValues.campType[1] ~= 0 then
		if not var_39_2 then
			return false
		end

		local var_39_9 = false

		for iter_39_2, iter_39_3 in ipairs(self.filterValues.campType) do
			for iter_39_4, iter_39_5 in ipairs(ShipIndexCfg.camp[iter_39_3 + 1].types) do
				if iter_39_5 == Nation.LINK then
					if var_39_3:getNation() >= Nation.LINK then
						var_39_9 = true
					end
				elseif iter_39_5 == var_39_3:getNation() then
					var_39_9 = true
				end
			end

			if var_39_9 then
				break
			end
		end

		if not var_39_9 then
			return false
		end
	end

	if self.filterValues.rarityType[1] ~= 0 then
		if not var_39_2 then
			return false
		end

		local var_39_10 = false

		for iter_39_6, iter_39_7 in ipairs(self.filterValues.rarityType) do
			if table.contains(ShipIndexCfg.rarity[iter_39_7 + 1].types, var_39_3:getRarity()) then
				var_39_10 = true
			end

			if var_39_10 then
				break
			end
		end

		if not var_39_10 then
			return false
		end
	end

	if self.filterValues.shipType[1] ~= 0 then
		if not var_39_2 then
			return false
		end

		local var_39_11 = false

		for iter_39_8, iter_39_9 in ipairs(self.filterValues.shipType) do
			if iter_39_9 + 1 < 4 then
				if table.contains(ShipIndexCfg.type[iter_39_9 + 1].types, var_39_3:getShipType()) then
					var_39_11 = true
				end

				if table.contains(ShipIndexCfg.type[iter_39_9 + 1].types, var_39_3:getTeamType()) then
					var_39_11 = true
				end
			elseif table.contains(ShipIndexCfg.type[iter_39_9 + 1].types, var_39_3:getShipType()) then
				var_39_11 = true
			end

			if var_39_11 then
				break
			end
		end

		if not var_39_11 then
			return false
		end
	end

	if self.filterValues.themeType[1] ~= 0 then
		local var_39_13 = false

		for iter_39_10, iter_39_11 in ipairs(self.filterValues.themeType) do
			local var_39_14 = self.classifyIds[iter_39_11 + 1]

			if arg_39_1:getConfig("genre") == ShopArgs.SkinShopTimeLimit then
				var_39_13 = self.mode == LatestSkinShopLayer.MODE_EXPERIENCE_FOR_ITEM and var_39_14 == var_0_15 and self:ExitSkinExperienceItem(arg_39_1.id) or var_39_14 == var_0_13
			elseif var_39_14 == var_0_12 then
				var_39_13 = true
			elseif var_39_14 == var_0_14 and table.contains(self.returnSkins, arg_39_1.id) then
				var_39_13 = true
			else
				local var_39_15 = self:GetShopTypeIdBySkinId(var_39_0)

				var_39_13 = ((var_39_15 == 0 or nil) and (var_0_16 or var_39_15)) == var_39_14
			end

			if var_39_13 then
				break
			end
		end

		if not var_39_13 then
			return false
		end
	end

	if self.filterValues.tagType[1] ~= 0 then
		if table.keyof(self.filterValues.tagType, (NewShopSkinCard.GetTagId(arg_39_1, (table.contains(self.returnSkins, arg_39_1.id))))) then
			return true
		else
			return false
		end
	end

	return true
end

function LatestSkinShopLayer:ToVShip(arg_40_1)
	if not self.vship then
		self.vship = {}

		function self.vship.getNation()
			return self.vship.config.nationality
		end

		function self.vship.getShipType()
			return self.vship.config.type
		end

		function self.vship.getTeamType()
			return ShipType.GetTeamFromShipType(self.vship.config.type)
		end

		function self.vship.getRarity()
			return self.vship.config.rarity
		end
	end

	self.vship.config = arg_40_1

	return self.vship
end

function LatestSkinShopLayer:ExitSkinExperienceItem(arg_45_1)
	self.cacheSkinExperienceItems = self.cacheSkinExperienceItems or getProxy(BagProxy):GetSkinExperienceItems()

	return _.any(self.cacheSkinExperienceItems, function(arg_46_0)
		return arg_46_0:CanUseForShop(arg_45_1)
	end)
end

function LatestSkinShopLayer:RegisterEvent()
	self:bind(LatestSkinShopLayer.EVT_SHOW_OR_HIDE_PURCHASE_VIEW, function(arg_48_0, arg_48_1)
		self:AdjustPainting(arg_48_1)
		setActive(self.top, not arg_48_1)
		setActive(self.bottom, not arg_48_1)
		setActive(self.right, not arg_48_1)

		if self.live2dChar then
			self.live2dChar:setPurchaseOffset(arg_48_1)
		end

		if self.spineChar then
			if arg_48_1 then
				if pg.ship_skin_template[self.skinId].purchase_offset and #pg.ship_skin_template[self.skinId].purchase_offset >= 3 then
					self.spineChar:SetLocalPosition(Vector3(pg.ship_skin_template[self.skinId].purchase_offset[1], pg.ship_skin_template[self.skinId].purchase_offset[2], pg.ship_skin_template[self.skinId].purchase_offset[3]))
				end

				if pg.ship_skin_template[self.skinId].purchase_offset and #pg.ship_skin_template[self.skinId].purchase_offset >= 4 then
					self.spineChar:SetLocalScale(Vector3(pg.ship_skin_template[self.skinId].purchase_offset[4], pg.ship_skin_template[self.skinId].purchase_offset[4], pg.ship_skin_template[self.skinId].purchase_offset[4]))
				end
			else
				self.spineChar:SetLocalScale(Vector3(0.9, 0.9, 1))
				self.spineChar:SetLocalPosition(Vector3(0, 0, 0))
			end
		end

		pg.m02:sendNotification(NewShopMainScene.SHOW_OR_HIDE_UI, not arg_48_1)
	end)
	self:bind(LatestSkinShopLayer.EVT_ON_PURCHASE, function(arg_49_0, arg_49_1)
		self:OnClickBtn(self:GetObtainBtnState(arg_49_1), arg_49_1)
	end)
	onButton(self, self.changeSkin, function()
		if ShipSkin.IsChangeSkin(self.skinId) then
			self.changeSkinId = ShipSkin.GetChangeSkinNextId(self.skinId)

			self:UpdateMainView(self.showingCommodity)
		end
	end, SFX_PANEL)
end

function LatestSkinShopLayer:OnInitItem(arg_51_1)
	local var_51_0 = NewShopSkinCard.New(arg_51_1)

	onButton(self, var_51_0._go, function()
		if not var_51_0.commodity then
			return
		end

		for iter_52_0, iter_52_1 in pairs(self.cards) do
			iter_52_1:UpdateSelected(false)
		end

		self.selectedId = var_51_0.commodity.id

		var_51_0:UpdateSelected(true)
		self:UpdateMainView(var_51_0.commodity)
	end, SFX_PANEL)

	self.cards[arg_51_1] = var_51_0
end

function LatestSkinShopLayer:OnUpdateItem(arg_53_1, arg_53_2)
	local var_53_0 = self.cards[arg_53_2]

	if not self.cards[arg_53_2] then
		self:OnInitItem(arg_53_2)

		var_53_0 = self.cards[arg_53_2]
	end

	local var_53_1 = self.displays[arg_53_1 + 1]
	local var_53_2

	if not self.displays[arg_53_1 + 1] then
		do return end

		var_53_2 = table.contains(self.returnSkins, var_53_1.id)
	end

	var_53_0:Update(var_53_1, self.selectedId == var_53_1.id, var_53_2)

	if self.pendingSelectId and self.pendingSelectId == var_53_1.id then
		self.pendingSelectId = nil

		triggerButton(var_53_0._go)
	end

	if self.triggerFirstCard and arg_53_1 == 0 then
		self.triggerFirstCard = false

		triggerButton(var_53_0._go)
	end
end

function LatestSkinShopLayer:UpdateMainView(arg_54_1)
	self.skinId = arg_54_1:getSkinId()

	local var_54_0 = ShipSkin.IsChangeSkin(self.skinId)

	setActive(self.changeSkin, var_54_0)

	if var_54_0 then
		self:FlushChangeSkin(arg_54_1)
	end

	self.shipSkin = ShipSkin.New({
		id = self.skinId
	})

	self:FlushName()
	self:FlushPreviewBtn(arg_54_1)
	self:FlushTimeLimit(arg_54_1)
	self:SwitchPreview(arg_54_1, self.isPreviewFurniture)
	self:FlushPaintingToggle(arg_54_1)
	self:FlushTag()
	self:FlushBuySkinGiveGiftTag()
	self:FlushBG(arg_54_1)
	self:FlushPainting(arg_54_1)
	self:FlushPrice(arg_54_1)
	self:FlushObtainBtn(arg_54_1)
	self:FlushGifgPackBtn(arg_54_1)
	setActive(self.npcFlag, self.shipSkin:AvailableForNpc())

	self.showingCommodity = arg_54_1
end

function LatestSkinShopLayer:FlushBuySkinGiveGiftTag()
	if self.mode ~= LatestSkinShopLayer.MODE_OVERVIEW then
		setActive(self.buySkinGiveGiftTag, false)

		return
	end

	local var_55_0 = false

	for iter_55_0, iter_55_1 in ipairs(getProxy(ActivityProxy):getActivitiesByType(ActivityConst.ACTIVITY_TYPE_BUY_SKIN_GIVE_GIFT)) do
		if self.skinId and iter_55_1:ShouldShowSkinTag(self.skinId) then
			var_55_0 = true

			setText(self.buySkinGiveGiftTag:Find("Text"), i18n("main_buy_skin_give_gift_tip", iter_55_1:GetOwnedSkinCount(), iter_55_1:GetTargetCount()))

			break
		end
	end

	setActive(self.buySkinGiveGiftTag, var_55_0)
end

function LatestSkinShopLayer:FlushChangeSkin(arg_56_1)
	local var_56_0 = ShipSkin.GetChangeSkinGroupId(self.skinId)
	local var_56_1 = ShipSkin.GetChangeSkinCustomDataId(self.skinId, "hide_shop")
	local var_56_2 = pg.gameset.changeskin_switch_block
	local var_56_3 = false
	local var_56_4 = false
	local var_56_5 = not not self.changeSkinToggle:IsAsmrSkin()

	if pg.gameset.changeskin_switch_block and var_56_2.description and table.contains(var_56_2.description, var_56_0) and HXSet.isHx() then
		var_56_4 = true
	end

	if var_56_1 and var_56_1 == 1 then
		var_56_3 = true
	end

	if not self.changeSkinId then
		self.changeSkinId = self.skinId
	elseif ShipSkin.GetChangeSkinGroupId(self.changeSkinId) == var_56_0 then
		self.skinId = self.changeSkinId
	else
		self.changeSkinId = self.skinId
	end

	self.changeSkinToggle:setSkinData(self.skinId)

	if var_56_3 or var_56_4 or var_56_5 then
		setActive(self.changeSkin, false)
	else
		setActive(self.changeSkin, true)
	end
end

function LatestSkinShopLayer:FlushName()
	setScrollText(self.skinName, SwitchSpecialChar(pg.ship_skin_template[self.skinId].name, true))

	if pg.ship_skin_template[self.skinId].skin_type == ShipSkin.SKIN_TYPE_TB then
		setScrollText(self.shipName, NewEducateHelper.GetShipNameBySecId(NewEducateHelper.GetSecIdBySkinId(self.skinId)))
	else
		setScrollText(self.shipName, ShipGroup.getDefaultShipConfig(pg.ship_skin_template[self.skinId].ship_group).name)
	end
end

function LatestSkinShopLayer:FlushPreviewBtn(arg_58_1)
	local var_58_0 = Goods.ExistFurniture(arg_58_1.id)

	removeOnButton(self.switchPreviewBtn)

	if not var_58_0 and self.isPreviewFurniture then
		self.isPreviewFurniture = false
	end

	setActive(self.switchPreviewBtn, var_58_0)

	if var_58_0 then
		onButton(self, self.switchPreviewBtn, function()
			self.isPreviewFurniture = not self.isPreviewFurniture

			self:SwitchPreview(arg_58_1, self.isPreviewFurniture)
			self:FlushPrice(arg_58_1)
			self:FlushObtainBtn(arg_58_1)
		end, SFX_PANEL)
	end
end

function LatestSkinShopLayer:SwitchPreview(arg_60_1, arg_60_2)
	if pg.ship_skin_template[self.skinId].skin_type == ShipSkin.SKIN_TYPE_TB then
		setActive(self.charContainer, false)

		return
	end

	setActive(self.charContainer, PlayerPrefs.GetInt("LatestSkinShopLayerSdTg" .. getProxy(PlayerProxy):getRawData().id, 0) == 1)
	setActive(self.charTf, not arg_60_2)
	setActive(self.furnitureContainer, arg_60_2)

	if not arg_60_2 then
		self:FlushChar(pg.ship_skin_template[self.skinId].prefab, pg.ship_skin_template[self.skinId].id)
		GetImageSpriteFromAtlasAsync("qicon/" .. pg.ship_skin_template[self.skinId].painting, "", self.backChara)
	else
		local var_60_0 = Goods.GetFurnitureConfig(arg_60_1.id)

		self.interactionPreview:Flush(self.skinId, Goods.Id2FurnitureId(arg_60_1.id), var_60_0.scale[2] or 1, var_60_0.position[2])
	end
end

function LatestSkinShopLayer:FlushChar(arg_61_1, arg_61_2)
	if self.prefabName and self.prefabName == arg_61_1 then
		return
	end

	self:ReturnChar()

	self.prefabName = arg_61_1

	local var_61_0 = SpineAnimChar.New()

	var_61_0:SetPaint(arg_61_1)
	var_61_0:Load(true, function(arg_62_0)
		if self.prefabName ~= arg_61_1 then
			arg_62_0:Dispose()

			return
		end

		self.spineChar = arg_62_0

		if pg.skinshop_spine_scale[arg_61_2] then
			self.spineChar:SetLocalScale(Vector3(pg.skinshop_spine_scale[arg_61_2].skinshop_scale, pg.skinshop_spine_scale[arg_61_2].skinshop_scale, 1))
		else
			self.spineChar:SetLocalScale(Vector3(0.9, 0.9, 1))
		end

		self.spineChar:SetLocalPosition(Vector3(0, 0, 0))
		self.spineChar:SetLayer(Layer.UI)
		self.spineChar:SetParent(self.charTf)
		self.spineChar:SetAction("normal", 0)
	end)
end

function LatestSkinShopLayer:ReturnChar()
	if self.spineChar then
		self.spineChar:Dispose()

		self.spineChar = nil
		self.prefabName = nil
	end
end

function LatestSkinShopLayer:ClearCards()
	if not self.cards then
		return
	end

	for iter_64_0, iter_64_1 in pairs(self.cards) do
		iter_64_1:Dispose()
	end

	self.cards = nil
end

function LatestSkinShopLayer:FlushTimeLimit(arg_65_1)
	local var_65_0 = false
	local var_65_1

	if arg_65_1:IsActivityExtra() and arg_65_1:ShowMaintenanceTime() then
		local var_65_2, var_65_3 = arg_65_1:GetMaintenanceMonthAndDay()

		function var_65_1()
			return i18n("limit_skin_time_before_maintenance", var_65_2, var_65_3)
		end

		var_65_0 = true
	elseif arg_65_1:getConfig("genre") == ShopArgs.SkinShopTimeLimit then
		local var_65_4 = getProxy(ShipSkinProxy):getSkinById(self.skinId)

		var_65_0 = var_65_4 and var_65_4:isExpireType() and not var_65_4:isExpired()

		if var_65_0 then
			function var_65_1()
				return skinTimeStamp(var_65_4:getRemainTime())
			end
		end
	else
		local var_65_5, var_65_6 = pg.TimeMgr.GetInstance():inTime(arg_65_1:getConfig("time"))

		var_65_0 = var_65_6

		if var_65_6 then
			local var_65_7 = pg.TimeMgr.GetInstance():Table2ServerTime(var_65_6)

			function var_65_1()
				return skinCommdityTimeStamp(var_65_7)
			end
		end
	end

	setActive(self.top:Find("title/limit_time"), var_65_0)
	self:ClearTimer()

	if var_65_0 then
		self:AddTimer(var_65_1)
	end
end

function LatestSkinShopLayer:AddTimer(arg_69_1)
	self.timer = Timer.New(function()
		setText(self.limitTime, arg_69_1())
	end, 1, -1)

	self.timer.func()
	self.timer:Start()
end

function LatestSkinShopLayer:ClearTimer()
	if self.timer then
		self.timer:Stop()

		self.timer = nil
	end
end

function LatestSkinShopLayer:FlushPaintingToggle(arg_72_1)
	removeOnToggle(self.dynamicToggle)
	removeOnToggle(self.showBgToggle)

	local var_72_0 = checkABExist("painting/" .. self.shipSkin:getConfig("painting") .. "_n")

	if self.isToggleShowBg and not var_72_0 then
		triggerToggle(self.showBgToggle, false)

		self.isToggleShowBg = false
	elseif var_72_0 then
		triggerToggle(self.showBgToggle, true)

		self.isToggleShowBg = true
	end

	local var_72_1 = self.shipSkin:IsSpine() or self.shipSkin:IsLive2d() or self.shipSkin:IsSpinePlus() or self.shipSkin:IsLive2dPlus()
	local var_72_2 = self.shipSkin:IsHxDynamicPreview()

	if var_72_1 and not var_72_2 then
		if PlayerPrefs.GetInt("skinShop#l2dPreViewToggle" .. getProxy(PlayerProxy):getRawData().id, 0) == 1 then
			self.isToggleDynamic = true
		end
	end

	if var_72_1 then
		local var_72_3 = 0

		if self.shipSkin:IsSpine() then
			var_72_3 = 6
		elseif self.shipSkin:IsLive2d() then
			var_72_3 = 1
		elseif self.shipSkin:IsSpinePlus() then
			var_72_3 = 7
		elseif self.shipSkin:IsLive2dPlus() then
			var_72_3 = 9
		end

		LoadImageSpriteAsync("SkinIcon", "type_" .. ShipSkin.Tag2Name(var_72_3) .. "_off", self.dynamicToggle)
		LoadImageSpriteAsync("SkinIcon", "type_" .. ShipSkin.Tag2Name(var_72_3), self.dynamicToggle:Find("select"))
	end

	if var_72_2 and self.isToggleDynamic then
		triggerToggle(self.dynamicToggle, false)

		self.isToggleDynamic = false
	end

	if self.isToggleDynamic and not var_72_1 then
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

	if var_72_0 then
		onToggle(self, self.showBgToggle, function(arg_73_0)
			self.isToggleShowBg = arg_73_0

			self:FlushPainting(arg_72_1)
			self:FlushBG(arg_72_1)
		end, SFX_PANEL)
	end

	if self.shipSkin:IsSpine() or self.shipSkin:IsLive2d() or self.shipSkin:IsSpinePlus() or self.shipSkin:IsLive2dPlus() then
		onToggle(self, self.dynamicToggle, function(arg_74_0)
			if arg_74_0 and self.shipSkin:IsHxDynamicPreview() then
				pg.TipsMgr.GetInstance():ShowTips(i18n("shop_tag_control_tip"))
				triggerToggle(self.dynamicToggle, false)
				setActive(self.dynamicResToggle, false)

				return
			end

			if arg_74_0 and Live2dConst.GetLive2DArm32MatchAble() and (self.shipSkin:IsLive2d() or self.shipSkin:IsLive2dPlus()) then
				Live2dConst.ShowLive2DArm32Tips()
				triggerToggle(self.dynamicToggle, false)

				return
			end

			self.isToggleDynamic = arg_74_0

			setActive(self.showBgToggle, not arg_74_0 and var_72_0)
			self:FlushPainting(arg_72_1)
			self:FlushDynamicPaintingResState(arg_72_1)
			self:RecordFlag(arg_74_0)
		end, SFX_PANEL)
	end

	setActive(self.dynamicIcon, true)

	if self.isToggleDynamic then
		self:FlushDynamicPaintingResState(arg_72_1)
	elseif var_72_2 then
		setActive(self.dynamicResToggle, false)
		setActive(self.dynamicIcon, false)
	end

	setActive(self.dynamicToggle, var_72_1)
	setActive(self.showBgToggle, not self.isToggleDynamic and var_72_0)
end

function LatestSkinShopLayer:FlushTag()
	local var_75_0 = Clone(pg.ship_skin_template[self.skinId].tag)

	for iter_75_0 = #var_75_0, 1, -1 do
		if var_75_0[iter_75_0] == 1 or var_75_0[iter_75_0] == 6 or var_75_0[iter_75_0] == 7 or var_75_0[iter_75_0] == 9 then
			table.remove(var_75_0, iter_75_0)
		end
	end

	local var_75_3 = checkABExist("painting/" .. self.shipSkin:getConfig("painting") .. "_n")

	self.tagList:make(function(arg_76_0, arg_76_1, arg_76_2)
		if arg_76_0 == UIItemList.EventUpdate then
			LoadSpriteAsync("SkinIcon", "type_" .. ShipSkin.Tag2Name(var_75_0[arg_76_1 + 1]), function(arg_77_0)
				if self.exited then
					return
				end

				arg_76_2:GetComponent(typeof(Image)).sprite = arg_77_0
			end)
		end
	end)
	setActive(self.adapt:Find("right/functionsAndTags/tags"), #var_75_0 > 0)
	self.tagList:align(#var_75_0)
end

function LatestSkinShopLayer:FlushPainting(arg_78_1)
	local var_78_0 = self:GetPaintingState(arg_78_1)
	local var_78_1 = pg.ship_skin_template[self.skinId].painting
	local var_78_2 = not not ShipSkin.GetChangeSkinData(self.skinId)

	if var_78_0 == var_0_2 and not self:ExistL2dRes(var_78_1) or var_78_0 == var_0_3 and not self:ExistSpineRes(var_78_1) then
		var_78_0 = var_0_1
	end

	if self.paintingState and self.paintingState.state == var_78_0 and self.paintingState.id == arg_78_1.id and self.paintingState.showBg == self.isToggleShowBg and self.paintingState.purchaseFlag == arg_78_1.buyCount and not var_78_2 then
		return
	end

	self:ClearPainting()

	if var_78_0 == var_0_1 then
		self:LoadMeshPainting(arg_78_1, self.isToggleShowBg)
	elseif var_78_0 == var_0_2 then
		self:LoadL2dPainting(arg_78_1)
	elseif var_78_0 == var_0_3 then
		self:LoadSpinePainting(arg_78_1)
	end

	self.paintingState = {
		state = var_78_0,
		id = arg_78_1.id,
		showBg = self.isToggleShowBg,
		purchaseFlag = arg_78_1.buyCount
	}

	self:AdjustPainting(false)
end

function LatestSkinShopLayer:ClearPainting(arg_79_1)
	if not self.paintingState then
		return
	end

	if self.paintingState.state == var_0_1 then
		self:ClearMeshPainting(arg_79_1)
	elseif self.paintingState.state == var_0_2 then
		self:ClearL2dPainting(arg_79_1)
	elseif self.paintingState.state == var_0_3 then
		self:ClearSpinePainting(arg_79_1)
	end

	self.paintingState = nil
end

function LatestSkinShopLayer:LoadMeshPainting(arg_80_1, arg_80_2)
	local var_80_0 = findTF(self.paintingTF, "fitter")
	local var_80_1 = GetOrAddComponent(var_80_0, "PaintingScaler")

	var_80_1.FrameName = "chuanwu"
	var_80_1.Tween = 1

	if self._paintingManager then
		self._paintingManager:SetMeshPaintingFillter("chuanwu")
	end

	local var_80_2 = pg.ship_skin_template[self.skinId].painting
	local var_80_3 = pg.ship_skin_template[self.skinId].painting

	if not arg_80_2 and checkABExist("painting/" .. var_80_2 .. "_n") then
		var_80_2 = var_80_2 .. "_n"
	end

	if not checkABExist("painting/" .. var_80_2) then
		return
	end

	if PLATFORM_CODE == PLATFORM_CH and checkABExist("painting/" .. var_80_2 .. "_shop") then
		var_80_2 = var_80_2 .. "_shop"
	end

	local var_80_4 = true

	local function var_80_5()
		if not var_80_4 then
			return
		end

		var_80_4 = false

		pg.UIMgr.GetInstance():LoadingOff()
	end

	pg.UIMgr.GetInstance():LoadingOn()

	self.requestPaintStop = var_80_5

	assert(not self.requestPaint)

	self.requestPaint = self._loader:GetPainting(var_80_2, true, function(arg_82_0)
		var_80_5()
		setParent(arg_82_0, var_80_0, false)
		ShipExpressionHelper.SetExpression(arg_82_0, var_80_3)

		self.paintingName = var_80_2

		if self.paintingState and self.paintingState.id ~= arg_80_1.id then
			self:ClearMeshPainting()

			return
		end

		self:CheckShowShopHx((arg_82_0.transform:Find("shop_hx")))
		self:CheckShowShopHx((arg_82_0.transform:Find("shop_hx_ch" .. pg.SdkMgr.GetInstance():GetChannelUIDIncludeHarmony())))

		if self._paintingManager then
			self._paintingManager:SetOpacityPainting(arg_82_0, var_80_0, PaintingFadeManager.PAINTING_TYPE.MESH)
			self._paintingManager:RevertPaintingContainer()
			self._paintingManager:SetPaintingAlpha(1)
		end
	end)
end

function LatestSkinShopLayer:ClearMeshPainting(arg_83_1)
	local function var_83_0()
		local var_84_0 = self.paintingTF:Find("fitter")

		if self.paintingName and var_84_0.childCount > 0 then
			self:RevertShopHx((var_84_0:GetChild(0).gameObject.transform:Find("shop_hx")))
		end

		self.paintingName = nil

		if self.requestPaint then
			if self.requestPaintStop then
				self.requestPaintStop()

				self.requestPaintStop = nil
			end

			self._loader:CancelRequest(self.requestPaint)

			self.requestPaint = nil
		end
	end

	if arg_83_1 and self._paintingManager then
		self._paintingManager:SetPaintingFadeOut(function()
			var_83_0()
		end)
	else
		if self._paintingManager then
			self._paintingManager:SetPaintingAlpha(0)
		end

		var_83_0()
	end
end

function LatestSkinShopLayer:LoadL2dPainting(arg_86_1)
	local var_86_0

	if pg.ship_skin_template[self.skinId].skin_type == ShipSkin.SKIN_TYPE_TB then
		var_86_0 = VirtualEducateCharShip.New(NewEducateHelper.GetSecIdBySkinId(self.skinId))
	else
		local var_86_1 = {
			noChangeSkin = true
		}

		var_86_1.configId = ShipGroup.getDefaultShipConfig(pg.ship_skin_template[self.skinId].ship_group).id
		var_86_1.skin_id = self.skinId
		var_86_0 = Ship.New(var_86_1)
	end

	local var_86_2 = Live2DPainting.GenerateData({
		ship = var_86_0,
		position = Vector3(0, 0, -1),
		parent = self.live2dContainer,
		offset = var_86_0:GetSkinConfig().shop_offset
	})

	var_86_2.shopPreView = true

	local var_86_3 = true

	local function var_86_4()
		if not var_86_3 then
			return
		end

		var_86_3 = false

		pg.UIMgr.GetInstance():LoadingOff()
	end

	pg.UIMgr.GetInstance():LoadingOn()

	self.l2dLoadingStop = var_86_4
	self.live2dChar = Live2DPainting.New(var_86_2, function(arg_88_0)
		arg_88_0:IgonreReactPos(true)
		self:CheckShowShopHxForL2d(arg_88_0, arg_86_1)

		if self.paintingState and self.paintingState.id ~= arg_86_1.id then
			self:ClearL2dPainting()
			var_86_4()

			return
		end

		arg_88_0:setSortingLayer(LayerWeightConst.L2D_DEFAULT_LAYER)
		var_86_4()

		if self._paintingManager then
			self._paintingManager:SetOpacityPainting(arg_88_0:GetLive2dTransform(), self.live2dContainer, PaintingFadeManager.PAINTING_TYPE.LIVE2D)
			self._paintingManager:SetPaintingFadeIn()
		end
	end)
end

function LatestSkinShopLayer:ClearL2dPainting(arg_89_1)
	local function var_89_0()
		if self.live2dChar then
			if self.l2dLoadingStop then
				self.l2dLoadingStop()

				self.l2dLoadingStop = nil
			end

			self:RevertShopHxForL2d(self.live2dChar)
			self.live2dChar:Dispose()

			self.live2dChar = nil
		end
	end

	if arg_89_1 and self._paintingManager then
		self._paintingManager:SetPaintingFadeOut(var_89_0)
	else
		var_89_0()
	end
end

function LatestSkinShopLayer:LoadSpinePainting(arg_91_1)
	local var_91_0

	if pg.ship_skin_template[self.skinId].skin_type == ShipSkin.SKIN_TYPE_TB then
		var_91_0 = VirtualEducateCharShip.New(NewEducateHelper.GetSecIdBySkinId(self.skinId))
	else
		local var_91_1 = {
			noChangeSkin = true
		}

		var_91_1.configId = ShipGroup.getDefaultShipConfig(pg.ship_skin_template[self.skinId].ship_group).id
		var_91_1.skin_id = self.skinId
		var_91_0 = Ship.New(var_91_1)
	end

	local var_91_2 = SpinePainting.GenerateData({
		ship = var_91_0,
		position = Vector3(0, 0, 0),
		parent = self.spTF,
		effectParent = self.spBg,
		offset = var_91_0:GetSkinConfig().shop_offset
	})
	local var_91_3 = true

	local function var_91_4()
		if not var_91_3 then
			return
		end

		var_91_3 = false

		pg.UIMgr.GetInstance():LoadingOff()
	end

	pg.UIMgr.GetInstance():LoadingOn()

	self.spineLoadingStop = var_91_4
	self.spinePainting = SpinePainting.New(var_91_2, function(arg_93_0)
		var_91_4()

		if self.paintingState and self.paintingState.id ~= arg_91_1.id then
			self:ClearSpinePainting()

			return
		end

		arg_93_0:SetShopHx(true)
		self:CheckShowShopHx((arg_93_0._tf:Find("shop_hx")))
		self:CheckShowShopHx((arg_93_0._tf:Find("shop_hx_ch" .. pg.SdkMgr.GetInstance():GetChannelUIDIncludeHarmony())))

		if self._paintingManager then
			self._paintingManager:SetOpacityPainting(arg_93_0:GetSpineTransform(), self.spTF, PaintingFadeManager.PAINTING_TYPE.SPINE)
			self._paintingManager:SetPaintingFadeIn(function()
				arg_93_0:UpdateGraphic()
			end)
		end
	end)
end

function LatestSkinShopLayer:ClearSpinePainting(arg_95_1)
	local function var_95_0()
		if self.spinePainting then
			if self.spineLoadingStop then
				self.spineLoadingStop()

				self.spineLoadingStop = nil
			end

			if self.spinePainting._tf then
				self:RevertShopHx(self.shopHx)
			end

			self.spinePainting:Dispose()

			self.spinePainting = nil
		end
	end

	if arg_95_1 and self._paintingManager then
		self._paintingManager:SetPaintingFadeOut(var_95_0)
	else
		var_95_0()
	end
end

function LatestSkinShopLayer:CheckShowShopHx(arg_97_1)
	if IsNil(arg_97_1) then
		return
	end

	setActive(arg_97_1, false)

	if PLATFORM_CODE ~= PLATFORM_CH then
		return
	end

	if not HXSet.isHx() then
		return
	end

	setActive(arg_97_1, true)
end

function LatestSkinShopLayer:RevertShopHx(arg_98_1)
	if not IsNil(arg_98_1) then
		setActive(arg_98_1, false)
	end
end

function LatestSkinShopLayer:CheckShowShopHxForL2d(arg_99_1, arg_99_2)
	if PLATFORM_CODE ~= PLATFORM_CH then
		return
	end

	if not HXSet.isHx() then
		return
	end

	arg_99_1:changeParamaterValue("shop_hx", 1)
end

function LatestSkinShopLayer:RevertShopHxForL2d(arg_100_1)
	arg_100_1:changeParamaterValue("shop_hx", 0)
end

function LatestSkinShopLayer:AdjustPainting(arg_101_1)
	if pg.ship_skin_newmainui_shift[self.skinId] then
		local var_101_0 = pg.ship_skin_newmainui_shift[self.skinId].skin_shop_shift

		self.paintingTF.anchoredPosition = arg_101_1 and Vector2(var_101_0[1] - 440, var_101_0[2] + self.defaultPaintingPosition.y) or Vector2(var_101_0[1] + self.defaultPaintingPosition.x, var_101_0[2] + self.defaultPaintingPosition.y)
		self.paintingTF.localScale = Vector3(var_101_0[4], var_101_0[4], 1)
	else
		self.paintingTF.anchoredPosition = Vector2(self.defaultPaintingPosition.x, self.defaultPaintingPosition.y)
		self.paintingTF.localScale = self.defaultPaintingScale
	end
end

function LatestSkinShopLayer:FlushBG(arg_102_1, arg_102_2)
	local var_102_0 = pg.ship_skin_template[self.skinId]
	local var_102_1

	if pg.ship_skin_template[self.skinId].skin_type == ShipSkin.SKIN_TYPE_TB then
		var_102_1 = VirtualEducateCharShip.New(NewEducateHelper.GetSecIdBySkinId(self.skinId))
	else
		local var_102_2 = {
			id = 999
		}

		var_102_2.configId = ShipGroup.getDefaultShipConfig(var_102_0.ship_group).id
		var_102_2.skin_id = self.skinId
		var_102_1 = Ship.New(var_102_2)
	end

	local var_102_3 = var_102_1:getShipBgPrint(true)

	if (self.isToggleShowBg or not checkABExist("painting/" .. pg.ship_skin_template[self.skinId].painting .. "_n")) and var_102_0.bg_sp ~= "" then
		var_102_3 = var_102_0.bg_sp
	end

	local var_102_4 = var_102_3 ~= var_102_1:rarity2bgPrintForGet()

	if var_102_4 then
		pg.DynamicBgMgr.GetInstance():LoadBg(self, var_102_3, self.bgs:Find("diffBg"), self.bgs:Find("diffBg/bg"), function(arg_103_0)
			if arg_102_2 then
				arg_102_2()
			end
		end, function(arg_104_0)
			if arg_102_2 then
				arg_102_2()
			end
		end)
	else
		pg.DynamicBgMgr.GetInstance():ClearBg(self:getUIName())

		if arg_102_2 then
			arg_102_2()
		end
	end

	setActive(self.bgs:Find("diffBg"), var_102_4)
	setActive(self.bgs:Find("default"), not var_102_4)
end

function LatestSkinShopLayer:FlushDynamicPaintingResState(arg_105_1)
	if not self.isToggleDynamic then
		return
	end

	local var_105_0 = self:GetPaintingState(arg_105_1)
	local var_105_1 = false
	local var_105_2 = ""

	if var_0_2 == var_105_0 then
		var_105_1, var_105_2 = self:ExistL2dRes(pg.ship_skin_template[self.skinId].painting)
	elseif var_0_3 == var_105_0 then
		var_105_1, var_105_2 = self:ExistSpineRes(pg.ship_skin_template[self.skinId].painting)
	end

	setActive(self.dynamicResToggle, not var_105_1)
	removeOnButton(self.dynamicResToggle)

	if not var_105_1 and var_105_2 ~= "" then
		onButton(self, self.dynamicResToggle, function()
			self:DownloadDynamicPainting(var_105_2, arg_105_1)
		end, SFX_PANEL)
	end
end

function LatestSkinShopLayer:DownloadDynamicPainting(arg_107_1, arg_107_2)
	local var_107_0 = self.skinId

	if self.downloads[self.skinId] then
		return
	end

	local var_107_1 = SkinShopDownloadRequest.New()

	self.downloads[self.skinId] = var_107_1

	var_107_1:Start(arg_107_1, function(arg_108_0)
		if arg_108_0 and self.paintingState and self.paintingState.id == arg_107_2.id then
			self:FlushPainting(arg_107_2)
			self:FlushDynamicPaintingResState(arg_107_2)
		end

		var_107_1:Dispose()

		self.downloads[var_107_0] = nil
	end)
end

function LatestSkinShopLayer:GetPaintingState(arg_109_1)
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

function LatestSkinShopLayer:ExistL2dRes(arg_110_1)
	local var_110_0 = HXSet.autoHxShiftPath("live2d/" .. string.lower(arg_110_1), nil, true)

	return checkABExist(var_110_0), var_110_0
end

function LatestSkinShopLayer:ExistSpineRes(arg_111_1)
	local var_111_0 = HXSet.autoHxShiftPath("SpinePainting/" .. string.lower(arg_111_1), nil, true)

	return checkABExist(var_111_0), var_111_0
end

function LatestSkinShopLayer:RecordFlag(arg_112_1)
	PlayerPrefs.SetInt("skinShop#l2dPreViewToggle" .. getProxy(PlayerProxy):getRawData().id, arg_112_1 and 1 or 0)
	PlayerPrefs.Save()
	self:emit(LatestSkinShopMediator.ON_RECORD_ANIM_PREVIEW_BTN, arg_112_1)
end

function LatestSkinShopLayer:FlushPrice(arg_113_1)
	local var_113_0 = arg_113_1:getConfig("genre") == ShopArgs.SkinShopTimeLimit
	local var_113_1 = arg_113_1.type == Goods.TYPE_ACTIVITY or arg_113_1.type == Goods.TYPE_ACTIVITY_EXTRA

	if var_113_0 then
		if self.mode == NewSkinShopScene.MODE_EXPERIENCE_FOR_ITEM then
			self:UpdateExperiencePrice4Item(arg_113_1)
		else
			self:UpdateExperiencePrice(arg_113_1)
		end
	elseif self.isPreviewFurniture then
		self:UpdateFurniturePrice(arg_113_1)
	elseif var_113_1 then
		-- block empty
	else
		self:UpdateCommodityPrice(arg_113_1)
	end

	local var_113_2 = arg_113_1.type == Goods.TYPE_SKIN

	setActive(self.price:Find("timeLimit"), var_113_0 and not var_113_1)
	setActive(self.price:Find("normal/consume"), var_113_2 and not var_113_0 and not var_113_1)
end

function LatestSkinShopLayer:UpdateExperiencePrice4Item(arg_114_1)
	local var_114_0 = arg_114_1:getConfig("resource_num")
	local var_114_1 = _.detect(getProxy(BagProxy):GetSkinExperienceItems(), function(arg_115_0)
		return arg_115_0:CanUseForShop(arg_114_1.id)
	end)
	local var_114_2

	if var_114_1 then
		var_114_2 = var_114_1.count or 0

		local var_114_3

		if var_114_2 < var_114_0 then
			var_114_3 = "<color=" .. COLOR_RED .. ">" or ""
		end
	end

	setText(self.price:Find("timeLimit/consume/Text"), (var_114_3 .. var_114_2 .. (var_114_2 < var_114_0 and "</color>" or "")) .. "/" .. var_114_0)
end

function LatestSkinShopLayer:UpdateExperiencePrice(arg_116_1)
	local var_116_0 = arg_116_1:getConfig("resource_num")
	local var_116_1 = getProxy(PlayerProxy):getRawData():getSkinTicket()

	setText(self.price:Find("timeLimit/consume/Text"), (((var_116_1 < var_116_0 or nil) and ("<color=" .. COLOR_RED .. ">" or "")) .. var_116_1 .. (var_116_1 < var_116_0 and "</color>" or "")) .. "/" .. var_116_0)
end

function LatestSkinShopLayer:UpdateCommodityPrice(arg_117_1)
	local var_117_0 = arg_117_1:GetPrice()
	local var_117_1 = arg_117_1:getConfig("resource_num")

	setText(self.price:Find("normal/consume/Text"), var_117_0)
	setText(self.price:Find("normal/consume/originalprice/Text"), var_117_1)
	setActive(self.price:Find("normal/consume/originalprice"), var_117_0 ~= var_117_1)
end

function LatestSkinShopLayer:UpdateFurniturePrice(arg_118_1)
	local var_118_0 = Furniture.New({
		id = Goods.Id2FurnitureId(arg_118_1.id)
	})
	local var_118_1 = var_118_0:getConfig("gem_price")

	setText(self.price:Find("normal/consume/originalprice/Text"), var_118_1)

	local var_118_2 = var_118_0:getPrice(PlayerConst.ResDiamond)

	setText(self.price:Find("normal/consume/Text"), var_118_2)
	setActive(self.price:Find("normal/consume/originalprice"), var_118_1 ~= var_118_2)
end

local function var_0_21(arg_119_0, arg_119_1)
	if arg_119_0 == var_0_6 or arg_119_0 == var_0_9 or arg_119_0 == var_0_8 then
		return false
	end

	return getProxy(ShopsProxy):CanPurchasedByCharge((arg_119_1:getSkinId()))
end

function LatestSkinShopLayer:UpdateChargeView(arg_120_1, arg_120_2, arg_120_3)
	local var_120_0 = self.btnsList[2]

	setActive(self.btnsList[2]:Find("buy_charge"), not (arg_120_1 == var_0_4))

	local var_120_1 = pg.pay_data_display[arg_120_3]

	assert(pg.pay_data_display[arg_120_3], "pay_data_display>>>>>>>>>>>>>" .. arg_120_3)

	local var_120_2 = GetMoneySymbol() .. GetChargePrice(var_120_1.money)

	setText(self.btnsList[2]:Find("buy_charge/value"), var_120_2)

	local var_120_3 = var_120_0.parent:Find("consume")
	local var_120_4 = var_120_0.parent:Find("rmb")

	setText(var_120_4:Find("Text"), var_120_2)
	setActive(var_120_4:Find("originalprice"), var_120_1.cash_show > var_120_1.money)
	setText(var_120_4:Find("originalprice/Text"), GetChargePrice(var_120_1.cash_show))

	local var_120_5 = arg_120_2:GetPrice()
	local var_120_6 = arg_120_2:getConfig("resource_num")

	setActive(var_120_3:Find("originalprice"), var_120_5 ~= var_120_6)
	setText(var_120_3:Find("Text"), var_120_5)
	setText(var_120_3:Find("originalprice/Text"), var_120_6)
end

function LatestSkinShopLayer:FlushObtainBtn(arg_121_1)
	local var_121_0 = self:GetObtainBtnState(arg_121_1)
	local var_121_1 = var_0_19(var_121_0)
	local var_121_2, var_121_3 = var_0_21(var_121_0, arg_121_1)

	setActive(self.btnsList[1].parent, not var_121_2)
	setActive(self.btnsList[2].parent, var_121_2)

	local var_121_4

	if var_121_2 then
		var_121_4 = self.btnsList[2] or self.btnsList[1]
	end

	for iter_121_0 = 0, var_121_4.childCount - 1 do
		local var_121_5 = var_121_4:GetChild(iter_121_0)

		setActive(var_121_5, var_121_5.name == var_121_1)
	end

	if var_121_2 then
		self:UpdateChargeView(var_121_0, arg_121_1, var_121_3)
	end

	setActive(self.price:Find("btn_charge"), var_121_2 and var_121_0 ~= var_0_4)
	setActive(self.price:Find("btn/item"), var_121_0 == var_0_11)
	setActive(self.price:Find("btn/tag"), var_121_0 == var_0_11)

	if var_121_0 == var_0_11 then
		self:FlushGift(arg_121_1)
	end

	onButton(self, self.price:Find("btn_charge"), function()
		if not var_121_2 then
			return
		end

		self:OpenChargePanel(var_121_3)
	end, SFX_PANEL)
	onButton(self, self.price:Find("btn"), function()
		local var_123_0 = {}
		local var_123_1 = SkinCouponActivity.StaticEncoreActTip(arg_121_1.id)

		if tobool(var_123_1) then
			table.insert(var_123_0, function(arg_124_0)
				pg.MsgboxMgr.GetInstance():ShowMsgBox({
					content = i18n("SkinDiscount_Hint"),
					onYes = function()
						if var_123_1 and not var_123_1:isEnd() then
							self:emit(LatestSkinShopMediator.OPEN_ACTIVITY, var_123_1.id)
						end
					end,
					onNo = arg_124_0
				})
			end)
		end

		if arg_121_1:getConfig("genre") == ShopArgs.SkinShop and not arg_121_1:IsItemDiscountType() and #SkinCouponActivity.GetOvercountEncoreActs(arg_121_1.id) > 0 then
			table.insert(var_123_0, function(arg_126_0)
				pg.MsgboxMgr.GetInstance():ShowMsgBox({
					content = i18n("SkinDiscount_Last_Coupon"),
					onYes = arg_126_0
				})
			end)
		end

		seriesAsync(var_123_0, function()
			if var_121_0 == var_0_5 or var_121_0 == var_0_7 or var_121_0 == var_0_11 then
				self.purchaseView:ExecuteAction("Show", arg_121_1)
			else
				self:OnClickBtn(var_121_0, arg_121_1)
			end
		end)
	end, SFX_PANEL)
end

function LatestSkinShopLayer:OpenChargePanel(arg_128_1)
	if ChargeConst.isNeedSetBirth() then
		self:emit(LatestSkinShopMediator.OPEN_CHARGE_BIRTHDAY)
	else
		pg.m02:sendNotification(GAME.CHARGE_OPERATION, {
			shopId = Goods.Create({
				shop_id = arg_128_1
			}, Goods.TYPE_CHARGE).id
		})
	end
end

function LatestSkinShopLayer:GetObtainBtnState(arg_129_1)
	if arg_129_1:getConfig("genre") == ShopArgs.SkinShopTimeLimit then
		return var_0_9
	elseif self.isPreviewFurniture then
		if getProxy(DormProxy):getRawData():HasFurniture(Goods.Id2FurnitureId(arg_129_1.id)) then
			return var_0_4
		else
			return var_0_8
		end
	elseif arg_129_1.type == Goods.TYPE_ACTIVITY or arg_129_1.type == Goods.TYPE_ACTIVITY_EXTRA then
		return var_0_6
	elseif arg_129_1.buyCount > 0 then
		return var_0_4
	elseif arg_129_1:isDisCount() and arg_129_1:IsItemDiscountType() then
		return var_0_7
	elseif arg_129_1:CanUseVoucherType() or arg_129_1:ExistExclusiveDiscountItem() or arg_129_1:ExistMeshImageSkinExchangeItem() then
		return var_0_10
	elseif #arg_129_1:GetGiftList() > 0 then
		return var_0_11
	else
		return var_0_5
	end
end

function LatestSkinShopLayer:FlushGift(arg_130_1)
	local var_130_0 = arg_130_1:GetGiftList()[1]

	updateDrop(self.price:Find("btn/item/mask/item"), {
		type = var_130_0.type,
		id = var_130_0.id,
		count = var_130_0.count
	})
end

function LatestSkinShopLayer:OnClickBtn(arg_131_1, arg_131_2)
	if arg_131_1 == var_0_5 or arg_131_1 == var_0_7 or arg_131_1 == var_0_11 then
		self:OnPurchase(arg_131_2)
	elseif arg_131_1 == var_0_10 then
		self:OnItemPurchase(arg_131_2)
	elseif arg_131_1 == var_0_6 then
		self:OnActivity(arg_131_2)
	elseif arg_131_1 == var_0_8 then
		self:OnBackyard(arg_131_2)
	elseif arg_131_1 == var_0_9 then
		if self.mode == NewSkinShopScene.MODE_EXPERIENCE_FOR_ITEM then
			self:OnExperience4Item(arg_131_2)
		else
			self:OnExperience(arg_131_2)
		end
	end
end

function LatestSkinShopLayer:FlushGifgPackBtn(arg_132_1)
	local var_132_0 = false
	local var_132_1
	local var_132_2
	local var_132_3

	for iter_132_0, iter_132_1 in pairs(self.giftSkinCommodities) do
		for iter_132_2, iter_132_3 in ipairs(iter_132_1) do
			if iter_132_3.id == arg_132_1.id then
				var_132_0 = true

				break
			end
		end

		if var_132_0 then
			var_132_1 = self.giftPackCommodities[iter_132_0]
			var_132_2 = self.giftSkinCommodities[iter_132_0]
			var_132_3 = self.giftSkinProbabilitys[iter_132_0]

			break
		end
	end

	if var_132_0 then
		setText(self.giftPackBtn:Find("title"), i18n("skinshop_on_sale_tip_2"))
		onButton(self, self.giftPackBtn, function()
			if not var_132_1:isChargeType() then
				return
			end

			local var_133_0 = var_132_1:GetSkinProbability()

			if #var_133_0 <= 0 or #var_133_0 ~= #getProxy(ShipSkinProxy):GetProbabilitySkins(var_133_0) then
				self:emit(LatestSkinShopMediator.OPEN_SCENE, {
					SCENE.CHARGE,
					{
						wrap = ChargeScene.TYPE_PICK
					}
				})
			else
				self:emit(LatestSkinShopMediator.OPEN_GIFT_PACK_LAYER, var_132_1, var_132_2, var_132_3)
			end
		end, SFX_PANEL)
	else
		var_132_0 = getProxy(ActivityProxy):GetFakeGiftPackActivity(arg_132_1)

		if var_132_0 then
			setText(self.giftPackBtn:Find("title"), i18n("skinshop_on_sale_tip"))
			onButton(self, self.giftPackBtn, function()
				self:emit(LatestSkinShopMediator.OPEN_GIFT_ACT_LAYER, var_132_0.id)
			end, SFX_PANEL)
		end
	end

	setActive(self.giftPackBtn, var_132_0)
end

function LatestSkinShopLayer:SetGiftPackLayer()
	return
end

function LatestSkinShopLayer:OnPurchase(arg_136_1)
	if arg_136_1.type ~= Goods.TYPE_SKIN then
		return
	end

	if arg_136_1:isDisCount() and arg_136_1:IsItemDiscountType() then
		self:emit(LatestSkinShopMediator.ON_SHOPPING_BY_ACT, arg_136_1.id, 1)
	else
		self:emit(LatestSkinShopMediator.ON_SHOPPING, arg_136_1.id, 1)
	end
end

function LatestSkinShopLayer:OnItemPurchase(arg_137_1)
	if arg_137_1.type ~= Goods.TYPE_SKIN then
		return
	end

	local var_137_0 = arg_137_1:GetVoucherIdList()
	local var_137_1 = getProxy(BagProxy):GetExclusiveDiscountItem4Shop(arg_137_1.id)
	local var_137_2 = arg_137_1:GetMeshImageSkinExchangeItems()

	if #var_137_0 <= 0 and #var_137_1 <= 0 and #var_137_2 <= 0 then
		return
	end

	local var_137_3 = {}

	for iter_137_0, iter_137_1 in ipairs(var_137_0) do
		table.insert(var_137_3, iter_137_1)
	end

	for iter_137_2, iter_137_3 in ipairs(var_137_1) do
		table.insert(var_137_3, iter_137_3.id)
	end

	local var_137_4 = {}

	for iter_137_4, iter_137_5 in ipairs(var_137_2) do
		table.insert(var_137_4, iter_137_5.id)
	end

	self:ShowVoucherMsgBox(var_137_3, var_137_4, self.skinId, SwitchSpecialChar(pg.ship_skin_template[self.skinId].name, true), arg_137_1)
end

function LatestSkinShopLayer:ShowVoucherMsgBox(arg_138_1, arg_138_2, arg_138_3, arg_138_4, arg_138_5)
	if #arg_138_1 <= 0 and #arg_138_2 <= 0 then
		return
	end

	local var_138_0 = {
		itemList = arg_138_1,
		meshImageItemList = arg_138_2,
		skinId = arg_138_3,
		skinName = arg_138_4,
		price = arg_138_5:GetPrice(),
		onYes = function(arg_139_0)
			if arg_139_0 then
				if Item.New({
					id = arg_139_0
				}):IsMeshImageSkinExchangeType() then
					self:emit(LatestSkinShopMediator.ON_ITEM_PURCHASE_4_MESHIMAGE, arg_139_0, arg_138_3, arg_138_5.id)
				else
					self:emit(LatestSkinShopMediator.ON_ITEM_PURCHASE, arg_139_0, arg_138_5.id)
				end
			else
				self:emit(LatestSkinShopMediator.ON_SHOPPING, arg_138_5.id, 1)
			end
		end
	}

	if #arg_138_1 > 0 and #arg_138_2 > 0 then
		self.voucherMulOpMsgBox:ExecuteAction("Show", var_138_0)
	else
		self.voucherMsgBox:ExecuteAction("Show", var_138_0)
	end
end

function LatestSkinShopLayer:OnActivity(arg_140_1)
	local var_140_0 = arg_140_1:getConfig("activity")
	local var_140_1 = getProxy(ActivityProxy):getActivityById(var_140_0)

	if var_140_0 == 0 then
		if not pg.TimeMgr.GetInstance():inTime((arg_140_1:getConfig("time"))) then
			if var_140_1 and not var_140_1:isEnd() then
				if arg_140_1.type == Goods.TYPE_ACTIVITY then
					self:emit(LatestSkinShopMediator.GO_SHOPS_LAYER, arg_140_1:getConfig("activity"))
				elseif arg_140_1.type == Goods.TYPE_ACTIVITY_EXTRA then
					local var_140_2 = arg_140_1:getConfig("scene")

					if var_140_2 and #var_140_2 > 0 then
						self:emit(LatestSkinShopMediator.OPEN_SCENE, var_140_2)
					else
						self:emit(LatestSkinShopMediator.OPEN_ACTIVITY, var_140_0)
					end
				end

				goto label_140_0
			end
		end
	end

	pg.TipsMgr.GetInstance():ShowTips(i18n("common_activity_not_start"))

	::label_140_0::
end

function LatestSkinShopLayer:OnBackyard(arg_141_1)
	if not pg.SystemOpenMgr.GetInstance():isOpenSystem(getProxy(PlayerProxy):getRawData().level, "BackYardMediator") then
		pg.TipsMgr.GetInstance():ShowTips(i18n("no_open_system_tip", pg.open_systems_limited[1].name, pg.open_systems_limited[1].level))

		return
	end

	self:emit(LatestSkinShopMediator.ON_BACKYARD_SHOP)
end

function LatestSkinShopLayer:OnExperience(arg_142_1)
	local var_142_0 = getProxy(ShipSkinProxy):getSkinById(self.skinId)

	if var_142_0 and not var_142_0:isExpireType() then
		pg.TipsMgr.GetInstance():ShowTips(i18n("already_have_the_skin"))

		return
	end

	local var_142_1 = arg_142_1:getConfig("resource_num")
	local var_142_2, var_142_3, var_142_4, var_142_5 = pg.TimeMgr.GetInstance():parseTimeFrom(arg_142_1:getConfig("time_second") * var_142_1)

	pg.MsgboxMgr.GetInstance():ShowMsgBox({
		content = i18n("exchange_limit_skin_tip", var_142_1, pg.ship_skin_template[self.skinId].name, var_142_2, var_142_3),
		onYes = function()
			if getProxy(PlayerProxy):getRawData():getSkinTicket() < var_142_1 then
				pg.TipsMgr.GetInstance():ShowTips(i18n("common_no_item_1"))

				return
			end

			self:emit(LatestSkinShopMediator.ON_SHOPPING, arg_142_1.id, 1)
		end
	})
end

function LatestSkinShopLayer:OnExperience4Item(arg_144_1)
	local var_144_0 = getProxy(ShipSkinProxy):getSkinById(self.skinId)

	if var_144_0 and not var_144_0:isExpireType() then
		pg.TipsMgr.GetInstance():ShowTips(i18n("already_have_the_skin"))

		return
	end

	local var_144_1 = arg_144_1:getConfig("resource_num")
	local var_144_2, var_144_3, var_144_4, var_144_5 = pg.TimeMgr.GetInstance():parseTimeFrom(arg_144_1:getConfig("time_second") * var_144_1)
	local var_144_6 = _.detect(getProxy(BagProxy):GetSkinExperienceItems(), function(arg_145_0)
		return arg_145_0:CanUseForShop(arg_144_1.id)
	end)

	pg.MsgboxMgr.GetInstance():ShowMsgBox({
		content = i18n("exchange_limit_skin_tip", var_144_1, pg.ship_skin_template[self.skinId].name, var_144_2, var_144_3),
		onYes = function()
			if not var_144_6 or var_144_6.count < var_144_1 then
				pg.TipsMgr.GetInstance():ShowTips(i18n("common_no_item_1"))

				return
			end

			self:emit(LatestSkinShopMediator.ON_ITEM_EXPERIENCE, var_144_6.id, arg_144_1.id, 1)
		end
	})
end

function LatestSkinShopLayer:SetFilterPanel()
	local var_147_0 = self.filterContent:Find("camp/options")
	local var_147_1 = self.filterContent:Find("rarity/options")
	local var_147_2 = self.filterContent:Find("shipType/options")
	local var_147_3 = self.filterContent:Find("themeType/options")

	self:SetOptionList(var_147_0, ShipIndexConst.CampNames, true)
	self:SetOptionList(var_147_1, ShipIndexConst.RarityNames, true)
	self:SetOptionList(var_147_2, ShipIndexConst.TypeNames, true)
	self:SetOptionList(var_147_3, self.classifyNames)
	self:SetSingleOptions(self.filterContent:Find("own/options"), "ownType")
	self:SetMultiOptions(self.filterContent:Find("type/options"), "typeType")
	self:SetSingleOptions(self.filterContent:Find("shipHave/options"), "shipHaveType")
	self:SetMultiOptions(var_147_0, "campType")
	self:SetMultiOptions(var_147_1, "rarityType")
	self:SetMultiOptions(var_147_2, "shipType")
	self:SetMultiOptions(var_147_3, "themeType")
	self:SetMultiOptions(self.filterContent:Find("tag/options"), "tagType")
	self:HideEmptyOptions()
	onButton(self, self.filterUI:Find("bg"), function()
		for iter_148_0, iter_148_1 in pairs(self.filterValues) do
			self.filterValuesTemp[iter_148_0] = Clone(self.filterValues[iter_148_0])
		end

		setActive(self.filterUI, false)
	end, SFX_PANEL)
	onButton(self, self.filterUI:Find("panelMask/panel/closeBtn"), function()
		for iter_149_0, iter_149_1 in pairs(self.filterValues) do
			self.filterValuesTemp[iter_149_0] = Clone(self.filterValues[iter_149_0])
		end

		setActive(self.filterUI, false)
	end, SFX_PANEL)
	onButton(self, self.filterUI:Find("panelMask/panel/bottom/ok"), function()
		for iter_150_0, iter_150_1 in pairs(self.filterValues) do
			self.filterValues[iter_150_0] = Clone(self.filterValuesTemp[iter_150_0])
		end

		setActive(self.filterUI, false)
		self:Refresh(true)
	end, SFX_PANEL)
end

function LatestSkinShopLayer:OpenFilterPanel()
	setActive(self.filterUI, true)
	self:SetSingleOptions(self.filterContent:Find("own/options"), "ownType", true)
	self:SetMultiOptions(self.filterContent:Find("type/options"), "typeType", true)
	self:SetSingleOptions(self.filterContent:Find("shipHave/options"), "shipHaveType", true)
	self:SetMultiOptions(self.filterContent:Find("camp/options"), "campType", true)
	self:SetMultiOptions(self.filterContent:Find("rarity/options"), "rarityType", true)
	self:SetMultiOptions(self.filterContent:Find("shipType/options"), "shipType", true)
	self:SetMultiOptions(self.filterContent:Find("themeType/options"), "themeType", true)
	self:SetMultiOptions(self.filterContent:Find("tag/options"), "tagType", true)
end

function LatestSkinShopLayer:SetOptionList(arg_152_1, arg_152_2, arg_152_3)
	local var_152_0 = UIItemList.New(arg_152_1, arg_152_1:GetChild(0))

	var_152_0:make(function(arg_153_0, arg_153_1, arg_153_2)
		if arg_153_0 == UIItemList.EventUpdate then
			local var_153_0 = arg_152_2[arg_153_1 + 1]

			if arg_152_3 then
				var_153_0 = i18n(var_153_0)
			end

			arg_153_2.name = arg_153_1

			setScrollText(arg_153_2:Find("mask/Text"), var_153_0)
		end
	end)
	var_152_0:align(#arg_152_2)
end

function LatestSkinShopLayer:SetSingleOptions(arg_154_1, arg_154_2, arg_154_3)
	for iter_154_0 = 0, arg_154_1.childCount - 1 do
		local var_154_0 = arg_154_1:GetChild(iter_154_0)

		self:SetOptionSelect(arg_154_1:GetChild(iter_154_0), iter_154_0 == self.filterValuesTemp[arg_154_2])

		if not arg_154_3 then
			onButton(self, var_154_0, function()
				self.filterValuesTemp[arg_154_2] = iter_154_0

				for iter_155_0 = 0, arg_154_1.childCount - 1 do
					self:SetOptionSelect(arg_154_1:GetChild(iter_155_0), iter_155_0 == iter_154_0)
				end
			end, SFX_PANEL)
		end
	end
end

function LatestSkinShopLayer:SetMultiOptions(arg_156_1, arg_156_2, arg_156_3)
	for iter_156_0 = 0, arg_156_1.childCount - 1 do
		local var_156_0 = arg_156_1:GetChild(iter_156_0)

		self:SetOptionSelect(arg_156_1:GetChild(iter_156_0), table.contains(self.filterValuesTemp[arg_156_2], iter_156_0))

		if not arg_156_3 then
			onButton(self, var_156_0, function()
				if iter_156_0 == 0 then
					self.filterValuesTemp[arg_156_2] = {
						0
					}

					for iter_157_0 = 0, arg_156_1.childCount - 1 do
						self:SetOptionSelect(arg_156_1:GetChild(iter_157_0), iter_157_0 == 0)
					end
				else
					table.removebyvalue(self.filterValuesTemp[arg_156_2], 0)

					if table.contains(self.filterValuesTemp[arg_156_2], iter_156_0) then
						table.removebyvalue(self.filterValuesTemp[arg_156_2], iter_156_0)
					else
						table.insert(self.filterValuesTemp[arg_156_2], iter_156_0)
					end

					local var_157_0 = true

					for iter_157_1 = 1, arg_156_1.childCount - 1 do
						if not table.contains(self.filterValuesTemp[arg_156_2], iter_157_1) and arg_156_1:GetChild(iter_157_1).gameObject.activeSelf then
							var_157_0 = false

							break
						end
					end

					if (#self.filterValuesTemp[arg_156_2] == 0 or nil) and true and arg_156_2 ~= "tagType" then
						self.filterValuesTemp[arg_156_2] = {
							0
						}
					end

					for iter_157_2 = 0, arg_156_1.childCount - 1 do
						self:SetOptionSelect(arg_156_1:GetChild(iter_157_2), table.contains(self.filterValuesTemp[arg_156_2], iter_157_2))
					end
				end
			end, SFX_PANEL)
		end
	end
end

function LatestSkinShopLayer:SetOptionSelect(arg_158_1, arg_158_2)
	setActive(arg_158_1:Find("selectedFrame"), arg_158_2)

	;(IsNil(arg_158_1:Find("Text")) and arg_158_1:Find("mask/Text"):GetComponent(typeof(Text)) or arg_158_1:Find("Text"):GetComponent(typeof(Text))).color = arg_158_2 and Color.New(1, 1, 1, 1) or Color.New(0, 0, 0, 0.5)
end

function LatestSkinShopLayer:HideEmptyOptions(arg_159_1, arg_159_2)
	local var_159_0 = {
		typeType = {
			0
		},
		shipHaveType = {
			0
		},
		campType = {
			0
		},
		rarityType = {
			0
		},
		shipType = {
			0
		},
		tagType = {
			0
		}
	}

	for iter_159_0, iter_159_1 in ipairs(self.commodities) do
		local var_159_1 = ShipSkin.New({
			id = iter_159_1:getSkinId()
		})

		for iter_159_2, iter_159_3 in ipairs((self:GetSkinType(var_159_1))) do
			if not table.keyof(var_159_0.typeType, iter_159_3) then
				table.insert(var_159_0.typeType, iter_159_3)
			end
		end

		local var_159_2 = self:GetShipHave(var_159_1)

		if not table.keyof(var_159_0.shipHaveType, var_159_2) then
			table.insert(var_159_0.shipHaveType, var_159_2)
		end

		local var_159_3 = self:GetCampType(var_159_1)

		if not table.keyof(var_159_0.campType, var_159_3) then
			table.insert(var_159_0.campType, var_159_3)
		end

		local var_159_4 = self:GetRarityType(var_159_1)

		if not table.keyof(var_159_0.rarityType, var_159_4) then
			table.insert(var_159_0.rarityType, var_159_4)
		end

		local var_159_5 = self:GetShipType(var_159_1)

		if not table.keyof(var_159_0.shipType, var_159_5) then
			table.insert(var_159_0.shipType, var_159_5)
		end

		local var_159_6 = self:GetTagType(iter_159_1)

		if not table.keyof(var_159_0.tagType, var_159_6) then
			table.insert(var_159_0.tagType, var_159_6)
		end
	end

	for iter_159_4, iter_159_5 in pairs(var_159_0) do
		table.sort(iter_159_5, function(arg_160_0, arg_160_1)
			return arg_160_0 < arg_160_1
		end)
	end

	for iter_159_6 = 1, self.uiTypeOptions.childCount - 1 do
		setActive(self.uiTypeOptions:GetChild(iter_159_6), table.contains(var_159_0.typeType, iter_159_6))
	end

	for iter_159_7 = 1, self.uiShipHaveOptions.childCount - 1 do
		setActive(self.uiShipHaveOptions:GetChild(iter_159_7), table.contains(var_159_0.shipHaveType, iter_159_7))
	end

	for iter_159_8 = 1, self.uiCampOptions.childCount - 1 do
		setActive(self.uiCampOptions:GetChild(iter_159_8), table.contains(var_159_0.campType, iter_159_8))
	end

	for iter_159_9 = 1, self.uiRrarityOptions.childCount - 1 do
		setActive(self.uiRrarityOptions:GetChild(iter_159_9), table.contains(var_159_0.rarityType, iter_159_9))
	end

	for iter_159_10 = 1, self.uiShipTypeOptions.childCount - 1 do
		setActive(self.uiShipTypeOptions:GetChild(iter_159_10), table.contains(var_159_0.shipType, iter_159_10))
	end

	for iter_159_11 = 1, self.uiTagTypeOptions.childCount - 1 do
		setActive(self.uiTagTypeOptions:GetChild(iter_159_11), table.contains(var_159_0.tagType, iter_159_11))
	end
end

function LatestSkinShopLayer:GetSkinType(arg_161_1)
	local var_161_0 = {}

	if arg_161_1:IsLive2d() or arg_161_1:IsLive2dPlus() then
		table.insert(var_161_0, 1)
	end

	if not arg_161_1:IsLive2d() and not arg_161_1:IsLive2dPlus() and not arg_161_1:IsSpine() and not arg_161_1:IsSpinePlus() then
		table.insert(var_161_0, 2)
	end

	if arg_161_1:IsSpine() or arg_161_1:IsSpinePlus() then
		table.insert(var_161_0, 3)
	end

	if arg_161_1:IsBG() then
		table.insert(var_161_0, 4)
	end

	if arg_161_1:IsDbg() then
		table.insert(var_161_0, 5)
	end

	if arg_161_1:isBgm() then
		table.insert(var_161_0, 6)
	end

	return var_161_0
end

function LatestSkinShopLayer:GetShipHave(arg_162_1)
	if arg_162_1:CantUse() then
		return 2
	else
		return 1
	end
end

function LatestSkinShopLayer:GetCampType(arg_163_1)
	local var_163_0 = arg_163_1:GetDefaultShipConfig()

	if not var_163_0 then
		return 0
	end

	local var_163_1 = self:ToVShip(var_163_0):getNation()

	for iter_163_0, iter_163_1 in ipairs(ShipIndexCfg.camp) do
		for iter_163_2, iter_163_3 in ipairs(iter_163_1.types) do
			if iter_163_3 == Nation.LINK then
				if var_163_1 >= Nation.LINK then
					return iter_163_0 - 1
				end
			elseif var_163_1 == iter_163_3 then
				return iter_163_0 - 1
			end
		end
	end

	return 0
end

function LatestSkinShopLayer:GetRarityType(arg_164_1)
	local var_164_0 = arg_164_1:GetDefaultShipConfig()

	if not var_164_0 then
		return 0
	end

	local var_164_1 = self:ToVShip(var_164_0):getRarity()

	for iter_164_0, iter_164_1 in ipairs(ShipIndexCfg.rarity) do
		if table.contains(iter_164_1.types, var_164_1) then
			return iter_164_0 - 1
		end
	end

	return 0
end

function LatestSkinShopLayer:GetShipType(arg_165_1)
	local var_165_0 = arg_165_1:GetDefaultShipConfig()

	if not var_165_0 then
		return 0
	end

	local var_165_1 = self:ToVShip(var_165_0):getShipType()

	for iter_165_0, iter_165_1 in ipairs(ShipIndexCfg.type) do
		for iter_165_2, iter_165_3 in pairs(iter_165_1) do
			if table.keyof(iter_165_3, var_165_1) then
				return iter_165_0 - 1
			end
		end
	end

	return 0
end

function LatestSkinShopLayer:GetTagType(arg_166_1)
	local var_166_0 = NewShopSkinCard.GetTagId(arg_166_1, (table.contains(self.returnSkins, arg_166_1.id)))

	if var_166_0 > 0 then
		return var_166_0
	else
		return 0
	end
end

function LatestSkinShopLayer:GetSkinClassify()
	self.classifyIds = {}
	self.classifyNames = {}

	local var_167_0 = {}
	local var_167_1 = {}

	for iter_167_0, iter_167_1 in ipairs(self.commodities) do
		local var_167_2 = self:GetShopTypeIdBySkinId(iter_167_1:getSkinId())
		local var_167_3

		if var_167_2 == 0 then
			var_167_3 = var_0_16 or var_167_2
		end

		var_167_1[var_167_3] = (var_167_1[var_167_3] or 0) + 1
	end

	local var_167_4 = {}

	for iter_167_2, iter_167_3 in ipairs(self.returnSkins) do
		var_167_4[iter_167_3] = true
	end

	if underscore.any(self.commodities, function(arg_168_0)
		return var_167_4[arg_168_0.id]
	end) then
		table.insert(var_167_0, var_0_14)
	end

	for iter_167_4, iter_167_5 in ipairs(pg.skin_page_template.all) do
		if iter_167_5 ~= var_0_17 and iter_167_5 ~= var_0_18 then
			if (var_167_1[iter_167_5] or 0) > 0 then
				table.insert(var_167_0, iter_167_5)
			end
		end
	end

	if self.mode == LatestSkinShopLayer.MODE_EXPERIENCE then
		table.insert(var_167_0, 1, var_0_13)
	end

	if self.mode == LatestSkinShopLayer.MODE_EXPERIENCE_FOR_ITEM then
		table.insert(var_167_0, 1, var_0_15)
	end

	table.insert(var_167_0, 1, var_0_12)

	self.classifyIds = var_167_0

	for iter_167_6, iter_167_7 in ipairs(self.classifyIds) do
		if iter_167_7 == var_0_12 then
			table.insert(self.classifyNames, i18n("shop_filter_all"))
		elseif iter_167_7 == var_0_13 or iter_167_7 == var_0_15 then
			table.insert(self.classifyNames, i18n("shop_filter_trial"))
		elseif iter_167_7 == var_0_14 then
			table.insert(self.classifyNames, i18n("shop_filter_retro"))
		else
			table.insert(self.classifyNames, pg.skin_page_template[iter_167_7].name)
		end
	end
end

function LatestSkinShopLayer:GetShopTypeIdBySkinId(arg_169_1)
	self.shopTypeIdList = self.shopTypeIdList or {}

	if self.shopTypeIdList[arg_169_1] then
		return self.shopTypeIdList[arg_169_1]
	end

	for iter_169_0, iter_169_1 in pairs(pg.ship_skin_template.get_id_list_by_shop_type_id) do
		for iter_169_2, iter_169_3 in ipairs(iter_169_1) do
			self.shopTypeIdList[iter_169_3] = iter_169_0

			if iter_169_3 == arg_169_1 then
				return iter_169_0
			end
		end
	end
end

function LatestSkinShopLayer:OnShopping(arg_170_1)
	if not self.showingCommodity then
		return
	end

	if self.purchaseView and self.purchaseView:GetLoaded() then
		self.purchaseView:Hide()
	end

	if self.showingCommodity.id == arg_170_1 then
		self.pendingSelectId = self:GetNextCommodityIndex(arg_170_1)

		self:GetAllCommodities()
		self:Refresh(false)
	end
end

function LatestSkinShopLayer:OnFurnitureUpdate(arg_171_1)
	if not self.showingCommodity then
		return
	end

	if Goods.ExistFurniture(self.showingCommodity.id) and Goods.Id2FurnitureId(self.showingCommodity.id) == arg_171_1 then
		self:GetAllCommodities()
		self:Refresh(true)
	end
end

function LatestSkinShopLayer:CheckDownloadSkinList(arg_172_1)
	local var_172_0 = {}

	self.commodities = self.commodities or {}

	for iter_172_0, iter_172_1 in ipairs(self.commodities) do
		PaintingGroupConst.AddPaintingNameBySkinID(var_172_0, iter_172_1:getSkinId())
	end

	PaintingGroupConst.PaintingDownload({
		showMask = true,
		isShowBox = true,
		paintingNameList = var_172_0,
		finishFunc = arg_172_1
	})
end

function LatestSkinShopLayer:willExit()
	self:ClearCards()

	self.spriteCache = nil

	ClearLScrollrect(self.scrollrect)
	pg.DynamicBgMgr.GetInstance():ClearBg(self:getUIName())

	if self.voucherMsgBox then
		self.voucherMsgBox:Destroy()

		self.voucherMsgBox = nil
	end

	if self.voucherMulOpMsgBox then
		self.voucherMulOpMsgBox:Destroy()

		self.voucherMulOpMsgBox = nil
	end

	if self.skinCouponMultiMsgBox then
		self.skinCouponMultiMsgBox:Destroy()

		self.skinCouponMultiMsgBox = nil
	end

	if self.purchaseView then
		self.purchaseView:Destroy()

		self.purchaseView = nil
	end

	for iter_173_0, iter_173_1 in pairs(self.downloads) do
		iter_173_1:Dispose()
	end

	self.downloads = {}

	self:ClearPainting()

	if self._paintingManager then
		self._paintingManager:Dispose()

		self._paintingManager = nil
	end

	if self.interactionPreview then
		self.interactionPreview:Dispose()

		self.interactionPreview = nil
	end

	self:disposeEvent()
	self:ClearTimer()
	self:ReturnChar()
	self:UnOverlay()
end

function LatestSkinShopLayer:GetNextCommodityIndex(arg_174_1)
	for iter_174_0, iter_174_1 in ipairs(self.displays) do
		if iter_174_1.id == arg_174_1 then
			if iter_174_0 == #self.displays then
				return arg_174_1
			end

			return self.displays[iter_174_0 + 1].id
		end
	end
end

function LatestSkinShopLayer:onBackPressed()
	pg.m02:sendNotification(NewShopMainScene.CLOSE_VIEW)
end

return LatestSkinShopLayer
