local WinterFestival2026ShrineSelectShipView = class("WinterFestival2026ShrineSelectShipView", import(".WinterFestival2025ShrineSelectShipView"))

function WinterFestival2026ShrineSelectShipView:setUIData()
	local var_1_0 = self._tf:Find("Res")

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
	self.cardPosList = {
		{
			x = -75.5,
			y = 290
		},
		{
			x = -75.5,
			y = 67.5
		},
		{
			x = -75.5,
			y = -155
		},
		{
			x = -75.5,
			y = -377.5
		},
		{
			x = 82,
			y = 290
		},
		{
			x = 82,
			y = 67.5
		},
		{
			x = 82,
			y = -155
		}
	}
	self.confirmPosList = {
		{
			x = -372,
			y = 15
		},
		{
			x = -75,
			y = 15
		},
		{
			x = 226,
			y = 15
		},
		{
			x = 523,
			y = 15
		},
		{
			x = -224,
			y = -350
		},
		{
			x = 80,
			y = -350
		},
		{
			x = 380,
			y = -350
		}
	}
end

return WinterFestival2026ShrineSelectShipView
