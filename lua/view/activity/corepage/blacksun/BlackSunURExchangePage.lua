local BlackSunURExchangePage = class("BlackSunURExchangePage", import("view.activity.CorePage.CoreURExchangeTemplatePage"))

function BlackSunURExchangePage:getResource(arg_1_1)
	local var_1_0 = {
		"ui/blacksunurexchangepage_atlas"
	}

	table.insertto(var_1_0, BlackSunURExchangePage.super.getResource(self, arg_1_1))

	return var_1_0
end

function BlackSunURExchangePage:OnInit()
	BlackSunURExchangePage.super.OnInit(self)

	self._btnExchange = self._tf:Find("AD/btn_exchange_on")
	self._btnExchange_off = self._tf:Find("AD/btn_exchange_off")
	self._msgBoxBtnCancel = self._msgBox:Find("msg_box/btn_cancel")
	self._msgBoxBtnConfirm = self._msgBox:Find("msg_box/btn_confirm")
	self._msgBoxLabel = self._msgBox:Find("msg_box/label/text_cn")
	self._msgBoxItem = self._msgBox:Find("msg_box/item/IconTpl")
	self._msgBoxItemName = self._msgBox:Find("msg_box/item/name")
	self._msgBoxItemDesc = self._msgBox:Find("msg_box/item/desc")

	setText(self._msgBoxLabel, i18n("title_info"))
end

function BlackSunURExchangePage:OnFirstFlush()
	BlackSunURExchangePage.super.OnFirstFlush(self)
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
	onButton(self, self._btnHelp, function()
		pg.MsgboxMgr.GetInstance():ShowMsgBox({
			type = MSGBOX_TYPE_HELP,
			helps = i18n("UrExchange_Pt_NPC_help")
		})
	end, SFX_PANEL)
end

function BlackSunURExchangePage:OnUpdateFlush()
	self:UpdateExchangeStatus()
	self.uilist:align(#self.taskConfig)
	self:UpdatePtCount()
	setActive(self._btnExchange:Find("red"), self.canExchange)
	setActive(self._btnExchange, self.canExchange)
	setActive(self._btnExchange_off, not self.canExchange)

	local var_8_0 = math.max(1, self.restExchange)

	GetImageSpriteFromAtlasAsync("ui/blacksunurexchangepage_atlas", "btn_exchange_on_" .. var_8_0, self._btnExchange)
	GetImageSpriteFromAtlasAsync("ui/blacksunurexchangepage_atlas", "btn_exchange_off_" .. var_8_0, self._btnExchange_off)
end

return BlackSunURExchangePage
