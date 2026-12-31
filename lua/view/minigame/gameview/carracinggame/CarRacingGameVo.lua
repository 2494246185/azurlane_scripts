local CarRacingGameVo = class("CarRacingGameVo")

function CarRacingGameVo:Ctor()
	self:Prepare()
end

function CarRacingGameVo:Prepare()
	self._elapsedTime = 0
	self._bestTime = nil
	self._completedCarCount = 0
	self._paused = false
	self._settlement = false
	self._tasktime = 0
	self._completedTime = 0
end

function CarRacingGameVo:Step(arg_3_1)
	if self._paused or self._settlement or arg_3_1 <= 0 then
		return
	end

	self._elapsedTime = self._elapsedTime + arg_3_1
end

function CarRacingGameVo:SetFinishTime()
	self._completedTime = self._elapsedTime
end

function CarRacingGameVo:GetFinishTime()
	return self._completedTime
end

function CarRacingGameVo:GetElapsedTime()
	return self._elapsedTime
end

function CarRacingGameVo:SetBestTime(arg_7_1)
	self._bestTime = arg_7_1
end

function CarRacingGameVo:GetBestTime()
	return self._bestTime or 0
end

function CarRacingGameVo:SetPaused(arg_9_1)
	self._paused = arg_9_1
end

function CarRacingGameVo:IsPaused()
	return self._paused
end

function CarRacingGameVo:SetSettlement(arg_11_1)
	self._settlement = arg_11_1
end

function CarRacingGameVo:IsSettlement()
	return self._settlement
end

function CarRacingGameVo:SetTaskShowTime(arg_13_1)
	self._tasktime = arg_13_1
end

function CarRacingGameVo:GetTaskShowTime()
	return self._tasktime
end

function CarRacingGameVo:Clear()
	self:Prepare()
end

return CarRacingGameVo
