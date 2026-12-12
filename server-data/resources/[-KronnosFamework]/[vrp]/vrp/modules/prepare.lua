-- INVENTARIO
vRP.prepare("vRP/inv_deltmpchest", "DELETE FROM vrp_srv_data WHERE `dkey` LIKE '%tmpChest:%'")

-- PORTA MALAS
vRP.prepare("vRP/get_portaMalas","SELECT portamalas FROM vrp_user_vehicles WHERE user_id = @user_id AND vehicle = @vehicle")
vRP.prepare("vRP/update_portaMalas","UPDATE vrp_user_vehicles SET portamalas = @portamalas WHERE user_id = @user_id AND vehicle = @vehicle")
---

