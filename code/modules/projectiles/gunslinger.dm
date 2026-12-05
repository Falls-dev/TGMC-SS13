#define GUNSLINGER_DEPLOY_COST 25
#define GUNSLINGER_BIND_TIME (5 SECONDS)
#define GUNSLINGER_REPAIR_AMOUNT 20
#define GUNSLINGER_RELOAD_AMOUNT 20

/obj/item/gunslinger
	name = "\improper Gunslinger"
	desc = "Инженерная механическая рука со встроенным сборщиком мини-турелей."
	icon = 'icons/obj/items/gunslinger.dmi'
	icon_state = "gunslinger"
	worn_icon_state = "gunslinger"
	worn_icon_list = list(
		slot_l_hand_str = 'icons/mob/inhands/equipment/gunslinger_left.dmi',
		slot_r_hand_str = 'icons/mob/inhands/equipment/gunslinger_right.dmi',
	)
	w_class = WEIGHT_CLASS_NORMAL
	force = 45
	hitsound = 'sound/weapons/genhit2.ogg'
	///The only wearer authorized to command this unit.
	var/mob/living/carbon/human/wearer
	///The deployed unit, if any.
	var/obj/machinery/deployable/mounted/sentry/gunslinger/mini_sentry
	///The folded turret, with its original magazine and remaining integrity.
	var/obj/item/weapon/gun/sentry/mini/gunslinger/packed_sentry
	///The living target whose damaging hits count toward the next critical hit.
	var/datum/weakref/combo_target
	var/combo_hits = 0

/obj/item/gunslinger/examine(mob/user)
	. = ..()
	. += span_notice("Активируйте предмет в руке, чтобы закрепить или снять его. Каждое действие занимает пять секунд. Снятие руки уничтожает развёрнутую турель.")
	. += span_notice("ПКМ по соседней клетке устанавливает мини-турель за одну секунду. Новая турель стоит [GUNSLINGER_DEPLOY_COST] листов металла. ПКМ по своей турели впритык складывает её в руку с оставшимися прочностью и патронами. Повторная установка сложенной турели бесплатна. ПКМ с расстояния или мимо турели уничтожает её со вспышкой.")
	. += span_notice("Удар по своей или дружественной мини-турели тратит один лист на ремонт и пополнение боезапаса. Удар по живой цели вызывает краткое замедление и стаггер на одну секунду.")
	. += span_notice("Третий удар, нанёсший урон одной и той же цели, наносит [initial(force) * 3] базового урона вместо [initial(force)]. После критического удара или при смене цели комбо начинается заново.")

/obj/item/gunslinger/attack_self(mob/user)
	. = ..()
	if(. || user.do_actions || !can_toggle_binding(user))
		return
	user.balloon_alert(user, wearer ? "Снимаете механическую руку..." : "Закрепляете механическую руку...")
	if(!do_after(user, GUNSLINGER_BIND_TIME, NONE, src, BUSY_ICON_BUILD) || QDELETED(src) || !can_toggle_binding(user))
		return
	if(wearer)
		UnregisterSignal(wearer, COMSIG_MOB_CLICK_RIGHT)
		wearer = null
		combo_hits = 0
		REMOVE_TRAIT(src, TRAIT_NODROP, TRAIT_GENERIC)
		item_flags &= ~DELONDROP
		if(mini_sentry)
			destroy_deployed_sentry(user)
		user.balloon_alert(user, "Механическая рука отвязана")
		return TRUE
	wearer = user
	ADD_TRAIT(src, TRAIT_NODROP, TRAIT_GENERIC)
	item_flags |= DELONDROP
	RegisterSignal(wearer, COMSIG_MOB_CLICK_RIGHT, PROC_REF(on_right_click))
	user.balloon_alert(user, "Механическая рука закреплена")
	return TRUE

/obj/item/gunslinger/dropped(mob/user)
	combo_hits = 0
	return ..()

/obj/item/gunslinger/proc/can_toggle_binding(mob/user)
	if(!ishuman(user) || user.get_active_held_item() != src || user.incapacitated(TRUE) || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return FALSE
	if(wearer)
		return wearer == user
	var/obj/item/gunslinger/other = user.get_inactive_held_item()
	if(istype(other) && other.wearer)
		user.balloon_alert(user, "Механическая рука уже установлена")
		return FALSE
	return TRUE

/obj/item/gunslinger/Destroy()
	if(wearer)
		UnregisterSignal(wearer, COMSIG_MOB_CLICK_RIGHT)
	wearer = null
	QDEL_NULL(mini_sentry)
	QDEL_NULL(packed_sentry)
	return ..()

/obj/item/gunslinger/proc/can_operate(mob/user)
	return wearer == user && loc == user && user.get_active_held_item() == src && !user.incapacitated(TRUE) && !user.lying_angle && !HAS_TRAIT(user, TRAIT_HANDS_BLOCKED)

/obj/item/gunslinger/proc/on_right_click(mob/user, atom/target)
	SIGNAL_HANDLER
	if(!can_operate(user) || !isturf(user.loc) || user.in_throw_mode)
		return
	if(LAZYACCESS(user.do_actions, src))
		return COMSIG_MOB_CLICK_HANDLED
	if(mini_sentry)
		if(target == mini_sentry && user.Adjacent(mini_sentry))
			pack_sentry(user)
		else
			destroy_deployed_sentry(user)
	else
		INVOKE_ASYNC(src, PROC_REF(deploy_sentry), user, get_turf(target))
	return COMSIG_MOB_CLICK_HANDLED

/obj/item/gunslinger/proc/deploy_sentry(mob/user, turf/open/site)
	if(user.do_actions || !can_deploy_at(user, site))
		return
	if(QDELETED(packed_sentry) && !spend_metal(user, GUNSLINGER_DEPLOY_COST, check_only = TRUE))
		user.balloon_alert(user, "Нужно [GUNSLINGER_DEPLOY_COST] листов металла")
		return
	user.setDir(get_cardinal_dir(user, site))
	if(!do_after(user, 1 SECONDS, NONE, src, BUSY_ICON_BUILD) || QDELETED(src) || !can_deploy_at(user, site))
		return
	var/obj/item/weapon/gun/sentry/mini/gunslinger/gun = packed_sentry
	if(QDELETED(gun))
		if(!spend_metal(user, GUNSLINGER_DEPLOY_COST))
			user.balloon_alert(user, "Нужно [GUNSLINGER_DEPLOY_COST] листов металла")
			return
		gun = new(null, TRUE)
		gun.fill_gun()
	packed_sentry = null
	mini_sentry = new(site, gun, user, src)
	mini_sentry.setDir(get_cardinal_dir(user, site))
	mini_sentry.update_appearance()
	log_combat(user, mini_sentry, "deployed")

/obj/item/gunslinger/proc/can_deploy_at(mob/user, turf/open/site)
	if(mini_sentry || !can_operate(user) || !isturf(user.loc) || user.in_throw_mode)
		return FALSE
	if(!istype(site) || !site.allow_construction || site == user.loc || !user.Adjacent(site) || LinkBlocked(user.loc, site) || is_blocked_turf(site))
		user.balloon_alert(user, "Здесь нельзя установить турель")
		return FALSE
	for(var/obj/object in site)
		if(object.obj_flags & BLOCKS_CONSTRUCTION)
			user.balloon_alert(user, "Что-то мешает установить турель")
			return FALSE
	for(var/obj/machinery/deployable/mounted/sentry/sentry in urange(1, site))
		user.balloon_alert(user, "Слишком близко к другой турели")
		return FALSE
	return TRUE

/obj/item/gunslinger/proc/pack_sentry(mob/user)
	var/obj/item/weapon/gun/sentry/mini/gunslinger/gun = mini_sentry.get_internal_item()
	if(QDELETED(gun))
		return
	mini_sentry.set_on(FALSE)
	gun.stop_fire()
	gun.obj_integrity = mini_sentry.obj_integrity
	gun.toggle_deployment_flag(FALSE)
	gun.forceMove(src)
	packed_sentry = gun
	log_combat(user, mini_sentry, "packed up")
	QDEL_NULL(mini_sentry)
	user.balloon_alert(user, "Мини-турель сложена")

/obj/item/gunslinger/proc/destroy_deployed_sentry(mob/user)
	var/turf/recall_site = get_turf(mini_sentry)
	log_combat(user, mini_sentry, "destroyed")
	QDEL_NULL(mini_sentry)
	if(recall_site)
		new /obj/effect/temp_visual/explosion(recall_site, 1, LIGHT_COLOR_LAVA, 15)
		playsound(recall_site, 'sound/effects/explosion/micro1.ogg', 40, TRUE, SHORT_SOUND_RANGE)

	user.balloon_alert(user, "Мини-турель уничтожена")

/obj/item/gunslinger/proc/spend_metal(mob/user, cost, check_only = FALSE)
	var/list/stacks = user.get_all_contents_type(/obj/item/stack/sheet/metal)
	var/available = 0
	for(var/obj/item/stack/sheet/metal/stack as anything in stacks)
		available += stack.get_amount()
		if(available >= cost)
			break
	if(available < cost)
		return FALSE
	if(check_only)
		return TRUE
	for(var/obj/item/stack/sheet/metal/stack as anything in stacks)
		var/used = min(cost, stack.get_amount())
		cost -= used
		stack.use(used)
		if(!cost)
			return TRUE

/obj/item/gunslinger/preattack(atom/target, mob/user, params)
	var/obj/machinery/deployable/mounted/sentry/gunslinger/sentry = target
	if(!istype(sentry) || !can_operate(user) || !user.Adjacent(sentry))
		return ..()
	if(sentry != mini_sentry && !sentry.match_iff(user))
		return ..()
	var/obj/item/weapon/gun/gun = sentry.get_internal_item()
	var/obj/item/ammo_magazine/magazine = gun.chamber_items[1]
	var/repair = min(GUNSLINGER_REPAIR_AMOUNT, sentry.max_integrity - sentry.obj_integrity)
	var/refill = min(GUNSLINGER_RELOAD_AMOUNT, gun.max_rounds - gun.rounds)
	user.changeNext_move(CLICK_CD_MELEE)
	user.do_attack_animation(sentry, used_item = src)
	if(repair <= 0 && refill <= 0)
		user.balloon_alert(user, "Турель исправна и заряжена")
		playsound(sentry, 'sound/items/turrets/gunslinger/service_fail.ogg', 35, FALSE, SHORT_SOUND_RANGE)
		return TRUE
	if(!spend_metal(user, 1))
		user.balloon_alert(user, "Нужен лист металла")
		playsound(sentry, 'sound/items/turrets/gunslinger/service_fail.ogg', 35, FALSE, SHORT_SOUND_RANGE)
		return TRUE
	if(repair > 0)
		sentry.repair_damage(repair, user)
	if(refill > 0)
		gun.adjust_current_rounds(magazine, refill)
		if(!gun.in_chamber)
			gun.cycle(after_fire = FALSE)
		gun.update_ammo_count()
	sentry.update_appearance()
	playsound(sentry, pick('sound/items/turrets/gunslinger/service_success1.ogg', 'sound/items/turrets/gunslinger/service_success2.ogg'), 35, FALSE, SHORT_SOUND_RANGE)
	return TRUE

/obj/item/gunslinger/attack(mob/living/target, mob/living/user)
	if(QDELETED(target))
		return FALSE
	if(combo_target?.resolve() != target)
		combo_target = WEAKREF(target)
		combo_hits = 0
	var/critical_hit = combo_hits == 2
	var/normal_force = force
	var/normal_hitsound = hitsound
	if(critical_hit)
		force = normal_force * 3
		hitsound = null
	// A fully blocked hit can still return TRUE, so require an increase in brute damage before applying effects.
	var/previous_brute_loss = target.get_brute_loss()
	. = ..()
	force = normal_force
	hitsound = normal_hitsound
	if(!. || QDELETED(target) || target.get_brute_loss() <= previous_brute_loss)
		return
	combo_hits = critical_hit ? 0 : combo_hits + 1
	if(critical_hit)
		user.balloon_alert(user, "Критический удар!")
		playsound(user, 'sound/items/turrets/gunslinger/critical_hit.ogg', 40, FALSE, SHORT_SOUND_RANGE)
	if(target.stat == DEAD)
		return
	target.Stagger(1 SECONDS)
	target.add_slowdown(1)

/obj/item/weapon/gun/sentry/mini/gunslinger
	name = "боевая мини-турель"
	desc = "Компактная автоматическая турель для механической руки Gunslinger. Ремонтируется и пополняет боезапас за счёт листов металла."
	icon = 'icons/obj/items/gunslinger.dmi'
	icon_state = "combat_mini"
	turret_flags = TURRET_IMMOBILE|TURRET_RADIAL|TURRET_SAFETY
	deployable_item = null
	deploy_flags = DEPLOYED_NO_PICKUP
	reciever_flags = AMMO_RECIEVER_MAGAZINES|AMMO_RECIEVER_AUTO_EJECT_LOCKED
	default_ammo_type = /obj/item/ammo_magazine/minisentry/gunslinger
	allowed_ammo_types = list(/obj/item/ammo_magazine/minisentry/gunslinger)
	max_integrity = 100
	max_shells = 100
	fire_delay = 0.2 SECONDS
	///Radial operation reduces the inherited range by two tiles.
	turret_range = 7

/obj/item/ammo_magazine/minisentry/gunslinger
	name = "встроенный магазин мини-турели"
	max_rounds = 100

/obj/machinery/deployable/mounted/sentry/gunslinger
	density = FALSE
	obj_flags = CAN_BE_HIT|BLOCKS_CONSTRUCTION
	scan_sound_type = null
	target_alert_sound = 'sound/items/turrets/gunslinger/spot.ogg'
	///The prosthesis that built this unit.
	var/obj/item/gunslinger/controller

/obj/machinery/deployable/mounted/sentry/gunslinger/Initialize(mapload, obj/item/weapon/gun/gun, mob/deployer, obj/item/gunslinger/builder)
	. = ..()
	controller = builder
	if(!iff_signal)
		iff_signal = GLOB.faction_to_iff[deployer.faction]
	gun.forceMove(src)
	gun.toggle_deployment_flag(TRUE)
	max_integrity = gun.max_integrity
	obj_integrity = gun.obj_integrity

/obj/machinery/deployable/mounted/sentry/gunslinger/Destroy()
	if(controller?.mini_sentry == src)
		controller.mini_sentry = null
	controller = null
	var/obj/item/weapon/gun/gun = get_internal_item()
	gun?.stop_fire()
	return ..()

/obj/machinery/deployable/mounted/sentry/gunslinger/update_icon_state()
	. = ..()
	var/obj/item/weapon/gun/gun = get_internal_item()
	if(gun && !gun.rounds)
		icon_state = "[default_icon_state]_e[machine_stat & KNOCKED_DOWN ? "_f" : ""]"

/obj/machinery/deployable/mounted/sentry/gunslinger/AltClick(mob/user)
	return

/obj/machinery/deployable/mounted/sentry/gunslinger/attack_hand_alternate(mob/living/user)
	return

/obj/machinery/deployable/mounted/sentry/gunslinger/attackby_alternate(obj/item/item, mob/user, params)
	return

/obj/machinery/deployable/mounted/sentry/gunslinger/reload(mob/user, ammo_magazine)
	return

/obj/machinery/deployable/mounted/sentry/gunslinger/welder_act(mob/living/user, obj/item/item)
	return FALSE

/obj/machinery/deployable/mounted/sentry/gunslinger/interact(mob/user, manual_mode = FALSE)
	return TRUE

#undef GUNSLINGER_DEPLOY_COST
#undef GUNSLINGER_BIND_TIME
#undef GUNSLINGER_REPAIR_AMOUNT
#undef GUNSLINGER_RELOAD_AMOUNT
