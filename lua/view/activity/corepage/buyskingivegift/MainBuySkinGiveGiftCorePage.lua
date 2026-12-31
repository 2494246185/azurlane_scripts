local MainBuySkinGiveGiftCorePage = class("MainBuySkinGiveGiftCorePage", import("view.activity.CorePage.CoreActivityMainScene"))

MainBuySkinGiveGiftCorePage.optionsPath = {
	"adapt/TopPage/top/btn_home"
}

function MainBuySkinGiveGiftCorePage:getUIName()
	return "MainBuySkinGiveGiftCorePage"
end

function MainBuySkinGiveGiftCorePage:init()
	MainBuySkinGiveGiftCorePage.super.init(self)

	self.btnBack = self._tf:Find("adapt/TopPage/top/btn_back")
end

function MainBuySkinGiveGiftCorePage:OnToggleUpdate(arg_3_1, arg_3_2)
	self:OnToggleName(arg_3_1, arg_3_2)
end

return MainBuySkinGiveGiftCorePage
