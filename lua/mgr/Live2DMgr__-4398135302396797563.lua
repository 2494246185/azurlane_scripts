pg = pg or {}
pg.Live2DMgr = singletonClass("Live2DMgr")

function pg.Live2DMgr.GetLoader(arg_1_0)
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function pg.Live2DMgr.Ctor(arg_2_0)
	arg_2_0.loadingDic = {}
	arg_2_0.nameList = {}
end

function pg.Live2DMgr:GetLive2DModelAsync(arg_3_1, arg_3_2)
	table.insert(self.nameList, arg_3_1)

	self.loadingDic[#self.nameList] = self:GetLoader():GetLive2D(arg_3_1, true, arg_3_2)

	return #self.nameList
end

function pg.Live2DMgr:StopLoadingLive2d(arg_4_1)
	assert(self.nameList[arg_4_1])

	if self.loadingDic[arg_4_1] then
		self:GetLoader():CancelRequest(self.loadingDic[arg_4_1])

		self.loadingDic[arg_4_1] = nil
	end
end
