local GetSpinePaintingRequestPackage = class("GetSpinePaintingRequestPackage", import(".RequestPackage"))

function GetSpinePaintingRequestPackage:Ctor(arg_1_1, arg_1_2, arg_1_3)
	self.name = arg_1_1
	self.async = arg_1_2
	self.onLoaded = arg_1_3
end

function GetSpinePaintingRequestPackage:OnStart(arg_2_1)
	local var_2_0, var_2_1 = HXSet.autoHxShiftPath("spinePainting/" .. self.name, "")

	pg.PoolMgr.GetInstance():GetPoolAsset(var_2_0, var_2_1, typeof(GameObject), self.async, arg_2_1)
end

function GetSpinePaintingRequestPackage:OnLoaded()
	self.target:SetActive(true)
end

function GetSpinePaintingRequestPackage:OnReturn()
	setActiveViaLayer(self.target, true)
	self.target:SetActive(false)

	local var_4_0, var_4_1 = HXSet.autoHxShiftPath("spinePainting/" .. self.name, "")

	pg.PoolMgr.GetInstance():ReturnPoolAsset(var_4_0, var_4_1, self.target)
end

return GetSpinePaintingRequestPackage
