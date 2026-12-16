local CarRacingGameRoad = class("CarRacingGameRoad")

function CarRacingGameRoad:Ctor(arg_1_1, arg_1_2, arg_1_3, arg_1_4)
	self.id = arg_1_2
	self.tf = arg_1_1
	self.tfbg = arg_1_4
	self.car = nil
	self.progress = self.tfbg:Find("progress")
	self.item = self.tf:Find("item")
	self.carStartPos = self.tf:Find("carStartPos")
	self.target = arg_1_3

	setSizeDelta(self.progress, {
		x = arg_1_3
	})
	setSlider(self.progress, 0, self.target, 0)
end

function CarRacingGameRoad:GetRoadId()
	return self.id
end

function CarRacingGameRoad:GetRoadTF()
	return self.tf
end

function CarRacingGameRoad:GetRoadPos()
	return self.tf.localPosition
end

function CarRacingGameRoad:GetCarStartPos()
	return self.carStartPos.localPosition
end

function CarRacingGameRoad:SetRoadCar(arg_6_1)
	self.car = arg_6_1
end

function CarRacingGameRoad:GetItemTF()
	return self.item
end

function CarRacingGameRoad:GetCarItemDistance()
	return self.car:GetPosX() + self.car:GetLunZiDis() - self.item.localPosition.x
end

function CarRacingGameRoad:GetCarWeiBuDistance()
	return self.car:GetPosX() + self.car:GetWeiBuPos().x + self.tf.localPosition.x
end

function CarRacingGameRoad:SetDistance()
	if self.car == nil then
		return
	end

	setSlider(self.progress, 0, self.target, (math.max(0, self.car:GetPosX() + self.car:GetLunZiDis())))
end

function CarRacingGameRoad:Clear()
	self:SetDistance()
end

return CarRacingGameRoad
