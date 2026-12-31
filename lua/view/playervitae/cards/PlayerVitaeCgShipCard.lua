local PlayerVitaeCgShipCard = class("PlayerVitaeCgShipCard", import(".PlayerVitaeEducateBaseCard"))

function PlayerVitaeCgShipCard:Ctor(arg_1_1, arg_1_2)
	PlayerVitaeCgShipCard.super.Ctor(self, arg_1_1, arg_1_2)

	self.paintingTr = arg_1_1:Find("ship_icon/painting")
	self.nameTxt = arg_1_1:Find("detail/name_bg/name_mask/name"):GetComponent("ScrollText")
end

function PlayerVitaeCgShipCard:Flush()
	self:Clear()
	onButton(self, self._tf, function()
		self:emit(PlayerVitaeMediator.ON_SEL_CG_CHAR)
	end, SFX_PANEL)

	local var_2_0 = VirtualCgCharShip.New(getProxy(PlayerProxy):getRawData():GetCgCharacter())
	local var_2_1 = var_2_0:getPrefab()

	self.nameTxt:SetText(var_2_0.name)

	self.ship = var_2_0

	local var_2_2 = "cgpaintingvitaeicon/" .. string.lower(self.ship:getPrefab())

	SplitPackConst.DownloadByLuaArr({
		var_2_2
	}, function()
		LoadSpriteAsync(var_2_2, "", function(arg_5_0)
			if not IsNil(self.paintingTr) then
				self.paintingTr:GetComponent("Image").sprite = arg_5_0
			end
		end)
	end)
end

function PlayerVitaeCgShipCard:Clear()
	if self.ship then
		-- block empty
	end

	removeOnButton(self._tf)
end

return PlayerVitaeCgShipCard
