local MainBuySkinGiveGiftTipPage = class("MainBuySkinGiveGiftTipPage", import("view.base.BaseSubView"))
local CardCarouselRect = import("view.main.MainUI.CardCarouselRect")
local var_0_2 = 8
local var_0_3 = "ui/mainbuyskingivegifttipui_atlas"
local var_0_4 = {
	[299061] = 110
}
local var_0_5 = {
	[299061] = 1.1
}

function MainBuySkinGiveGiftTipPage:getUIName()
	return "MainBuySkinGiveGiftTipPage"
end

function MainBuySkinGiveGiftTipPage:getResource()
	local var_2_0 = MainBuySkinGiveGiftTipPage.super.getResource(self)

	table.insert(var_2_0, var_0_3)

	return var_2_0
end

function MainBuySkinGiveGiftTipPage:GetStopRemindKey()
	return "#BuySkinGiveGiftStopRemind#_" .. getProxy(PlayerProxy):getRawData().id .. "_" .. self
end

function MainBuySkinGiveGiftTipPage:IsStopRemind()
	return PlayerPrefs.GetInt(MainBuySkinGiveGiftTipPage.GetStopRemindKey(self), 0) == 1
end

function MainBuySkinGiveGiftTipPage:OnLoaded()
	local var_5_0 = self._tf:Find("window")

	self.cancelBtn = var_5_0:Find("btn_confirm")
	self.progressText = var_5_0:Find("tag/Text")
	self.stopRemindToggle = var_5_0:Find("stopRemind")
	self.skinContainer = var_5_0:Find("list")
	self.skinTpl = self.skinContainer:Find("tpl")
	self.skinTpl.sizeDelta = self.skinTpl:Find("main").sizeDelta

	setActive(self.skinTpl, false)

	local var_5_1 = self._tf:Find("material")

	self.perspectiveMaterial = var_5_1:GetComponent(typeof(UnityEngine.UI.Graphic)).material

	setActive(var_5_1, false)
	setText(self.stopRemindToggle:Find("Text"), i18n("common_stop_remind"))
	setText(var_5_0:Find("list/tpl/main/got/Text"), i18n("shop_new_purchased"))
	setActive(self._tf, false)
end

function MainBuySkinGiveGiftTipPage:OnInit()
	onToggle(self, self.stopRemindToggle, function(arg_7_0)
		PlayerPrefs.SetInt(MainBuySkinGiveGiftTipPage.GetStopRemindKey(self.activity.id), arg_7_0 and 1 or 0)
		PlayerPrefs.Save()
	end, SFX_PANEL)
	onButton(self, self.cancelBtn, function()
		self:Hide()
	end, SFX_CANCEL)
end

function MainBuySkinGiveGiftTipPage:Show(arg_9_1)
	self.activity = arg_9_1

	setText(self.progressText, i18n("main_buy_skin_give_gift_tip", arg_9_1:GetOwnedSkinCount(), arg_9_1:GetTargetCount()))
	self:UpdatePaintings()
end

function MainBuySkinGiveGiftTipPage:UpdatePaintings()
	self:ClearCarousel()

	self.paintingsLoading = true

	pg.UIMgr.GetInstance():LoadingOn(false)
	setActive(self._tf, false)

	self.cardCarousel = CardCarouselRect.New(self.skinContainer, self.skinTpl, (CardCarouselRect.CreateConfig({
		interval = var_0_2,
		perspectiveMaterial = self.perspectiveMaterial
	})))

	local var_10_0 = self.paintings
	local var_10_1 = {}
	local var_10_2 = HXSet.isHx()
	local var_10_3 = {
		function(arg_11_0)
			SplitPackConst.DownloadByLuaArr(var_10_1, arg_11_0)
		end
	}

	for iter_10_0, iter_10_1 in ipairs((self.activity:GetSkinIds())) do
		local var_10_4 = pg.ship_skin_template[iter_10_1].painting
		local var_10_5 = "painting/" .. string.lower(pg.ship_skin_template[iter_10_1].painting)

		table.insert(var_10_1, var_10_5)

		if var_10_2 then
			table.insert(var_10_1, var_10_5 .. "_hx")
		end

		table.insert(var_10_3, function(arg_12_0)
			if self.paintings ~= var_10_0 then
				return
			end

			self:UpdatePainting(iter_10_1, var_10_4, self.cardCarousel:AddItem(), arg_12_0)
		end)
	end

	seriesAsync(var_10_3, function()
		if self.paintings == var_10_0 and self.cardCarousel then
			MainBuySkinGiveGiftTipPage.super.Show(self)
			pg.UIMgr.GetInstance():BlurPanel(self._tf)

			self.isBlurred = true

			self.cardCarousel:Start()
			self:StopPaintingLoading()
		end
	end)
end

function MainBuySkinGiveGiftTipPage:UpdatePainting(arg_14_1, arg_14_2, arg_14_3, arg_14_4)
	setImageSprite(arg_14_3:Find("main/name"), LoadSprite(var_0_3, (table.indexof(self.activity:GetSkinIds(), arg_14_1))), true)

	local var_14_0 = self.paintings
	local var_14_1 = arg_14_3:Find("main/mask/paint")

	if var_0_4[arg_14_1] then
		setAnchoredPosition(var_14_1, {
			x = var_14_1.anchoredPosition.x + var_0_4[arg_14_1]
		})
	end

	local var_14_2 = var_0_5[arg_14_1]

	if var_0_5[arg_14_1] then
		var_14_1.localScale = Vector3.New(var_14_1.localScale.x * var_14_2, var_14_1.localScale.y * var_14_2, var_14_1.localScale.z)
	end

	table.insert(self.paintings, (self._loader:GetPainting(arg_14_2, true, function(arg_15_0, arg_15_1)
		if self.paintings ~= var_14_0 or IsNil(arg_14_3) then
			self._loader:CancelRequest(arg_15_1)

			return
		end

		setParent(arg_15_0, arg_14_3:Find("main/mask/paint/fitter"), false)

		if arg_14_4 then
			arg_14_4()
		end
	end)))

	local var_14_3 = pg.ship_skin_template[arg_14_1].shop_id
	local var_14_4 = pg.shop_template[pg.ship_skin_template[arg_14_1].shop_id] ~= nil

	setActive(arg_14_3:Find("main/price"), pg.shop_template[pg.ship_skin_template[arg_14_1].shop_id] ~= nil)

	if var_14_4 then
		setText(arg_14_3:Find("main/price/Text"), Goods.Create({
			shop_id = var_14_3
		}, Goods.TYPE_SKIN):GetPrice())
	end

	setActive(arg_14_3:Find("main/got"), (getProxy(ShipSkinProxy):hasNonLimitSkin(arg_14_1)))
	onButton(self, arg_14_3, function()
		self:Hide()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.SKINSHOP)
	end, SFX_PANEL)
end

function MainBuySkinGiveGiftTipPage:ClearPaintings()
	self.paintings = {}

	for iter_17_0, iter_17_1 in ipairs(self.paintings or {}) do
		self._loader:CancelRequest(iter_17_1)
	end
end

function MainBuySkinGiveGiftTipPage:StopPaintingLoading()
	if not self.paintingsLoading then
		return
	end

	self.paintingsLoading = false

	pg.UIMgr.GetInstance():LoadingOff()
end

function MainBuySkinGiveGiftTipPage:ClearCarousel()
	if self.cardCarousel then
		self.cardCarousel:Stop()
		self.cardCarousel:ClearPerspective()
	end

	self:ClearPaintings()

	if self.cardCarousel then
		self.cardCarousel:Dispose()

		self.cardCarousel = nil
	end

	self:StopPaintingLoading()
end

function MainBuySkinGiveGiftTipPage:Hide()
	MainBuySkinGiveGiftTipPage.super.Hide(self)
	self:ClearCarousel()
end

function MainBuySkinGiveGiftTipPage:OnDestroy()
	self:ClearCarousel()

	if self.isBlurred then
		pg.UIMgr.GetInstance():UnOverlayPanel(self._tf, pg.UIMgr.GetInstance()._normalUIMain)

		self.isBlurred = false
	end
end

return MainBuySkinGiveGiftTipPage
