ys = ys or {}
ys.Battle.BattleScaleBullet = class("BattleScaleBullet", ys.Battle.BattleBullet)
ys.Battle.BattleScaleBullet.__name = "BattleScaleBullet"

local var_0_0 = ys.Battle.BattleScaleBullet

function ys.Battle.BattleScaleBullet.Ctor(arg_1_0)
	var_0_0.super.Ctor(arg_1_0)
end

function ys.Battle.BattleScaleBullet:TraceLifecycle(arg_2_1, arg_2_2, arg_2_3)
	arg_2_2 = arg_2_2 or self._factory and self._factory:GetSceneMediator()

	local var_2_0 = self._bulletData
	local var_2_1 = self._bulletData and var_2_0:GetUniqueID()
	local var_2_2 = self._bulletData and var_2_0:GetTemplate()
	local var_2_3 = arg_2_2 and arg_2_2._bulletList
	local var_2_4 = arg_2_2 and arg_2_2._dataProxy and (arg_2_2 and arg_2_2._dataProxy):GetBulletList()

	originalPrint(string.format("[ScaleBulletTrace] stage=%s frame=%s uid=%s template=%s view=%s data=%s disposed=%s dataDisposed=%s go=%s goNil=%s tf=%s tfNil=%s temp=%s scene=%s sceneView=%s sceneMatch=%s dataEntry=%s dataMatch=%s", arg_2_1, tostring(Time.frameCount), tostring(var_2_1), tostring(var_2_2 and var_2_2.id), tostring(self), tostring(self._bulletData), tostring(self._disposed), tostring(self._bulletData and var_2_0._disposed), tostring(self._go), tostring(IsNil(self._go)), tostring(self._tf), tostring(IsNil(self._tf)), tostring(self._isTempGO), tostring(arg_2_2), tostring(arg_2_2 and arg_2_2._bulletList and var_2_3[var_2_1]), tostring((arg_2_2 and arg_2_2._bulletList and var_2_3[var_2_1]) == self), tostring(var_2_4 and var_2_4[var_2_1]), tostring(self._bulletData ~= nil and (var_2_4 and var_2_4[var_2_1]) == var_2_0)))

	if arg_2_3 then
		originalPrint(debug.traceback("[ScaleBulletTrace] " .. arg_2_1, 2))
	end
end

function ys.Battle.BattleScaleBullet:AddModel(arg_3_1)
	self:TraceLifecycle("model.begin")
	self:TraceLifecycle("model.end")

	return (var_0_0.super.AddModel(self, arg_3_1))
end

function ys.Battle.BattleScaleBullet:AddTempModel(arg_4_1)
	var_0_0.super.AddTempModel(self, arg_4_1)
	self:TraceLifecycle("temp.ready")
end

function ys.Battle.BattleScaleBullet:Dispose()
	self:TraceLifecycle("dispose.begin", nil, true)
	var_0_0.super.Dispose(self)
	self:TraceLifecycle("dispose.end")
end

function ys.Battle.BattleScaleBullet:Update(arg_6_1)
	var_0_0.super.Update(self, arg_6_1)
	self:updateModelScale()
end

function ys.Battle.BattleScaleBullet:updateModelScale()
	if not self._scaleTraceInvalidLogged and (self._disposed or not self._bulletData or IsNil(self._go) or IsNil(self._tf)) then
		self._scaleTraceInvalidLogged = true

		self:TraceLifecycle("update.invalid", nil, true)
	end

	self._tf.localScale.x = self._bulletData:GetBoxSize().x * 2
	self._tf.localScale = self._tf.localScale
end
