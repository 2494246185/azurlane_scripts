local MainManualsSequence = class("MainManualsSequence")

function MainManualsSequence:Execute(arg_1_1)
	if not getProxy(RefluxProxy):isActive() then
		local var_1_0

		if getProxy(PlayerProxy):getRawData().level < 10 then
			var_1_0 = false

			goto label_1_0
		end
	end

	var_1_0 = true

	::label_1_0::

	if var_1_0 and getProxy(RefluxProxy):NeedAutoOpen() then
		getProxy(RefluxProxy):SetAutoPopFlag(true)
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.MANUALS)
	else
		arg_1_1()
	end
end

return MainManualsSequence
