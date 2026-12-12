local nationcfg = module("vrp","cfg/nationcfg")

function tvRP.getNearestVehicles(radius)
	local r = {}
	local px,py,pz = table.unpack(GetEntityCoords(PlayerPedId()))

	local vehs = {}
	local it,veh = FindFirstVehicle()
	if veh then
		table.insert(vehs,veh)
	end
	local ok
	repeat
		ok,veh = FindNextVehicle(it)
		if ok and veh then
			table.insert(vehs,veh)
		end
	until not ok
	EndFindVehicle(it)

	for _,veh in pairs(vehs) do
		local x,y,z = table.unpack(GetEntityCoords(veh))
		local distance = Vdist(x,y,z,px,py,pz)
		if distance <= radius then
			r[veh] = distance
		end
	end
	return r
end

function tvRP.getNearestVehicle(radius)
	local veh
	local vehs = tvRP.getNearestVehicles(radius)
	local min = radius+0.0001
	for _veh,dist in pairs(vehs) do
		if dist < min then
			min = dist
			veh = _veh
		end
	end
	return veh 
end

function tvRP.ejectVehicle()
	local ped = PlayerPedId()
	if IsPedSittingInAnyVehicle(ped) then
		TaskLeaveVehicle(ped,GetVehiclePedIsIn(ped),4160)
	end
end

function tvRP.isInVehicle()
	return IsPedSittingInAnyVehicle(PlayerPedId())
end

function tvRP.GetVehicleSeat()
    return GetPedInVehicleSeat(GetVehiclePedIsUsing(PlayerPedId()),-1) == PlayerPedId()
end

function tvRP.vehListHash()
	local ped = PlayerPedId()
	local veh = GetVehiclePedIsUsing(ped)

	if not IsPedInAnyVehicle(ped) then
		veh = GetPlayersLastVehicle()
	end

	if IsEntityAVehicle(veh) then
--		for k,v in pairs(vehs.vehglobal) do
		for i in ipairs(nationcfg.vehList) do
--			if v.hash == GetEntityModel(veh) then
			if nationcfg.vehList[i].hash == GetEntityModel(veh) then
				if nationcfg.vehList then
					return veh,nationcfg.vehList[i].hash,GetVehicleNumberPlateText(veh),nationcfg.vehList
				end
			end
		end
	end
end


-----------------------------------------------------------------------------------------------------------------------------------------
-- VEHLIST
-----------------------------------------------------------------------------------------------------------------------------------------
function tvRP.vehList(radius)
	local ped = PlayerPedId()
	local veh = GetVehiclePedIsUsing(ped)
	if not IsPedInAnyVehicle(ped) then
		veh = tvRP.getNearestVehicle(radius)
	end
	if IsEntityAVehicle(veh) then
		local lock = GetVehicleDoorLockStatus(veh)
		local trunk = GetVehicleDoorAngleRatio(v,5)
		local x,y,z = table.unpack(GetEntityCoords(ped))
--		for k,v in pairs(vehList) do
		for i in ipairs(nationcfg.vehList) do
--			if v.hash == GetEntityModel(veh) then
			if nationcfg.vehList[i].hash == GetEntityModel(veh) then
--				if v.name then
				if nationcfg.vehList[i].name then
					local tuning = { GetNumVehicleMods(veh,13),GetNumVehicleMods(veh,12),GetNumVehicleMods(veh,15),GetNumVehicleMods(veh,11),GetNumVehicleMods(veh,16) }
--					return veh,VehToNet(veh),GetVehicleNumberPlateText(veh),v.name,lock,v.banned,trunk,GetDisplayNameFromVehicleModel(v.name),GetStreetNameFromHashKey(GetStreetNameAtCoord(x,y,z)),tuning
					return veh,VehToNet(veh),GetVehicleNumberPlateText(veh),nationcfg.vehList[i].name,lock,nationcfg.vehList[i].banned,trunk,GetDisplayNameFromVehicleModel(nationcfg.vehList[i].name),GetStreetNameFromHashKey(GetStreetNameAtCoord(x,y,z)),tuning,nationcfg.vehList[i].capacidade
				end
			end
		end
	end
end

function tvRP.getCar(vehicle)
	for k,v in pairs(nationcfg.vehList) do
		if vehicle == v.modelo then 
			return v.modelo,v.price,v.capacidade,v.hash,v.name,v.banido,v.vendivel
		end
	end
end

function tvRP.ModelName(radius)
	local veh = tvRP.getNearestVehicle(radius)
	if IsEntityAVehicle(veh) then
		local lock = GetVehicleDoorLockStatus(veh) >= 2
		local x,y,z = table.unpack(GetEntityCoords(PlayerPedId()))
		for k,v in pairs(nationcfg.vehList) do
			if v.hash == GetEntityModel(veh) then
				if v.name then
					return GetVehicleNumberPlateText(veh),v.name,VehToNet(veh),v.capacidade,parseInt(v.price),lock,GetDisplayNameFromVehicleModel(v.name),GetStreetNameFromHashKey(GetStreetNameAtCoord(x,y,z))
				end
			end
		end
	end
end


