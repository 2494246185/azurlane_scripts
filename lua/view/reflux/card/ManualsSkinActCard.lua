local ManualsSkinActCard = class("ManualsSkinActCard")

function ManualsSkinActCard:Ctor(arg_1_1)
	self._go = arg_1_1
	self._tf = arg_1_1.transform
	self.iconTF = self._tf:Find("icon")
	self.maskTF = self._tf:Find("mask")
	self.descTF = self._tf:Find("desc/Text")
	self.tipTF = self._tf:Find("tip")
end

function ManualsSkinActCard:Update(arg_2_1)
	self.data = arg_2_1
	self.config = arg_2_1.config

	setActive(self.maskTF, self.data.isFinishedPlus)
	GetImageSpriteFromAtlasAsync("activitybanner/" .. self.config.banner_route, "", self.iconTF)
	setText(self.descTF, self.config.gametip)
	setText(self.tipTF, self.config.gametip_extra)
end

function ManualsSkinActCard:Dispose()
	return
end

return ManualsSkinActCard
