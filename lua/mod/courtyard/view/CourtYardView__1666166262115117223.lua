local CourtYardBaseView = class("CourtYardBaseView")

function CourtYardBaseView:Ctor(arg_1_1, arg_1_2)
	self.name = arg_1_1
	self.storey = arg_1_2

	self:Init()
end

function CourtYardBaseView:Init()
	self.isInit = false

	local var_2_0 = self:GetStoreyModule()
	local var_2_1

	seriesAsync({
		function(arg_3_0)
			self:LoadUI(var_2_0.__cname, function(arg_4_0)
				var_2_1 = arg_4_0

				arg_3_0()
			end)
		end,
		function(arg_5_0)
			self:InitObjPool(arg_5_0)
		end,
		function(arg_6_0)
			onNextTick(arg_6_0)
		end
	}, function()
		self.storeyModule = var_2_0.New(self.storey, var_2_1)
		self.isInit = true
	end)
end

function CourtYardBaseView:IsInit()
	return self.isInit == true
end

function CourtYardBaseView:LoadUI(arg_9_1, arg_9_2)
	self.resName = arg_9_1

	LoadAnyAsync("UI/" .. self.resName, "", nil, function(arg_10_0)
		setParent(arg_10_0, self.storey:GetStyle() == CourtYardConst.STYLE_PREVIEW and pg.UIMgr.GetInstance().OverlayMain:Find("BackYardInterActionPreview(Clone)/frame/view") or pg.UIMgr.GetInstance().UIMain:Find(self.name .. "(Clone)"))

		self._go = arg_10_0

		arg_10_0.transform:SetSiblingIndex(1)
		setActive(arg_10_0, true)

		self.poolRoot = arg_10_0.transform:Find("root")

		arg_9_2(arg_10_0)
	end)
end

function CourtYardBaseView:GetRect()
	assert(self.storeyModule)

	return self.storeyModule.rectTF
end

function CourtYardBaseView:GetStoreyModule()
	return ({
		[CourtYardConst.STYLE_INNER] = CourtYardStoreyModule,
		[CourtYardConst.STYLE_OUTSIDE] = CourtYardOutStoreyModule,
		[CourtYardConst.STYLE_FEAST] = CourtYardFeastStoreyModule,
		[CourtYardConst.STYLE_PREVIEW] = CourtYardStoreyPreviewModule,
		[CourtYardConst.STYLE_REVERSE_PACMAN] = CourtYardReversePacmanStoreyModule
	})[self.storey:GetStyle()]
end

function CourtYardBaseView:InitObjPool(arg_13_1)
	local var_13_0 = ({
		[CourtYardConst.STYLE_INNER] = CourtYardPoolMgr,
		[CourtYardConst.STYLE_OUTSIDE] = CourtYardPoolMgr,
		[CourtYardConst.STYLE_FEAST] = CourtYardFeastPoolMgr,
		[CourtYardConst.STYLE_PREVIEW] = CourtYardPoolMgr,
		[CourtYardConst.STYLE_REVERSE_PACMAN] = CourtYardReversePacmanPoolMgr
	})[self.storey:GetStyle()].New()

	var_13_0:Init(self.poolRoot, arg_13_1)

	self.poolMgr = var_13_0
end

function CourtYardBaseView:GetCurrStorey()
	return self.storeyModule
end

function CourtYardBaseView:Dispose()
	if self.storeyModule then
		self.storeyModule:Dispose()

		self.storeyModule = nil
	end

	self.storey = nil

	self.poolMgr:Dispose()

	self.poolMgr = nil
end

return CourtYardBaseView
