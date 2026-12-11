local GetPrefabRequestPackage = class("GetPrefabRequestPackage", import(".RequestPackage"))

function GetPrefabRequestPackage:Ctor(arg_1_1, arg_1_2, arg_1_3, arg_1_4)
	self.path = arg_1_1
	self.name = arg_1_2
	self.async = arg_1_3
	self.onLoaded = arg_1_4
end

function GetPrefabRequestPackage:OnStart(arg_2_1)
	self.path, self.name = HXSet.autoHxShiftPath(self.path, self.name)

	pg.PoolMgr.GetInstance():GetPoolAsset(self.path, self.name, typeof(GameObject), self.async, arg_2_1)
end

function GetPrefabRequestPackage:OnLoaded()
	if string.find(self.path, "emoji/") == 1 then
		local var_3_0 = self.target:GetComponent(typeof(CriManaEffectUI))

		if var_3_0 then
			var_3_0:Pause(false)
		end
	end
end

function GetPrefabRequestPackage:OnReturn()
	if string.find(self.path, "emoji/") == 1 then
		local var_4_0 = self.target:GetComponent(typeof(CriManaEffectUI))

		if var_4_0 then
			var_4_0:Pause(true)
		end
	end

	pg.PoolMgr.GetInstance():ReturnPoolAsset(self.path, self.name, self.target)
end

return GetPrefabRequestPackage
