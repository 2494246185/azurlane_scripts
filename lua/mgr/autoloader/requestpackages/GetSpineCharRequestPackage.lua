local GetSpineCharRequestPackage = class("GetSpineCharRequestPackage", import(".RequestPackage"))

function GetSpineCharRequestPackage:Ctor(arg_1_1, arg_1_2, arg_1_3)
	self.name = arg_1_1
	self.async = arg_1_2
	self.onLoaded = arg_1_3
end

function GetSpineCharRequestPackage:OnStart(arg_2_1)
	local var_2_0, var_2_1 = HXSet.autoHxShiftPath("char/" .. self.name, self.name)

	pg.PoolMgr.GetInstance():GetPoolAsset(var_2_0, "", typeof(Object), self.async, arg_2_1)
end

function GetSpineCharRequestPackage:OnLoaded()
	self.data = self.target

	local var_3_0 = self.target

	assert(self.target ~= nil, "Spine角色不存在: " .. self.name)

	local var_3_1 = SpineAnimUI.AnimChar(self.name, var_3_0)

	tf(var_3_1):SetParent(self.root, false)

	local var_3_2 = var_3_1:GetComponent("SkeletonGraphic")

	var_3_2.material = var_3_2.skeletonDataAsset.atlasAssets[0].materials[0]

	setActiveViaLayer(var_3_1, true)

	self.target = var_3_1
end

function GetSpineCharRequestPackage:OnReturn()
	local var_4_0 = self.data or self.target

	if self.data and not IsNil(self.target) then
		local var_4_1 = go(self.target)

		var_4_1.transform.localPosition = Vector3.New(0, 0, 0)
		var_4_1.transform.localScale = Vector3.New(0.5, 0.5, 1)
		var_4_1.transform.localRotation = Quaternion.identity

		PoolUtil.Destroy(var_4_1)
	end

	pg.PoolMgr.GetInstance():ReturnPoolAsset(HXSet.autoHxShiftPath("char/" .. self.name, self.name), "", var_4_0)
end

return GetSpineCharRequestPackage
