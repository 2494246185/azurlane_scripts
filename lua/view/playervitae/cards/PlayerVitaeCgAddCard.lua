local PlayerVitaeCgAddCard = class("PlayerVitaeCgAddCard", import(".PlayerVitaeEducateBaseCard"))

function PlayerVitaeCgAddCard:Flush()
	onButton(self, self._tf, function()
		self:emit(PlayerVitaeMediator.ON_SEL_CG_CHAR)
	end, SFX_PANEL)
end

function PlayerVitaeCgAddCard:Clear()
	removeOnButton(self._tf)
end

return PlayerVitaeCgAddCard
