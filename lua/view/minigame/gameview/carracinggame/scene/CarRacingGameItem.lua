local CarRacingGameItem = class("CarRacingGameItem")

CarRacingGameItem.State = {
	hit = 2,
	normal = 1
}

function CarRacingGameItem:Ctor(arg_1_1, arg_1_2, arg_1_3)
	self.id = arg_1_1
	self.config = CarRacingGameConst.OBSTACLE_CONFIG[arg_1_1]
	self.stopTime = self.config.obstacle_car_stop
	self.tf = tf(instantiate(go(arg_1_2:GetItemTpl(arg_1_1))))
	self.spine = self.tf:Find("spine")
	self._onClick = arg_1_3

	onButton(nil, self.spine, function()
		if not self._disposed and self.state == CarRacingGameItem.State.normal and self._onClick then
			self:_onClick()
		end
	end, SFX_CONFIRM)
	self:SetState(CarRacingGameItem.State.normal)
	setActive(self.tf, true)
end

function CarRacingGameItem:getConfig(arg_3_1)
	return self.config[arg_3_1]
end

function CarRacingGameItem:SetParent(arg_4_1)
	setParent(self.tf, arg_4_1)
end

function CarRacingGameItem:SetPosition(arg_5_1)
	self.pos = arg_5_1

	setAnchoredPosition(self.tf, {
		y = 0,
		x = arg_5_1
	})
end

function CarRacingGameItem:SetState(arg_6_1)
	self.state = arg_6_1
end

function CarRacingGameItem:GetState()
	return self.state
end

function CarRacingGameItem:GetID()
	return self.id
end

function CarRacingGameItem:GetPosition()
	return self.tf.anchoredPosition
end

function CarRacingGameItem:GetDistance()
	return self.pos
end

function CarRacingGameItem:GetStopTime()
	return self.stopTime
end

function CarRacingGameItem:GetCarHitAction()
	return self.config.obstacle_car_action or "pia"
end

function CarRacingGameItem:Dispose()
	if self._disposed then
		return
	end

	self._disposed = true
	self._onClick = nil

	removeOnButton(self.tf)
	destroy(self.tf)
end

return CarRacingGameItem
