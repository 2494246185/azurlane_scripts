local WSMapResource = class("WSMapResource", import("...BaseEntity"))

WSMapResource.Fields = {
	requestDarkFog = "table",
	rtDarkFog = "userdata",
	map = "table",
	requestSairenFog = "table",
	rtSairenFog = "userdata"
}

function WSMapResource:Setup(arg_1_1)
	self.map = arg_1_1
end

function WSMapResource:Dispose()
	self:Clear()
end

function WSMapResource:Load(arg_3_1)
	local var_3_0 = {}

	table.insert(var_3_0, function(arg_4_0)
		self.requestDarkFog = self:GetLoader():GetPrefab("ui/darkfog", "", true, function(arg_5_0)
			setParent(arg_5_0, GameObject.Find("__Pool__").transform)

			self.rtDarkFog = arg_5_0.transform

			setActive(self.rtDarkFog, false)
			arg_4_0()
		end)
	end)
	table.insert(var_3_0, function(arg_6_0)
		self.requestSairenFog = self:GetLoader():GetPrefab("ui/sairenfog", "", true, function(arg_7_0)
			setParent(arg_7_0, GameObject.Find("__Pool__").transform)

			self.rtSairenFog = arg_7_0.transform

			setActive(self.rtSairenFog, false)
			arg_6_0()
		end)
	end)
	parallelAsync(var_3_0, arg_3_1)
end

function WSMapResource:Unload()
	if self.requestDarkFog then
		self:GetLoader():CancelRequest(self.requestDarkFog)

		self.requestDarkFog = nil
	end

	if self.requestSairenFog then
		self:GetLoader():CancelRequest(self.requestSairenFog)

		self.requestSairenFog = nil
	end
end

return WSMapResource
