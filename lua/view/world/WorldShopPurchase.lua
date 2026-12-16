local WorldShopPurchaseMode = class("WorldShopPurchaseMode")

function WorldShopPurchaseMode:Ctor(arg_1_1, arg_1_2, arg_1_3)
	self._binder = arg_1_1
	self._tf = arg_1_2
	self.btnSwitch = self._tf:Find("btnPurchase")
	self.mode = self._tf:Find("mode")
	self.btnCancel = self.mode:Find("btnCancel")
	self.btnConfirm = self.mode:Find("btnConfirm")
	self.btnSelectAll = self.mode:Find("btnSelectAll")
	self.rtCostOverview = self.mode:Find("btnConfirm/overview")
	self.costTpl = self.rtCostOverview:Find("tpl")
	self.rtWindow = self._binder._tf:Find("purchase_window")
	self.isOn = false
	self.isWinOpened = false

	onButton(self._binder, self.btnCancel, function()
		self:Switch()
	end)
	onButton(self._binder, self.btnSelectAll, function()
		self:onSelectAll()
	end)
	onButton(self._binder, self.btnConfirm, function()
		self:openWindow()
	end)
end

function WorldShopPurchaseMode:IsOn()
	return self.isOn
end

function WorldShopPurchaseMode:Switch()
	self.isOn = not self.isOn

	setActive(self.mode, self.isOn)
	self:Reset()
end

function WorldShopPurchaseMode:Reset()
	self.shoppingCart = {}
	self.shoppingCartIds = {}
	self.costs = {}

	self:updateBinderView()
end

function WorldShopPurchaseMode:setShop(arg_8_1)
	self.shop = arg_8_1
end

function WorldShopPurchaseMode:updateBinderView()
	self:updateCostOverview()
	self._binder:emit(WorldPortMediator.RefreshItemList)
end

function WorldShopPurchaseMode:addShoppingCart(arg_10_1)
	local var_10_0 = arg_10_1:GetPriceInfo()
	local var_10_1 = self:getOwnedCount(var_10_0)
	local var_10_2

	if var_10_1 < var_10_0.count then
		do return false end

		var_10_2 = {
			vo = arg_10_1
		}
	end

	var_10_2.buyCount = math.min(arg_10_1:GetPurchasableCnt(), math.floor(var_10_1 / var_10_0.count))
	self.shoppingCart[arg_10_1.id] = var_10_2

	table.insert(self.shoppingCartIds, arg_10_1.id)
	self:addShoppingCartCost(arg_10_1)

	return true
end

function WorldShopPurchaseMode:subShoppingCart(arg_11_1)
	self:subShoppingCartCost(arg_11_1)

	self.shoppingCart[arg_11_1.id] = nil

	table.removebyvalue(self.shoppingCartIds, arg_11_1.id)
end

function WorldShopPurchaseMode:updateShoppingCart(arg_12_1, arg_12_2, arg_12_3)
	if self:isInShoppingCart(arg_12_1.id) then
		self:subShoppingCart(arg_12_1)
	elseif self._binder.atlas:GetPressingUnlockCount() >= arg_12_1:getConfig("unlock_num") and arg_12_1:canPurchase() and not self:addShoppingCart(arg_12_1) then
		pg.TipsMgr.GetInstance():ShowTips(i18n("buyProp_noResource_error", arg_12_1:GetPriceInfo():getName()))

		return
	end

	self:updateCostOverview()
	arg_12_2()
end

function WorldShopPurchaseMode:isInShoppingCart(arg_13_1)
	return self:getGoodBuyCount(arg_13_1) > 0
end

function WorldShopPurchaseMode:getGoodBuyCount(arg_14_1)
	return (self.shoppingCart and self.shoppingCart[arg_14_1] or nil) and (self.shoppingCart[arg_14_1].buyCount or 0)
end

function WorldShopPurchaseMode:getCostKey(arg_15_1)
	return arg_15_1.type .. "_" .. arg_15_1.id
end

function WorldShopPurchaseMode:getCurrentCost(arg_16_1)
	return (self.costs[arg_16_1] or nil) and (self.costs[arg_16_1].total or 0)
end

function WorldShopPurchaseMode:getOwnedCount(arg_17_1)
	return arg_17_1:getOwnedCount() - self:getCurrentCost(self:getCostKey(arg_17_1))
end

function WorldShopPurchaseMode:addShoppingCartCost(arg_18_1)
	local var_18_0 = arg_18_1:GetPriceInfo()
	local var_18_1 = self:getCostKey(var_18_0)

	self.costs[var_18_1] = self.costs[var_18_1] or self.costs[var_18_1] or {
		total = 0,
		type = var_18_0.type,
		id = var_18_0.id,
		drop = var_18_0
	}
	self.costs[var_18_1].total = self.costs[var_18_1].total + var_18_0.count * self.shoppingCart[arg_18_1.id].buyCount
end

function WorldShopPurchaseMode:subShoppingCartCost(arg_19_1)
	local var_19_0 = arg_19_1:GetPriceInfo()
	local var_19_1 = self:getCostKey(var_19_0)

	if not self.costs[var_19_1] then
		return
	end

	self.costs[var_19_1].total = self.costs[var_19_1].total - var_19_0.count * self.shoppingCart[arg_19_1.id].buyCount

	if self.costs[var_19_1].total <= 0 then
		self.costs[var_19_1] = nil
	end
end

function WorldShopPurchaseMode:updateCostOverview()
	setActive(self.rtCostOverview, next(self.costs))

	if not next(self.costs) then
		return
	end

	for iter_20_0 = 1, self.rtCostOverview.childCount do
		setActive(self.rtCostOverview:GetChild(iter_20_0 - 1), false)
	end

	for iter_20_1, iter_20_2 in pairs(self.costs) do
		local var_20_0 = iter_20_2.drop:getIcon()
		local var_20_1 = self.rtCostOverview:GetChild(0) or cloneTplTo(self.costTpl, self.rtCostOverview, iter_20_1)

		setActive(var_20_1, true)
		GetImageSpriteFromAtlasAsync(var_20_0, "", var_20_1:Find("icon"))
		setText(var_20_1:Find("text"), string.format("%d/%d", self:getCurrentCost(iter_20_1), iter_20_2.drop:getOwnedCount()))
	end
end

function WorldShopPurchaseMode:clear()
	self.shop = nil
	self.shoppingCart = nil
	self.costs = nil
	self.isOn = false

	setActive(self.mode, self.isOn)
	self:updateBinderView()
end

function WorldShopPurchaseMode:getDisplayOrderGoods()
	local var_22_0 = {}

	for iter_22_0, iter_22_1 in ipairs(self.shop or {}) do
		local var_22_1 = iter_22_1:getConfig("unlock_num")

		var_22_0[var_22_1] = var_22_0[var_22_1] or {}

		table.insert(var_22_0[var_22_1], iter_22_1)
	end

	local var_22_2 = underscore.keys(var_22_0)

	table.sort(var_22_2)

	local var_22_3 = {}

	for iter_22_2, iter_22_3 in ipairs(var_22_2) do
		for iter_22_4, iter_22_5 in ipairs(var_22_0[iter_22_3]) do
			table.insert(var_22_3, iter_22_5)
		end
	end

	return var_22_3
end

function WorldShopPurchaseMode:onSelectAll()
	if not self.shop then
		return
	end

	local var_23_0 = self._binder.atlas:GetPressingUnlockCount()

	for iter_23_0, iter_23_1 in ipairs(self:getDisplayOrderGoods()) do
		if var_23_0 >= iter_23_1:getConfig("unlock_num") and iter_23_1:canPurchase() and not self:isInShoppingCart(iter_23_1.id) then
			self:addShoppingCart(iter_23_1)
		end
	end

	self:updateBinderView()
end

function WorldShopPurchaseMode:openWindow()
	if table.isEmpty(self.shoppingCart) then
		return
	end

	self:initWindow()
	self:updateWindow()
end

function WorldShopPurchaseMode:onUpdateItem(arg_25_1, arg_25_2)
	local var_25_0 = self.shoppingCart[self.shoppingCartIds[arg_25_1 + 1]].vo
	local var_25_1 = self.shoppingCart[self.shoppingCartIds[arg_25_1 + 1]].vo:getDropInfo()
	local var_25_2 = tf(arg_25_2)

	setActive(var_25_2, true)
	updateDrop(var_25_2:Find("IconTpl"), var_25_1)
	setText(var_25_2:Find("name_mask/name"), shortenString(var_25_1:getConfig("name"), 6))

	local var_25_3 = self.shoppingCart[self.shoppingCartIds[arg_25_1 + 1]].vo:GetPriceInfo()

	GetImageSpriteFromAtlasAsync(var_25_3:getIcon(), "", var_25_2:Find("consume/contain/icon"), false)
	setText(var_25_2:Find("consume/contain/Text"), var_25_3.count)
	setText(var_25_2:Find("count_contain/count"), self.shoppingCart[self.shoppingCartIds[arg_25_1 + 1]].vo:GetPurchasableCnt() .. "/" .. self.shoppingCart[self.shoppingCartIds[arg_25_1 + 1]].vo:GetLimitGoodCount())
	setText(var_25_2:Find("count_contain/label"), i18n("activity_shop_exchange_count"))
	onButton(self._binder, var_25_2:Find("select/off"), function()
		self:subShoppingCart(var_25_0)
		self:updateWindow()
		setActive(var_25_2, false)

		if table.isEmpty(self.shoppingCart) then
			self:closeWindow()
		end
	end)
end

function WorldShopPurchaseMode:initWindow()
	setActive(self.rtWindow, true)

	self.scrollRect = findTF(self.rtWindow, "main/goodsView"):GetComponent("LScrollRect")

	function self.scrollRect.onUpdateItem(arg_28_0, arg_28_1)
		self:onUpdateItem(arg_28_0, arg_28_1)
	end

	onButton(self._binder, self.rtWindow:Find("main/top/btnClose"), function()
		self:closeWindow()
	end)
	onButton(self._binder, self.rtWindow:Find("main/btnCancel"), function()
		self:closeWindow()
	end)
	onButton(self._binder, self.rtWindow:Find("main/btnConfirm"), function()
		self:onConfirm()
	end)
	self.scrollRect:SetTotalCount(#self.shoppingCartIds, 0)

	self.isWinOpened = true

	pg.UIMgr.GetInstance():BlurPanel(self.rtWindow)
end

function WorldShopPurchaseMode:updateWindow()
	local var_32_0 = self.rtWindow:Find("main/top/cost")
	local var_32_1 = self.rtWindow:Find("main/top/cost/tpl")

	for iter_32_0 = 1, var_32_0.childCount do
		setActive(var_32_0:GetChild(iter_32_0 - 1), false)
	end

	for iter_32_1, iter_32_2 in pairs(self.costs) do
		local var_32_2 = iter_32_2.drop:getIcon()
		local var_32_3 = var_32_0:GetChild(1 - 1) or cloneTplTo(var_32_1, var_32_0, iter_32_1)

		setActive(var_32_3, true)
		GetImageSpriteFromAtlasAsync(var_32_2, "", var_32_3:Find("icon"))

		local var_32_4 = iter_32_2.drop:getOwnedCount()

		setText(var_32_3:Find("text"), string.format("%d → %d", var_32_4, var_32_4 - self:getCurrentCost(iter_32_1)))
	end
end

function WorldShopPurchaseMode:closeWindow()
	setActive(self.rtWindow, false)

	if self.scrollRect then
		self.scrollRect.onUpdateItem = nil
		self.scrollRect = nil
	end

	self.isWinOpened = false

	pg.UIMgr.GetInstance():UnOverlayPanel(self.rtWindow, self._tf)
	self:updateBinderView()
end

function WorldShopPurchaseMode:onConfirm()
	if not next(self.shoppingCart) then
		return
	end

	self._binder:emit(WorldPortMediator.OnBuyNShopGoods, self.shoppingCart)

	if self.isWinOpened then
		self:closeWindow()
	end
end

function WorldShopPurchaseMode:Dispose()
	self:closeWindow()
	self:clear()
end

return WorldShopPurchaseMode
