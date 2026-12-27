/// Used until a vote or an admin saves another mode to data/mode.txt.
#ifdef UNIT_TESTS
GLOBAL_VAR_INIT(master_mode, "Extended")
#else
GLOBAL_VAR_INIT(master_mode, "Extraction")
#endif
GLOBAL_LIST_EMPTY(tower_relays)
