local HelenaUrExchangeRePage = class("HelenaUrExchangeRePage", import("view.activity.CorePage.CoreURExchangeTemplatePage"))

function HelenaUrExchangeRePage:Ctor(arg_1_1, arg_1_2, arg_1_3)
	HelenaUrExchangeRePage.super.Ctor(self, arg_1_1, arg_1_2, arg_1_3)
	ActivityRemasterUtil.AdapterCoreScene(self, arg_1_1, arg_1_2, arg_1_3)
end

function HelenaUrExchangeRePage:OnInit()
	HelenaUrExchangeRePage.super.OnInit(self)

	self._btnExchange = self._tf:Find("AD/btn_exchange_on")
	self._btnExchange_off = self._tf:Find("AD/btn_exchange_off")
	self._msgBoxBtnCancel = self._msgBox:Find("msg_box/btn_cancel")
	self._msgBoxBtnConfirm = self._msgBox:Find("msg_box/btn_confirm")
	self._msgBoxLabel = self._msgBox:Find("msg_box/label/text_cn")
	self._msgBoxItem = self._msgBox:Find("msg_box/item/IconTpl")
	self._msgBoxItemName = self._msgBox:Find("msg_box/item/name")
	self._msgBoxItemDesc = self._msgBox:Find("msg_box/item/desc")
end

function HelenaUrExchangeRePage:OnFirstFlush()
	HelenaUrExchangeRePage.super.OnFirstFlush(self)
	onButton(self, self._btnExchange, function()
		local var_4_0 = Drop.Create({
			self.curGoods.commodity_type,
			self.curGoods.commodity_id,
			1
		})

		updateDrop(self._msgBoxItem, var_4_0)
		setText(self._msgBoxItemName, var_4_0:getName())
		setText(self._msgBoxItemDesc, var_4_0.desc)
		pg.UIMgr.GetInstance():BlurPanel(self._msgBox)
		setActive(self._msgBox, true)

		self.isMsgBoxShow = true
	end, SFX_PANEL)
	onButton(self, self._btnExchange_off, function()
		setActive(self._ptTip, true)

		self.leantween = LeanTween.delayedCall(1, System.Action(function()
			setActive(self._ptTip, false)
		end)).uniqueId
	end, SFX_PANEL)
end

function HelenaUrExchangeRePage:OnUpdateFlush()
	self:UpdateTime()
	self:UpdateExchangeStatus()
	self.uilist:align(#self.taskConfig)
	self:UpdatePtCount()
	setActive(self._btnExchange:Find("red"), self.canExchange)
	setActive(self._btnExchange, self.canExchange)
	setActive(self._btnExchange_off, not self.canExchange)
end

function HelenaUrExchangeRePage:UpdateTime()
	ActivityRemasterUtil.UpdateTime(self)
end

return HelenaUrExchangeRePage
