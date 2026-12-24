local UIStrikeAnim = class("UIStrikeAnim", import(".UIAnim"))

UIStrikeAnim.Fields = {
	char = "table",
	aniEvent = "userdata",
	painting = "userdata",
	playing = "boolean",
	transform = "userdata",
	prefab = "string",
	onTrigger = "function",
	onStart = "function",
	onEnd = "function",
	requestPainting = "table",
	skelegraph = "userdata",
	requestLoad = "table",
	shipVO = "table"
}
UIStrikeAnim.EventLoaded = "UIStrikeAnim.EventLoaded"

function UIStrikeAnim:Setup(arg_1_1, arg_1_2)
	self.prefab = arg_1_1
	self.shipVO = arg_1_2
end

function UIStrikeAnim:LoadBack()
	if self.transform and self.painting and self.char and self.char:isComplete() then
		self:Init()
		self:DispatchEvent(UIStrikeAnim.EventLoaded)
	end
end

function UIStrikeAnim:Load()
	if self.requestLoad then
		self:GetLoader():CancelRequest(self.requestLoad)

		self.requestLoad = nil
	end

	self.requestLoad = self:GetLoader():GetPrefab("ui/" .. self.prefab, "", true, function(arg_4_0)
		self.transform = arg_4_0.transform

		self:LoadBack()
	end)

	self:ReloadShip(self.shipVO)
end

function UIStrikeAnim:ReloadShip(arg_5_1)
	self.shipVO = arg_5_1
	self.aniEvent = nil
	self.painting = nil
	self.char = nil

	assert(not self.requestPainting)

	self.requestPainting = self:GetLoader():GetPainting(arg_5_1:getPainting(), true, function(arg_6_0)
		self.painting = arg_6_0

		ShipExpressionHelper.SetExpression(self.painting, arg_5_1:getPainting())
		self:LoadBack()
	end)
	self.char = SpineAnimChar.New()

	self.char:SetPaint(arg_5_1:getPrefab())
	self.char:Load(true, function(arg_7_0)
		self.char = arg_7_0

		self.char:SetLocalScale(Vector3.one)
		self:LoadBack()
	end)
end

function UIStrikeAnim:UnloadShipVO()
	if self.requestPainting then
		self:GetLoader():CancelRequest(self.requestPainting)

		self.requestPainting = nil
	end

	self.char:Dispose()

	self.shipVO = nil
	self.painting = nil
	self.char = nil
end

function UIStrikeAnim:Play(arg_9_1)
	self.playing = true

	function self.onStart(arg_10_0)
		self.char:SetAction("attack", 0)

		self.skelegraph.freeze = true
	end

	function self.onTrigger(arg_11_0)
		self.skelegraph.freeze = false

		self.char:SetActionCallBack(function(arg_12_0)
			if arg_12_0 == "action" then
				-- block empty
			elseif arg_12_0 == "finish" then
				self.skelegraph.freeze = true
			end
		end)
	end

	self.onEnd = arg_9_1

	self:Update()
end

function UIStrikeAnim:Stop()
	self.playing = false

	self:Update()

	if self.skelegraph then
		self.skelegraph.freeze = false
	end

	self:UnloadShipVO()
end

function UIStrikeAnim:Init()
	setActive(self.transform, false)

	local var_14_0 = self.transform:Find("ship")

	setParent(self.painting, self.transform:Find("mask/painting"):Find("fitter"), false)
	self.char:SetParent(var_14_0)
	setActive(var_14_0, false)
	setActive(self.transform:Find("torpedo"), false)

	self.skelegraph = self.char:GetSkeletonGraphic()
	self.aniEvent = self.transform:GetComponent("DftAniEvent")

	self:Update()
end

return UIStrikeAnim
