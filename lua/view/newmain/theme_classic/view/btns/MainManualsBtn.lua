local MainManualsBtn = class("MainManualsBtn", import(".MainBaseSpcailActBtn"))

function MainManualsBtn:GetContainer()
	return self.root.parent:Find("link_top/layout")
end

function MainManualsBtn:InShowTime()
	local var_2_0

	if not getProxy(RefluxProxy):isActive() then
		if getProxy(PlayerProxy):getRawData().level < 10 then
			var_2_0 = false

			goto label_2_0
		end
	end

	::label_2_0::

	return true
end

function MainManualsBtn:GetUIName()
	return "MainUIManualsBtn"
end

function MainManualsBtn:OnClick()
	self.event:emit(NewMainMediator.GO_SCENE, SCENE.MANUALS)
end

function MainManualsBtn:OnRegister()
	self.redDotUI = self._tf:Find("tip")

	setActive(self.redDotUI, false)
end

return MainManualsBtn
