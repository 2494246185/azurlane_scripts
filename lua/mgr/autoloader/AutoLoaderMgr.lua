local var_0_0 = singletonClass("AutoLoaderMgr")

pg = pg or {}
pg.AutoLoaderMgr = var_0_0

function var_0_0.Ctor(arg_1_0)
	arg_1_0.loaderDic = {}
end

function var_0_0:Init(arg_2_1)
	print("initializing autoLoader manager...")

	self.baseAutoLoader = self:GetAutoLoader("base")

	existCall(arg_2_1)
end

function var_0_0:GetAutoLoader(arg_3_1, arg_3_2)
	if not arg_3_1 or not self.loaderDic[arg_3_1] then
		arg_3_2 = arg_3_2 or AutoLoader

		local var_3_0 = arg_3_2.New()

		arg_3_1 = arg_3_1 or tostring(var_3_0)
		self.loaderDic[arg_3_1] = var_3_0
	end

	return self.loaderDic[arg_3_1]
end

function var_0_0:ReleaseAutoLoader(arg_4_1)
	if not self.loaderDic[arg_4_1] then
		return
	end

	self.loaderDic[arg_4_1]:Clear()

	self.loaderDic[arg_4_1] = nil
end

function var_0_0:GetBaseLoader()
	return self.baseAutoLoader
end

function var_0_0:Dispose()
	for iter_6_0, iter_6_1 in pairs(self.loaderDic) do
		iter_6_1:Clear()
	end

	self.loaderDic = nil

	self.baseAutoLoader:Clear()

	self.baseAutoLoader = nil
end

return var_0_0
