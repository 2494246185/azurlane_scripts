local GetPaintingPrefabRequestPackage = class("GetPaintingPrefabRequestPackage", import(".RequestPackage"))

function GetPaintingPrefabRequestPackage:Ctor(arg_1_1, arg_1_2, arg_1_3)
	self.args = arg_1_1
	self.async = arg_1_2
	self.onLoaded = arg_1_3
end

function GetPaintingPrefabRequestPackage:OnStart(arg_2_1)
	local var_2_0, var_2_1, var_2_2, var_2_3, var_2_4, var_2_5 = unpack(self.args, 1, 6)
	local var_2_6, var_2_7, var_2_8, var_2_9 = checkPaintingPrefab(var_2_0, var_2_1, var_2_2, var_2_3, var_2_4)

	PaintingShiftTransform(var_2_6, var_2_2, var_2_5)

	self.path = HXSet.autoHxShiftPath(var_2_9 .. var_2_7, "")
	self.args = packEx(var_2_6, var_2_8)

	pg.PoolMgr.GetInstance():GetPoolAsset(self.path, "", typeof(GameObject), self.async, arg_2_1)
end

function GetPaintingPrefabRequestPackage:OnLoaded()
	self.target:SetActive(true)

	if ShipExpressionHelper.DefaultFaceless(self.name) then
		setActive(tf(self.target):Find("face"), true)
	end

	local var_3_0 = self.target
	local var_3_1, var_3_2 = unpackEx(self.args)

	onLoadedPaintingPrefab(var_3_0, var_3_1, var_3_2)
end

function GetPaintingPrefabRequestPackage:OnReturn()
	local var_4_0 = findTF(self.target, "Touch")

	if not IsNil(var_4_0) then
		eachChild(var_4_0, function(arg_5_0)
			if not IsNil((arg_5_0:GetComponent(typeof(Button)))) then
				removeOnButton(arg_5_0)
			end
		end)
	end

	local var_4_1 = self.target

	setActiveViaLayer(self.target, true)

	local var_4_2 = tf(var_4_1):Find("face")

	if var_4_2 then
		setActive(var_4_2, false)
	end

	var_4_1:SetActive(false)
	pg.PoolMgr.GetInstance():ReturnPoolAsset(self.path, "", var_4_1)
end

return GetPaintingPrefabRequestPackage
