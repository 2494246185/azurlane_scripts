local MainBuySkinGiveGiftMainPage = class("MainBuySkinGiveGiftMainPage", import("view.activity.CorePage.CoreActivityPage"))

function MainBuySkinGiveGiftMainPage:getResource()
	local var_1_0 = MainBuySkinGiveGiftMainPage.super.getResource(self)

	table.insert(var_1_0, "ui/buyskingivegiftactivityui_atlas")

	return var_1_0
end

function MainBuySkinGiveGiftMainPage:OnInit()
	self.bg = self._tf:Find("AD")
	self.progressText = self.bg:Find("tip/Text")
	self.getBtn = self.bg:Find("tip")
	self.getTip = self.bg:Find("tip/red")
	self.got = self.bg:Find("tip/got")
	self.goBtn = self.bg:Find("go")

	local var_2_0 = self.bg:Find("content")

	self.skinList = UIItemList.New(var_2_0, (var_2_0:Find("tpl")))
end

function MainBuySkinGiveGiftMainPage:OnFirstFlush()
	onButton(self, self.getBtn, function()
		self:GetAward()
	end, SFX_CONFIRM)
	onButton(self, self.goBtn, function()
		self:emit(ActivityMediator.GO_CHANGE_SHOP)
	end, SFX_PANEL)
	self.skinList:make(function(arg_6_0, arg_6_1, arg_6_2)
		if arg_6_0 == UIItemList.EventUpdate then
			setActive(arg_6_2:Find("got"), getProxy(ShipSkinProxy):hasNonLimitSkin(self.activity:GetSkinIds()[arg_6_1 + 1]))
		end
	end)
end

function MainBuySkinGiveGiftMainPage:OnUpdateFlush()
	local var_7_0 = self.activity:CanGetAward()
	local var_7_1 = self.activity:IsAwardGot()

	setText(self.progressText, i18n("main_buy_skin_give_gift_tip", self.activity:GetOwnedSkinCount(), (self.activity:GetTargetCount())))
	setActive(self.getTip, var_7_0)
	setActive(self.got, var_7_1)
	setActive(self.goBtn, not var_7_1 and not var_7_0)
	self.skinList:align(#self.activity:GetSkinIds())
end

function MainBuySkinGiveGiftMainPage:GetAward()
	local var_8_0 = getProxy(ActivityProxy):getActivityById(self.activity.id)

	if var_8_0 and var_8_0:CanGetAward() then
		pg.m02:sendNotification(GAME.BUY_SKIN_GIVE_GIFT, {
			activity_id = var_8_0.id
		})
	end
end

return MainBuySkinGiveGiftMainPage
