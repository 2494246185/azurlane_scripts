local CarRacingGameHelper = class("CarRacingGameHelper")

function CarRacingGameHelper:GetTimeHHMM()
	local var_1_0 = math.floor(math.max(self, 0) * 100 + 1e-07)

	return string.format("%02d:%02d:%02d", math.floor(var_1_0 / 6000), math.floor(var_1_0 / 100) % 60, var_1_0 % 100)
end

function CarRacingGameHelper:TimeToScore()
	return math.max(CarRacingGameConst.SCORE_TIME_BASE - math.floor(math.max(self, 0) * 100 + 1e-07), 1)
end

function CarRacingGameHelper:ScoreToTime()
	if not self or self == 0 then
		return 0
	end

	return (CarRacingGameConst.SCORE_TIME_BASE - self) / 100
end

function CarRacingGameHelper.GetBestTime()
	return CarRacingGameHelper.ScoreToTime(getProxy(MiniGameProxy):GetHighScore(CarRacingGameConst.GAME_ID)[1])
end

function CarRacingGameHelper:RandomRange()
	return self[1] + math.random() * (self[2] - self[1])
end

function CarRacingGameHelper:ConfigRandom(arg_6_1)
	return CarRacingGameHelper.RandomRange(self:getConfig(arg_6_1))
end

function CarRacingGameHelper:WeightRandom()
	local var_7_0 = 0

	for iter_7_0, iter_7_1 in ipairs(self) do
		var_7_0 = var_7_0 + iter_7_1[2]
	end

	assert(var_7_0 > 0, "random weights must have a positive total")

	local var_7_1 = math.random() * var_7_0

	for iter_7_2, iter_7_3 in ipairs(self) do
		var_7_1 = var_7_1 - iter_7_3[2]

		if var_7_1 < 0 then
			return iter_7_3[1]
		end
	end
end

function CarRacingGameHelper:GetGridIndex(arg_8_1)
	return math.floor(self / arg_8_1) + 1
end

function CarRacingGameHelper:GetGridPosition(arg_9_1)
	return (self - 0.5) * arg_9_1
end

return CarRacingGameHelper
