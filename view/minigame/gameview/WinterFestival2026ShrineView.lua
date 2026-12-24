local WinterFestival2026ShrineView = class("WinterFestival2026ShrineView", import(".WinterFestival2025ShrineView"))

WinterFestival2026ShrineView.SHRINE_SELECT_SHIP_VIEW_CLS = WinterFestival2026ShrineSelectShipView

function WinterFestival2026ShrineView:setUIData()
	local var_1_0 = self._tf:Find("Res")

	self.curBuffSpriteList = {
		getImageSprite(var_1_0:Find("CurBuff1")),
		getImageSprite(var_1_0:Find("CurBuff2")),
		(getImageSprite(var_1_0:Find("CurBuff3")))
	}
	self.shipCardSpriteList = {}

	for iter_1_0 = 1, 7 do
		table.insert(self.shipCardSpriteList, (getImageSprite(var_1_0:Find("ShipCard" .. iter_1_0))))
	end

	self.shipNameSpriteList = {}

	for iter_1_1 = 1, 7 do
		table.insert(self.shipNameSpriteList, (getImageSprite(var_1_0:Find("ShipName" .. iter_1_1))))
	end

	self.shipNameTextList = {
		Ship.getShipName(206071),
		Ship.getShipName(105141),
		Ship.getShipName(702051),
		Ship.getShipName(402101),
		Ship.getShipName(202121),
		Ship.getShipName(802021),
		Ship.getShipName(407011)
	}
	self.curBuffPosStart = 217
	self.curBuffPosEnd = -130

	setText(self._tf:Find("Data/Count2"), i18n("winterwish_20251225_tip1"))
	setText(self._tf:Find("Data/Count/Tip"), i18n("winterwish_20251225_tip2"))

	self.countText = self._tf:Find("Data/Count/Text")
	self.countText2 = self._tf:Find("Data/Count2/BG/Text")
end

return WinterFestival2026ShrineView
