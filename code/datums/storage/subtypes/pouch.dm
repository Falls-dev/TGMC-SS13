/datum/storage/pouch
	max_w_class = WEIGHT_CLASS_SMALL
	storage_slots = 1
	allow_drawing_method = TRUE

/datum/storage/pouch/dedmorozpouch
	max_w_class = 4
	storage_slots = 8

/datum/storage/pouch/dedmorozpouch/New(atom/parent)
	. = ..()
	set_holdable(list(
		/obj/item/reagent_containers/food/snacks/christmas_cookieone,
		/obj/item/reagent_containers/food/snacks/christmas_cookietwo,
		/obj/item/reagent_containers/food/snacks/christmas_cookiethree,
		/obj/item/reagent_containers/food/snacks/christmas_cookiefour,
		/obj/item/reagent_containers/food/snacks/christmas_cookiefive,
		/obj/item/reagent_containers/food/snacks/christmas_cookiesix,
		/obj/item/reagent_containers/food/snacks/christmas_cookieseven,
		/obj/item/reagent_containers/food/drinks/bottle/eggnog,
		/obj/item/reagent_containers/food/snacks/christmas_cookieone/special,
		/obj/item/reagent_containers/food/snacks/christmas_cookietwo/special,
		/obj/item/reagent_containers/food/snacks/christmas_cookiethree/special,
		/obj/item/reagent_containers/food/snacks/christmas_cookiefour/special,
		/obj/item/reagent_containers/food/snacks/christmas_cookiefive/special,
		/obj/item/reagent_containers/food/snacks/christmas_cookiesix/special,
		/obj/item/reagent_containers/food/snacks/christmas_cookieseven/special,
		/obj/item/reagent_containers/food/drinks/bottle/eggnog/special,
	))
