GLOBAL_LIST_EMPTY(building_exteriors)

/// Paint only the lowest storey, including walls. -1 finds the highest solid floor.
/area/var/exterior_levels = 0
/// Optional boundary between touching buildings. Unnamed rooms join by default.
/area/var/exterior_group
/// Only used by areas with exterior detection enabled. Zero disables collapse.
/area/var/roof_support_range = 4

/area/building_exterior
	name = "Building interior"
	icon_state = "blue"
	outside = FALSE
	ceiling = CEILING_METAL
	exterior_levels = -1

/// Keep the existing map path; all areas now inherit the same support range.
/area/building_exterior/structural

/// Join enabled ground-floor rooms for projection only. Never change turf.loc.
/area/proc/detect_exteriors(list/seen)
	for(var/turf/start AS in get_turfs_from_all_zlevels())
		if(seen[start] || !GET_TURF_ABOVE(start))
			continue
		var/list/region = list(start)
		seen[start] = TRUE
		var/left = start.x
		var/bottom = start.y
		var/right = left
		var/top = bottom
		var/has_landmark = FALSE
		var/height = 0
		var/span = 0
		var/index = 1
		while(index <= length(region))
			var/turf/tile = region[index++]
			left = min(left, tile.x)
			right = max(right, tile.x)
			bottom = min(bottom, tile.y)
			top = max(top, tile.y)
			for(var/obj/effect/landmark/building_exterior/marker in tile)
				// An irregular footprint's bounding corner can be in a different building.
				if(!marker.footprint_mask || marker.footprint_mask[tile])
					has_landmark = TRUE
			var/area/room = tile.loc
			// A single projection has one roof height and support span. Resolve
			// both independently of which room the loader encountered first.
			span = max(span, room.roof_support_range)
			if(room.exterior_levels > 0)
				height = max(height, room.exterior_levels)
			else
				var/turf/column = GET_TURF_ABOVE(tile)
				while(column && !isgroundlessturf(column))
					height = max(height, column.z - start.z)
					column = GET_TURF_ABOVE(column)
			for(var/direction in GLOB.cardinals)
				var/turf/neighbor = get_step(tile, direction)
				if(!neighbor || seen[neighbor])
					continue
				var/area/adjacent_room = neighbor.loc
				if(!adjacent_room.exterior_levels || adjacent_room.exterior_group != exterior_group)
					continue
				seen[neighbor] = TRUE
				region += neighbor
		if(!height || has_landmark)
			continue
		var/turf/corner = locate(left, bottom, start.z)
		for(var/obj/effect/landmark/building_exterior/existing in corner)
			if(existing.footprint_mask?[start])
				has_landmark = TRUE
		if(!has_landmark)
			new /obj/effect/landmark/building_exterior(corner, region, right - left + 1, top - bottom + 1, height, span)

/client/var/show_building_interiors = FALSE

/mob/verb/toggle_building_cutaways()
	set name = "Toggle Building Cutaways"
	set category = "IC"
	set desc = "Switch between seeing through exterior openings and keeping the roof visible."
	if(!client)
		return
	client.show_building_interiors = !client.show_building_interiors
	for(var/obj/effect/landmark/building_exterior/building AS in GLOB.building_exteriors)
		if(building.active_views[client])
			building.hide_from(client)
	to_chat(src, span_notice("Building cutaways [client.show_building_interiors ? "enabled" : "disabled"]."))

/// Place on the southwest corner of a rectangular building. Dimensions include walls.
/// Stack ordinary /turf/closed/wall at matching x,y along the south edge.
/// Cap the building with /turf/open/floor/roof. Count the roof in upper_levels:
/// three wall floors plus a roof use upper_levels = 3. No facade objects needed.
/// The exterior view chooses the foundation, middle panels and rim at runtime.
/obj/effect/landmark/building_exterior
	name = "building exterior"
	var/footprint_width = 1
	var/footprint_height = 1
	var/upper_levels = 2
	var/list/footprint_mask
	var/list/nearest_edges
	/// Cardinal span from a wall on the storey below. Zero disables collapse.
	var/roof_support_range = 0
	/// Previous load paths, keyed by upper turf. Keep mapped overhangs until their support recedes.
	var/list/support_limits = list()
	var/checking_supports = FALSE
	/// Upper turfs in drawing order, indexed by height above the viewer.
	var/list/floors = list()
	var/list/surfaces = list()
	var/list/surface_positions = list()
	var/list/surface_sources = list()
	/// An empty projection is a valid cached result after demolition.
	var/surfaces_built = FALSE
	/// Keep a backdrop only where a real surface was removed, not over mapped courtyards.
	var/list/breaches = list()
	/// Only dim upper tiles need an override on the projected image.
	var/list/dim_tiles = list()
	var/next_light_sample = 0
	var/list/ground_tiles
	/// Per-turf replacements stay on the wall plane, behind signs and fixtures.
	var/list/ground_faces = list()
	var/list/cutaways = list()
	var/roof_revision = 0
	var/list/roof_tiles = list()
	var/list/roof_state = list()
	var/list/roof_overlays = list()
	var/list/roof_effects = list()
	/// Per-viewer status icons must never be added to the shared roof image.
	var/list/status_views = list()
	var/list/particle_views = list()
	/// Shared exterior appearances, anchored to the near wall so opaque walls don't clip the roof.
	var/list/images_by_anchor = list()
	var/list/active_views = list()
	var/dirty = TRUE

/obj/effect/landmark/building_exterior/Initialize(mapload, list/region, width, height, levels, span)
	. = ..()
	if(region)
		footprint_width = width
		footprint_height = height
		upper_levels = levels
		roof_support_range = span
		footprint_mask = list()
		for(var/turf/tile AS in region)
			footprint_mask[tile] = TRUE
		if(length(region) == width * height)
			footprint_mask = null
		else
			nearest_edges = list()
	return INITIALIZE_HINT_LATELOAD

/obj/effect/landmark/building_exterior/LateInitialize()
	var/turf/corner = get_turf(src)
	var/turf/far_corner = locate(x + footprint_width - 1, y + footprint_height - 1, z)
	if(!far_corner)
		return
	ground_tiles = footprint_mask || block(corner, far_corner)
	for(var/turf/tile AS in ground_tiles)
		watch_tile(tile)
	for(var/level in 1 to upper_levels)
		corner = GET_TURF_ABOVE(corner)
		if(!corner)
			break
		var/turf/opposite = locate(x + footprint_width - 1, y + footprint_height - 1, corner.z)
		if(!opposite)
			break
		var/list/tiles
		if(footprint_mask)
			tiles = list()
			for(var/turf/base AS in ground_tiles)
				tiles += locate(base.x, base.y, corner.z)
		else
			tiles = block(corner, opposite)
		floors += list(tiles)
		// Turf signals persist through ChangeTurf. Refresh once after the changes settle.
		for(var/turf/tile AS in tiles)
			watch_tile(tile)
	if(length(floors))
		if(roof_support_range > 0)
			check_supports()
		GLOB.building_exteriors += src
		START_PROCESSING(SSfastprocess, src)

/obj/effect/landmark/building_exterior/Destroy()
	STOP_PROCESSING(SSfastprocess, src)
	GLOB.building_exteriors -= src
	clear_views()
	floors.Cut()
	return ..()

/obj/effect/landmark/building_exterior/proc/mark_dirty()
	SIGNAL_HANDLER
	dirty = TRUE

/obj/effect/landmark/building_exterior/proc/watch_tile(turf/tile)
	RegisterSignals(tile, list(COMSIG_ATOM_SMOOTHED_ICON, COMSIG_ATOM_UPDATE_ICON_STATE), PROC_REF(mark_dirty))
	RegisterSignal(tile, COMSIG_TURF_CHANGE, PROC_REF(on_tile_change))

/obj/effect/landmark/building_exterior/proc/on_tile_change(turf/tile, new_type)
	SIGNAL_HANDLER
	dirty = TRUE
	if(tile.z > z)
		if(ispath(new_type, /turf/open/openspace) && !isgroundlessturf(tile))
			breaches[tile] = TRUE
		else if(!ispath(new_type, /turf/open/openspace))
			breaches -= tile
	if(roof_support_range > 0 && !checking_supports)
		addtimer(CALLBACK(src, PROC_REF(check_supports)), 2, TIMER_UNIQUE)

/// Resolve lower floors first. A wall lost on this pass cannot carry the
/// storey above, and occupants fall through holes that have already opened.
/obj/effect/landmark/building_exterior/proc/check_supports()
	if(checking_supports || roof_support_range <= 0)
		return
	checking_supports = TRUE
	var/list/previous = support_limits
	support_limits = list()
	for(var/list/storey AS in floors)
		var/list/solid = list()
		var/list/front = list()
		for(var/turf/tile AS in storey)
			if(!iswallturf(tile) && (!isfloorturf(tile) || isgroundlessturf(tile)))
				continue
			if(istype(tile, /turf/open/floor/roof))
				var/turf/open/floor/roof/roof = tile
				roof.structural = TRUE
			solid[tile] = TRUE
			if(iswallturf(GET_TURF_BELOW(tile)) || tile.protected_from_collapse())
				front += tile
				support_limits[tile] = roof_support_range
		var/distance = 0
		while(length(front))
			distance++
			var/list/next = list()
			for(var/turf/tile AS in front)
				for(var/direction in GLOB.cardinals)
					var/turf/neighbor = get_step(tile, direction)
					if(!neighbor || !solid[neighbor] || support_limits[neighbor])
						continue
					if(previous[neighbor] && distance > previous[neighbor])
						continue
					// Record long mapped spans too: they must not float when
					// the last wall goes, or collapse just from loading a map.
					support_limits[neighbor] = max(distance, roof_support_range)
					next += neighbor
			front = next
		for(var/turf/tile AS in solid)
			if(previous[tile] && !support_limits[tile])
				tile.collapse_building_tile()
	checking_supports = FALSE

/obj/effect/landmark/building_exterior/proc/clear_views()
	for(var/client/viewer in active_views)
		hide_from(viewer)
	active_views.Cut()
	images_by_anchor.Cut()
	ground_faces.Cut()
	surfaces_built = FALSE
	surfaces.Cut()
	surface_positions.Cut()
	surface_sources.Cut()
	dim_tiles.Cut()
	next_light_sample = 0
	roof_tiles.Cut()
	roof_state.Cut()
	roof_overlays.Cut()
	roof_effects.Cut()

/obj/effect/landmark/building_exterior/proc/hide_from(client/viewer)
	SIGNAL_HANDLER
	viewer.images -= active_views[viewer]
	viewer.images -= ground_faces
	if(particle_views[viewer])
		var/list/holders = particle_views[viewer]
		for(var/owner in holders)
			viewer.images -= holders[owner]
		particle_views -= viewer
	cutaways -= viewer
	if(status_views[viewer])
		viewer.images -= status_views[viewer]
		status_views -= viewer
	active_views -= viewer
	UnregisterSignal(viewer, COMSIG_CLIENT_MOB_LOGOUT)

/// An eye inside the footprint or on another level sees the ordinary map instead.
/obj/effect/landmark/building_exterior/proc/view_anchor(turf/eye)
	if(!eye || eye.z != z)
		return
	var/near_x = clamp(eye.x, x, x + footprint_width - 1)
	var/near_y = clamp(eye.y, y, y + footprint_height - 1)
	if(near_x == eye.x && near_y == eye.y)
		if(!footprint_mask || footprint_mask[eye])
			return
	if(footprint_mask)
		var/turf/boundary = locate(near_x, near_y, z)
		if(footprint_mask[boundary])
			return boundary
		if(nearest_edges[boundary])
			return nearest_edges[boundary]
		var/turf/nearest
		var/distance = INFINITY
		for(var/turf/tile AS in ground_tiles)
			var/offset = get_dist(boundary, tile)
			if(offset < distance)
				nearest = tile
				distance = offset
		nearest_edges[boundary] = nearest
		return nearest
	return locate(near_x, near_y, z)

/// Reverse the northward offset used by build_surfaces. Aim at a turf, never
/// a tracked mob: moving behind cover must not drag somebody's aim along.
/obj/effect/landmark/building_exterior/proc/roof_target(turf/origin, turf/clicked, turf/anchor)
	if(!anchor || !clicked || clicked.z != z || anchor != view_anchor(origin))
		return
	var/roof_y = clicked.y - length(floors)
	if(clicked.x < x || clicked.x >= x + footprint_width || roof_y < y || roof_y >= y + footprint_height)
		return
	var/turf/target = locate(clicked.x, roof_y, anchor.z)
	if(footprint_mask && !footprint_mask[target])
		return
	for(var/level in 1 to length(floors))
		target = GET_TURF_ABOVE(target)
		if(!target)
			return
	if(isgroundlessturf(target) || !get_multiz_shot_origin(origin, target))
		return
	if(!line_of_sight(origin, anchor, INFINITY, ignore_target_opacity = TRUE))
		return
	return target

/// Keep the camera outside the building and on the same open column as the viewer.
/// Ordinary one-floor looking still applies indoors, under cover and away from buildings.
/proc/exterior_look_turf(turf/origin, turf/first_opening, list/dimensions, max_eye_z)
	if(!isopenspaceturf(first_opening) || first_opening.x != origin.x || first_opening.y != origin.y)
		return first_opening
	var/nearest = INFINITY
	var/turf/result = first_opening
	for(var/obj/effect/landmark/building_exterior/building AS in GLOB.building_exteriors)
		var/turf/anchor = building.view_anchor(origin)
		if(!anchor || abs(anchor.x - origin.x) > dimensions[1] / 2 || abs(anchor.y - origin.y) > dimensions[2] / 2)
			continue
		var/distance = get_dist(origin, anchor)
		if(distance >= nearest)
			continue
		var/turf/eye = first_opening
		for(var/level in 2 to length(building.floors))
			if(max_eye_z && eye.z >= max_eye_z)
				break
			eye = GET_TURF_ABOVE(eye)
			if(!isopenspaceturf(eye) || IS_OPAQUE_TURF(eye))
				eye = null
				break
		if(eye)
			nearest = distance
			result = eye
	return result

/obj/effect/landmark/building_exterior/proc/is_south_edge(turf/tile)
	if(tile.y == y)
		return TRUE
	return footprint_mask && !footprint_mask[locate(tile.x, tile.y - 1, z)]

/// Random variants of the same material can use different DMI files per tile.
/proc/exterior_wall_matches(turf/closed/wall/source_wall, turf/neighbor)
	return iswallturf(neighbor) && neighbor.base_icon_state == source_wall.base_icon_state && (neighbor.icon == source_wall.icon || (istype(source_wall, /turf/closed/wall/variable) && neighbor.type == source_wall.type))

/// A window, other wall material or end of the mapped stack breaks the run.
/obj/effect/landmark/building_exterior/proc/wall_face(turf/tile, level)
	if(!iswallturf(tile) || !is_south_edge(tile))
		return
	var/turf/above = level < length(floors) ? GET_TURF_ABOVE(tile) : null
	var/turf/below = level ? GET_TURF_BELOW(tile) : null
	var/joins_above = exterior_wall_matches(tile, above)
	var/joins_below = exterior_wall_matches(tile, below)
	if(!joins_above && !joins_below)
		return
	var/section = joins_above ? (joins_below ? "middle" : "ground") : "roof"
	return "[section]-[tile.smoothing_junction & (EAST_JUNCTION | WEST_JUNCTION)]"

/// Generate each material/edge/section once, leaving the actual turf untouched.
/// BYOND counts rows from the bottom. Repeat rows 5-20 in phase across
/// storeys, keeping the original bottom four and top twelve rows at the ends.
/obj/effect/landmark/building_exterior/proc/facade_icon(turf/tile, face)
	if(tile.icon == 'icons/turf/walls/regular_wall.dmi')
		return 'icons/turf/walls/exterior_metal.dmi'
	var/static/list/cache = list()
	var/key = "[tile.icon]:[tile.base_icon_state]:[face]"
	if(!isnull(cache[key]))
		return cache[key]
	var/state = "[tile.base_icon_state]-[tile.smoothing_junction & (EAST_JUNCTION | WEST_JUNCTION)]"
	if(!icon_exists(tile.icon, state))
		cache[key] = FALSE
		return
	var/icon/source_tile = icon(tile.icon, state, SOUTH, 1)
	if(source_tile.Width() != 32 || source_tile.Height() != 32)
		cache[key] = FALSE
		return
	var/keep_base = findtext(face, "ground-") == 1
	var/keep_rim = findtext(face, "roof-") == 1
	var/icon/result = icon(source_tile)
	var/bottom = keep_base ? 1 : 5
	var/top = keep_rim ? 32 : 20
	result.Crop(1, bottom, 32, top)
	result.Crop(1, 2 - bottom, 32, 33 - bottom)
	if(!keep_base)
		var/icon/base_strip = icon(source_tile)
		base_strip.Crop(1, 17, 32, 20)
		result.Blend(base_strip, ICON_OVERLAY, 1, 1)
	if(!keep_rim)
		var/icon/rim_strip = icon(source_tile)
		rim_strip.Crop(1, 5, 32, 16)
		result.Blend(rim_strip, ICON_OVERLAY, 1, 21)
	cache[key] = result
	return result

/// Only mask a hole framed by real surfaces on this floor. A demolished
/// section must reveal the level below, even when other wings still stand.
/obj/effect/landmark/building_exterior/proc/framed_breach(turf/tile, list/intact)
	return (intact[get_step(tile, EAST)] && intact[get_step(tile, WEST)]) || (intact[get_step(tile, NORTH)] && intact[get_step(tile, SOUTH)])

/obj/effect/landmark/building_exterior/proc/build_surfaces()
	surfaces_built = TRUE
	for(var/turf/tile AS in ground_tiles)
		var/face = wall_face(tile, 0)
		if(!face)
			continue
		var/facade = facade_icon(tile, face)
		if(!facade)
			continue
		var/image/replacement = image(loc = tile)
		replacement.appearance = tile.appearance
		replacement.icon = facade
		replacement.icon_state = facade == 'icons/turf/walls/exterior_metal.dmi' ? face : ""
		replacement.override = TRUE
		ground_faces += replacement
	for(var/level in 1 to length(floors))
		var/list/intact
		if(length(breaches))
			intact = list()
			for(var/turf/tile AS in floors[level])
				if(iswallturf(tile) || istype(tile, /turf/open/floor/roof) || (level == length(floors) && !isgroundlessturf(tile)))
					intact[tile] = TRUE
		for(var/turf/tile AS in floors[level])
			// The landmark defines the roof level. Replacing a roof tile with
			// plating or building a wall on it must keep that level visible.
			var/top_surface = level == length(floors) && !isgroundlessturf(tile)
			var/breach = breaches[tile] && isopenspaceturf(tile) && (level == length(floors) || is_south_edge(tile)) && framed_breach(tile, intact)
			if(!breach && !top_surface && !iswallturf(tile) && !istype(tile, /turf/open/floor/roof))
				continue
			if(top_surface && isopenturf(tile))
				roof_tiles += tile
			var/mutable_appearance/surface = mutable_appearance(tile.icon, tile.icon_state)
			var/face = wall_face(tile, level)
			var/facade = face ? facade_icon(tile, face) : null
			if(facade)
				surface.icon = facade
				surface.icon_state = facade == 'icons/turf/walls/exterior_metal.dmi' ? face : ""
			surface.color = tile.color
			if(breach)
				// Air is transparent. Without a backdrop it exposes unrelated
				// ground tiles north of the actual hole to street viewers.
				surface.icon = 'icons/turf/floors.dmi'
				surface.icon_state = "platingdmg1"
				surface.color = "#474747"
			surface.dir = tile.dir
			surface.pixel_x = (tile.x - x) * world.icon_size
			surface.pixel_y = (tile.y - y + level) * world.icon_size
			surface.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
			surfaces += surface
			surface_sources[surface] = tile
			surface_positions[surface] = locate(tile.x, tile.y + level, z)

/// Sample the real upper floors once per building, independently of the
/// ground tiles that happen to sit behind their screen coordinates.
/obj/effect/landmark/building_exterior/proc/sample_lighting()
	if(world.time < next_light_sample)
		return
	next_light_sample = world.time + 0.5 SECONDS
	var/list/updated = list()
	var/changed = FALSE
	for(var/list/floor_tiles AS in floors)
		for(var/turf/tile AS in floor_tiles)
			var/area/source_area = tile.loc
			if(source_area.base_lighting_alpha == 255)
				continue
			var/brightness = min(255, source_area.base_lighting_alpha + round(255 * tile.get_lumcount()))
			if(brightness == 255)
				continue
			updated[tile] = brightness
			if(isnull(dim_tiles[tile]) || dim_tiles[tile] != brightness)
				changed = TRUE
	if(changed || length(updated) != length(dim_tiles))
		dim_tiles = updated
		roof_revision++

/// Share one snapshot across viewers. Only copy publicly visible atoms directly on
/// the roof; a container's contents, lighting helpers and hidden mobs stay private.
/obj/effect/landmark/building_exterior/proc/update_rooftop()
	var/list/current = list()
	var/list/effects = list()
	var/changed = FALSE
	for(var/turf/tile AS in roof_tiles)
		for(var/atom/movable/thing AS in tile)
			if(!can_project(thing))
				continue
			if(isliving(thing) || is_exterior_effect(thing))
				for(var/atom/movable/effect in thing.vis_contents)
					if(!can_project_effect(effect))
						continue
					effects[effect] = effect.appearance
					if(roof_effects[effect] != effect.appearance)
						changed = TRUE
			var/list/previous = roof_state[thing]
			if(previous && previous[1] == tile && previous[2] == thing.dir && previous[3] == thing.appearance)
				current[thing] = previous
				continue
			changed = TRUE
			current[thing] = list(tile, thing.dir, thing.appearance)
	if(!changed && length(current) == length(roof_state) && length(effects) == length(roof_effects))
		return
	roof_state = current
	roof_revision++
	roof_effects = effects
	roof_overlays.Cut()
	var/list/people = list()
	for(var/atom/movable/thing AS in current)
		var/mutable_appearance/copy = project_movable(thing, length(floors))
		if(isliving(thing))
			people[thing] = copy
		else
			roof_overlays[thing] = copy
	roof_overlays += people

/// Only mirror the original HUD images already granted to this client.
/obj/effect/landmark/building_exterior/proc/status_overlays(list/permitted, datum/exterior_cutaway/cut)
	var/list/result = list()
	for(var/mob/living/occupant AS in cut.people)
		for(var/slot in occupant.hud_list)
			var/image/status = occupant.hud_list[slot]
			if(!isimage(status) || !(status in permitted) || (!status.icon_state && !length(status.overlays) && !status.maptext))
				continue
			var/mutable_appearance/badge = new(status.appearance)
			badge.plane = FLOAT_PLANE
			badge.layer = FLOAT_LAYER
			badge.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
			badge.pixel_x += (occupant.x - x) * world.icon_size
			badge.pixel_y += (occupant.y - y + cut.people[occupant]) * world.icon_size
			result += badge
	return result

/obj/effect/landmark/building_exterior/proc/update_status_view(client/viewer, image/exterior)
	var/list/badges = status_overlays(viewer.images, cutaways[viewer])
	var/image/status = status_views[viewer]
	if(!length(badges))
		if(status)
			viewer.images -= status
			status_views -= viewer
		return
	if(!status)
		status = image(loc = exterior.loc, layer = FLY_LAYER + 0.1)
		status.plane = exterior.plane
		status.pixel_x = exterior.pixel_x
		status.pixel_y = exterior.pixel_y
		status.alpha = exterior.alpha
		status.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
		status_views[viewer] = status
		viewer.images += status
	status.overlays = badges

/// vis_contents belongs to the image itself and isn't part of an overlay's
/// appearance. Keep each visible emitter attached to a stable per-eye image.
/obj/effect/landmark/building_exterior/proc/update_particles(client/viewer, datum/exterior_cutaway/cut)
	var/list/previous = particle_views[viewer]
	var/list/current = list()
	for(var/atom/movable/owner AS in cut.emitters)
		var/image/holder = previous?[owner]
		if(!holder)
			holder = image(loc = cut.base.loc, layer = FLY_LAYER + 0.05)
			holder.plane = cut.base.plane
			holder.alpha = cut.base.alpha
			holder.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
			viewer.images += holder
		holder.pixel_x = cut.base.pixel_x + (owner.x - x) * world.icon_size + owner.pixel_x
		holder.pixel_y = cut.base.pixel_y + (owner.y - y + cut.emitters[owner]) * world.icon_size + owner.pixel_y
		var/list/visible = list()
		for(var/obj/effect/abstract/particle_holder/emitter in owner.vis_contents)
			if(can_project_effect(emitter))
				visible += emitter
		if(length(visible) != length(holder.vis_contents) || length(visible - holder.vis_contents))
			holder.vis_contents = visible
		current[owner] = holder
	for(var/owner in previous)
		if(!current[owner])
			viewer.images -= previous[owner]
	if(length(current))
		particle_views[viewer] = current
	else
		particle_views -= viewer

/obj/effect/landmark/building_exterior/proc/exterior_image(turf/anchor, faded)
	var/key = "[anchor.x],[anchor.y],[faded]"
	if(images_by_anchor[key])
		return images_by_anchor[key]
	if(!surfaces_built)
		build_surfaces()
	var/image/exterior = image(loc = anchor, layer = FLY_LAYER)
	// Ground light masks (especially flares) must not multiply the upper floors.
	SET_PLANE(exterior, ABOVE_LIGHTING_PLANE, anchor)
	exterior.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	exterior.appearance_flags = KEEP_TOGETHER | PIXEL_SCALE
	exterior.pixel_x = (x - anchor.x) * world.icon_size
	exterior.pixel_y = (y - anchor.y) * world.icon_size
	if(faded)
		exterior.alpha = 100
	exterior.overlays = surfaces
	images_by_anchor[key] = exterior
	return exterior

/// Share expensive client eye and viewport lookups across buildings in a tick.
/client/var/turf/exterior_eye
/client/var/list/exterior_dimensions
/client/var/exterior_center_x
/client/var/exterior_center_y

/proc/exterior_viewers_on_level(level)
	var/static/last_update = -1
	var/static/list/by_level = list()
	if(last_update != world.time)
		last_update = world.time
		by_level = list()
		for(var/client/viewer AS in GLOB.clients)
			var/turf/eye = get_turf(viewer.eye)
			viewer.exterior_eye = eye
			if(!eye)
				continue
			viewer.exterior_dimensions = getviewsize(viewer.view)
			viewer.exterior_center_x = eye.x + round(viewer.pixel_x / world.icon_size)
			viewer.exterior_center_y = eye.y + round(viewer.pixel_y / world.icon_size)
			LAZYADD(by_level["[eye.z]"], viewer)
	return by_level["[level]"]

/obj/effect/landmark/building_exterior/process()
	if(dirty)
		clear_views()
		dirty = FALSE
	if(surfaces_built && !length(surfaces))
		return
	var/updated_roof = FALSE
	var/list/viewers = exterior_viewers_on_level(z)
	for(var/client/viewer in active_views)
		if(viewer.exterior_eye?.z != z)
			hide_from(viewer)
	for(var/client/viewer in viewers)
		var/turf/eye = viewer.exterior_eye
		var/list/dimensions = viewer.exterior_dimensions
		var/center_x = viewer.exterior_center_x
		var/center_y = viewer.exterior_center_y
		if(abs(clamp(center_x, x, x + footprint_width - 1) - center_x) > dimensions[1] / 2 || abs(clamp(center_y, y, y + footprint_height - 1 + length(floors)) - center_y) > dimensions[2] / 2)
			if(active_views[viewer])
				hide_from(viewer)
			continue
		var/turf/anchor = view_anchor(eye)
		var/image/desired
		var/datum/exterior_cutaway/cut
		if(anchor)
			// Fade the overhang when standing immediately behind the north wall.
			var/faded = eye.y > anchor.y && eye.y <= anchor.y + length(floors)
			desired = exterior_image(anchor, faded)
			if(!length(surfaces))
				return
			if(!updated_roof)
				sample_lighting()
				update_rooftop()
				updated_roof = TRUE
			cut = cutaways[viewer]
			if(!cut || cut.center_x != center_x || cut.center_y != center_y || !cut.valid(eye, viewer.view, desired))
				cut = new(src, eye, viewer.view, desired, center_x, center_y, viewer.show_building_interiors)
			desired = cut.render(src, viewer.mob)
		var/image/current = active_views[viewer]
		if(current != desired || (desired && !(desired in viewer.images)))
			if(current)
				hide_from(viewer)
			if(desired)
				viewer.images += desired
				viewer.images += ground_faces
				active_views[viewer] = desired
				RegisterSignal(viewer, COMSIG_CLIENT_MOB_LOGOUT, PROC_REF(hide_from))
		if(desired)
			cutaways[viewer] = cut
			if(length(cut.emitters) || particle_views[viewer])
				update_particles(viewer, cut)
			if(length(cut.people) || status_views[viewer])
				update_status_view(viewer, desired)

/obj/effect/landmark/building_exterior/proc/can_project(atom/movable/thing)
	if(thing.invisibility || !thing.alpha || HAS_TRAIT(thing, TRAIT_STEALTH) || HAS_TRAIT(thing, TRAIT_BURROWED))
		return FALSE
	return isliving(thing) || isitem(thing) || isstructure(thing) || ismachinery(thing) || isvehicle(thing) || is_exterior_effect(thing)

/// Only public world effects; never project targeting markers or camera helpers.
/obj/effect/landmark/building_exterior/proc/is_exterior_effect(atom/movable/thing)
	var/static/list/public_effects = typecacheof(list(
		/obj/fire,
		/obj/effect/particle_effect/smoke,
		/obj/effect/particle_effect/sparks,
		/obj/effect/temp_visual/explosion,
		/obj/effect/temp_visual/xeno_fireball_explosion,
		/obj/effect/temp_visual/dir_setting/bloodsplatter,
		/obj/effect/temp_visual/gib_particles,
		/obj/effect/temp_visual/leap_dust,
		/obj/effect/temp_visual/warrior/impact,
		/atom/movable/projectile,
	))
	return is_type_in_typecache(thing, public_effects) && !istype(thing, /atom/movable/projectile/hitscan)

/obj/effect/landmark/building_exterior/proc/can_project_effect(atom/movable/effect)
	return (effect.vis_flags & VIS_INHERIT_PLANE) && !(effect.vis_flags & VIS_HIDE) && !effect.invisibility && effect.alpha && !effect.render_source

/obj/effect/landmark/building_exterior/proc/project_movable(atom/movable/thing, level)
	var/mutable_appearance/copy = new(thing.appearance)
	copy.dir = thing.dir
	copy.plane = FLOAT_PLANE
	copy.layer = FLOAT_LAYER
	copy.render_target = null
	copy.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	copy.pixel_x += (thing.x - x) * world.icon_size
	copy.pixel_y += (thing.y - y + level) * world.icon_size
	if(isliving(thing) || is_exterior_effect(thing))
		for(var/atom/movable/effect in thing.vis_contents)
			if(!can_project_effect(effect))
				continue
			if(istype(effect, /obj/effect/abstract/particle_holder))
				continue
			var/mutable_appearance/visual = new(effect.appearance)
			visual.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
			visual.plane = FLOAT_PLANE
			visual.layer = FLOAT_LAYER
			visual.render_target = null
			visual.dir = (effect.vis_flags & VIS_INHERIT_DIR) ? thing.dir : effect.dir
			copy.overlays += visual
	return copy

/// One viewer's ground coordinates -> visible real floor tiles. Cache the rays
/// until the eye moves or a wall, door, shutter or other occluder changes.
/datum/exterior_cutaway
	var/turf/origin
	var/center_x
	var/center_y
	var/turf/roof_eye
	var/list/roof_targets = list()
	var/view_size
	var/image/base
	var/image/display
	var/list/tiles = list()
	/// A closed door can be seen, but never project anyone sharing its tile.
	var/list/opaque_faces = list()
	var/list/columns = list()
	var/list/opacity_checks = list()
	var/list/people = list()
	var/list/emitters = list()
	var/list/contents_state = list()
	var/revision = -1
	var/minimum_red
	var/minimum_green
	var/minimum_blue

/datum/exterior_cutaway/New(obj/effect/landmark/building_exterior/building, turf/eye, dimensions, image/exterior, view_x, view_y, show_interiors = TRUE)
	origin = eye
	center_x = isnull(view_x) ? eye.x : view_x
	center_y = isnull(view_y) ? eye.y : view_y
	view_size = dimensions
	base = exterior
	// Leave reachable ground clear even with interior cutaways disabled.
	// A faded image can still mask the item's pixels in a render relay.
	var/north_edge = building.y + building.footprint_height
	if(eye.y >= north_edge - 1 && eye.y <= north_edge + length(building.floors))
		for(var/turf/nearby in range(1, eye))
			if(nearby.y >= north_edge && nearby.x >= building.x && nearby.x < building.x + building.footprint_width)
				tiles[nearby] = nearby
	var/list/size = getviewsize(dimensions)
	var/turf/column = eye
	for(var/level in 0 to length(building.floors))
		if(level)
			column = GET_TURF_ABOVE(column)
			if(!column)
				break
			columns[column] = istransparentturf(column)
			if(!columns[column])
				break
		if(blocked(column))
			break
		if(level == length(building.floors))
			roof_eye = column
			break
		if(!show_interiors && !level)
			continue
		var/list/candidates = level ? building.floors[level] : building.ground_tiles
		for(var/turf/tile AS in candidates)
			// Keep the window itself on the facade without cutting a strip
			// through the roof to show the room behind it.
			if(!show_interiors && !building.is_south_edge(tile))
				continue
			if(!isfloorturf(tile) || istype(tile, /turf/open/floor/roof))
				continue
			if(abs(tile.x - center_x) > size[1] / 2 || abs(tile.y + level - center_y) > size[2] / 2)
				continue
			var/turf/screen_tile = locate(tile.x, tile.y + level, eye.z)
			if(!screen_tile || tiles[screen_tile])
				continue
			var/opaque = IS_OPAQUE_TURF(tile)
			if(!clear_ray(column, tile, opaque))
				continue
			if(opaque)
				opaque_faces[tile] = TRUE
			tiles[screen_tile] = tile

/datum/exterior_cutaway/proc/valid(turf/eye, dimensions, image/exterior)
	if(eye != origin || dimensions != view_size || base != exterior)
		return FALSE
	for(var/turf/tile AS in columns)
		if(istransparentturf(tile) != columns[tile])
			return FALSE
	for(var/turf/tile AS in opacity_checks)
		if(tile.directional_opacity != opacity_checks[tile])
			return FALSE
	return TRUE

/datum/exterior_cutaway/proc/blocked(turf/tile)
	opacity_checks[tile] = tile.directional_opacity
	return IS_OPAQUE_TURF(tile)

/// Recheck at click time. The projectile still crosses the actual window
/// and uses the ordinary glass collision and damage rules.
/datum/exterior_cutaway/proc/shot_target(turf/eye, turf/clicked)
	var/turf/target = roof_targets[clicked] || tiles[clicked]
	if(eye != origin || !target || target == clicked || !valid(eye, view_size, base))
		return
	var/turf/start = get_multiz_shot_origin(eye, target)
	if(start && clear_ray(start, target, roof_targets[clicked] == target))
		return target

/// Trace cardinal crossings so a shallow ray cannot skip a window jamb.
/// Check both borders of each step for directional blockers.
/datum/exterior_cutaway/proc/clear_ray(turf/start, turf/target, allow_opaque_target = FALSE)
	var/turf/previous = start
	for(var/turf/step_tile AS in get_traversal_line(start, target))
		var/direction = get_dir(previous, step_tile)
		var/is_blocked = blocked(step_tile)
		if(previous.directional_opacity & direction)
			return FALSE
		if(!(allow_opaque_target && step_tile == target) && (is_blocked || (step_tile.directional_opacity & turn(direction, 180))))
			return FALSE
		previous = step_tile
	return TRUE

/// Apply sampled brightness with the viewer's night vision thresholds.
/datum/exterior_cutaway/proc/shaded(mutable_appearance/sprite, brightness)
	if(isnull(brightness))
		return sprite
	// Keep the original sprite's color matrix and its overlays intact.
	var/mutable_appearance/group = mutable_appearance(appearance_flags = KEEP_TOGETHER)
	group.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	group.color = rgb(max(brightness, minimum_red), max(brightness, minimum_green), max(brightness, minimum_blue))
	group.overlays += sprite
	return group

/// Leave the ground to BYOND. For upper floors replace only the corresponding
/// projected pixels, keeping furniture and living mobs above the floor.
/datum/exterior_cutaway/proc/render(obj/effect/landmark/building_exterior/building, mob/viewer)
	if(!length(building.dim_tiles) && !length(tiles) && (!roof_eye || !length(building.roof_state)))
		people.Cut()
		emitters.Cut()
		roof_targets.Cut()
		return base
	if(!display)
		display = image(loc = base.loc)
		display.appearance = base.appearance
	var/list/current = list()
	var/cutoff = viewer?.lighting_cutoff || 0
	var/list/channels = viewer?.lighting_color_cutoffs
	var/red = clamp(round(255 * (cutoff + LAZYACCESS(channels, 1)) / 100), 0, 255)
	var/green = clamp(round(255 * (cutoff + LAZYACCESS(channels, 2)) / 100), 0, 255)
	var/blue = clamp(round(255 * (cutoff + LAZYACCESS(channels, 3)) / 100), 0, 255)
	var/changed = revision != building.roof_revision || minimum_red != red || minimum_green != green || minimum_blue != blue
	minimum_red = red
	minimum_green = green
	minimum_blue = blue
	for(var/turf/screen_tile AS in tiles)
		var/turf/tile = tiles[screen_tile]
		if(tile == screen_tile)
			continue
		for(var/atom/movable/thing AS in tile)
			if(opaque_faces[tile] && (!thing.opacity || isliving(thing)))
				continue
			if(!building.can_project(thing))
				continue
			var/list/old = contents_state[thing]
			if(!old || old[1] != tile || old[2] != thing.appearance || old[3] != thing.dir)
				changed = TRUE
				current[thing] = list(tile, thing.appearance, thing.dir)
			else
				current[thing] = old
			if(isliving(thing) || building.is_exterior_effect(thing))
				for(var/atom/movable/effect in thing.vis_contents)
					if(!building.can_project_effect(effect))
						continue
					current[effect] = effect.appearance
					if(contents_state[effect] != effect.appearance)
						changed = TRUE
	if(!changed && length(current) == length(contents_state))
		return display
	contents_state = current
	revision = building.roof_revision
	people.Cut()
	emitters.Cut()
	roof_targets.Cut()
	var/height = length(building.floors)
	if(roof_eye)
		var/list/size = getviewsize(view_size)
		for(var/atom/movable/thing AS in building.roof_overlays)
			if(abs(thing.x - center_x) > size[1] / 2 || abs(thing.y + height - center_y) > size[2] / 2)
				continue
			var/turf/projected = locate(thing.x, thing.y + height, origin.z)
			if(!projected)
				continue
			if(tiles[projected])
				if(projected.y >= building.y + building.footprint_height)
					continue
				if(!thing.density && !isliving(thing) && !building.is_exterior_effect(thing))
					continue
			if(clear_ray(roof_eye, thing.loc, thing.opacity))
				roof_targets[projected] = thing.loc
	var/list/visible = list()
	for(var/mutable_appearance/surface AS in building.surfaces)
		var/turf/position = building.surface_positions[surface]
		if(!tiles[position] || roof_targets[position])
			visible += shaded(surface, building.dim_tiles[building.surface_sources[surface]])
	var/list/objects = list()
	for(var/turf/screen_tile AS in tiles)
		var/turf/tile = tiles[screen_tile]
		if(tile == screen_tile || roof_targets[screen_tile])
			continue
		var/level = screen_tile.y - tile.y
		var/mutable_appearance/floor_copy = mutable_appearance(tile.icon, tile.icon_state)
		floor_copy.color = tile.color
		floor_copy.dir = tile.dir
		floor_copy.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
		floor_copy.pixel_x = (tile.x - building.x) * world.icon_size
		floor_copy.pixel_y = (screen_tile.y - building.y) * world.icon_size
		visible += shaded(floor_copy, building.dim_tiles[tile])
		for(var/atom/movable/thing AS in tile)
			if(!islist(current[thing]))
				continue
			if(locate(/obj/effect/abstract/particle_holder) in thing.vis_contents)
				emitters[thing] = level
			if(isliving(thing))
				people[thing] = level
			else
				objects += shaded(building.project_movable(thing, level), building.dim_tiles[tile])
	visible += objects
	for(var/mob/living/occupant AS in people)
		visible += shaded(building.project_movable(occupant, people[occupant]), building.dim_tiles[occupant.loc])
	for(var/atom/movable/thing AS in building.roof_overlays)
		if(!roof_targets[locate(thing.x, thing.y + height, origin.z)])
			continue
		if(isliving(thing))
			var/turf/occupied = thing.loc
			if(IS_OPAQUE_TURF(occupied))
				continue
			people[thing] = height
		if(locate(/obj/effect/abstract/particle_holder) in thing.vis_contents)
			emitters[thing] = height
		visible += shaded(building.roof_overlays[thing], building.dim_tiles[thing.loc])
	display.overlays = visible
	return display

/area/exterior_test
	name = "Exterior test yard"
	icon_state = "green"
	requires_power = FALSE
	base_lighting_alpha = 255
	minimap_color = MINIMAP_AREA_COLONY

/area/exterior_test/inside
	name = "Test building"
	icon_state = "blue"
	outside = FALSE
	ceiling = CEILING_METAL

/area/exterior_test/roof
	name = "Test building roof"
	icon_state = "red"

/area/exterior_test/medical
	name = "Test medical"
	exterior_levels = 1

/area/exterior_test/surgery
	name = "Test surgery"
	exterior_levels = -1

/area/exterior_test/garage
	name = "Test garage"
	exterior_levels = -1
	exterior_group = "garage"
