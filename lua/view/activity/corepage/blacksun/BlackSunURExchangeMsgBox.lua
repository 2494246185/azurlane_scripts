local BlackSunURExchangeMsgBox = class("BlackSunURExchangeMsgBox", import("view.base.BaseSubView"))

BlackSunURExchangeMsgBox.ACTIVITY_ID = 51217

function BlackSunURExchangeMsgBox:getUIName()
	return "BlackSunURExchangeMsgBox"
end

function BlackSunURExchangeMsgBox:OnLoaded()
	self.tip = findTF(self._tf, "window/bg/tip/text")
	self.btnGo = findTF(self._tf, "window/btnGo")
end

function BlackSunURExchangeMsgBox:OnInit()
	onButton(self, self.btnGo, function()
		self.onClose = nil

		self:Hide()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.ACTIVITY, {
			id = BlackSunURExchangeMsgBox.ACTIVITY_ID
		})
	end, SFX_PANEL)
	onButton(self, self._tf, function()
		self:Hide()
	end, SFX_CANCEL)
	setText(self.tip, i18n("kongxiang_activity_end_prompt"))
end

function BlackSunURExchangeMsgBox:Show(arg_6_1)
	BlackSunURExchangeMsgBox.super.Show(self)

	self.onClose = arg_6_1

	pg.UIMgr.GetInstance():BlurPanel(self._tf)
end

function BlackSunURExchangeMsgBox:Hide()
	if not self:isShowing() then
		return
	end

	pg.UIMgr.GetInstance():UnOverlayPanel(self._tf, self._parentTf)
	BlackSunURExchangeMsgBox.super.Hide(self)

	self.onClose = nil

	if self.onClose then
		self.onClose()
	end
end

function BlackSunURExchangeMsgBox:OnDestroy()
	self.onClose = nil
end

return BlackSunURExchangeMsgBox
