local FriendCard = class("FriendCard")

function FriendCard:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function FriendCard:Ctor(arg_2_1)
	pg.DelegateInfo.New(self)

	self.go = arg_2_1
	self.tf = tf(arg_2_1)
	self.nameTF = self.tf:Find("frame/request_info/name_bg/Text"):GetComponent(typeof(Text))
	self.iconTF = self.tf:Find("icon/icon_bg/icon"):GetComponent(typeof(Image))
	self.circle = self.tf:Find("icon/icon_bg/frame")
	self.starList = UIItemList.New(self.tf:Find("icon/icon_bg/stars"), self.tf:Find("icon/icon_bg/stars/star"))
	self.manifestoTF = self.tf:Find("frame/request_content/Text"):GetComponent(typeof(Text))
	self.resumeBtn = self.tf:Find("resume_btn")
end

function FriendCard:update(arg_3_1)
	self:clear()

	self.friendVO = arg_3_1
	self.nameTF.text = arg_3_1.name

	local var_3_1 = Ship.New({
		configId = arg_3_1.icon
	})

	LoadSpriteAsync("qicon/" .. var_3_1:getPrefab(), "", function(arg_4_0)
		self.iconTF.sprite = arg_4_0
	end)

	local var_3_2 = AttireFrame.attireFrameRes(arg_3_1, arg_3_1.id == getProxy(PlayerProxy):getRawData().id, AttireConst.TYPE_ICON_FRAME, arg_3_1.propose)

	self:GetLoader():RegisterInst(self.circle, self:GetLoader():GetPrefab("IconFrame/" .. var_3_2, var_3_2, true, function(arg_5_0)
		arg_5_0.name = var_3_2
		findTF(arg_5_0.transform, "icon"):GetComponent(typeof(Image)).raycastTarget = false

		setParent(arg_5_0, self.circle, false)
	end))
	self.starList:align((var_3_1:getStar()))
end

function FriendCard:clear()
	self:GetLoader():RemoveInst(self.circle)
end

function FriendCard:dispose()
	pg.DelegateInfo.Dispose(self)
	self:clear()
end

return FriendCard
