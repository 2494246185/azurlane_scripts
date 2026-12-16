local CGPaintingCollectionScene = class("CGPaintingCollectionScene", import("..base.BaseUI"))
local var_0_1 = 9

function CGPaintingCollectionScene:getUIName()
	return "CGPaintingCollectionUI"
end

function CGPaintingCollectionScene:getResource()
	local var_2_0 = {}

	for iter_2_0, iter_2_1 in ipairs((CgSkin.GetCgConfigList())) do
		table.insert(var_2_0, "cgpaintingicon/" .. iter_2_1.prefab)
		table.insert(var_2_0, "cgpaintingvitaeicon/" .. iter_2_1.prefab)
	end

	table.insertto(var_2_0, CGPaintingCollectionScene.super.getResource(self))

	return var_2_0
end

function CGPaintingCollectionScene:init()
	self._cgPaintingConfigList = CgSkin.GetCgConfigList()
	self._initGridCount = math.max(#self._cgPaintingConfigList, var_0_1)
end

function CGPaintingCollectionScene:didEnter()
	self._ad = findTF(self._tf, "ad")
	self._emptyTF = findTF(self._ad, "empty")
	self._listTF = findTF(self._ad, "list")
	self._listContent = findTF(self._listTF, "ScoreView/Viewport/Content")
	self._listGridTpl = findTF(self._listContent, "grid_tpl")

	setActive(self._listGridTpl, false)
	setText(findTF(self._ad, "top/title/Text"), i18n("cg_skin_title"))

	self._grids = {}

	for iter_4_0 = 1, self._initGridCount do
		local var_4_0 = cloneTplTo(self._listGridTpl, self._listContent)

		setActive(var_4_0, true)
		table.insert(self._grids, var_4_0)
	end

	onButton(self, findTF(self._ad, "top/closeBtn"), function()
		self:closeView()
	end, SFX_CANCEL)
	onButton(self, findTF(self._ad, "top/homeBtn"), function()
		self:emit(CGPaintingCollectionScene.ON_HOME)
	end, SFX_UI_HOME_SELECT)
	self:updateUI()
end

function CGPaintingCollectionScene:updateUI()
	if 1 == 0 then
		self:setPageEmpty(true)

		return
	else
		self:setPageEmpty(false)
	end

	for iter_7_0 = 1, #self._grids do
		if iter_7_0 <= #self._cgPaintingConfigList then
			self:setGridData(self._grids[iter_7_0], self._cgPaintingConfigList[iter_7_0])
		else
			self:setGridData(self._grids[iter_7_0], nil)
		end
	end
end

function CGPaintingCollectionScene:setGridData(arg_8_1, arg_8_2)
	if not arg_8_1 then
		return
	end

	if not arg_8_2 then
		self:setGridEmpty(arg_8_1, true)

		return
	end

	self:setGridEmpty(arg_8_1, false)

	local var_8_1 = findTF(arg_8_1, "ad/buy")
	local var_8_2 = findTF(arg_8_1, "ad/select")
	local var_8_3 = getProxy(PlayerProxy):getRawData()

	setActive(var_8_1, (arg_8_2.pay_id and arg_8_2.pay_id > 0 or false) and not var_8_3:ExistCgId(arg_8_2.id))
	setActive(var_8_2, var_8_3:ExistCgId(arg_8_2.id))

	if arg_8_2.scene then
		onButton(self, var_8_1, function()
			if CgSkin.GetCgSkinShopInTime(arg_8_2.id) then
				pg.m02:sendNotification(GAME.GO_SCENE, SCENE[arg_8_2.scene[1]], arg_8_2.scene[2])
			else
				pg.TipsMgr.GetInstance():ShowTips(i18n("cg_skin_shop_buy_time_out"))
			end
		end, SFX_CONFIRM)
	end

	onButton(self, var_8_2, function()
		pg.m02:sendNotification(GAME.CHANGE_CG_PAINTING, {
			id = arg_8_2.id
		})
		self:closeView()
	end, SFX_CONFIRM)

	local var_8_4 = findTF(arg_8_1, "ad/cg")

	LoadSpriteAsync("cgpaintingicon/" .. arg_8_2.prefab, "", function(arg_11_0)
		if not IsNil(var_8_4) then
			var_8_4:GetComponent(typeof(Image)).sprite = arg_11_0
		end
	end)

	local var_8_5 = findTF(arg_8_1, "ad/cg/image")
end

function CGPaintingCollectionScene:setGridEmpty(arg_12_1, arg_12_2)
	setActive(findTF(arg_12_1, "ad"), not arg_12_2)
	setActive(findTF(arg_12_1, "empty"), arg_12_2)
end

function CGPaintingCollectionScene:setPageEmpty(arg_13_1)
	setActive(self._emptyTF, arg_13_1)
	setActive(self._listTF, not arg_13_1)
end

function CGPaintingCollectionScene:willExit()
	return
end

return CGPaintingCollectionScene
