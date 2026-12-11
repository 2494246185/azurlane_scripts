local StoreBundleRequestPackage = class("StoreBundleRequestPackage", import(".RequestPackage"))

function StoreBundleRequestPackage:Ctor(arg_1_1, arg_1_2)
	self.path = arg_1_1
	self.onLoaded = arg_1_2
end

function StoreBundleRequestPackage:OnStart(arg_2_1)
	AssetBundleHelper.StoreAssetBundle(self.path, function(arg_3_0)
		arg_2_1(arg_3_0 or nil)
	end)
end

function StoreBundleRequestPackage:OnLoaded()
	return
end

function StoreBundleRequestPackage:OnReturn()
	AssetBundleHelper.UnstoreAssetBundle(self.path, true)
end

return StoreBundleRequestPackage
