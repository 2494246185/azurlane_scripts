local MainCGCharIcon = class("MainCGCharIcon", import(".MainBaseIcon"))

function MainCGCharIcon:Ctor(arg_1_1)
	MainCGCharIcon.super.Ctor(self, arg_1_1)

	self.iconTr = arg_1_1:Find("icon")
	self.iconImg = self.iconTr:GetComponent(typeof(Image))
end

function MainCGCharIcon:Load(arg_2_1)
	setActive(self.iconTr, true)
	GetImageSpriteFromAtlasAsync("SquareIcon/" .. arg_2_1, "", self.iconTr, true)
end

function MainCGCharIcon:Unload()
	setActive(self.iconTr, false)

	self.iconImg.sprite = nil
end

return MainCGCharIcon
