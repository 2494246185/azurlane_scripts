local BaseSubView = class("BaseSubView", import("view.base.BaseEventLogic"))

BaseSubView.STATES = {
	LOADED = 3,
	DESTROY = 5,
	LOADING = 2,
	INITED = 4,
	NONE = 1
}

function BaseSubView:Ctor(arg_1_1, arg_1_2, arg_1_3)
	BaseSubView.super.Ctor(self, arg_1_2)

	self.contextData = arg_1_3
	self._parentTf = arg_1_1
	self.event = arg_1_2
	self._go = nil
	self._tf = nil
	self._state = BaseSubView.STATES.NONE
	self._funcQueue = {}
end

BaseSubView.InheritFuncs = {
	"getGroupName",
	"Add2Overlay",
	"DelFromOverlay",
	"OverlayPanel",
	"UnOverlayPanel",
	"BlurPanel",
	"TempOverlayPanelPB",
	"TempUnOverlayPanelPB"
}

local function var_0_1(arg_2_0)
	local var_2_0

	if arg_2_0 and arg_2_0.getUIName then
		local var_2_1, var_2_2 = pcall(function()
			return arg_2_0:getUIName()
		end)

		if var_2_1 then
			var_2_0 = var_2_2
		end
	end

	if not noEmptyStr(var_2_0) and arg_2_0 then
		var_2_0 = arg_2_0.__cname
	end

	return tostring(var_2_0 or "Unknown")
end

local function var_0_2(arg_4_0)
	local var_4_0 = string.format("进入界面: BaseSubView - %s", var_0_1(arg_4_0))

	print(var_4_0)

	local var_4_1, var_4_2 = pcall(function()
		ResourceMgr.Inst:WriteMarkedShortPathLog(var_4_0)
	end)

	if not var_4_1 then
		warning(string.format("Write base sub view load log failed: %s", tostring(var_4_2)))
	end
end

function BaseSubView:RegisterView(arg_6_1)
	self.viewComponent = arg_6_1

	for iter_6_0, iter_6_1 in ipairs(BaseSubView.InheritFuncs) do
		self[iter_6_1] = self[iter_6_1] or function(arg_7_0, ...)
			return arg_7_0.viewComponent[iter_6_1](arg_7_0.viewComponent, ...)
		end
	end
end

function BaseSubView:Load(arg_8_1)
	if self._state ~= BaseSubView.STATES.NONE then
		return
	end

	if EDITOR_TOOL then
		var_0_2(self)
	end

	self._state = BaseSubView.STATES.LOADING

	self:setAutoLoaderRegister(true)
	pg.UIMgr.GetInstance():LoadingOn()

	local var_8_0 = {}

	table.insert(var_8_0, function(arg_9_0)
		SplitPackConst.DownloadByLuaArr(self:getResource(self.contextData), arg_9_0)
	end)

	if not arg_8_1 then
		table.insert(var_8_0, function(arg_10_0)
			self._loader:GetPrefab("ui/" .. self:getUIName(), "", true, function(arg_11_0)
				arg_8_1 = arg_11_0

				arg_10_0()
			end)
		end)
	end

	seriesAsync(var_8_0, function()
		self:Loaded(arg_8_1)
		self:Init()
	end)
end

function BaseSubView:Loaded(arg_13_1)
	pg.UIMgr.GetInstance():LoadingOff()

	if self._state ~= BaseSubView.STATES.LOADING then
		return
	end

	self._state = BaseSubView.STATES.LOADED
	self._go = arg_13_1
	self._tf = tf(arg_13_1)

	setActiveViaLayer(self._tf, true)
	pg.DelegateInfo.New(self)

	if self._tf.parent ~= self._parentTf then
		SetParent(self._tf, self._parentTf, false)
	end

	bindComponent(self, self._go)
	self:OnLoaded()
end

function BaseSubView:Init()
	if self._state ~= BaseSubView.STATES.LOADED then
		return
	end

	self._state = BaseSubView.STATES.INITED

	self:OnInit()
	self:HandleFuncQueue()
end

function BaseSubView:Destroy()
	if self._state == BaseSubView.STATES.DESTROY then
		return
	end

	if self._state == BaseSubView.STATES.LOADING then
		pg.UIMgr.GetInstance():LoadingOff()
	end

	self._state = BaseSubView.STATES.DESTROY

	if not self:GetLoaded() then
		return
	end

	pg.DelegateInfo.Dispose(self)
	self:OnDestroy()
	bindComponent(self, self._go, true)
	self:disposeEvent()
	self:cleanManagedTween()

	self._tf = nil
	self._go = nil

	self:setAutoLoaderRegister(false)
end

function BaseSubView:HandleFuncQueue()
	if self._state == BaseSubView.STATES.INITED then
		while #self._funcQueue > 0 do
			local var_16_0 = table.remove(self._funcQueue, 1)

			var_16_0.func(unpackEx(var_16_0.params))
		end
	end
end

function BaseSubView:setAutoLoaderRegister(arg_17_1)
	local var_17_0, var_17_1 = self:loaderInfo()

	if arg_17_1 then
		self._loader = pg.AutoLoaderMgr.GetInstance():GetAutoLoader(var_17_0, var_17_1)
	else
		var_17_0 = var_17_0 or tostring(self._loader)

		pg.AutoLoaderMgr.GetInstance():ReleaseAutoLoader(var_17_0)
	end
end

function BaseSubView:Reset()
	self._state = BaseSubView.STATES.NONE
end

function BaseSubView:ActionInvoke(arg_19_1, ...)
	assert(self[arg_19_1], "func not exist >>>" .. arg_19_1)

	self._funcQueue[#self._funcQueue + 1] = {
		funcName = arg_19_1,
		func = self[arg_19_1],
		params = packEx(self, ...)
	}

	self:HandleFuncQueue()
end

function BaseSubView:ActionInvokeExclusive(arg_20_1, ...)
	while #self._funcQueue > 0 do
		if self._funcQueue[#self._funcQueue].funcName == arg_20_1 then
			table.remove(self._funcQueue, #self._funcQueue)
		end
	end

	self:ActionInvoke(arg_20_1, ...)
end

function BaseSubView:CallbackInvoke(arg_21_1, ...)
	self._funcQueue[#self._funcQueue + 1] = {
		func = arg_21_1,
		params = packEx(...)
	}

	self:HandleFuncQueue()
end

function BaseSubView:ExecuteAction(arg_22_1, ...)
	self:Load()
	self:ActionInvoke(arg_22_1, ...)
end

function BaseSubView:GetLoaded()
	return self._state >= BaseSubView.STATES.LOADED
end

function BaseSubView:CheckState(arg_24_1)
	return self._state == arg_24_1
end

function BaseSubView:Show()
	setActive(self._tf, true)
	self:ShowOrHideResUI(true)
	self:PlayBGM()
end

function BaseSubView:Hide()
	setActive(self._tf, false)
	self:ShowOrHideResUI(false)
	self:StopBgm()
end

function BaseSubView:isShowing()
	return self._tf and isActive(self._tf) or false
end

function BaseSubView:getBGM(arg_28_1)
	return getBgm(arg_28_1 or self.__cname)
end

function BaseSubView:PlayBGM()
	local var_29_0 = self:getBGM()

	if var_29_0 then
		pg.BgmMgr.GetInstance():Push(self.__cname, var_29_0)
	end
end

function BaseSubView:StopBgm()
	pg.BgmMgr.GetInstance():Pop(self.__cname)
end

function BaseSubView:getTpl(arg_31_1, arg_31_2)
	local var_31_0 = (arg_31_2 or self._tf):Find(arg_31_1)

	var_31_0:SetParent(self._tf, false)
	SetActive(var_31_0, false)

	return var_31_0
end

function BaseSubView:getUIName()
	return nil
end

function BaseSubView:loaderInfo()
	return nil, AutoLoader
end

function BaseSubView:getResource()
	return {
		"ui/" .. self:getUIName()
	}
end

function BaseSubView:OnLoaded()
	return
end

function BaseSubView:OnInit()
	return
end

function BaseSubView:OnDestroy()
	return
end

function BaseSubView:ResUISettings()
	return nil
end

function BaseSubView:ShowOrHideResUI(arg_39_1)
	local var_39_0 = self:ResUISettings()

	if not var_39_0 then
		return
	end

	if var_39_0 == true then
		var_39_0 = {
			anim = true,
			showType = PlayerResUI.TYPE_ALL
		}
	end

	local var_39_1 = self:getGroupName()

	if arg_39_1 then
		pg.playerResUI:SetSettings(var_39_1, setmetatable({
			groupName = var_39_1
		}, {
			__index = var_39_0
		}))
	else
		pg.playerResUI:RemoveSettings(var_39_1)
	end
end

return BaseSubView
