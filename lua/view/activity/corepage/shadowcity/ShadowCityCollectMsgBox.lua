local ShadowCityCollectMsgBox = class("ShadowCityCollectMsgBox", import("view.activity.CorePage.DOA.DOACoreActivityMsgBox"))

function ShadowCityCollectMsgBox:getUIName()
	return "ShadowCityCollectMsgBox"
end

function ShadowCityCollectMsgBox:OnInit()
	ShadowCityCollectMsgBox.super.OnInit(self)
	setText(self.window:Find("top/title"), i18n("island_get_way"))
end

function ShadowCityCollectMsgBox:Show(arg_3_1)
	ShadowCityCollectMsgBox.super.Show(self, arg_3_1)
	self:setWindowSize(#arg_3_1.skipable_list - 1)
end

function ShadowCityCollectMsgBox:setWindowSize(arg_4_1)
	setSizeDelta(self.window:Find("bg"), Vector2(769, 440 + 50 * arg_4_1))
end

return ShadowCityCollectMsgBox
