/datum/supply_packs/vehicles
	group = "Vehicles"
	containertype = /obj/structure/closet/crate/weapon

/datum/supply_packs/vehicles/bfg_cannon
	name = "Tank-mounted BFG 9500"
	contains = list(/obj/item/armored_weapon/bfg)
	cost = 1600

/datum/supply_packs/vehicles/bfg_rounds
	name = "Tank BFG antimatter container"
	contains = list(/obj/item/ammo_magazine/tank/bfg)
	cost = 200

/datum/supply_packs/vehicles/ltb_he_shell
	name = "LTB high explosive tank shell"
	contains = list(/obj/item/ammo_magazine/tank/ltb_cannon)
	cost = 50

/datum/supply_packs/vehicles/ltb_apfds_shell
	name = "LTB APFDS tank shell"
	contains = list(/obj/item/ammo_magazine/tank/ltb_cannon/apfds)
	cost = 50

/datum/supply_packs/vehicles/ltaap_rounds
	name = "LTAAP tank magazine"
	contains = list(/obj/item/ammo_magazine/tank/ltaap_chaingun)
	cost = 50

/datum/supply_packs/weapons/ltb_canister_shell
	name = "LTB canister tank shell"
	contains = list(/obj/item/ammo_magazine/tank/ltb_cannon/canister)
	cost = 50

/datum/supply_packs/vehicles/autocannon_ap_rounds
	name = "Bushwhacker Autocannon Armor Piercing ammo box"
	contains = list(/obj/item/ammo_magazine/tank/autocannon)
	cost = 50

/datum/supply_packs/vehicles/autocannon_he_rounds
	name = "Bushwhacker Autocannon High Explosive ammo box"
	contains = list(/obj/item/ammo_magazine/tank/autocannon/high_explosive)
	cost = 50

/datum/supply_packs/vehicles/cupola_rounds
	name = "Cupola tank magazine"
	contains = list(/obj/item/ammo_magazine/tank/secondary_cupola)
	cost = 50

/datum/supply_packs/vehicles/secondary_flamer_tank
	name = "Spray flamer tank"
	contains = list(/obj/item/ammo_magazine/tank/secondary_flamer_tank)
	cost = 50

/datum/supply_packs/vehicles/tank_glauncher
	name = "Tank grenade laucnher magazine"
	contains = list(/obj/item/ammo_magazine/tank/tank_glauncher)
	cost = 50

/datum/supply_packs/vehicles/tow_rocket
	name = "TOW missile"
	contains = list(/obj/item/ammo_magazine/tank/tow_missile)
	cost = 15

/datum/supply_packs/vehicles/microrocket_pod
	name = "Microrocket pod"
	contains = list(/obj/item/ammo_magazine/tank/microrocket_rack)
	cost = 40

/datum/supply_packs/vehicles/motorbike
	name = "All-terrain motorbike"
	cost = 400
	contains = list(/obj/vehicle/ridden/motorbike)
	containertype = null

/datum/supply_packs/vehicles/assault_motorbike
	name = "TerraGov assault motorbike"
	cost = 800
	contains = list(/obj/vehicle/ridden/big_bike)
	containertype = null

/datum/supply_packs/vehicles/sidecar
	name = "Sidecar motorbike upgrade"
	cost = 200
	contains = list(/obj/item/sidecar)

/datum/supply_packs/vehicles/jerrycan
	name = "Jerry can"
	cost = 100
	contains = list(/obj/item/reagent_containers/jerrycan)

/datum/supply_packs/vehicles/droid_combat
	name = "Combat droid with weapon equipped"
	contains = list(/obj/vehicle/unmanned/droid)
	cost = 400
	containertype = null

/datum/supply_packs/vehicles/droid_scout
	name = "Scout droid"
	contains = list(/obj/vehicle/unmanned/droid/scout)
	cost = 300
	containertype = null

/datum/supply_packs/vehicles/droid_powerloader
	name = "Powerloader droid"
	contains = list(/obj/vehicle/unmanned/droid/ripley)
	cost = 300
	containertype = null

/datum/supply_packs/vehicles/droid_weapon
	name = "Droid weapon"
	contains = list(/obj/item/uav_turret/droid)
	cost = 200

/datum/supply_packs/vehicles/tiny_uv
	name = "Tiny unmanned vehicle - Skink"
	contains = list(/obj/item/deployable_vehicle/tiny)
	cost = 50

/datum/supply_packs/vehicles/light_uv
	name = "Light unmanned vehicle - Iguana"
	contains = list(/obj/vehicle/unmanned)
	cost = 250

/datum/supply_packs/vehicles/medium_uv
	name = "Medium unmanned vehicle - Gecko"
	contains = list(/obj/vehicle/unmanned/medium)
	cost = 350

/datum/supply_packs/vehicles/heavy_uv
	name = "Heavy unmanned vehicle - Komodo"
	contains = list(/obj/vehicle/unmanned/heavy)
	cost = 550

/datum/supply_packs/vehicles/uv_cell
	name = "Unmanned vehicle battery"
	contains = list(/obj/item/cell/unmanned_vehicle)
	cost = 150

/datum/supply_packs/vehicles/uv_light_weapon
	name = "Light UV weapon"
	contains = list(/obj/item/uav_turret)
	cost = 100
	containertype = /obj/structure/closet/crate/weapon

/datum/supply_packs/vehicles/uv_heavy_weapon
	name = "Heavy UV weapon"
	contains = list(/obj/item/uav_turret/heavy)
	cost = 150
	containertype = /obj/structure/closet/crate/weapon

/datum/supply_packs/vehicles/uv_claw
	name = "UV Claw module"
	contains = list(/obj/item/uav_turret/claw)
	cost = 50
	containertype = /obj/structure/closet/crate/weapon

/datum/supply_packs/vehicles/uv_light_ammo
	name = "Light UV ammo - 11x35mm"
	contains = list(/obj/item/ammo_magazine/box11x35mm)
	cost = 20
	containertype = /obj/structure/closet/crate/ammo

/datum/supply_packs/vehicles/uv_heavy_ammo
	name = "Heavy UV ammo - 12x40mm"
	contains = list(/obj/item/ammo_magazine/box12x40mm)
	cost = 30
	containertype = /obj/structure/closet/crate/ammo

/datum/supply_packs/vehicles/vehicle_remote
	name = "Vehicle remote"
	contains = list(/obj/item/unmanned_vehicle_remote)
	cost = 10
	containertype = /obj/structure/closet/crate

/datum/supply_packs/vehicles/mounted_hsg
	name = "Dropship mounted HSG-102 heavy smartgun"
	contains = list(/obj/structure/dropship_equipment/shuttle/weapon_holder/machinegun)
	cost = 500

/datum/supply_packs/vehicles/minigun_nest
	name = "Dropship mounted MG-2005 minigun"
	contains = list(/obj/structure/dropship_equipment/shuttle/weapon_holder/minigun)
	cost = 750

/datum/supply_packs/vehicles/mounted_heavy_laser
	name = "Dropship mounted TE-9001 heavy laser"
	contains = list(/obj/structure/dropship_equipment/shuttle/weapon_holder/heavylaser)
	cost = 900

/datum/supply_packs/vehicles/hsg_ammo
	name = "Dropship mounted HSG-102 mounted heavy smartgun ammo"
	contains = list(/obj/item/ammo_magazine/hsg102/hsg_nest)
	cost = 100
	containertype = /obj/structure/closet/crate/ammo

/datum/supply_packs/vehicles/minigun_ammo
	name = "Dropship mounted MG-2005 minigun ammo"
	contains = list(/obj/item/ammo_magazine/heavy_minigun)
	cost = 30
	containertype = /obj/structure/closet/crate/ammo

/datum/supply_packs/vehicles/hl_ammo
	name = "Dropship mounted TE-9001 heavy laser ammo (x3)"
	contains = list(
		/obj/item/cell/lasgun/heavy_laser,
		/obj/item/cell/lasgun/heavy_laser,
		/obj/item/cell/lasgun/heavy_laser,
	)
	cost = 50
	containertype = /obj/structure/closet/crate/ammo

/datum/supply_packs/vehicles/lvrt
	name = "LVRT 'Fallow' Recce Vehicle"
	contains = list(
		/obj/vehicle/sealed/armored/multitile/lvrt,
		/obj/item/pamphlet/tank_crew,
		/obj/item/pamphlet/tank_crew,
		/obj/item/pamphlet/tank_loader,
	)
	cost = 1600
	crash_restricted = TRUE
	containertype = /obj/structure/largecrate/supply

/datum/supply_packs/vehicles/lvrt_sarden
	name = "EM-2600 'SARDEN' Autocannon"
	contains = list(/obj/item/armored_weapon/lvrt_sarden,)
	cost = 300
	crash_restricted = TRUE
	containertype = /obj/structure/closet/crate/weapon

/datum/supply_packs/vehicles/lvrt_cannon
	name = "EM-2500 Low Velocity Cannon"
	contains = list(/obj/item/armored_weapon/lvrt_cannon,)
	cost = 400
	crash_restricted = TRUE
	containertype = /obj/structure/closet/crate/weapon

/datum/supply_packs/vehicles/lvrt_flamer
	name = "EM-2400 Low Impulse Flamer"
	contains = list(/obj/item/armored_weapon/lvrt_flamer,)
	cost = 350
	crash_restricted = TRUE
	containertype = /obj/structure/closet/crate/weapon

/datum/supply_packs/vehicles/lvrt_sarden_ammo
	name = "LVRT SARDEN Autocannon ammo (x2)"
	contains = list(
		/obj/item/ammo_magazine/tank/sarden_clip,
		/obj/item/ammo_magazine/tank/sarden_clip,
	)
	cost = 50
	crash_restricted = TRUE
	containertype = /obj/structure/closet/crate/ammo

/datum/supply_packs/vehicles/lvrt_sarden_ammo_he
	name = "LVRT SARDEN Autocannon HE ammo (x2)"
	contains = list(
		/obj/item/ammo_magazine/tank/sarden_clip/high_explosive,
		/obj/item/ammo_magazine/tank/sarden_clip/high_explosive,
	)
	cost = 50
	crash_restricted = TRUE
	containertype = /obj/structure/closet/crate/ammo

/datum/supply_packs/vehicles/lvrt_cannon_ammo
	name = "EM-2500 HEAT shell (76mm) (x2)"
	contains = list(
		/obj/item/ammo_magazine/tank/lowvel_cannon_recon,
		/obj/item/ammo_magazine/tank/lowvel_cannon_recon,
	)
	cost = 50
	crash_restricted = TRUE
	containertype = /obj/structure/closet/crate/ammo

/datum/supply_packs/vehicles/lvrt_cannon_ammo_he
	name = "EM-2500 HE shell (76mm) (x2)"
	contains = list(
		/obj/item/ammo_magazine/tank/lowvel_cannon_recon/high_explosive,
		/obj/item/ammo_magazine/tank/lowvel_cannon_recon/high_explosive,
	)
	cost = 50
	crash_restricted = TRUE
	containertype = /obj/structure/closet/crate/ammo

/datum/supply_packs/vehicles/lvrt_cannon_ammo_hefa
	name = "EM-2500 HEFA shell (76mm) (x2)"
	contains = list(
		/obj/item/ammo_magazine/tank/lowvel_high_explosive_fragmenting_antipersonnel,
		/obj/item/ammo_magazine/tank/lowvel_high_explosive_fragmenting_antipersonnel,
	)
	cost = 50
	crash_restricted = TRUE
	containertype = /obj/structure/closet/crate/ammo

/datum/supply_packs/vehicles/lvrt_flamer_ammo
	name = "EM-2400 Flamer ammo (x2)"
	contains = list(
		/obj/item/ammo_magazine/tank/lowvel_canister,
		/obj/item/ammo_magazine/tank/lowvel_canister,
	)
	cost = 50
	crash_restricted = TRUE
	containertype = /obj/structure/closet/crate/ammo

/datum/supply_packs/vehicles/logistics_truck
	name = "TransCO Roadmaster Logistics Truck"
	cost = 1200
	contains = list(/obj/vehicle/sealed/armored/multitile/mrap/logi)
	containertype = null

/datum/supply_packs/vehicles/military_truck
	name = "TransCO Roughauler Treaded Military Truck"
	cost = 1500
	contains = list(/obj/vehicle/sealed/armored/multitile/mrap/logi/treads)
	containertype = null

/datum/supply_packs/vehicles/warthog
	name = "M12 LRV 'Warthog'"
	cost = 1200
	contains = list(/obj/vehicle/sealed/armored/multitile/warthog)
	containertype = null
