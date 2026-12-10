local GetSpineRequestPackage = class("GetSpineRequestPackage", import(".RequestPackage"))

function GetSpineRequestPackage:Ctor(arg_1_1, arg_1_2)
	self.path = "Spine"
	self.name = arg_1_1
	self.onLoaded = arg_1_2
end

function GetSpineRequestPackage:OnStart(arg_2_1)
	self.spineChar = SpineAnimChar.New()

	self.spineChar:SetPaint(self.name)
	self.spineChar:Load(true, arg_2_1)
end

function GetSpineRequestPackage:OnLoaded()
	return
end

function GetSpineRequestPackage:OnReturn()
	self.target:Dispose()
end

return GetSpineRequestPackage
