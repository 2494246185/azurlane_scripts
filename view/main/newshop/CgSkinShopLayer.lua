local CgSkinShopLayer = class("CgSkinShopLayer", import("...base.BaseUI"))
local var_0_1 = 2
local var_0_3 = 2
local var_0_4 = {
	["2"] = "spine"
}

function CgSkinShopLayer:getResource()
	if not self.commodities or #self.commodities == 0 then
		self:GetAllCommodities()
	end

	local var_1_0 = {}

	for iter_1_0, iter_1_1 in ipairs(self.commodities) do
		for iter_1_2, iter_1_3 in ipairs((iter_1_1:GetResource())) do
			table.insert(var_1_0, iter_1_3)
		end
	end

	return (ResPathSupport.UniqueLuaArr(ResPathSupport.MergeLuaArr(CgSkinShopLayer.super.getResource(self), {}, var_1_0)))
end

function CgSkinShopLayer:getUIName()
	return "CgSkinShopUI"
end

function CgSkinShopLayer:init()
	self:GetAllCommodities()
end

function CgSkinShopLayer:didEnter()
	self.charContainer = self._tf:Find("charContainer")
	self.paintingTF = self._tf:Find("painting/paint")
	self.adapt = self._tf:Find("adapt")
	self.top = self.adapt:Find("top")
	self.bottom = self.adapt:Find("bottom")
	self.limitTimeTf = self.adapt:Find("top/title/limit_time/Text")
	self.scrollrectTf = self.adapt:Find("bottom/scroll/content")
	self.scrollrect = self.adapt:Find("bottom/scroll/content"):GetComponent("LScrollRect")
	self.spBg = self._tf:Find("painting/paintBg/spinePainting")
	self.spTF = self._tf:Find("painting/paint/spinePainting")
	self.hideUITg = self.adapt:Find("right/hideUITg")
	self.tag = self.adapt:Find("right/functionsAndTags/tags/tag")
	self.btns = self.adapt:Find("right/price/btns")

	setText(self.adapt:Find("right/price/btns/goumai_button/Text"), i18n("shop_new_purchase"))
	setText(self.adapt:Find("right/price/btns/yigoumai_button/Text"), i18n("shop_new_purchased"))
	onButton(self, self.adapt:Find("right/price/btns/goumai_button"), function()
		if self.selectedId then
			pg.m02:sendNotification(GAME.CHARGE_OPERATION, {
				shopId = self.selectedId
			})
		end
	end, SFX_CONFIRM)
	onToggle(self, self.hideUITg, function(arg_6_0)
		setActive(self.top, not arg_6_0)
		setActive(self.bottom, not arg_6_0)
		setActive(self.btns, not arg_6_0)
		setText(self.adapt:Find("top/title/skin_name_mask/skin_name"), self.showingCommodity:getCgConfig("name_illustration"))
		pg.m02:sendNotification(NewShopMainScene.SHOW_OR_HIDE_UI, not arg_6_0)
	end, SFX_PANEL)
	onDelayTick(function()
		local var_7_0 = {}

		table.insert(var_7_0, function(arg_8_0)
			self:CheckDownloadSkinList(arg_8_0)
		end)
		seriesAsync(var_7_0, function()
			self:SetSkinScroll()
			self:Refresh(true)
		end)
	end, 0.001)
end

function CgSkinShopLayer:GetAllCommodities()
	self.commodities = {}

	for iter_10_0, iter_10_1 in ipairs(pg.ship_skin_illustration.all or {}) do
		if pg.ship_skin_illustration[iter_10_1] and pg.ship_skin_illustration[iter_10_1].pay_id > 0 then
			if pg.pay_data_display[pg.ship_skin_illustration[iter_10_1].pay_id] then
				local var_10_0, var_10_1 = pg.TimeMgr.GetInstance():inTime(pg.pay_data_display[pg.ship_skin_illustration[iter_10_1].pay_id].time)

				if var_10_0 then
					table.insert(self.commodities, (CgShopInfo.New(pg.pay_data_display[pg.ship_skin_illustration[iter_10_1].pay_id], pg.ship_skin_illustration[iter_10_1])))
				end
			end
		end
	end
end

function CgSkinShopLayer:SetSkinScroll()
	self.scrollrect.isNewLoadingMethod = true

	function self.scrollrect.onInitItem(arg_12_0)
		self:OnInitItem(arg_12_0)
	end

	function self.scrollrect.onUpdateItem(arg_13_0, arg_13_1)
		self:OnUpdateItem(arg_13_0, arg_13_1)
	end

	self.scrollrect.enabled = true
end

function CgSkinShopLayer:OnInitItem(arg_14_1)
	local var_14_0 = NewShopCgCard.New(arg_14_1)

	onButton(self, var_14_0._go, function()
		if not var_14_0.commodity then
			return
		end

		if self.selectedId == var_14_0.commodity.id then
			return
		end

		for iter_15_0, iter_15_1 in pairs(self.cards) do
			iter_15_1:UpdateSelected(false)
		end

		self.selectedId = var_14_0.commodity.id

		var_14_0:UpdateSelected(true)
		self:UpdateMainView(var_14_0.commodity)

		self.pendingSelectId = self.selectedId
	end, SFX_PANEL)

	self.cards[arg_14_1] = var_14_0
end

function CgSkinShopLayer:OnUpdateItem(arg_16_1, arg_16_2)
	local var_16_0 = self.cards[arg_16_2]

	if not self.cards[arg_16_2] then
		self:OnInitItem(arg_16_2)

		var_16_0 = self.cards[arg_16_2]
	end

	local var_16_1 = self.displays[arg_16_1 + 1]

	if not self.displays[arg_16_1 + 1] then
		return
	end

	var_16_0:Update(var_16_1, self.selectedId == var_16_1.id)

	if self.pendingSelectId and self.pendingSelectId == var_16_1.id then
		self.pendingSelectId = nil

		triggerButton(var_16_0._go)
	end

	if self.triggerFirstCard and arg_16_1 == 0 then
		self.triggerFirstCard = false

		triggerButton(var_16_0._go)
	end
end

function CgSkinShopLayer:GetCardByCommodityId(arg_17_1)
	for iter_17_0, iter_17_1 in pairs(self.cards) do
		if iter_17_1.commodity and iter_17_1.commodity.id == arg_17_1 then
			return iter_17_1
		end
	end

	return nil
end

function CgSkinShopLayer:UpdateMainView(arg_18_1)
	if arg_18_1 then
		self.cgId = arg_18_1.id
		self.showingCommodity = arg_18_1
	elseif not self.showingCommodity then
		return
	end

	arg_18_1 = self.showingCommodity

	self:FlushTimeLimit(self.showingCommodity)
	self:FlushPainting(arg_18_1)
	self:FlushPrice(arg_18_1)
	self:FlushObtainBtn(arg_18_1)
	self:FlushName(arg_18_1)
	self:FlushTag(arg_18_1)

	local var_18_0 = self:GetCardByCommodityId(arg_18_1.id)

	if var_18_0 then
		var_18_0:Update(arg_18_1, true)
	end
end

function CgSkinShopLayer:FlushTag(arg_19_1)
	local var_19_0 = var_0_4[arg_19_1:getCgConfig("tag")]

	if not var_19_0 then
		setActive(self.tag, false)

		return
	end

	LoadSpriteAsync("SkinIcon", "type_" .. var_19_0, function(arg_20_0)
		if self.showingCommodity:getCgConfig("id") ~= arg_19_1:getCgConfig("id") then
			return
		end

		self.tag:GetComponent(typeof(Image)).sprite = arg_20_0

		setActive(self.tag, true)
	end)
end

function CgSkinShopLayer:FlushTimeLimit(arg_21_1)
	local var_21_1
	local var_21_2, var_21_3 = pg.TimeMgr.GetInstance():inTime(arg_21_1:getPayConfig("time"))

	if var_21_3 then
		local var_21_4 = pg.TimeMgr.GetInstance():Table2ServerTime(var_21_3)

		function var_21_1()
			return skinCommdityTimeStamp(var_21_4)
		end
	end

	setActive(self.top:Find("title/limit_time"), var_21_3)
	self:ClearTimer()

	if var_21_3 then
		self:AddTimer(var_21_1)
	end
end

function CgSkinShopLayer:AddTimer(arg_23_1)
	self.timer = Timer.New(function()
		setText(self.limitTimeTf, arg_23_1())
	end, 1, -1)

	self.timer.func()
	self.timer:Start()
end

function CgSkinShopLayer:ClearTimer()
	if self.timer then
		self.timer:Stop()

		self.timer = nil
	end
end

function CgSkinShopLayer:FlushPainting(arg_26_1)
	self:clearPainting()

	local var_26_0 = arg_26_1:getCgConfig("painting")
	local var_26_1 = arg_26_1:getCgConfig("tag")
	local var_26_2 = arg_26_1:getCgConfig("shop_offset")

	if checkABExist("spinepainting/" .. var_26_0) and var_0_1 == var_0_3 then
		pg.UIMgr.GetInstance():LoadingOn()
		SpinePainting.New(SpinePainting.GenerateData({
			ship = VirtualCgCharShip.New(arg_26_1:getCgConfig("id")),
			position = Vector3(0, 0, 0),
			parent = self.spTF,
			effectParent = self.spBg
		}), function(arg_27_0)
			if self.paintingName and self.paintingName ~= var_26_0 or self._isExit then
				arg_27_0:Dispose()

				return
			end

			self.spinePainting = arg_27_0
			self.paintingName = var_26_0
			self.loadPaintingTF = arg_27_0:GetSpineTransform()
			self.loadPaintingTF.anchoredPosition = Vector2(var_26_2[1], var_26_2[2])
			self.loadPaintingTF.localScale = Vector3(var_26_2[3], var_26_2[3], var_26_2[3])

			arg_27_0:SetShopHx(true)
			pg.UIMgr.GetInstance():LoadingOff()
		end)
	else
		local var_26_3 = findTF(self.paintingTF, "fitter")
		local var_26_4 = GetOrAddComponent(var_26_3, "PaintingScaler")

		var_26_4.FrameName = "chuanwu"
		var_26_4.Tween = 1

		pg.UIMgr.GetInstance():LoadingOn()
		PoolMgr.GetInstance():GetPainting(var_26_0, true, function(arg_28_0)
			pg.UIMgr.GetInstance():LoadingOff()
			setParent(arg_28_0, var_26_3, false)

			if self.paintingName ~= var_26_0 or self._isExit then
				PoolMgr.GetInstance():ReturnPainting(var_26_0, arg_28_0)

				return
			end

			self.paintingName = var_26_0
			self._meshPaintingGO = arg_28_0
		end)
	end
end

function CgSkinShopLayer:clearPainting()
	if self._meshPaintingGO then
		PoolMgr.GetInstance():ReturnCgPainting(self.paintingName, self._meshPaintingGO, "painting/")

		self._meshPaintingGO = nil
	end

	if self.spinePainting then
		self.spinePainting:Dispose()

		self.spinePainting = nil
	end

	self.paintingName = nil
end

function CgSkinShopLayer:FlushPrice(arg_30_1)
	setText(self.adapt:Find("right/price/btns/goumai_button/consume/Text"), GetMoneySymbol() .. GetChargePrice(arg_30_1:getPayConfig("money")))
end

function CgSkinShopLayer:FlushObtainBtn(arg_31_1)
	if arg_31_1:getBuyCount() == 0 and not getProxy(PlayerProxy):getRawData():ExistCgId((arg_31_1:getCgConfig("id"))) then
		setActive(self.adapt:Find("right/price/btns/goumai_button"), true)
		setActive(self.adapt:Find("right/price/btns/yigoumai_button"), false)
	else
		setActive(self.adapt:Find("right/price/btns/goumai_button"), false)
		setActive(self.adapt:Find("right/price/btns/yigoumai_button"), true)
	end
end

function CgSkinShopLayer:FlushName(arg_32_1)
	setText(self.adapt:Find("top/title/skin_name_mask/skin_name"), (arg_32_1:getCgConfig("name_illustration")))
	setScrollText(self.adapt:Find("top/title/name_mask/name"), ShipGroup.getDefaultShipConfig((arg_32_1:getCgConfig("ship_id"))).name)
end

function CgSkinShopLayer:Refresh(arg_33_1)
	self.displays = {}
	self.cards = {}

	self:updateCommodityBuyCount()

	for iter_33_0, iter_33_1 in ipairs(self.commodities) do
		table.insert(self.displays, iter_33_1)
	end

	local var_33_0 = #self.displays == 0

	setActive(self.scrollrectTf, false)

	if not var_33_0 then
		if arg_33_1 then
			self.triggerFirstCard = true

			self.scrollrect:SetTotalCount(#self.displays, 0)
		else
			self.scrollrect:SetTotalCount(#self.displays)
		end
	end

	setActive(self.scrollrectTf, true)
end

function CgSkinShopLayer:updateCommodityBuyCount()
	local var_34_0 = getProxy(ShopsProxy):getChargedList()

	for iter_34_0, iter_34_1 in ipairs(self.commodities) do
		if var_34_0 and var_34_0[iter_34_1.id] then
			iter_34_1:setBuyCount(var_34_0[iter_34_1.id].buyCount)
		end
	end
end

function CgSkinShopLayer:CheckDownloadSkinList(arg_35_1)
	PaintingGroupConst.PaintingDownload({
		isShowBox = true,
		paintingNameList = {},
		finishFunc = arg_35_1
	})
end

function CgSkinShopLayer:ClearCards()
	if not self.cards then
		return
	end

	for iter_36_0, iter_36_1 in pairs(self.cards) do
		iter_36_1:Dispose()
	end

	self.cards = nil
end

function CgSkinShopLayer:onBackPressed()
	self:emit(CgSkinShopLayer.ON_HOME)
end

function CgSkinShopLayer:willExit()
	CgSkinShopLayer.super.willExit(self)
	self:ClearTimer()
	self:ClearCards()
	self:clearPainting()
	ClearLScrollrect(self.scrollrect)

	self._isExit = true
end

return CgSkinShopLayer
