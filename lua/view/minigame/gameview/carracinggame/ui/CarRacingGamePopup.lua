local CarRacingGamePopup = class("CarRacingGamePopup")

function CarRacingGamePopup:Ctor(arg_1_1, arg_1_2)
	self._tf = arg_1_1
	self._event = arg_1_2
	self._buttons = {}

	self:Show(false)
end

function CarRacingGamePopup:Show(arg_2_1)
	if arg_2_1 then
		pg.UIMgr.GetInstance():BlurPanel(self._tf)
	elseif self:IsShowing() then
		pg.UIMgr.GetInstance():UnOverlayPanel(self._tf)
	end

	setActive(self._tf, arg_2_1)
end

function CarRacingGamePopup:IsShowing()
	return isActive(self._tf)
end

function CarRacingGamePopup:BindButton(arg_4_1, arg_4_2, arg_4_3)
	local var_4_0 = findTF(self._tf, arg_4_1)

	table.insert(self._buttons, var_4_0)
	onButton(self._event, var_4_0, function()
		if self._disposed or not self:IsShowing() then
			return
		end

		self:Show(false)
		arg_4_2()
	end, arg_4_3 or SFX_CONFIRM)
end

function CarRacingGamePopup:SetEndEvent(arg_6_1)
	self.animator = GetOrAddComponent(self._tf, typeof(DftAniEvent))

	self.animator:SetEndEvent(function()
		arg_6_1()
	end)
end

function CarRacingGamePopup:SetTFText(arg_8_1, arg_8_2)
	setText(self._tf:Find(arg_8_1), arg_8_2)
end

function CarRacingGamePopup:Dispose()
	if self._disposed then
		return
	end

	self._disposed = true
	self.animator = nil

	self:Show(false)

	for iter_9_0, iter_9_1 in ipairs(self._buttons) do
		removeOnButton(iter_9_1)
	end

	self._buttons = {}
	self._event = nil
	self._tf = nil
end

return CarRacingGamePopup
