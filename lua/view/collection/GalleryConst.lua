GalleryConst = {}

local var_0_0 = GalleryConst

GalleryConst.Version = 3
GalleryConst.AutoScrollIndex = 41
GalleryConst.NewCount = 15
GalleryConst.Sort_Order_Up = 0
GalleryConst.Sort_Order_Down = 1
GalleryConst.Filte_Normal_Value = 0
GalleryConst.Filte_Like_Value = 1
GalleryConst.Filte_Set_Normal_Value = 0
GalleryConst.Filte_Set_Value = 1
GalleryConst.CARD_PATH_PREFIX = "gallerypic/"
GalleryConst.PIC_PATH_PREFIX = "gallerypic/"
GalleryConst.DROP_ICON_PATH = "Props/guochangtu"

function GalleryConst.GetGalleryPicPathByID(arg_1_0)
	if not pg.gallery_config[arg_1_0] then
		return nil
	end

	return var_0_0.PIC_PATH_PREFIX .. pg.gallery_config[arg_1_0].illustration
end

function GalleryConst.GetGalleryPreviewPicPathByID(arg_2_0)
	if not pg.gallery_config[arg_2_0] then
		return nil
	end

	return var_0_0.CARD_PATH_PREFIX .. pg.gallery_config[arg_2_0].illustration .. "_t"
end

function GalleryConst.isGalleryLikeByID(arg_3_0)
	return table.contains(getProxy(AppreciateProxy):getGalleryLikeIDList(), arg_3_0)
end

GalleryConst.GainBy = {
	Default = 1,
	Drop = 2
}
GalleryConst.LockType = {
	Hide = 1,
	Lock = 2
}

function GalleryConst.isUnlocked(arg_4_0)
	if not pg.gallery_config[arg_4_0] then
		return false
	end

	if pg.gallery_config[arg_4_0].gain_by == var_0_0.GainBy.Default then
		return true
	end

	return getProxy(AppreciateProxy):isPicUnlockedByID(arg_4_0)
end

function GalleryConst.isHidden(arg_5_0)
	local var_5_0 = pg.gallery_config[arg_5_0]

	if not pg.gallery_config[arg_5_0] then
		return true
	end

	return not var_0_0.isUnlocked(arg_5_0) and var_5_0.lock_type == var_0_0.LockType.Hide
end

function GalleryConst.isLocked(arg_6_0)
	local var_6_0 = pg.gallery_config[arg_6_0]

	if not pg.gallery_config[arg_6_0] then
		return false
	end

	return not var_0_0.isUnlocked(arg_6_0) and var_6_0.lock_type == var_0_0.LockType.Lock
end

function GalleryConst.getName(arg_7_0)
	return (pg.gallery_config[arg_7_0] or nil) and (pg.gallery_config[arg_7_0].name or "")
end

function GalleryConst.getLockTip(arg_8_0)
	return (pg.gallery_config[arg_8_0] or nil) and (pg.gallery_config[arg_8_0].illustrate or "")
end

function GalleryConst.filterUnlockedPicIDList(arg_9_0)
	local var_9_0 = {}

	if arg_9_0 and type(arg_9_0) == "table" then
		for iter_9_0, iter_9_1 in ipairs(arg_9_0) do
			if var_0_0.isUnlocked(iter_9_1) then
				table.insert(var_9_0, iter_9_1)
			end
		end
	end

	return var_9_0
end

function GalleryConst:UpdateCardLockState(arg_10_1, arg_10_2)
	local var_10_0 = var_0_0.isLocked(arg_10_1)
	local var_10_1 = self:Find(arg_10_2)

	if IsNil(var_10_1) then
		return
	end

	setActive(var_10_1, var_10_0)

	if not var_10_0 then
		return
	end

	local var_10_2 = var_10_1:Find("TextUnlockTip")

	if not IsNil(var_10_2) then
		setText(var_10_2, var_0_0.getName(arg_10_1))
	end
end

function GalleryConst.CheckLockTip(arg_11_0)
	if not var_0_0.isLocked(arg_11_0) then
		return false
	end

	local var_11_0 = var_0_0.getLockTip(arg_11_0)

	if noEmptyStr(var_11_0) then
		pg.TipsMgr.GetInstance():ShowTips(var_11_0)
	end

	return true
end

return GalleryConst
