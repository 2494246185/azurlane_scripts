pg = pg or {}
pg.GuildPaintingMgr = singletonClass("GuildPaintingMgr")

function pg.GuildPaintingMgr.GetLoader(arg_1_0)
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function pg.GuildPaintingMgr.Enter(arg_2_0, arg_2_1)
	arg_2_0._tf = arg_2_1
end

function pg.GuildPaintingMgr:Update(arg_3_1, arg_3_2, arg_3_3)
	if HXSet.isHx() and CUSTOM_HX then
		arg_3_1 = pg.ship_skin_template[107030].painting
		arg_3_3 = true
	end

	self.isShipPainting = arg_3_3

	self:Show()

	if self.name == arg_3_1 then
		return
	end

	self:Clear()

	if self.isShipPainting then
		self:GetLoader():GetPaintingPrefab({
			self._tf,
			arg_3_1,
			"chuanwu"
		}, true, nil)
	else
		self:GetLoader():GetPaintingPrefab({
			self._tf,
			arg_3_1,
			"chuanwu",
			nil,
			"guildpainting/"
		}, true, nil)
	end

	self.name = arg_3_1

	if arg_3_2 then
		self._tf.localPosition = arg_3_2
	end
end

function pg.GuildPaintingMgr:Show()
	if not IsNil(self._tf) then
		setActive(self._tf, true)
	end
end

function pg.GuildPaintingMgr:Hide()
	if not IsNil(self._tf) then
		setActive(self._tf, false)
	end
end

function pg.GuildPaintingMgr:Clear()
	if self.name then
		self:GetLoader():RemoveInst(self._tf)

		self.name = nil
	end
end

function pg.GuildPaintingMgr:Exit()
	self:Clear()
end
