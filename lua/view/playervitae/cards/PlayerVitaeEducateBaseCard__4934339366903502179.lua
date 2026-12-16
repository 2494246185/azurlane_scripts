local PlayerVitaeEducateBaseCard = class("PlayerVitaeEducateBaseCard", import("view.base.BaseEventLogic"))

function PlayerVitaeEducateBaseCard:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function PlayerVitaeEducateBaseCard:Ctor(arg_2_1, arg_2_2)
	PlayerVitaeEducateBaseCard.super.Ctor(self, arg_2_2)
	pg.DelegateInfo.New(self)

	self._tf = arg_2_1
	self._go = arg_2_1.gameObject
end

function PlayerVitaeEducateBaseCard:ShowOrHide(arg_3_1)
	setActive(self._tf, arg_3_1)

	if not arg_3_1 then
		self:Clear()
	end
end

function PlayerVitaeEducateBaseCard:Flush()
	return
end

function PlayerVitaeEducateBaseCard:Clear()
	return
end

function PlayerVitaeEducateBaseCard:Dispose()
	pg.DelegateInfo.Dispose(self)
	self:Clear()
end

return PlayerVitaeEducateBaseCard
