local SettingsBasePanel = class("SettingsBasePanel")
local var_0_1 = 0
local var_0_2 = 1
local var_0_3 = 2

function SettingsBasePanel:Ctor(arg_1_1)
	self.parentTF = arg_1_1

	pg.DelegateInfo.New(self)

	self.state = var_0_1
end

function SettingsBasePanel:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function SettingsBasePanel:Init(arg_3_1)
	if self.state == var_0_1 then
		self:Load(arg_3_1)
	else
		arg_3_1()
	end
end

function SettingsBasePanel:IsLoaded()
	return self.state == var_0_3
end

function SettingsBasePanel:Load(arg_5_1)
	self.state = var_0_2

	seriesAsync({
		function(arg_6_0)
			SplitPackConst.DownloadByLuaArr(self:getResource(), arg_6_0)
		end,
		function(arg_7_0)
			self.requestUI = self:GetLoader():GetPrefab("ui/" .. self:GetUIName(), "", true, function(arg_8_0)
				self.state = var_0_3
				self._go = arg_8_0
				self._tf = arg_8_0.transform

				setParent(self._tf, self.parentTF)
				self:InitTitle()
				self:OnInit()
				self:OnUpdate()
				setActive(self._tf, true)
				arg_7_0()
			end)
		end
	}, arg_5_1)
end

function SettingsBasePanel:InitTitle()
	setText(self._tf:Find("title"), self:GetTitle())
	setText(self._tf:Find("title/title_text"), self:GetTitleEn())
end

function SettingsBasePanel:Dispose()
	self.exited = true

	pg.DelegateInfo.Dispose(self)

	if self.requestUI then
		self:GetLoader():CancelRequest(self.requestUI)

		self.requestUI = nil
	end
end

function SettingsBasePanel:GetUIName()
	assert(false, "overwrite me !!!")
end

function SettingsBasePanel:getResource()
	return {
		"ui/" .. self:GetUIName()
	}
end

function SettingsBasePanel:GetTitle()
	assert(false, "overwrite me !!!")
end

function SettingsBasePanel:GetTitleEn()
	assert(false, "overwrite me !!!")
end

function SettingsBasePanel:OnInit()
	return
end

function SettingsBasePanel:OnUpdate()
	return
end

return SettingsBasePanel
