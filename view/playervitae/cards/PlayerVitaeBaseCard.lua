local PlayerVitaeBaseCard = class("PlayerVitaeBaseCard")
local var_0_1 = 160
local var_0_2 = 25

function PlayerVitaeBaseCard:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function PlayerVitaeBaseCard:Ctor(arg_2_1, arg_2_2)
	self.event = arg_2_2

	pg.DelegateInfo.New(self)
	self:Init(arg_2_1)
end

function PlayerVitaeBaseCard:Init(arg_3_1)
	self._go = arg_3_1
	self._tf = arg_3_1.transform
	self.width = self._tf.sizeDelta.x
	self.mask = self._tf:Find("mask")

	self:OnInit()
end

function PlayerVitaeBaseCard:UpdatePosition(arg_4_1)
	self._tf.anchoredPosition3D = Vector3(var_0_1 + (self.width + var_0_2) * (arg_4_1 - 1), 0, 0)

	self._tf:SetSiblingIndex(arg_4_1 - 1)
end

function PlayerVitaeBaseCard:Update(arg_5_1, arg_5_2, arg_5_3, arg_5_4, arg_5_5)
	self:OnUpdate(arg_5_1, arg_5_2, arg_5_3, arg_5_4, arg_5_5)
	self:UpdatePosition(arg_5_1)
end

function PlayerVitaeBaseCard:Enable()
	setActive(self._tf, true)
end

function PlayerVitaeBaseCard:Disable()
	setActive(self._tf, false)
end

function PlayerVitaeBaseCard:Clone()
	return _G[self.__cname].New(cloneTplTo(self._go, self._go.parent), self.event)
end

function PlayerVitaeBaseCard:emit(...)
	if self.event then
		self.event:emit(...)
	end
end

function PlayerVitaeBaseCard:Dispose()
	pg.DelegateInfo.Dispose(self)
	self:OnDispose()
end

function PlayerVitaeBaseCard:OnInit()
	return
end

function PlayerVitaeBaseCard:OnUpdate(arg_12_1, arg_12_2, arg_12_3, arg_12_4, arg_12_5)
	return
end

function PlayerVitaeBaseCard:OnDispose()
	return
end

return PlayerVitaeBaseCard
