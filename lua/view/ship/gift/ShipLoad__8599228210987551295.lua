local ShipLoad = class("ShipLoad")

function ShipLoad:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function ShipLoad:Ctor(arg_2_1, arg_2_2, arg_2_3)
	self.meshImageList = {}
	self.meshCallback = arg_2_1
	self.l2dCallback = arg_2_2
	self.spineCallback = arg_2_3
end

function ShipLoad:LoadShip(arg_3_1, arg_3_2, arg_3_3)
	local var_3_0, var_3_1, var_3_2 = self:GetShipPaintingName(arg_3_1)

	if self.spineCallback and MainPaintingView.Live2dIsDownload(var_3_1) and checkABExist(var_3_1) then
		if self.live2dClass then
			self.live2dClass:Dispose()

			self.live2dClass = nil
		end

		self.live2dClass = Live2DPainting.New(Live2DPainting.GenerateData(arg_3_2), function(arg_4_0)
			if self.exit == true then
				return
			end

			self.l2dCallback(arg_4_0)
		end)
	elseif self.l2dCallback and checkABExist(var_3_2) then
		if self.spinePaintingClass then
			self.spinePaintingClass:Dispose()

			self.spinePaintingClass = nil
		end

		self.spinePaintingClass = SpinePainting.New(SpinePainting.GenerateData(arg_3_3), function(arg_5_0)
			if self.exit == true then
				return
			end

			self.spineCallback(arg_5_0)
		end)
	else
		self:LoadMeshShip(arg_3_1, self.meshCallback)
	end
end

function ShipLoad:LoadMeshShip(arg_6_1, arg_6_2)
	local var_6_0 = self:GetShipPaintingName(arg_6_1)

	self.meshImageList[var_6_0] = self:GetLoader():GetPainting(var_6_0, true, arg_6_2)
end

function ShipLoad:ReturnPainting(arg_7_1)
	local var_7_0 = self:GetShipPaintingName(arg_7_1)

	if self.meshImageList[var_7_0] then
		self:GetLoader():CancelRequest(self.meshImageList[var_7_0])

		self.meshImageList[var_7_0] = nil
	end
end

function ShipLoad:GetLive2dClass()
	return self.live2dClass
end

function ShipLoad:GetSpinePaintingClass()
	return self.spinePaintingClass
end

function ShipLoad:GetShipPaintingName(arg_10_1)
	local var_10_0 = getProxy(BayProxy):getShipById(arg_10_1):getPainting()
	local var_10_2 = HXSet.autoHxShiftPath((self:IsHideMeshBg(var_10_0) or nil) and string.format("%s_n", var_10_0))

	return var_10_2, HXSet.autoHxShiftPath(string.format("live2d/%s", var_10_2)), (HXSet.autoHxShiftPath(string.format("spinepainting/%s", var_10_2)))
end

function ShipLoad:IsHideMeshBg(arg_11_1)
	return checkABExist(string.format("painting/%s_n", arg_11_1)) and PlayerPrefs.GetInt(string.format("paint_hide_other_obj_%s", arg_11_1), 0) ~= 0
end

function ShipLoad:ClearShip()
	for iter_12_0, iter_12_1 in pairs(self.meshImageList) do
		self:GetLoader():CancelRequest(iter_12_1)
	end

	self.meshImageList = {}

	if self.live2dClass then
		self.live2dClass:Dispose()

		self.live2dClass = nil
	end

	if self.spinePaintingClass then
		self.spinePaintingClass:Dispose()

		self.spinePaintingClass = nil
	end
end

function ShipLoad:Dispose()
	self.exit = true

	self:ClearShip()
end

return ShipLoad
