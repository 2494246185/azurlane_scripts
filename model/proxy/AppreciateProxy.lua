local AppreciateProxy = class("AppreciateProxy", import(".NetProxy"))

function AppreciateProxy:register()
	self:initData()
	self:checkPicFileState()
	self:checkMusicFileState()
end

function AppreciateProxy:initData()
	self.picManager = BundleWizard.Inst:GetGroupMgr("GALLERY_PIC")
	self.musicManager = BundleWizard.Inst:GetGroupMgr("GALLERY_BGM")
	self.reForVer = PathMgr.MD5Result
	self.galleryPicUnLockIDLIst = {}
	self.galleryPicExistStateTable = {}
	self.galleryPicLikeIDList = {}
	self.musicUnLockIDLIst = {}
	self.musicExistStateTable = {}
	self.musicLikeIDList = {}
	self.mangaReadIDList = {}
	self.mangaLikeIDList = {}
	self.galleryRunData = {
		middleIndex = 1,
		dateValue = GalleryConst.Data_All_Value,
		sortValue = GalleryConst.Sort_Order_Up,
		likeValue = GalleryConst.Filte_Normal_Value,
		bgFilteValue = GalleryConst.Loading_BG_NO_Filte
	}
	self.musicRunData = {
		middleIndex = 1,
		sortValue = MusicCollectionConst.Sort_Order_Up,
		likeValue = MusicCollectionConst.Filte_Normal_Value
	}
end

function AppreciateProxy:checkPicFileState()
	for iter_3_0, iter_3_1 in ipairs(pg.gallery_config.all) do
		local var_3_2 = checkABExist(GalleryConst.PIC_PATH_PREFIX .. pg.gallery_config[iter_3_1].illustration)
		local var_3_3 = GalleryConst.GetGalleryPreviewPicPathByID(iter_3_1)

		var_3_2 = var_3_2 and var_3_3 and checkABExist(var_3_3)
		self.galleryPicExistStateTable[iter_3_1] = var_3_2
	end
end

function AppreciateProxy:checkMusicFileState()
	for iter_4_0, iter_4_1 in ipairs(pg.music_collect_config.all) do
		self.musicExistStateTable[iter_4_1] = checkABExist(MusicCollectionConst.MUSIC_SONG_PATH_PREFIX .. pg.music_collect_config[iter_4_1].music .. ".b")
	end
end

function AppreciateProxy:updatePicFileExistStateTable(arg_5_1, arg_5_2)
	self.galleryPicExistStateTable[arg_5_1] = arg_5_2
end

function AppreciateProxy:updateMusicFileExistStateTable(arg_6_1, arg_6_2)
	self.musicExistStateTable[arg_6_1] = arg_6_2
end

function AppreciateProxy:getPicExistStateByID(arg_7_1)
	if not arg_7_1 then
		assert("不能为空的picID:" .. tostring(arg_7_1))
	end

	return self.galleryPicExistStateTable[arg_7_1]
end

function AppreciateProxy:getMusicExistStateByID(arg_8_1)
	if not arg_8_1 then
		assert("不能为空的musicID:" .. tostring(arg_8_1))
	end

	return self.musicExistStateTable[arg_8_1]
end

function AppreciateProxy:updateGalleryRunData(arg_9_1, arg_9_2, arg_9_3, arg_9_4, arg_9_5)
	self.galleryRunData.dateValue = arg_9_1 and arg_9_1 or self.galleryRunData.dateValue
	self.galleryRunData.sortValue = arg_9_2 and arg_9_2 or self.galleryRunData.sortValue
	self.galleryRunData.middleIndex = arg_9_3 and arg_9_3 or self.galleryRunData.middleIndex
	self.galleryRunData.likeValue = arg_9_4 and arg_9_4 or self.galleryRunData.likeValue
	self.galleryRunData.bgFilteValue = arg_9_5 and arg_9_5 or self.galleryRunData.bgFilteValue
end

function AppreciateProxy:updateMusicRunData(arg_10_1, arg_10_2, arg_10_3)
	self.musicRunData.sortValue = arg_10_1 and arg_10_1 or self.musicRunData.sortValue
	self.musicRunData.middleIndex = arg_10_2 and arg_10_2 or self.musicRunData.middleIndex
	self.musicRunData.likeValue = arg_10_3 and arg_10_3 or self.musicRunData.likeValue
end

function AppreciateProxy:getGalleryRunData(arg_11_1)
	return self.galleryRunData
end

function AppreciateProxy:getMusicRunData(arg_12_1)
	return self.musicRunData
end

function AppreciateProxy:getResultForVer()
	return self.reForVer
end

function AppreciateProxy:clearVer()
	self.reForVer = nil
end

function AppreciateProxy:addPicIDToUnlockList(arg_15_1)
	if table.contains(self.galleryPicUnLockIDLIst, arg_15_1) then
		print("already exist picID:" .. arg_15_1)
	else
		self.galleryPicUnLockIDLIst[#self.galleryPicUnLockIDLIst + 1] = arg_15_1
	end
end

function AppreciateProxy:addMusicIDToUnlockList(arg_16_1)
	if table.contains(self.musicUnLockIDLIst, arg_16_1) then
		print("already exist musicID:" .. arg_16_1)
	else
		self.musicUnLockIDLIst[#self.musicUnLockIDLIst + 1] = arg_16_1
	end
end

function AppreciateProxy:addMangaIDToReadList(arg_17_1)
	if table.contains(self.mangaReadIDList, arg_17_1) then
		print("already exist mangaID:" .. arg_17_1)
	else
		table.insert(self.mangaReadIDList, arg_17_1)
	end
end

function AppreciateProxy:initMangaReadIDList(arg_18_1)
	self.mangaReadIDList = {}

	for iter_18_0, iter_18_1 in ipairs(arg_18_1) do
		for iter_18_2 = 1, 32 do
			if bit.band(iter_18_1, bit.lshift(1, iter_18_2 - 1)) ~= 0 then
				self:addMangaIDToReadList((iter_18_0 - 1) * 32 + iter_18_2)
			end
		end
	end

	MangaConst.setVersionAndNewCount()
end

function AppreciateProxy:getMangaReadIDList()
	return self.mangaReadIDList
end

function AppreciateProxy:addMangaIDToLikeList(arg_20_1)
	if table.contains(self.mangaLikeIDList, arg_20_1) then
		print("already exist mangaID:" .. arg_20_1)
	else
		table.insert(self.mangaLikeIDList, arg_20_1)
	end
end

function AppreciateProxy:removeMangaIDFromLikeList(arg_21_1)
	if table.contains(self.mangaLikeIDList, arg_21_1) then
		table.removebyvalue(self.mangaLikeIDList, arg_21_1, true)
	else
		print("not exist mangaID:" .. arg_21_1)
	end
end

function AppreciateProxy:initMangaLikeIDList(arg_22_1)
	self.mangaLikeIDList = {}

	for iter_22_0, iter_22_1 in ipairs(arg_22_1) do
		for iter_22_2 = 1, 32 do
			if bit.band(iter_22_1, bit.lshift(1, iter_22_2 - 1)) ~= 0 then
				self:addMangaIDToLikeList((iter_22_0 - 1) * 32 + iter_22_2)
			end
		end
	end
end

function AppreciateProxy:getMangaLikeIDList()
	return self.mangaLikeIDList
end

function AppreciateProxy:isPicUnlockedByID(arg_24_1)
	if table.contains(self.galleryPicUnLockIDLIst, arg_24_1) then
		return true
	else
		return false
	end
end

function AppreciateProxy:isMusicUnlockedByID(arg_25_1)
	if table.contains(self.musicUnLockIDLIst, arg_25_1) then
		return true
	else
		return false
	end
end

function AppreciateProxy:addPicIDToLikeList(arg_26_1)
	if table.contains(self.galleryPicLikeIDList, arg_26_1) then
		print("already exist picID:" .. arg_26_1)
	else
		self.galleryPicLikeIDList[#self.galleryPicLikeIDList + 1] = arg_26_1
	end
end

function AppreciateProxy:removePicIDFromLikeList(arg_27_1)
	for iter_27_0, iter_27_1 in ipairs(self.galleryPicLikeIDList) do
		if iter_27_1 == arg_27_1 then
			table.remove(self.galleryPicLikeIDList, iter_27_0)

			return
		end
	end

	print("no exist picID:" .. arg_27_1)
end

function AppreciateProxy:isLikedByPicID(arg_28_1)
	return table.contains(self.galleryPicLikeIDList, arg_28_1)
end

function AppreciateProxy:getGalleryLikeIDList()
	return self.galleryPicLikeIDList
end

function AppreciateProxy:addMusicIDToLikeList(arg_30_1)
	if table.contains(self.musicLikeIDList, arg_30_1) then
		print("already exist picID:" .. arg_30_1)
	else
		self.musicLikeIDList[#self.musicLikeIDList + 1] = arg_30_1
	end
end

function AppreciateProxy:removeMusicIDFromLikeList(arg_31_1)
	for iter_31_0, iter_31_1 in ipairs(self.musicLikeIDList) do
		if iter_31_1 == arg_31_1 then
			table.remove(self.musicLikeIDList, iter_31_0)

			return
		end
	end

	print("no exist musicID:" .. arg_31_1)
end

function AppreciateProxy:isLikedByMusicID(arg_32_1)
	return table.contains(self.musicLikeIDList, arg_32_1)
end

function AppreciateProxy:setMainPlayMusicAlbum(arg_33_1)
	self.mainMarkMusicId = arg_33_1
end

function AppreciateProxy:getMainPlayerAlbumName()
	if not self.mainMarkMusicId or self.mainMarkMusicId == 0 then
		return "none"
	elseif self.mainMarkMusicId == 999 then
		return "favor"
	else
		return pg.music_album[pg.music_collect_config[self.mainMarkMusicId].album_id].album_name
	end
end

function AppreciateProxy:setMusicPlayerLoopType(arg_35_1)
	self.musicPlayerLoopType = arg_35_1
end

local var_0_1 = {
	[0] = "list",
	"random",
	"one"
}

function AppreciateProxy:getMusicPlayerLoopType()
	return var_0_1[self.musicPlayerLoopType]
end

function AppreciateProxy:getAlbumMusicList(arg_37_1)
	if arg_37_1 == "favor" then
		return underscore.to_array(self.musicLikeIDList)
	else
		return underscore.to_array(pg.music_collect_config.get_id_list_by_album_id[(pg.music_album.get_id_list_by_album_name[arg_37_1] or {
			0
		})[1]] or {})
	end
end

function AppreciateProxy:CanPlayMainMusicPlayer()
	local var_38_0 = getProxy(AppreciateProxy):getMainPlayerAlbumName()

	return var_38_0 ~= "none" and #self:getAlbumMusicList(var_38_0) > 0
end

function AppreciateProxy:isGalleryHaveNewRes()
	if PlayerPrefs.GetInt("galleryVersion", 0) < GalleryConst.Version then
		return true
	else
		return false
	end
end

function AppreciateProxy:isMusicHaveNewRes()
	if PlayerPrefs.GetInt("musicVersion", 0) < MusicCollectionConst.Version then
		return true
	else
		return false
	end
end

function AppreciateProxy:isMangaHaveNewRes()
	if PlayerPrefs.GetInt("mangaVersion", 0) < MangaConst.Version then
		return true
	else
		return false
	end
end

return AppreciateProxy
