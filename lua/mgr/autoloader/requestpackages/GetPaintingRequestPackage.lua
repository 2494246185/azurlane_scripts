local GetPaintingRequestPackage = class("GetPaintingRequestPackage", import(".RequestPackage"))

function GetPaintingRequestPackage:Ctor(arg_1_1, arg_1_2, arg_1_3, arg_1_4)
	self.name = arg_1_1
	self.async = arg_1_2
	self.onLoaded = arg_1_3
	self.prefix = arg_1_4
end

function GetPaintingRequestPackage:OnStart(arg_2_1)
	pg.PoolMgr.GetInstance():GetPoolAsset(HXSet.autoHxShiftPath((self.prefix or "painting/") .. self.name, ""), "", typeof(GameObject), self.async, arg_2_1)
end

function GetPaintingRequestPackage:OnLoaded()
	self.target:SetActive(true)

	if ShipExpressionHelper.DefaultFaceless(self.name) then
		setActive(tf(self.target):Find("face"), true)
	end
end

function GetPaintingRequestPackage:OnReturn()
	setActiveViaLayer(self.target, true)

	local var_4_0 = tf(self.target):Find("face")

	if var_4_0 then
		setActive(var_4_0, false)
	end

	self.target:SetActive(false)
	pg.PoolMgr.GetInstance():ReturnPoolAsset(HXSet.autoHxShiftPath((self.prefix or "painting/") .. self.name, ""), "", self.target)
end

return GetPaintingRequestPackage
