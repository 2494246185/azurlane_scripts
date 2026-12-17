local PlayerVitaeDockyardScene = class("PlayerVitaeDockyardScene", import("view.ship.DockyardScene"))

function PlayerVitaeDockyardScene:SortShips(arg_1_1)
	local var_1_0 = getProxy(PlayerProxy):getRawData().characters
	local var_1_1 = {}

	for iter_1_0, iter_1_1 in ipairs(var_1_0) do
		var_1_1[iter_1_1] = #var_1_0 + 1 - iter_1_0
	end

	table.insert(arg_1_1, 1, function(arg_2_0)
		return arg_2_0:isActivityNpc() and 0 or 1
	end)
	table.insert(arg_1_1, function(arg_3_0)
		return -(var_1_1[arg_3_0.id] or 0)
	end)
	table.sort(self.shipVOs, CompareFuncs(arg_1_1))
end

function PlayerVitaeDockyardScene:init()
	PlayerVitaeDockyardScene.super.init(self)

	self.selectedMarks = {}

	for iter_4_0, iter_4_1 in ipairs(self.contextData.selectedMarks or {}) do
		local var_4_0, var_4_1 = ShipPhantom.UnpackMark(iter_4_1)

		if var_4_1 == 0 then
			table.insert(self.selectedIds, var_4_0)
		else
			table.insert(self.selectedMarks, iter_4_1)
		end
	end

	self.contextData.selectedMarks = nil

	setActive(self.togglePhantom, true)
end

function PlayerVitaeDockyardScene:OnClickPhantom(arg_5_1)
	if arg_5_1.phantomId == 0 then
		self:selectShip(arg_5_1)
	else
		self:selectPhantom(arg_5_1)
	end
end

function PlayerVitaeDockyardScene:selectPhantom(arg_6_1)
	local var_6_0 = arg_6_1:GetShipPhantomMark()
	local var_6_1 = false
	local var_6_2

	for iter_6_0, iter_6_1 in ipairs(self.selectedMarks) do
		if iter_6_1 == var_6_0 then
			var_6_1 = true
			var_6_2 = iter_6_0

			break
		end
	end

	if var_6_1 or self.selectedMax == 1 and self:GetSelectCount() > 0 then
		local var_6_3 = defaultValue(var_6_2, 1)
		local var_6_4, var_6_5 = self.onCancelShip(getProxy(BayProxy):GetShipPhantom(self.selectedMarks[var_6_3]), function()
			if not self.exited then
				return
			end

			self:selectPhantom(arg_6_1)
		end, self.selectedMarks)

		if not var_6_4 then
			if var_6_5 then
				pg.TipsMgr.GetInstance():ShowTips(var_6_5)
			end

			return
		end

		table.remove(self.selectedMarks, var_6_3)
	end

	if not var_6_1 then
		local var_6_6, var_6_7 = self.checkShip(arg_6_1, function()
			if self.exited then
				return
			end

			self:selectPhantom(arg_6_1)
		end, self.selectedMarks)

		if not var_6_6 then
			if var_6_7 then
				pg.TipsMgr.GetInstance():ShowTips(var_6_7)
			end

			return
		end

		if self.selectedMax == 0 or self:GetSelectCount() < self.selectedMax then
			table.insert(self.selectedMarks, var_6_0)
		else
			pg.TipsMgr.GetInstance():ShowTips(i18n("ship_dockyardScene_error_choiseRoleLess", self.selectedMax))

			return
		end
	end

	self:updateSelected()

	if self.contextData.mode == PlayerVitaeDockyardScene.MODE_DESTROY then
		self:updateDestroyRes()
	elseif self.contextData.mode == PlayerVitaeDockyardScene.MODE_MOD then
		self:updateModAttr()
	end

	self:UpdateGuildViewEquipmentsBtn()
end

function PlayerVitaeDockyardScene:GetSelectCount()
	return #self.selectedIds + #self.selectedMarks
end

function PlayerVitaeDockyardScene:GetConfirmSelect()
	local var_10_0 = {}

	for iter_10_0, iter_10_1 in ipairs(self.selectedIds) do
		table.insert(var_10_0, ShipPhantom.PackMark(iter_10_1, 0))
	end

	table.insertto(var_10_0, self.selectedMarks)

	return var_10_0
end

return PlayerVitaeDockyardScene
