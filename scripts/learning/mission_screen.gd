extends Control
## MissionScreen - one mission of a Learning World, step by step, with Doel
## at the child's side the whole way:
##   1 intro     the story, then the new letters, big, heard and named
##   2 practice  a short untimed game with the mission's letters
##   3 run       the adventure in the child's ride (runner, car, bike,
##               boat or plane): the story goal fills with every right letter
##   4 special   a special challenge (some missions)
##   5 check     the learning check: alone, no help, no clock
##               (what was mixed up is then shown once more, side by side)
##   6 celebrate stars, Doel's story ending and the rewards
## "আজকের অনুশীলন" of the grown-ups' corner (`home_practice`) is only 1, 2 and 5 and then a word of
## thanks: it earns no star and no prize and moves nothing on the map.
## Every step starts from a card with one big ▶, so the child is never
## rushed. The run leaves this screen for the 3D game; MissionSession keeps
## the place and the home screen opens the mission again afterwards.

signal closed
signal run_requested(stage: int, level: int)
signal village_requested
signal next_requested
signal home_requested      # ✕ (← and the phone's Back: closed, back to where it was begun)

const SunRays = preload("res://scripts/ui/kit/sun_rays.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const RidePopup = preload("res://scripts/ui/ride_popup.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const TownPlan = preload("res://scripts/learning/town/town_plan.gd")
const MkPilot = preload("res://scripts/learning/murakkab/mk_pilot.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Daily = preload("res://scripts/learning/daily.gd")
const AgePreset = preload("res://scripts/learning/age_preset.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const StageBook = preload("res://scripts/learning/stage_book.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const LookAgain = preload("res://scripts/learning/activities/look_again.gd")
const FeastLetters = preload("res://scripts/learning/stages/feast_letters.gd")
const DoelHelperScript = preload("res://scripts/learning/doel_helper.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const CoachOverlayScript = preload("res://scripts/ui/coach_overlay.gd")
const LearningCheckScript = preload("res://scripts/learning/activities/learning_check.gd")
const VillageStory = preload("res://scripts/learning/village/village_story.gd")
const Stage3DScript = preload("res://scripts/learning/stage/stage3d.gd")
const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const CelebrationPage = preload("res://scripts/learning/premium/celebration_page.gd")
const LessonPage = preload("res://scripts/learning/premium/lesson_page.gd")
const GameFrame = preload("res://scripts/learning/premium/game_frame.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const PlayClock = preload("res://scripts/learning/play_clock.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const GoodbyeCard = preload("res://scripts/ui/goodbye_card.gd")
const ConfirmPopup = preload("res://scripts/ui/confirm_popup.gd")
const TesterBar = preload("res://scripts/learning/tester_bar.gd")
const LessonSound = preload("res://scripts/ui/lesson_sound.gd")

const ACTIVITIES := {
	"firefly": "res://scripts/ui/mini_games/firefly_catch.gd",
	"boat_race": "res://scripts/ui/mini_games/boat_race.gd",
	"butterfly": "res://scripts/ui/mini_games/butterfly_catch.gd",
	"trace": "res://scripts/ui/mini_games/letter_trace.gd",
	"dots": "res://scripts/learning/activities/letter_dots.gd",
	"detective": "res://scripts/learning/activities/sound_detective.gd",
	"memory": "res://scripts/learning/activities/memory_match.gd",
	"puzzle": "res://scripts/learning/activities/letter_puzzle.gd",
	"fishing": "res://scripts/learning/activities/fishing.gd",
	"treasure": "res://scripts/learning/activities/treasure_hunt.gd",
	"nest": "res://scripts/learning/activities/doel_nest.gd",
	"train": "res://scripts/learning/activities/alphabet_train.gd",
	"fruit": "res://scripts/learning/activities/fruit_garden.gd",
	"balloon": "res://scripts/learning/activities/balloon_adventure.gd",
	"rainbow": "res://scripts/learning/activities/build_rainbow.gd",
	"hideseek": "res://scripts/learning/activities/hide_seek.gd",
	"cloud": "res://scripts/learning/activities/cloud_adventure.gd",
	"shop": "res://scripts/learning/activities/little_shop.gd",
	"home": "res://scripts/learning/activities/guide_doel_home.gd",
	"teacher": "res://scripts/learning/activities/teacher.gd",
	# World 2 (হরফের বন্ধুত্ব): one workshop with six hands-on games, and
	# the memory and teacher games in their joined-letters versions.
	"join": "res://scripts/learning/activities/join_world.gd",
	"morph": "res://scripts/learning/activities/join_world.gd",
	"jtrain": "res://scripts/learning/activities/join_world.gd",
	"missing": "res://scripts/learning/activities/join_world.gd",
	"separate": "res://scripts/learning/activities/join_world.gd",
	"bridge": "res://scripts/learning/activities/join_world.gd",
	"family": "res://scripts/learning/activities/memory_match.gd",
	"wrongjoin": "res://scripts/learning/activities/teacher.gd",
	# Worlds 3-4 (Qaida lessons 3-4): one workshop, and the teacher game
	# with marks.
	"door": "res://scripts/learning/activities/qaida_world.gd",
	"path": "res://scripts/learning/activities/qaida_world.gd",
	"stars": "res://scripts/learning/activities/qaida_world.gd",
	"mqtrain": "res://scripts/learning/activities/qaida_world.gd",
	"mqseparate": "res://scripts/learning/activities/qaida_world.gd",
	"factory": "res://scripts/learning/activities/qaida_world.gd",
	"compare": "res://scripts/learning/activities/qaida_world.gd",
	"road": "res://scripts/learning/activities/qaida_world.gd",
	"missingh": "res://scripts/learning/activities/qaida_world.gd",
	"selfread": "res://scripts/learning/activities/qaida_world.gd",
	"pair": "res://scripts/learning/activities/qaida_world.gd",
	"wrongmark": "res://scripts/learning/activities/teacher.gd",
	# Stage 1 (Curriculum.STAGE1).
	"signs": "res://scripts/learning/activities/signs.gd",
	"dot_board": "res://scripts/learning/activities/dot_board.gd",
	"sand_trace": "res://scripts/learning/activities/sand_trace.gd",
	"three_fish": "res://scripts/learning/activities/three_fish.gd",
	"three_ghats": "res://scripts/learning/activities/three_ghats.gd",
	"ant_path": "res://scripts/learning/activities/ant_path.gd",
	"ant_food": "res://scripts/learning/activities/ant_food.gd",
	"water_leaves": "res://scripts/learning/activities/water_leaves.gd",
	"water_trace": "res://scripts/learning/activities/water_trace.gd",
	"lost_signs": "res://scripts/learning/activities/lost_signs.gd",
	"boat_ghats": "res://scripts/learning/activities/boat_ghats.gd",
	"boat_row": "res://scripts/learning/activities/boat_row.gd",
	"bamboo_load": "res://scripts/learning/activities/bamboo_load.gd",
	"clay_trace": "res://scripts/learning/activities/clay_trace.gd",
	"glow_find": "res://scripts/learning/activities/glow_find.gd",
	"garden_walk": "res://scripts/learning/activities/garden_walk.gd",
	"light_trace": "res://scripts/learning/activities/light_trace.gd",
	"lamps": "res://scripts/learning/activities/lamps.gd",
	"deck_find": "res://scripts/learning/activities/deck_find.gd",
	"rope_bind": "res://scripts/learning/activities/rope_bind.gd",
	"bridge_build": "res://scripts/learning/activities/bridge_build.gd",
	"wood_trace": "res://scripts/learning/activities/wood_trace.gd",
	"families": "res://scripts/learning/activities/families.gd",
	"map_draw": "res://scripts/learning/activities/map_draw.gd",
	"ink_trace": "res://scripts/learning/activities/ink_trace.gd",
	"mango_tags": "res://scripts/learning/activities/mango_tags.gd",
	"basket_sort": "res://scripts/learning/activities/basket_sort.gd",
	"leaf_trace": "res://scripts/learning/activities/leaf_trace.gd",
	"kite_letters": "res://scripts/learning/activities/kite_letters.gd",
	"kite_fly": "res://scripts/learning/activities/kite_fly.gd",
	"sky_trace": "res://scripts/learning/activities/sky_trace.gd",
	"post_man": "res://scripts/learning/activities/post_man.gd",
	"rail_ways": "res://scripts/learning/activities/rail_ways.gd",
	"coach_letters": "res://scripts/learning/activities/coach_letters.gd",
	"window_trace": "res://scripts/learning/activities/window_trace.gd",
	"sweet_letters": "res://scripts/learning/activities/sweet_letters.gd",
	"sweet_make": "res://scripts/learning/activities/sweet_make.gd",
	"sweet_shop": "res://scripts/learning/activities/sweet_shop.gd",
	"sugar_trace": "res://scripts/learning/activities/sugar_trace.gd",
	"flag_letters": "res://scripts/learning/activities/flag_letters.gd",
	"glow_ways": "res://scripts/learning/activities/glow_ways.gd",
	"light_boat": "res://scripts/learning/activities/light_boat.gd",
	"dot_wheel": "res://scripts/learning/activities/dot_wheel.gd",
	"dot_works": "res://scripts/learning/activities/dot_works.gd", "letter_detective": "res://scripts/learning/activities/letter_detective.gd", "be_teacher": "res://scripts/learning/activities/be_teacher.gd", "ant_ways": "res://scripts/learning/activities/ant_ways.gd", "light_final": "res://scripts/learning/activities/light_final.gd", "look_again": "res://scripts/learning/activities/look_again.gd", "letter_search": "res://scripts/learning/activities/letter_search.gd", "wind_maze": "res://scripts/learning/activities/wind_maze.gd", "wood_puzzle": "res://scripts/learning/activities/wood_puzzle.gd", "library_make": "res://scripts/learning/activities/library_make.gd",
	"flag_make": "res://scripts/learning/activities/flag_make.gd",
	"cart_ride": "res://scripts/learning/activities/cart_ride.gd",
	"fair_lamps": "res://scripts/learning/activities/fair_lamps.gd",
	"bridge_cross": "res://scripts/learning/activities/bridge_cross.gd",
	"sugar_dots": "res://scripts/learning/activities/sugar_dots.gd",
	"dew_dots": "res://scripts/learning/activities/dew_dots.gd",
	"dot_make": "res://scripts/learning/activities/dot_make.gd",
	"dot_fix": "res://scripts/learning/activities/dot_fix.gd",
	"bubble_dots": "res://scripts/learning/activities/bubble_dots.gd",
	"ant_store": "res://scripts/learning/activities/ant_store.gd",
	"ant_letters": "res://scripts/learning/activities/ant_letters.gd",
	"duck_cross": "res://scripts/learning/activities/duck_cross.gd",
	"odd_one": "res://scripts/learning/activities/odd_one.gd",
	"lantern_find": "res://scripts/learning/activities/lantern_find.gd",
	"missing_one": "res://scripts/learning/activities/missing_one.gd",
	# Stage 2 (Curriculum.STAGE2).
	"shape_hands": "res://scripts/learning/town/shape_hands.gd",
	"shape_leaves": "res://scripts/learning/town/shape_leaves.gd",
	"shape_count": "res://scripts/learning/town/shape_count.gd",
	"shape_locks": "res://scripts/learning/town/shape_locks.gd",
	"shape_sails": "res://scripts/learning/town/shape_sails.gd",
	"shape_sew": "res://scripts/learning/town/shape_sew.gd",
	"shape_fish": "res://scripts/learning/town/shape_fish.gd",
	"shape_rooms": "res://scripts/learning/town/shape_rooms.gd",
	"shape_find": "res://scripts/learning/town/shape_find.gd",
	"shape_pairs": "res://scripts/learning/town/shape_pairs.gd",
	"shape_fix": "res://scripts/learning/town/shape_fix.gd",
	"shape_slip": "res://scripts/learning/town/shape_fix.gd",
	"shape_ink": "res://scripts/learning/town/shape_ink.gd",
	"shape_check": "res://scripts/learning/town/shape_check.gd",
	"shape_dots": "res://scripts/learning/town/shape_dots.gd",
	"shape_boxes": "res://scripts/learning/town/shape_boxes.gd",
	"shape_boats": "res://scripts/learning/town/shape_boats.gd",
	"shape_shelf": "res://scripts/learning/town/shape_boxes.gd",
	"shape_shelve": "res://scripts/learning/town/shape_shelve.gd",
	"shape_trolley": "res://scripts/learning/town/shape_trolley.gd",
	"shape_buyers": "res://scripts/learning/town/shape_buyers.gd",
	"shape_covers": "res://scripts/learning/town/shape_covers.gd",
	"shape_press": "res://scripts/learning/town/shape_press.gd",
	"shape_mosaic": "res://scripts/learning/town/shape_mosaic.gd",
	"shape_carve": "res://scripts/learning/town/shape_carve.gd",
	"shape_maze": "res://scripts/learning/town/shape_maze.gd",
	"shape_door": "res://scripts/learning/town/shape_door.gd",
	"shape_mend": "res://scripts/learning/town/shape_mend.gd",
	"shape_potter": "res://scripts/learning/town/shape_potter.gd",
	"shape_paint": "res://scripts/learning/town/shape_paint.gd",
	"shape_lens": "res://scripts/learning/town/shape_lens.gd",
	"shape_seal": "res://scripts/learning/town/shape_seal.gd",
	"shape_letter": "res://scripts/learning/town/shape_letter.gd",
	"shape_deep": "res://scripts/learning/town/shape_deep.gd",
	"shape_bubbles": "res://scripts/learning/town/shape_bubbles.gd",
	"shape_fountain": "res://scripts/learning/town/shape_fountain.gd",
	"shape_gears": "res://scripts/learning/town/shape_gears.gd",
	"shape_tubes": "res://scripts/learning/town/shape_tubes.gd",
	"shape_lamp": "res://scripts/learning/town/shape_lamp.gd",
	"shape_tinker": "res://scripts/learning/town/shape_tinker.gd",
	"shape_scope": "res://scripts/learning/town/shape_scope.gd",
	"shape_skymap": "res://scripts/learning/town/shape_skymap.gd",
	"shape_orbs": "res://scripts/learning/town/shape_orbs.gd",
	"shape_glide": "res://scripts/learning/town/shape_glide.gd",
	"shape_sky": "res://scripts/learning/town/shape_sky.gd",
	"shape_rover": "res://scripts/learning/town/shape_rover.gd",
	"shape_dust": "res://scripts/learning/town/shape_dust.gd",
	"shape_beam": "res://scripts/learning/town/shape_beam.gd",
	"shape_seat": "res://scripts/learning/town/shape_seat.gd",
	"shape_rings": "res://scripts/learning/town/shape_rings.gd",
	"shape_dome": "res://scripts/learning/town/shape_dome.gd",
	"shape_keys": "res://scripts/learning/town/shape_keys.gd",
	"shape_lift": "res://scripts/learning/town/shape_lift.gd",
	"shape_dials": "res://scripts/learning/town/shape_dials.gd",
	"shape_search": "res://scripts/learning/town/shape_search.gd",
	"shape_pull": "res://scripts/learning/town/shape_pull.gd",
	"shape_blue": "res://scripts/learning/town/shape_blue.gd",
	"shape_hide": "res://scripts/learning/town/shape_hide.gd",
	"shape_shake": "res://scripts/learning/town/shape_shake.gd",
	"shape_train": "res://scripts/learning/town/shape_train.gd",
	"shape_clock": "res://scripts/learning/town/shape_clock.gd",
	"shape_span": "res://scripts/learning/town/shape_span.gd",
	"shape_mybook": "res://scripts/learning/town/shape_mybook.gd",
	"shape_table_2": "res://scripts/learning/town/shape_table.gd",
	"shape_table_3": "res://scripts/learning/town/shape_table.gd",
	"shape_chest": "res://scripts/learning/town/shape_chest.gd",
	"shape_family": "res://scripts/learning/town/shape_family.gd",
	"shape_thinker": "res://scripts/learning/town/shape_thinker.gd",
	"shape_secret": "res://scripts/learning/town/shape_secret.gd",
	"shape_class": "res://scripts/learning/town/shape_class.gd",
	"shape_desks": "res://scripts/learning/town/shape_desks.gd",
	"shape_asker": "res://scripts/learning/town/shape_asker.gd",
	"shape_together": "res://scripts/learning/town/shape_together.gd",
	"last_river": "res://scripts/learning/town/last_river.gd",
	"last_wheel": "res://scripts/learning/town/last_wheel.gd",
	"last_six": "res://scripts/learning/town/last_six.gd",
	"last_door": "res://scripts/learning/town/last_door.gd",
	"shape_prize": "res://scripts/learning/town/shape_prize.gd",
	"shape_canal": "res://scripts/learning/town/shape_canal.gd",
	"shape_paddles": "res://scripts/learning/town/shape_paddles.gd",
	"shape_gates": "res://scripts/learning/town/shape_gates.gd",
	"shape_table": "res://scripts/learning/town/shape_table.gd",
	"shape_gap": "res://scripts/learning/town/shape_gap.gd",
	"shape_blot": "res://scripts/learning/town/shape_blot.gd",
	"shape_odd": "res://scripts/learning/town/shape_odd.gd",
	"shape_pot": "res://scripts/learning/town/shape_orbit.gd",
	"shape_wheel": "res://scripts/learning/town/shape_orbit.gd",
	"shape_stamp": "res://scripts/learning/town/shape_stamp.gd",
	"shape_sum": "res://scripts/learning/town/shape_sum.gd",
	"shape_stars": "res://scripts/learning/town/shape_stars.gd",
	"shape_moon": "res://scripts/learning/town/shape_orbit.gd",
	"shape_judge": "res://scripts/learning/town/shape_judge.gd",
	# Stage 3 (Curriculum.STAGE3).
	"mk_meet": "res://scripts/learning/isles/mk_meet.gd",
	"mk_make": "res://scripts/learning/isles/mk_make.gd",
	"mk_open": "res://scripts/learning/isles/mk_open.gd",
	"mk_planks": "res://scripts/learning/isles/mk_planks.gd",
	"mk_lens": "res://scripts/learning/isles/mk_lens.gd",
	"mk_gears": "res://scripts/learning/isles/mk_gears.gd",
	"mk_check": "res://scripts/learning/isles/mk_check.gd",
	"mk_deep": "res://scripts/learning/isles/mk_deep.gd",
	"mk_crane": "res://scripts/learning/isles/mk_crane.gd",
	"mk_store": "res://scripts/learning/isles/mk_store.gd",
	"mk_bridge": "res://scripts/learning/isles/mk_bridge.gd",
	"mk_open_b": "res://scripts/learning/isles/mk_open.gd",
	"mk_rafts": "res://scripts/learning/isles/mk_rafts.gd",
	"mk_cable": "res://scripts/learning/isles/mk_cable.gd",
	"mk_ride": "res://scripts/learning/isles/mk_ride.gd",
	"mk_ropes": "res://scripts/learning/isles/mk_ropes.gd",
	"mk_plan": "res://scripts/learning/isles/mk_plan.gd",
	"mk_winch": "res://scripts/learning/isles/mk_winch.gd",
	"mk_hands": "res://scripts/learning/isles/mk_hands.gd",
	"mk_canal": "res://scripts/learning/isles/mk_canal.gd",
	"mk_wagons": "res://scripts/learning/isles/mk_wagons.gd",
	"mk_scoops": "res://scripts/learning/isles/mk_scoops.gd",
	"mk_whirl": "res://scripts/learning/isles/mk_whirl.gd",
	"mk_stones": "res://scripts/learning/isles/mk_stones.gd",
	"mk_tunnel": "res://scripts/learning/isles/mk_tunnel.gd",
	"mk_echo": "res://scripts/learning/isles/mk_echo.gd",
	"mk_spokes": "res://scripts/learning/isles/mk_spokes.gd",
	"mk_maze": "res://scripts/learning/isles/mk_maze.gd",
	"mk_gate": "res://scripts/learning/isles/mk_gate.gd",
	"mk_quiz": "res://scripts/learning/isles/mk_check.gd",
	"mk_lamps": "res://scripts/learning/isles/mk_lamps.gd",
	"mk_lock": "res://scripts/learning/isles/mk_lock.gd",
	"mk_clock": "res://scripts/learning/isles/mk_clock.gd",
	"mk_fit": "res://scripts/learning/isles/mk_fit.gd",
	"mk_tram": "res://scripts/learning/isles/mk_tram.gd",
	"mk_rings": "res://scripts/learning/isles/mk_rings.gd",
	"mk_fault": "res://scripts/learning/isles/mk_fault.gd",
	"mk_ribbon": "res://scripts/learning/isles/mk_ribbon.gd",
	"mk_wind": "res://scripts/learning/isles/mk_wind.gd",
	"mk_sew": "res://scripts/learning/isles/mk_sew.gd",
	"mk_hoist": "res://scripts/learning/isles/mk_hoist.gd",
	"mk_sailing": "res://scripts/learning/isles/mk_sailing.gd",
	"mk_tight": "res://scripts/learning/isles/mk_tight.gd",
	"mk_cross": "res://scripts/learning/isles/mk_cross.gd",
	"mk_pull": "res://scripts/learning/isles/mk_pull.gd",
	"mk_hide": "res://scripts/learning/isles/mk_hide.gd",
	"mk_path": "res://scripts/learning/isles/mk_path.gd",
	"mk_petals": "res://scripts/learning/isles/mk_petals.gd",
	"mk_lake": "res://scripts/learning/isles/mk_lake.gd",
	"mk_crystals": "res://scripts/learning/isles/mk_crystals.gd",
	"mk_mirrors": "res://scripts/learning/isles/mk_mirrors.gd",
	"mk_groups": "res://scripts/learning/isles/mk_groups.gd",
	"mk_mist": "res://scripts/learning/isles/mk_mist.gd",
	"mk_way": "res://scripts/learning/isles/mk_way.gd",
	"mk_crate": "res://scripts/learning/isles/mk_crate.gd",
	"mk_differ": "res://scripts/learning/isles/mk_differ.gd",
	"mk_ascend": "res://scripts/learning/isles/mk_ascend.gd",
	"mk_sky": "res://scripts/learning/isles/mk_sky.gd",
	"mk_dial": "res://scripts/learning/isles/mk_dial.gd",
	"mk_memories": "res://scripts/learning/isles/mk_memories.gd",
	"mk_install": "res://scripts/learning/isles/mk_install.gd",
	"mk_teach": "res://scripts/learning/isles/mk_teach.gd",
	"mk_alone": "res://scripts/learning/isles/mk_alone.gd",
	"mk_key_plan": "res://scripts/learning/isles/mk_keymaker.gd",
	"mk_key_frame": "res://scripts/learning/isles/mk_keymaker.gd",
	"mk_key_gems": "res://scripts/learning/isles/mk_keymaker.gd",
	"mk_key_shaft": "res://scripts/learning/isles/mk_keymaker.gd",
	"mk_exam_1": "res://scripts/learning/isles/mk_check.gd",
	"mk_exam_2": "res://scripts/learning/isles/mk_check.gd",
	"mk_exam_3": "res://scripts/learning/isles/mk_check.gd",
	"mk_exam_4": "res://scripts/learning/isles/mk_make.gd",
	"mk_exam_5": "res://scripts/learning/isles/mk_alone.gd",
	"mk_leaves": "res://scripts/learning/isles/mk_leaves.gd",
	"mk_discs": "res://scripts/learning/isles/mk_discs.gd",
	"mk_climb": "res://scripts/learning/isles/mk_climb.gd",
	"mk_baskets": "res://scripts/learning/isles/mk_baskets.gd",
	"mk_lift": "res://scripts/learning/isles/mk_lift.gd",
	"shape_dots_2": "res://scripts/learning/town/shape_dots.gd",
	"page_dots": "res://scripts/learning/activities/qaida_page.gd",
	"page_tan": "res://scripts/learning/activities/qaida_page.gd",
	"page_six": "res://scripts/learning/activities/qaida_page.gd",
	"page_find": "res://scripts/learning/activities/qaida_page.gd",
	"page_fill": "res://scripts/learning/activities/qaida_page.gd",
	"page_read": "res://scripts/learning/activities/qaida_page.gd",
	"page_hard": "res://scripts/learning/activities/qaida_page.gd",
}
## What is told, not played (StageScene).
const SCENES := {
	"isle_living": "res://scripts/learning/isles/isle_living.gd",
	"isle_done": "res://scripts/learning/isles/isle_done.gd",
	"isle_open_b": "res://scripts/learning/isles/isle_finale.gd",
	"isle_open_c": "res://scripts/learning/isles/isle_tale.gd",
	"isle_open_d": "res://scripts/learning/isles/isle_tale.gd",
	"isle_reveal": "res://scripts/learning/isles/isle_reveal.gd",
	"opening": "res://scripts/learning/stages/opening.gd",
	"story_book": "res://scripts/learning/stages/story_book.gd",
	"story_who": "res://scripts/learning/stages/story_who.gd",
	"story_birds": "res://scripts/learning/stages/story_birds.gd",
	"birds_end": "res://scripts/learning/stages/birds_end.gd",
	"ending": "res://scripts/learning/stages/ending.gd",
	"canal_open": "res://scripts/learning/stages/canal_open.gd",
	"canal_end": "res://scripts/learning/stages/canal_end.gd",
	"boat_open": "res://scripts/learning/stages/boat_open.gd",
	"boat_end": "res://scripts/learning/stages/boat_end.gd",
	"night_open": "res://scripts/learning/stages/night_open.gd",
	"night_end": "res://scripts/learning/stages/night_end.gd",
	"bridge_open": "res://scripts/learning/stages/bridge_open.gd",
	"bridge_end": "res://scripts/learning/stages/bridge_end.gd",
	"story_two": "res://scripts/learning/stages/story_two.gd",
	"good_deeds": "res://scripts/learning/stages/good_deeds.gd",
	"fifteen": "res://scripts/learning/stages/fifteen.gd",
	"map_open": "res://scripts/learning/stages/map_open.gd",
	"map_end": "res://scripts/learning/stages/map_end.gd",
	"gate_open": "res://scripts/learning/stages/gate_open.gd",
	"kite_found": "res://scripts/learning/stages/kite_found.gd",
	"kite_make": "res://scripts/learning/stages/kite_make.gd",
	"sky_view": "res://scripts/learning/stages/sky_view.gd",
	"train_end": "res://scripts/learning/stages/train_end.gd",
	"fair_day": "res://scripts/learning/stages/fair_day.gd",
	"way_choose": "res://scripts/learning/stages/way_cart.gd",
	"cart_cross": "res://scripts/learning/stages/way_cart.gd",
	"fair_lights": "res://scripts/learning/stages/fair_lights.gd",
	"all_letters": "res://scripts/learning/stages/fifteen.gd",
	"story_hudhud": "res://scripts/learning/stages/story_hudhud.gd",
	"know_hudhud": "res://scripts/learning/stages/know_hudhud.gd",
	"story_news": "res://scripts/learning/stages/story_news.gd",
	"story_sun": "res://scripts/learning/stages/story_sun.gd",
	"story_letter": "res://scripts/learning/stages/story_letter.gd",
	"story_council": "res://scripts/learning/stages/story_council.gd",
	"story_gift": "res://scripts/learning/stages/story_gift.gd",
	"sweet_gift": "res://scripts/learning/stages/sweet_gift.gd",
	"letters29": "res://scripts/learning/stages/letters29.gd",
	"story_throne": "res://scripts/learning/stages/story_throne.gd",
	"story_glass": "res://scripts/learning/stages/story_glass.gd",
	"water_light": "res://scripts/learning/stages/water_light.gd",
	"cards_blown": "res://scripts/learning/stages/cards_blown.gd",
	"story_wind": "res://scripts/learning/stages/story_wind.gd",
	"story_aqsa": "res://scripts/learning/stages/story_aqsa.gd",
	"fair_eve": "res://scripts/learning/stages/fair_eve.gd",
	"story_farewell": "res://scripts/learning/stages/story_farewell.gd",
	"invite": "res://scripts/learning/stages/invite.gd",
	"feast_fair": "res://scripts/learning/stages/feast_fair.gd",
	"feast_letters": "res://scripts/learning/stages/feast_letters.gd",
	"feast_story": "res://scripts/learning/stages/feast_story.gd",
	"feast_certificate": "res://scripts/learning/stages/feast_certificate.gd",
	"next_land": "res://scripts/learning/stages/next_land.gd",
	"library_old": "res://scripts/learning/stages/library_old.gd",
	"story_works": "res://scripts/learning/stages/story_works.gd",
	"picture_book": "res://scripts/learning/stages/picture_book.gd",
	"dot_hunt": "res://scripts/learning/stages/dot_hunt.gd",
	"town_arrival": "res://scripts/learning/town/town_arrival.gd",
	"book_gift": "res://scripts/learning/town/book_gift.gd",
	"book_page": "res://scripts/learning/town/book_page.gd",
	"box_open": "res://scripts/learning/town/box_open.gd",
	"tale_open": "res://scripts/learning/town/town_tale.gd",
	"tale_mid": "res://scripts/learning/town/town_tale.gd",
	"tale_end": "res://scripts/learning/town/town_tale.gd",
	"town_quiz": "res://scripts/learning/town/town_quiz.gd",
	"sage_story": "res://scripts/learning/town/sage_story.gd",
	"six_meet": "res://scripts/learning/town/six_meet.gd",
	"word_meet": "res://scripts/learning/town/word_meet.gd",
	"face_meet": "res://scripts/learning/town/face_meet.gd",
	"town_keys": "res://scripts/learning/town/town_keys.gd",
	"town_album": "res://scripts/learning/town/town_album.gd",
	"town_half": "res://scripts/learning/town/town_half.gd",
	"town_end": "res://scripts/learning/town/town_end.gd",
	"town_certificate": "res://scripts/learning/town/town_certificate.gd",
	"town_farewell": "res://scripts/learning/town/town_farewell.gd",
	"isle_arrival": "res://scripts/learning/isles/isle_arrival.gd",
	"isle_open": "res://scripts/learning/isles/isle_finale.gd",
	"isle_mid": "res://scripts/learning/isles/isle_tale.gd",
	"isle_end": "res://scripts/learning/isles/isle_tale.gd",
	"shed_play": "res://scripts/learning/isles/shed_play.gd",
	"isle_finale": "res://scripts/learning/isles/isle_finale.gd",
	"isle_lifter": "res://scripts/learning/isles/isle_lifter.gd",
	"isle_blueprint": "res://scripts/learning/isles/isle_blueprint.gd",
	"isle_part": "res://scripts/learning/isles/isle_part.gd",
}
## What Doel says as a game of a stage begins (else its act_ line).
const STAGE_LINES := {"mk_meet": "", "mk_make": "", "mk_open": "", "mk_planks": "", "mk_lens": "", "mk_gears": "", "mk_check": "", "mk_deep": "", "mk_crane": "", "mk_store": "", "mk_bridge": "", "mk_open_b": "", "mk_rafts": "", "mk_cable": "", "mk_ride": "", "mk_ropes": "", "mk_plan": "", "mk_winch": "", "mk_hands": "", "mk_canal": "", "mk_wagons": "", "mk_scoops": "", "mk_whirl": "", "mk_stones": "", "mk_tunnel": "", "mk_echo": "", "mk_spokes": "", "mk_maze": "", "mk_gate": "", "mk_quiz": "", "mk_lamps": "", "mk_lock": "", "mk_clock": "", "mk_fit": "", "mk_tram": "", "mk_rings": "", "mk_fault": "", "mk_ribbon": "", "mk_wind": "", "mk_sew": "", "mk_hoist": "", "mk_sailing": "", "mk_tight": "", "mk_cross": "", "mk_pull": "", "mk_memories": "", "mk_install": "", "mk_teach": "", "mk_alone": "", "mk_key_plan": "", "mk_key_frame": "", "mk_key_gems": "", "mk_key_shaft": "", "mk_exam_1": "", "mk_exam_2": "", "mk_exam_3": "", "mk_exam_4": "", "mk_exam_5": "", "mk_groups": "", "mk_mist": "", "mk_way": "", "mk_crate": "", "mk_differ": "", "mk_ascend": "", "mk_sky": "", "mk_dial": "", "mk_hide": "", "mk_path": "", "mk_petals": "", "mk_lake": "", "mk_crystals": "", "mk_mirrors": "", "mk_leaves": "", "mk_discs": "", "mk_climb": "", "mk_baskets": "", "mk_lift": "", "shape_hands": "", "last_river": "", "last_wheel": "", "last_six": "", "last_door": "", "shape_prize": "", "shape_class": "", "shape_desks": "", "shape_asker": "", "shape_together": "", "shape_family": "", "shape_thinker": "", "shape_secret": "", "shape_chest": "", "shape_clock": "", "shape_span": "", "shape_mybook": "", "shape_table_2": "", "shape_table_3": "", "shape_hide": "", "shape_shake": "", "shape_train": "", "shape_search": "", "shape_pull": "", "shape_blue": "", "shape_keys": "", "shape_lift": "", "shape_dials": "", "shape_seat": "", "shape_rings": "", "shape_dome": "", "shape_rover": "", "shape_dust": "", "shape_beam": "", "shape_orbs": "", "shape_glide": "", "shape_sky": "", "shape_scope": "", "shape_skymap": "", "shape_gears": "", "shape_tubes": "", "shape_lamp": "", "shape_tinker": "", "shape_deep": "", "shape_bubbles": "", "shape_fountain": "", "shape_canal": "", "shape_paddles": "", "shape_gates": "", "shape_lens": "", "shape_seal": "", "shape_letter": "", "shape_mend": "", "shape_potter": "", "shape_paint": "", "shape_carve": "carve_write", "shape_maze": "", "shape_door": "", "shape_covers": "", "shape_press": "", "shape_mosaic": "", "shape_shelve": "", "shape_trolley": "", "shape_buyers": "", "shape_slip": "", "shape_sails": "", "shape_sew": "", "shape_fish": "", "shape_count": "", "shape_locks": "", "shape_leaves": "", "shape_rooms": "", "shape_find": "", "shape_pairs": "", "shape_fix": "", "shape_check": "sh_check", "shape_dots": "", "shape_boxes": "", "shape_boats": "", "shape_shelf": "", "shape_table": "", "shape_gap": "", "shape_blot": "", "shape_odd": "", "shape_pot": "", "shape_wheel": "", "shape_stamp": "", "shape_sum": "", "shape_stars": "", "shape_moon": "", "shape_judge": "", "shape_dots_2": "", "shape_ink": "pen_write", "signs": "", "sugar_dots": "sugar_start", "dew_dots": "dew_start", "dot_make": "make_start", "bubble_dots": "bubble_start", "ant_store": "store_start", "ant_letters": "ants_write", "duck_cross": "duck_start", "odd_one": "odd_start", "lantern_find": "lantern_start", "missing_one": "missing_start", "page_dots": "page_dots", "page_tan": "", "page_six": "", "page_find": "page_find", "page_fill": "page_fill", "page_read": "page_read", "page_hard": "page_hard", "dot_fix": "", "dot_board": "dots_body", "sand_trace": "sand_write", "three_fish": "", "three_ghats": "ghat_start", "ant_path": "path_start", "ant_food": "food_start",
	"water_leaves": "", "water_trace": "water_write", "lost_signs": "lost_signs",
	"boat_ghats": "ghat_two", "boat_row": "row_start", "bamboo_load": "load_start", "clay_trace": "clay_write",
	"glow_find": "", "garden_walk": "walk_night", "light_trace": "light_write", "lamps": "lamps_start",
	"deck_find": "", "rope_bind": "rope_start", "bridge_build": "build_start", "wood_trace": "wood_paint",
	"families": "family_start", "bridge_cross": "cross_start",
	"map_draw": "", "ink_trace": "ink_write",
	"mango_tags": "", "basket_sort": "basket_start", "leaf_trace": "leaf_write",
	"kite_letters": "", "kite_fly": "kite_fly", "sky_trace": "sky_write",
	"coach_letters": "", "post_man": "post_start", "rail_ways": "rail_start", "window_trace": "window_write",
	"sweet_letters": "", "sweet_make": "sm_roll", "sweet_shop": "ss_start", "sugar_trace": "sugar_write", "flag_letters": "", "flag_make": "", "glow_ways": "", "light_boat": "lb_start", "dot_wheel": "dw_start", "dot_works": "df_start", "letter_detective": "ld_start", "be_teacher": "bt_start", "ant_ways": "", "light_final": "lf_start", "look_again": "", "letter_search": "ls_start", "wind_maze": "wm_start", "wood_puzzle": "wp_start", "library_make": "", "cart_ride": "cr_start", "fair_lamps": "lamps_fair"}
## A picture of every game's own place, in the order of ACTIVITIES (tools/godot/game_cards.tscn).
const GAME_CARDS := "res://assets/premium/ui/play/T_GameCards.webp"
const GAME_CARD := Vector2i(400, 240)
const GAME_CARDS_WIDE := 6
const STEP_NAMES := {"intro": "পরিচয়", "practice": "খেলা", "run": "অভিযান", "special": "চ্যালেঞ্জ",
	"check": "নিজে নিজে", "celebrate": "উৎসব"}
## Doel's corner (in the maktab her words come from where she sits).
const DOEL_CORNER := Vector2(110, 800)
const RUN_NEEDED := {"beginner": 5, "standard": 6, "advanced": 7}

var mission: Dictionary = {}
var _root: Control
var _content: Control
var _doel: Control
var _dots: HBoxContainer
var _steps: Array[String] = []
var _activity: Control
var _new_rewards: Array[String] = []
## The level's number is shown before it begins (when it is opened from the game itself).
var show_level: bool = false
var _before: Dictionary = {}   # how the mission stood before this time
var _stars: int = 0
var _classroom: Control
var _way_in: Control        # takes the tap that skips the way into the maktab
var _lesson: Control        # the letters' page (LessonPage), while it shows
var _goal: Control
var _left: Control          # the buttons of the two edges (see _fit)
var _right: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if mission.is_empty():
		mission = MissionSession.active
	if MissionSession.active.get("id", "") != mission.get("id", "") or not MissionSession.is_active():
		MissionSession.start(mission, Mastery.weak_letters(10, Curriculum.world_of(mission)))
		if _daily():                # (left half-way: Daily gave only what is left of it)
			MissionSession.step = ""
		elif mission.has("steps"):   # a level left half-way goes on where it was
			var kept := Journey.place(str(mission["id"]))
			MissionSession.step = str(kept.get("step", ""))
			MissionSession.results = kept.get("results", {})
	var clock := PlayClock.new()
	clock.patience = func() -> float: return 150.0 if not scene_of(MissionSession.step).is_empty() else 45.0      # (a story is watched)
	add_child(clock)
	_steps = ["intro", "practice"]
	if not _at_home():
		_steps.append("run")
	if not str(mission.get("special", "")).is_empty():
		_steps.append("special")
	_steps.append_array(["check", "celebrate"])
	if mission.has("steps"):   # a level of a stage knows its own way
		_steps.assign(mission["steps"])

	_root = KidUI.make_screen(self, Color(0.04, 0.1, 0.05, 0.12))
	_build_frame()
	TesterBar.put(self, _steps, jump)
	resized.connect(_fit)
	_fit()
	var first := not _steps.has(MissionSession.step) or MissionSession.step == _steps[0]
	if show_level and first and GameFrame.level > 0 and not _daily() and not MissionSession.awaiting_run:
		MissionSession.step = _steps[0]
		_level_card()
		return
	_show_step(MissionSession.step if _steps.has(MissionSession.step) else _steps[0])
	KidUI.open_screen(self, _root)


## "লেভেল ৫" and its name, before anything else; what comes first is loaded behind it.
func _level_card() -> void:
	var card := Control.new()
	card.name = "LevelCard"
	card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	var back := ColorRect.new()
	back.color = Color("0F5C43")
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(back)
	add_child(card)
	var board := Control.new()
	board.size = KidUI.BASE_SIZE
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(board)
	KidUI.fit_root(self, board)
	var rays := SunRays.new()
	rays.set("color", Color(1.0, 0.80, 0.30, 0.55))
	rays.position = Vector2(420, -110)
	rays.size = Vector2(760, 760)
	board.add_child(rays)
	var disc := Kit.pic("disc_gold", Vector2(270, 270), Vector2(665, 130))
	var number := Kit.label(KidUI.bn(GameFrame.level), 136, Color("6B3F0A"), Color(1, 0.95, 0.7, 0.7))
	number.position = Vector2(0, 20)
	number.size = Vector2(270, 200)
	disc.add_child(number)
	board.add_child(disc)
	for line: Array in [[Lang.f("লেভেল %s", KidUI.bn(GameFrame.level)), 96, 396.0, Color("FFE08A")], [str(mission.get("title", "")), 58, 520.0, Color.WHITE]]:
		var text := Kit.label(line[0], line[1], line[3], Color(0, 0.16, 0.10, 0.6))
		text.position = Vector2(100, line[2])
		text.size = Vector2(1400, 130)
		board.add_child(text)
	var fresh: Array = mission.get("new", [])   # the letters it brings, the first at the right
	for i in fresh.size():
		var text := str(ListenManager.get_letter(str(fresh[i])).get("letter", ""))
		var tile := KidUI.make_letter_tile(text, Vector2(120, 124), 66, Kit.GOLD)
		tile.position = Vector2(740.0 + 70.0 * (fresh.size() - 1) - 140.0 * i, 680)
		tile.size = tile.custom_minimum_size
		board.add_child(tile)
	KidUI.pop_in(disc)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	await get_tree().create_timer(1.6).timeout
	if not is_inside_tree():
		return
	_show_step(_steps[0])
	move_child(card, -1)
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_inside_tree():
		return
	var away := create_tween()
	away.tween_property(card, "modulate:a", 0.0, 0.35)
	away.tween_callback(card.queue_free)


## A practice for home (see the top).
func _at_home() -> bool:
	return bool(mission.get("home_practice", false))


## The little adventure of the day: beside the way, no stars, no prizes, and one may go whenever one likes.
func _daily() -> bool:
	return bool(mission.get("daily", false))


## The board of 1600x900 in the middle; the round buttons go out to the edges.
func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x <= 0.0:
		return
	var spare: Vector2 = KidUI.room(_root)
	_left.position = -spare
	_right.position = Vector2(spare.x, -spare.y)
	_root.get_node("Ribbon").position.y = 8.0 - spare.y
	if _classroom and is_instance_valid(_classroom) and MaktabStage.of(_classroom) and _way_in == null:
		MaktabStage.of(_classroom).call("settle")


## A game covers the cards and the maktab behind them: they are not drawn meanwhile.
func _process(_delta: float) -> void:
	if _classroom and is_instance_valid(_classroom):
		_place_doel()
	if _daily() and _activity != null and is_instance_valid(_activity) and _activity.has_method("rounds_played"):
		Daily.keep(MissionSession.step, maxi(0, int(_activity.call("rounds_played"))) + int((mission.get("began_at", {}) as Dictionary).get(MissionSession.step, 0)))
	var covered := _activity != null and is_instance_valid(_activity) and _activity.is_inside_tree()
	_root.visible = not covered
	if _classroom and is_instance_valid(_classroom):
		_classroom.visible = not covered
		_classroom.call("freeze", covered)


## Doel sits on the carpet; her words stand over her, at the free wall.
func _place_doel() -> void:
	var room := MaktabStage.of(_classroom)
	if room == null or _root.scale.x <= 0.0:
		return
	var at: Vector2 = (room.call("doel_spot") - _root.position) / _root.scale.x
	_doel.call("set_home", at)
	_doel.set("bubble_offset", Vector2(22.0 - _root.position.x / _root.scale.x, 222.0) - at)


func _build_frame() -> void:
	_left = Control.new()
	_right = Control.new()
	GameFrame.daily = _daily()
	GameFrame.level = int(mission.get("level", 1)) if _daily() else 0 if bool(mission.get("revision", false)) or _at_home() else Curriculum.mission_index(str(mission.get("id", ""))) + 1
	_root.add_child(GameFrame.ribbon(str(mission.get("title", "")), GameFrame.level))
	for edge: Control in [_left, _right]:
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(edge)
	var back: Button = Kit.RoundButton.new().setup("cream", 100.0, "s_leave", 0.72)
	back.name = "Back"
	back.position = Vector2(22, 18)
	back.pressed.connect(_close)
	_left.add_child(back)
	var close: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
	close.name = "Close"
	close.position = Vector2(1478, 18)
	close.pressed.connect(_go_home)
	_right.add_child(close)
	_dots = GameFrame.steps_row()
	_root.add_child(_dots)
	_content = Control.new()
	_content.size = KidUI.BASE_SIZE
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_content)
	_doel = Control.new()
	_doel.set_script(DoelHelperScript)
	_doel.set("home", Vector2(110, 810))
	_root.add_child(_doel)


func _update_dots(current: String) -> void:
	GameFrame.fill_steps(_dots, _steps, current)
	for dot: Control in _dots.get_children():      # (a long way shows only some of its steps)
		if dot.has_meta("step"):
			dot.tooltip_text = str(STEP_NAMES.get(dot.get_meta("step"), dot.get_meta("step")))


func _clear() -> void:
	_close_classroom()
	if _goal and is_instance_valid(_goal):
		_goal.queue_free()
	_goal = null
	for child in _content.get_children():
		child.queue_free()
	_doel.call("go_home")
	_doel.call("hide_help")


func _show_step(step: String) -> void:
	if not _steps.has(step):
		step = _steps[0]
	MissionSession.step = step
	if mission.has("steps") and step != "celebrate" and not _daily():
		Journey.keep_place(str(mission["id"]), step, MissionSession.results)
		if SAVE_FIRST.has(step):
			_save_early()
	_clear()
	UITheme.forget_letters()
	_update_dots(step)
	match step:
		"intro":
			_show_intro()
		"practice", "special":
			_show_activity_card(step)
		"run":
			_show_run_card()
		"check":
			_show_check_card()
		"celebrate":
			_show_celebrate()
		"look_again":                      # (only what went wrong at the lanterns; nothing: on)
			if _to_see_again().is_empty():
				_next_step()
			else:
				_launch_activity(step, step)
		_:
			if not scene_of(step).is_empty():
				_show_scene(step)
			else:
				_launch_activity(step, step)   # (in a stage one thing leads to the next, without a card)


## A long farewell comes after the last question: the level is saved before it begins, so that whoever is called away in the middle has lost nothing. What
## was won is kept with the place, and the celebration shows it afterwards (it saves nothing a second time).
const SAVE_FIRST := ["town_farewell", "isle_finale", "isle_open_b", "isle_living"]      # ("isle_open_b": the key in the great lock, 3.32)


func _save_early() -> void:
	if MissionSession.results.has("saved"):
		return
	var id := str(mission.get("id", ""))
	var stars := _stars_won()
	var was := {"was_passed": Journey.is_done(id) and Journey.is_passed(id), "best_before": Journey.stars(id)}
	var won := Journey.complete(mission, stars, MissionSession.weak_before)
	MissionSession.results["saved"] = {"stars": stars, "before": was, "won": won}
	Journey.keep_place(id, MissionSession.step, MissionSession.results)
	SaveManager.save_now()


func current_step() -> String:
	return MissionSession.step


func _next_step() -> void:
	var i := _steps.find(MissionSession.step)
	if i == _steps.size() - 1 and MissionSession.step != "celebrate":      # (3.32: the stars came before the last pages; now it is over)
		Journey.forget_place(str(mission.get("id", "")))
		SaveManager.save_now()
		_finish_session()
		next_requested.emit()
		return
	var next: String = _steps[mini(i + 1, _steps.size() - 1)]
	if PlayTime.is_time_up() and next != "celebrate" and (scene_of(next).is_empty() or PlayTime.is_long_over()):
		_rest(next)
		return
	_show_step(next)


## Only for whoever looks through the game (TesterBar): out of what is on now, whatever it is, and to that part of the level ("": the level is over, on to the next).
func jump(step: String) -> void:
	VoiceLines.stop()
	ListenManager.hush_letter()
	for child in get_children():
		if child == _activity or child.name in ["ConfirmPopup", "Goodbye", "LevelCard", "CoachOverlay"]:
			remove_child(child)
			child.queue_free()
	_activity = null
	if step.is_empty():
		if not Journey.is_done(str(mission.get("id", ""))):
			MissionSession.results["check"] = _as_if_passed()
			Journey.complete(mission, 3, MissionSession.weak_before)
			SaveManager.save_now()
		_finish_session()
		next_requested.emit()
		return
	if (_steps.find(step) >= _steps.find("celebrate") or SAVE_FIRST.has(step) or step.ends_with("certificate")) and not MissionSession.results.has("check"):
		MissionSession.results["check"] = _as_if_passed()
	MissionSession.awaiting_run = false
	_show_step(step)


func _as_if_passed() -> Dictionary:
	return {"stars": 3, "mistakes": 0, "rounds": 6, "hints": 0, "slips": 0, "helped": 0, "mixed": [], "errors": [], "missed": []}


## Today's time is over. Between two parts of a level is the place for the goodbye: the level goes on at the next part, tomorrow or as soon as a grown-up gives more time. (A told ending is still told, and
## the stars are always given.)
func _rest(next: String) -> void:
	MissionSession.step = next
	if _daily():
		Daily.keep(next, 0)
	elif mission.has("steps"):
		Journey.keep_place(str(mission["id"]), next, MissionSession.results)
	SaveManager.save_now()
	_clear()
	var card := Control.new()
	card.set_script(GoodbyeCard)
	card.name = "Goodbye"
	card.connect("closed", func(more_time: bool) -> void:
		if more_time:
			_show_step(next)
			return
		MissionSession.clear()
		home_requested.emit()
		closed.emit()
		queue_free())
	add_child(card)


# =============================================================================
# 1 Intro: the story and the letters
# =============================================================================

func _letters_new() -> Array[String]:
	var out: Array[String] = []
	for id in mission.get("new", []):
		out.append(str(id))
	return out


func _show_intro() -> void:
	# At home two that get mixed up are looked at side by side first.
	var pair: Array = mission.get("pair", [])
	if _at_home() and pair.size() == 2:
		_show_review([pair], func() -> void:
			mission.erase("pair")
			_show_step("intro"))
		return
	var id := str(mission.get("id", ""))
	var world := Curriculum.world_of(mission)
	var joined := world == Curriculum.WORLD_JOINED
	var story_line := "journey_revision" if bool(mission.get("revision", false)) else "%s_intro" % id
	var shown := _letters_new()
	var is_new := not shown.is_empty()
	if not is_new:
		for letter_id in Curriculum.mission_letters(mission):
			if shown.size() >= (9 if joined else 7):
				break
			shown.append(letter_id)
	_open_classroom()
	var room := MaktabStage.of(_classroom)
	var page: Control = LessonPage.new().setup(shown, _doel, room)
	page.connect("go", _next_step)
	_content.add_child(page)
	_lesson = page
	LessonSound.offer(_content, Vector2(800, 240), func() -> void: page.call("hear_all"))
	_doel.set("avoid_source", func() -> Array[Rect2]:
		var out: Array[Rect2] = [Rect2(400, 740, 800, 140)]
		for card: Control in page.get("cards"):
			out.append(Rect2(card.position, card.size))
		return out)
	_add_story_goal(id, world)
	# New letters introduce themselves one after the other (after Doel's
	# tour of a mission's steps, the very first time).
	var begin := func() -> void:
		if not is_inside_tree() or MissionSession.step != "intro":
			return
		_doel.call("say", story_line, "", 4.5)
		if joined:
			_doel.call("say_next", "intro_forms" if is_new else "intro_review", "", 4.0)
		if not is_new:
			return
		if not Journey.is_done(id):
			if world == Curriculum.WORLD_MUQ:
				_doel.call("say_next", "intro_mq", "", 4.0)
			elif world == Curriculum.WORLD_LETTERS:
				_doel.call("say_next", "intro_new_letters", "", 4.0)
		page.call("introduce")
	var tiles: Array[Control] = page.get("cards")
	_walk_in(func() -> void:
		page.call("arrive")
		if Tutorial.due("mission"):
			_start_mission_tour.call_deferred(tiles, page.get("go_button"), begin)
		else:
			begin.call())


## The village story: what this mission will build at home (small, at the top right).
func _add_story_goal(id: String, world: String) -> void:
	if bool(mission.get("revision", false)) or Journey.is_passed(id):
		return
	var step := VillageStory.step_for(int(Journey.done_count(world)) + 1, world)
	if step.is_empty():
		return
	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := KidUI.make_style(Kit.CREAM, Kit.GOLD, 3, 24, 8)
	style.content_margin_left = 20
	style.content_margin_right = 20
	pill.add_theme_stylebox_override("panel", style)
	var story := Kit.label(Lang.f("এবার গ্রামে আসবে:\n%s", str(step[2])), 24)
	story.name = "StoryGoal"
	story.add_theme_constant_override("line_spacing", -8)
	pill.add_child(story)
	_right.add_child(pill)
	_goal = pill
	pill.reset_size()
	pill.position = Vector2(1578.0 - pill.size.x, 142)


## Doel's first-mission tour: the trail at the top, the letter cards and "চলো" (once;
## then the letters come in). Each step explains itself when the child gets there.
func _start_mission_tour(tiles: Array[Control], go: Control, then: Callable) -> Control:
	var steps: Array = [{"target": _dots, "line": "tut_mission_steps", "gesture": "look"}]
	if not tiles.is_empty():
		steps.append({"target": tiles[0], "line": "tut_card_tap"})
	steps.append({"target": go, "line": "tut_mission_play"})
	var tour := CoachOverlayScript.new()
	tour.name = "CoachOverlay"
	tour.tour_id = "mission"
	tour.host_doel = _doel
	tour.steps = steps
	tour.finished.connect(func(_skipped: bool) -> void: then.call())
	add_child(tour)
	return tour


## The maktab classroom in 3D behind the intro (only while it shows).
func _open_classroom() -> void:
	if _classroom and is_instance_valid(_classroom):
		return
	_classroom = Stage3DScript.new()
	_classroom.name = "Classroom"
	_classroom.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_classroom)
	move_child(_classroom, 1)
	MaktabStage.build(_classroom, true)
	_classroom.call("join_still")
	var room := MaktabStage.of(_classroom)
	room.call("settle")
	if _doel:
		# One Doel on the screen: she sits in the class, on her own perch.
		room.call("seat_doel", _doel)
		_doel.set("show_bird", false)
		_doel.call("set_bubble_width", 270.0)
		_place_doel()


## The camera comes from the hero's open book back to the whole class while the
## cards wait; a tap skips it. then: the lesson begins.
func _walk_in(then: Callable) -> void:
	if not MaktabStage.ways_in:
		then.call()
		return
	_content.modulate.a = 0.0
	_way_in = Control.new()
	_way_in.name = "WayIn"
	_way_in.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_way_in.offset_top = 130.0   # the close button stays in reach
	_root.add_child(_way_in)
	var room := MaktabStage.of(_classroom)
	_way_in.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
			room.call("skip_enter"))
	_root.move_child(_way_in, _content.get_index() + 1)
	room.call("enter", func() -> void:
		_way_in.queue_free()
		_way_in = null
		create_tween().tween_property(_content, "modulate:a", 1.0, 0.25)
		then.call())


func _close_classroom() -> void:
	if _way_in:
		_way_in.queue_free()
		_way_in = null
		_content.modulate.a = 1.0
	if _doel and _classroom and is_instance_valid(_classroom) and MaktabStage.of(_classroom):
		_doel.set("show_bird", true)
		_doel.call("set_home", DOEL_CORNER)
		_doel.set("bubble_offset", Vector2(64, -64))
		_doel.call("set_bubble_width", 380.0)
		_doel.set("avoid_source", Callable())
		_lesson = null
	if _classroom and is_instance_valid(_classroom):
		_classroom.queue_free()
	_classroom = null


# =============================================================================
# 2 / 4 Practice and the special challenge
# =============================================================================

func _show_activity_card(step: String) -> void:
	var activity := str(mission.get(step, "firefly"))
	_doel.call("say", "practice_start" if step == "practice" else "special_start")
	var card := _make_step_card(_game_picture(activity),
		str(Curriculum.ACTIVITY_NAMES.get(activity, "")), VoiceLines.text(_act_line(activity)))
	var go := card.find_child("Go", true, false) as Button
	go.pressed.connect(_launch_activity.bind(step, activity))


func _game_picture(activity: String) -> Control:
	var i := maxi(ACTIVITIES.keys().find(activity), 0)
	var part := AtlasTexture.new()
	part.atlas = load(GAME_CARDS)
	part.region = Rect2(Vector2(i % GAME_CARDS_WIDE, i / GAME_CARDS_WIDE) * Vector2(GAME_CARD), GAME_CARD)
	var picture := TextureRect.new()
	picture.name = "Picture"
	picture.texture = part
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.size = GAME_CARD
	picture.position = Vector2(120, 24)
	return picture


func _make_step_card(picture: Control, title: String, line: String) -> Control:
	_open_classroom()
	var panel := _make_panel(Rect2(480, 214, 640, 646))
	panel.add_child(picture)
	if picture.name == "Picture":
		panel.add_child(Kit.rim(Rect2(picture.position, picture.size), 26.0, Color("E0A62B"), 4.0))
	var name_label := Kit.label(title, 56)
	name_label.position = Vector2(20, 262)
	name_label.size = Vector2(600, 74)
	panel.add_child(name_label)
	var line_label := Kit.label(line, 34, Color("4A5B4E"))
	line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line_label.add_theme_constant_override("line_spacing", -14)
	line_label.position = Vector2(52, 340)
	line_label.custom_minimum_size = Vector2(536, 150)
	line_label.set_deferred("size", Vector2(536, 150))
	panel.add_child(line_label)
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(160, 500)
	panel.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
	return panel


## A cream panel with a golden rim between the imam and the child.
func _make_panel(box: Rect2) -> Control:
	var panel := Control.new()
	panel.position = box.position
	panel.size = box.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(Kit.patch("panel", box.size + Vector2(30, 34), Vector2(-15, -12)))
	_content.add_child(panel)
	_doel.set("avoid_source", func() -> Array[Rect2]: return [box] as Array[Rect2])
	return panel


## Doel's line for a game: a World may have its own (World 6 spells words
## where World 3 joined letters).
func _act_line(activity: String) -> String:
	var own := "act_%s_%s" % [activity, Curriculum.world_of(mission)]
	return own if not VoiceLines.text(own).is_empty() else "act_%s" % activity


func _mission_letters() -> Array[String]:
	return Curriculum.mission_letters(mission)


func _launch_activity(step: String, activity: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var pilot := MkPilot.told(str(mission.get("id", "")), activity)
	var path := str(pilot.get("script", path_of(activity)))
	var game := Control.new()
	game.set_script(load(path))
	game.set("pool_override", _mission_letters())
	game.set("mission_mode", true)
	game.set("rounds_total", mini(AgePreset.rounds(), AgePreset.rounds_for(_mission_letters().size())))
	var told_line := str(((mission.get("set", {}) as Dictionary).get(activity, {}) as Dictionary).get("line", ""))
	game.set("intro_line", told_line if not told_line.is_empty() else str(STAGE_LINES[activity]) if STAGE_LINES.has(activity) else _act_line(activity))
	game.set("activity_id", activity)
	game.set("word_bank", Curriculum.mission_words(mission))
	game.set("known_only", mission.has("steps"))
	game.connect("finished", func(result: Dictionary) -> void:
		MissionSession.results[step] = result
		if activity in ["shape_check", "mk_check"]:      # (the check of the levels of stages 2 and 3)
			MissionSession.results["check"] = result
		elif activity.begins_with("last_"):   # (2.24: four games together are its check, twenty questions)
			var sum: Dictionary = (MissionSession.results.get("check", {}) as Dictionary).duplicate(true) if activity != "last_river" else {}
			for key: String in ["mistakes", "rounds", "hints", "slips", "helped"]:
				sum[key] = int(sum.get(key, 0)) + int(result.get(key, 0))
			var pairs: Array = game.get("wrong_pairs")
			sum["mixed"] = (sum.get("mixed", []) as Array) + pairs
			sum["errors"] = (sum.get("errors", []) as Array) + pairs.map(func(one: Array) -> Dictionary: return {"kind": "room", "item": one[0], "taken": one[1]})
			sum["missed"] = (sum.get("missed", []) as Array) + pairs.map(func(one: Array) -> Variant: return one[0])
			sum["stars"] = 3 if sum["mistakes"] < 2 else (2 if sum["mistakes"] < 6 else 1)
			MissionSession.results["check"] = sum
		elif activity in ["mk_memories"]:      # (3.29: the games of the memories. 3.32 asks nothing: its stars are the feast's)
			MissionSession.results["check"] = result
		elif activity.begins_with("mk_key_") or activity.begins_with("mk_exam_"):      # (3.30 the four parts of the key, 3.31 the five parts of the last reading: together they are the check)
			var sum: Dictionary = (MissionSession.results.get("check", {}) as Dictionary).duplicate(true) if activity not in ["mk_key_plan", "mk_exam_1"] else {}
			for key: String in ["mistakes", "rounds", "hints", "slips", "helped"]:
				sum[key] = int(sum.get(key, 0)) + int(result.get(key, 0))
			for key: String in ["mixed", "missed", "errors"]:
				sum[key] = (sum.get(key, []) as Array) + (result.get(key, []) as Array)
			MissionSession.results["check"] = sum
		elif activity == "light_final":    # (the check of its level)
			MissionSession.results["check"] = result.merged({"missed": game.call("to_see_again")})
		elif _own_checks().has(activity):      # (a later stage says itself which of its steps ask for the stars; several are added up)
			MissionSession.results["check"] = added(MissionSession.results.get("check", {}) if _own_checks().find(activity) > 0 and MissionSession.results.has("check") else {}, result)
		elif activity == "look_again":
			MissionSession.results["check"] = (MissionSession.results.get("check", {}) as Dictionary).merged({"fixed": int(game.get("fixed"))}, true)
		_activity = null
		_next_step())
	game.connect("closed", func() -> void:
		_activity = null
		if mission.has("steps"):
			_leave_or_again(step)
			return
		_show_step(step))
	var told: Dictionary = (mission.get("set", {}) as Dictionary).get(activity, {})
	for key: String in told:
		game.set(key, told[key])
	for key: String in pilot:
		if key != "script":
			game.set(key, pilot[key])
	if activity == "look_again":
		game.set("letters", _to_see_again())
	if _own_checks().has(activity):           # (asked for the stars: alike for every child of one age, and without Doel's help)
		game.set("assessment", true)
	_frame_game(game, step)


## The script of a game: one of ours, or one a later stage brings along.
static func path_of(activity: String) -> String:
	if ACTIVITIES.has(activity):
		return ACTIVITIES[activity]
	var own := StageBook.script_of(activity, "games")
	return own if not own.is_empty() else ACTIVITIES["firefly"]


## The script of a told part, "" when this step is none.
static func scene_of(step: String) -> String:
	return SCENES[step] if SCENES.has(step) else StageBook.script_of(step, "scenes")


## The steps of this level that ask for the stars, as its stage says (in the order of the level).
func _own_checks() -> Array:
	var stage := StageBook.of(Curriculum.world_of(mission)) if StageBook.has(Curriculum.world_of(mission)) else null
	return _steps.filter(func(step: String) -> bool: return stage.checks().has(step)) if stage else []


## Two parts of one check together.
static func added(before: Dictionary, result: Dictionary) -> Dictionary:
	if before.is_empty():
		return result.duplicate(true)
	var sum := before.duplicate(true)
	for key: String in ["mistakes", "rounds", "hints", "slips", "helped"]:
		sum[key] = int(sum.get(key, 0)) + int(result.get(key, 0))
	for key: String in ["mixed", "missed", "errors"]:
		sum[key] = (sum.get(key, []) as Array) + (result.get(key, []) as Array)
	return sum


func _to_see_again() -> Array:
	return LookAgain.after((MissionSession.results.get("check", {}) as Dictionary).get("missed", []), _mission_letters())


## A told part of a stage: it fills the screen and leads on by itself.
func _show_scene(step: String) -> void:
	var scene := Control.new()
	scene.set_script(load(scene_of(step)))
	var told: Dictionary = (mission.get("set", {}) as Dictionary).get(step, {})
	for key: String in told:
		scene.set(key, told[key])
	scene.connect("finished", func() -> void:
		_activity = null
		_next_step())
	scene.connect("closed", func() -> void:
		_activity = null
		_leave_or_again(step))
	_activity = scene
	add_child(scene)


## ← in a level of a stage: out of the level (it asks first), or this step once more.
func _leave_or_again(step: String) -> void:
	if _daily():
		_leave()
		return
	_open_classroom()
	if _steps.find(step) == 0:
		_leave()
		return
	_sure(_leave)
	var ask := get_node_or_null("ConfirmPopup")
	if ask:
		ask.tree_exited.connect(func() -> void:
			if is_inside_tree() and MissionSession.is_active() and _activity == null and not is_queued_for_deletion():
				_show_step.call_deferred(step))


# =============================================================================
# 3 The run
# =============================================================================

func _show_run_card() -> void:
	var kind := str(mission.get("kind", "bridge"))
	if str(mission.get("id", "")).begins_with("s3_"):   # (on the islands one thing leads to the next: the story says how one goes)
		MissionSession.ride = str(mission.get("ride", "runner"))
		_launch_run.call_deferred()
		return
	if _with_bird():   # (nothing to choose: the hoopoe of the village takes the child along)
		_doel.call("say", "run_bird", "", 4.6)
		get_tree().create_timer(4.4).timeout.connect(func() -> void:
			if is_inside_tree() and MissionSession.step == "run" and not MissionSession.awaiting_run:
				_launch_run())
		_open_classroom()
		return
	var touring := Tutorial.due("run")
	if not touring:
		_doel.call("say", "run_%s" % kind, "", 4.0)
	_open_classroom()
	var panel := _make_panel(Rect2(330, 214, 940, 646))
	var title := Kit.label(Lang.f("অভিযান: %s", str(Curriculum.KIND_NAMES.get(kind, ""))), 54)
	title.position = Vector2(20, 26)
	title.size = Vector2(900, 72)
	panel.add_child(title)
	var ask := Kit.label("কীসে চড়ে যাবে?", 36, Color("4A5B4E"))
	ask.position = Vector2(20, 104)
	ask.size = Vector2(900, 50)
	panel.add_child(ask)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	row.position = Vector2(20, 214)
	row.size = Vector2(900, 220)
	panel.add_child(row)
	if MissionSession.ride.is_empty():
		var suggested := str(mission.get("ride", ""))
		MissionSession.ride = suggested if AdventureMode.MODES.has(suggested) else AdventureMode.get_mode()
	for ride in AdventureMode.MODES:
		var chosen: bool = ride == MissionSession.ride
		var chip: Button = Kit.CardButton.new().setup(Vector2(156, 212), chosen)
		chip.name = "Ride_%s" % ride
		var art := chip.get("face") as Control
		# (The child's own ride, as on the page "কীভাবে যাবে?".)
		var view: Control = Kit.Portrait.new().setup(Vector2(148, 126), false)
		view.position = Vector2(4, 20)
		art.add_child(view)
		var label := Kit.label(RidePopup.ride_name(ride), 32)
		label.position = Vector2(0, 146)
		label.size = Vector2(156, 48)
		art.add_child(label)
		if ride == str(mission.get("ride", "")):
			KidUI.add_new_tag(chip, Vector2(-14, -22), "দোয়েল বলে")
		chip.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			MissionSession.ride = ride
			_show_step("run"))
		row.add_child(chip)
		view.call("ride", ride)
	var go: Button = Kit.PillButton.new().setup("চলো যাই", "green", Vector2(400, 116), 56, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(270, 500)
	go.pressed.connect(_launch_run)
	panel.add_child(go)
	KidUI.breathe(go, 0.03, 1.8)
	if touring:
		# The first run: Doel shows how to steer (swipe, or tap a card).
		var tour := CoachOverlayScript.new()
		tour.name = "CoachOverlay"
		tour.tour_id = "run"
		tour.host_doel = _doel
		tour.steps = [
			{"target": panel, "line": "run_%s" % kind, "gesture": "look"},
			{"picture": "lanes", "line": "tut_run_how", "gesture": "swipe"},
			{"target": go, "line": "tut_home_go", "go": true, "action": _launch_run},
		]
		add_child.call_deferred(tour)


func _with_bird() -> bool:
	return bool(((mission.get("set", {}) as Dictionary).get("run", {}) as Dictionary).get("bird", false))


## Sets up the mission's run and asks the home screen to start it.
func _launch_run() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var focus := _letters_new()
	var earlier: Array[String] = []
	for id in Curriculum.mission_letters(mission):
		if not focus.has(id):
			earlier.append(id)
	if focus.is_empty():
		focus = earlier
		earlier = []
	var festival := str(mission.get("kind", "")) == "festival"
	var needed := int(RUN_NEEDED.get(AgePreset.band(), 6)) + (1 if festival else 0)
	var told: Dictionary = (mission.get("set", {}) as Dictionary).get("run", {})
	if told.has("focus"):   # (a short run that asks only what the level names)
		focus.assign(told["focus"])
		earlier = []
		needed = int(told.get("needed", needed))
	ListenManager.mission_run = {
		"id": str(mission.get("id", "")), "title": str(mission.get("title", "")),
		"kind": str(mission.get("kind", "bridge")), "focus": focus, "earlier": earlier,
		# (In a stage no gate shows a letter the child has not met: two letters, two gates and a flower.)
		"config": {"lanes": mini(AgePreset.run_lanes(), maxi(2, focus.size() + earlier.size())) if mission.has("steps") else AgePreset.run_lanes(), "correct_needed": needed, "speed": 8.5,
			"gate_gap": 60.0, "similar_chance": 0.55 if festival else 0.3,
			"review_earlier": not earlier.is_empty(), "with_earlier": not earlier.is_empty()},
	}
	if str(mission.get("id", "")).begins_with("s2_"):
		# Stage 2 runs through the quarter of the town its story is in.
		ListenManager.mission_run["town"] = TownPlan.AREAS[clampi(int(mission.get("chapter", 6)) - 6, 0, 6)]["id"]
		if mission.get("chapter_end", false) and int(mission["chapter"]) < 12:
			ListenManager.mission_run["town_next"] = TownPlan.AREAS[int(mission["chapter"]) - 5]["id"]
	elif str(mission.get("id", "")).begins_with("s3_"):
		ListenManager.mission_run["town"] = preload("res://scripts/learning/isles/isle_plan.gd").area_of(int(str(mission["id"]).get_slice("_l", 1)))
	ListenManager.mission_run["cargo"] = str(mission.get("cargo", ""))
	ListenManager.mission_run.merge(MkPilot.told(str(mission.get("id", "")), "run"), true)
	ListenManager.mission_result = {}
	if _with_bird():
		ListenManager.mission_run["bird"] = true
		MissionSession.ride = "plane"
	AdventureMode.set_mode(MissionSession.ride if AdventureMode.MODES.has(MissionSession.ride) else AdventureMode.RUNNER)
	MissionSession.awaiting_run = true
	MissionSession.auto_open = true
	var chapter := Curriculum.chapter(int(mission.get("chapter", 1)))
	var stage: int = clampi(int(chapter.get("stage", 1)), 1, 5)
	run_requested.emit(stage, 1)
	_watch_the_run()


## Seconds after which a run that has not begun is offered once more. (Its scene takes the place of this one long before; loading holds the clock still.)
const RUN_WAITS := 5.0


## The run could not be opened (a file that did not come, a phone without memory): never an empty screen. A card stands there with "try again"; ← and ✕ lead out as always. Nothing is counted as done.
func _watch_the_run() -> void:
	if not SceneManager.change_failed.is_connected(_run_did_not_come):
		SceneManager.change_failed.connect(_run_did_not_come)
	create_tween().tween_callback(func() -> void:      # (a tween goes with this screen, a timer would outlive it)
		if not SceneManager.is_transitioning():
			_run_did_not_come()).set_delay(RUN_WAITS)


func _run_did_not_come(_scene: String = "") -> void:
	if not is_inside_tree() or MissionSession.step != "run" or not MissionSession.awaiting_run:
		return
	MissionSession.awaiting_run = false
	push_warning("MissionScreen: the run of %s did not open; it is offered again" % str(mission.get("id", "")))
	_clear()
	var card := _make_step_card(Kit.pic("i_field", Vector2(210, 210), Vector2(215, 40)), "অভিযান", "দৌড়টা খুলতে পারেনি। আরেকবার চেষ্টা করি।")
	(card.find_child("Go", true, false) as Button).pressed.connect(_launch_run)


## Back from the run (called by the home screen).
func on_run_returned() -> void:
	MissionSession.awaiting_run = false
	var result: Dictionary = ListenManager.mission_result.duplicate(true)
	ListenManager.mission_run = {}
	ListenManager.mission_result = {}
	if result.is_empty():
		_show_step("run")
		return
	MissionSession.results["run"] = result
	if not TesterBar.wanted.is_empty():
		var to := TesterBar.wanted
		TesterBar.wanted = ""
		_show_step(to)
		return
	var i := _steps.find("run")
	_show_step(_steps[i + 1])


# =============================================================================
# 5 The learning check
# =============================================================================

func _show_check_card() -> void:
	_doel.call("say", "check_start", "", 4.0)
	var card := _make_step_card(Kit.pic("medal", Vector2(202, 240), Vector2(219, 22)), "নিজে নিজে", "এবার দোয়েল চুপ করে দেখবে। যত সময় লাগে নাও।")
	(card.find_child("Go", true, false) as Button).pressed.connect(_launch_check)


func _launch_check() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var check := Control.new()
	check.set_script(LearningCheckScript)
	check.set("pool_override", _mission_letters())
	check.set("mission_mode", true)
	check.set("known_only", mission.has("steps"))
	check.set("rounds_total", AgePreset.check_questions(int(mission.get("check", 5))))
	check.set("dot_asks", ((mission.get("set", {}) as Dictionary).get("check", {}) as Dictionary).get("dot_asks", []).duplicate())
	check.connect("finished", func(result: Dictionary) -> void:
		result["mixed"] = check.get("mixed")
		result["errors"] = check.get("errors_made")
		MissionSession.results["check"] = result
		_activity = null
		_next_step())
	check.connect("closed", func() -> void:
		_activity = null
		_show_step("check"))
	_frame_game(check, "check")


## A game stands in the same frame as the lesson: the mission's name and steps on
## top, back to this step's card, and home.
func _frame_game(game: Control, step: String) -> void:
	game.set("frame_title", str(mission.get("title", "")))
	game.set("frame_steps", _steps)
	game.set("frame_step", step)
	game.connect("home_requested", func() -> void:
		_activity = null
		_show_step(step)   # (whoever stays finds the step's card)
		_go_home())
	if game.has_signal("time_over"):
		game.connect("time_over", func() -> void:
			_activity = null
			_rest(step))
	_activity = game
	add_child(game)


# =============================================================================
# 6 Celebrate
# =============================================================================

## Stars come from the check (what the child knows alone); a missing check
## falls back to the run.
static func stars_for(results: Dictionary) -> int:
	var check: Dictionary = results.get("check", {})
	if not check.is_empty():
		var rounds := maxi(1, int(check.get("rounds", 1)))
		var helped := int(check.get("helped", 0))      # (Doel showed the way: that is no mistake, but the third star is for what one finds alone)
		var acc := float(rounds - int(check.get("mistakes", 0)) - helped) / float(rounds)
		if acc >= 0.85:
			return 3
		acc += float(int(check.get("fixed", 0)) + helped) / float(rounds)   # (seen again and right by itself: enough to go on, not for the third star)
		return 2 if acc >= 0.6 else 1
	return clampi(int((results.get("run", {}) as Dictionary).get("stars", 1)), 1, 3)


## At a feast (1.22, 3.32) nothing is asked: three stars for being there, and nothing is written down as known.
func _stars_won() -> int:
	return 3 if bool(mission.get("feast", false)) else stars_for(MissionSession.results)


## The mission is saved first: whoever leaves from the look back loses nothing.
func _show_celebrate() -> void:
	if _daily():
		_thank_for_today()
		return
	if _at_home():
		_thank_at_home()
		return
	_stars = _stars_won()
	var id := str(mission.get("id", ""))
	_before = {"was_passed": Journey.is_done(id) and Journey.is_passed(id), "best_before": Journey.stars(id)}
	if MissionSession.results.has("saved"):
		var saved: Dictionary = MissionSession.results["saved"]
		_stars = int(saved["stars"])
		_before = saved["before"]
		_new_rewards.assign(saved["won"])
		Journey.forget_place(id)
		SaveManager.save_now()
	else:
		_new_rewards = Journey.complete(mission, _stars, MissionSession.weak_before)
	if _steps[-1] != "celebrate" and Journey.is_passed(id):      # (3.32: more is told after the stars; whoever goes now finds it next time)
		Journey.keep_place(id, _steps[_steps.find("celebrate") + 1], MissionSession.results)
		SaveManager.save_now()
	if _steps.has("light_final") and not Journey.is_passed(id):   # (next time only the lanterns, not the whole story)
		Journey.keep_place(id, "light_final", {})
	var some := to_mend((MissionSession.results.get("check", {}) as Dictionary).get("errors", []))
	var later := StageBook.has(Curriculum.world_of(mission))      # (a later stage shows a miss again in a game of its own, "mend" in its games(), or not at all: the cards here know letters and shapes)
	if some.is_empty() or MissionSession.results.has("mend") or later and StageBook.script_of("mend", "games").is_empty():
		_show_party()
	elif later:
		_mend(some, StageBook.script_of("mend", "games"))
	elif str(some[0]["item"]).begins_with("mk_"):
		_mend(some, "res://scripts/learning/isles/mk_mend.gd")
	else:
		_show_review(some.map(func(one: Dictionary) -> Array: return [one["item"], one["taken"]]), _mend.bind(some,
			"res://scripts/learning/town/shape_mend_again.gd" if str(mission.get("id", "")).begins_with("s2_") else "res://scripts/learning/activities/letters_mend.gd"))


## At most two mistakes of the check are looked at once more, what is known least first, each thing once. More would be a second test.
static func to_mend(errors: Array) -> Array:
	var out: Array = []
	var some := errors.filter(func(one: Dictionary) -> bool: return not str(one.get("taken", "")).is_empty() and one["taken"] != one["item"])
	some.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Mastery.score(a["item"]) < Mastery.score(b["item"]))
	for one: Dictionary in some:
		if out.size() < 2 and not out.any(func(o: Dictionary) -> bool: return o["item"] == one["item"] or o["item"] == one["taken"] and o["taken"] == one["item"]):
			out.append(one)
	return out


## One more question about each, asked in another way. The stars are given already and stay as they are.
func _mend(some: Array, path: String) -> void:
	_clear()
	_update_dots("celebrate")
	var game := Control.new()
	game.set_script(load(path))
	game.set("pool_override", _mission_letters())
	game.set("mission_mode", true)
	game.set("known_only", true)
	game.set("intro_line", "")
	game.set("activity_id", "mend")
	var told: Dictionary = (mission.get("set", {}) as Dictionary).get("mk_check", {})
	if told.has("at"):
		game.set("at", told["at"])
	game.set("errors", some)
	var on := func() -> void:
		_activity = null
		_show_party()
	game.connect("finished", func(result: Dictionary) -> void:
		MissionSession.results["mend"] = result
		on.call())
	game.connect("closed", on)
	_frame_game(game, "celebrate")


## The little adventure is over: what was met once more, and back to the story (or home). Nothing is counted out, nothing is missing.
func _thank_for_today() -> void:
	Daily.finish(mission)
	_clear()
	_update_dots("celebrate")
	_open_classroom()
	var panel := _make_panel(Rect2(440, 226, 720, 600))
	panel.name = "Thanks"
	var great := Kit.label("মাশাআল্লাহ!", 72)
	great.position = Vector2(20, 26)
	great.size = Vector2(680, 96)
	panel.add_child(great)
	var line := Kit.label("পুরনো বন্ধুদের সাথে আবার দেখা হলো", 38, Color("4A5B4E"))
	line.position = Vector2(20, 122)
	line.size = Vector2(680, 56)
	panel.add_child(line)
	var rows: Array = [[]]                   # (as in the book, the first at the right; what does not fit stands below)
	var free := 660.0
	for one: Dictionary in mission.get("asked", []):
		var text := str(ListenManager.get_letter(str(one["id"])).get("letter", ""))
		var box := clampf(44.0 + UITheme.font_arabic.get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, 50).x, 96.0, 320.0)
		if box > free:
			if rows.size() == 2:
				break
			rows.append([])
			free = 660.0
		var tile := KidUI.make_letter_tile(text, Vector2(box, 98), 50, Kit.GOLD)
		(tile.get_node("Letter") as Label).add_theme_font_size_override("font_size", 50)
		tile.size = Vector2(box, 98)
		(rows[-1] as Array).append(tile)
		free -= box + 12.0
	for r in rows.size():
		var wide: float = (rows[r] as Array).reduce(func(sum: float, tile: Control) -> float: return sum + tile.size.x + 12.0, -12.0)
		var x := 360.0 + wide * 0.5
		for tile: Control in rows[r]:
			x -= tile.size.x
			tile.position = Vector2(x, (228.0 if rows.size() == 1 else 188.0) + 108.0 * r)
			x -= 12.0
			panel.add_child(tile)
	var on: Button = Kit.PillButton.new().setup("গল্পে চলো", "green", Vector2(330, 116), 50, "s_arrow", true)
	on.name = "Story"
	on.position = Vector2(364, 418)
	on.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_finish_session()
		next_requested.emit())
	panel.add_child(on)
	var end: Button = Kit.PillButton.new().setup("শেষ", "green", Vector2(270, 116), 50, "s_check")
	end.name = "Done"
	end.position = Vector2(40, 418)
	end.pressed.connect(_close)
	panel.add_child(end)
	if not Daily.waiting(str(mission["world"])).is_empty():      # (whoever likes: another one. Nothing asks for it)
		var more: Button = Kit.PillButton.new().setup("আরেকটা", "blue", Vector2(220, 78), 34)
		more.name = "Another"
		more.position = Vector2(250, 536)
		more.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			mission = Daily.open(str(mission["world"]))
			_steps.assign(mission["steps"])
			MissionSession.start(mission, [] as Array[String])
			_show_step(_steps[0]))
		panel.add_child(more)
	KidUI.breathe(on, 0.03, 1.6)
	KidUI.pop_in(panel)
	_doel.call("say", "revision_done", "", 5.0)
	var room := MaktabStage.of(_classroom)
	if room:
		room.call("cheer")


## The practice is over: kind words, again or home. (What was answered is kept by Mastery.)
func _thank_at_home() -> void:
	var mixed: Array = (MissionSession.results.get("check", {}) as Dictionary).get("mixed", [])
	var done := func() -> void:
		_clear()
		_update_dots("celebrate")
		_open_classroom()
		var panel := _make_panel(Rect2(480, 230, 640, 560))
		panel.name = "Thanks"
		panel.add_child(Kit.pic("star", Vector2(150, 150), Vector2(245, 34)))
		var great := Kit.label("শাবাশ!", 76)
		great.position = Vector2(20, 184)
		great.size = Vector2(600, 100)
		panel.add_child(great)
		var line := Kit.label("আজকের অনুশীলন শেষ", 42, Color("4A5B4E"))
		line.position = Vector2(20, 284)
		line.size = Vector2(600, 60)
		panel.add_child(line)
		var again: Button = Kit.PillButton.new().setup("আবার", "green", Vector2(250, 106), 48, "s_turn_left")
		again.name = "Again"
		again.position = Vector2(56, 396)
		again.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			MissionSession.start(mission, [] as Array[String])
			_show_step("practice"))
		panel.add_child(again)
		var home: Button = Kit.PillButton.new().setup("শেষ", "green", Vector2(250, 106), 48, "s_check")
		home.name = "Done"
		home.position = Vector2(334, 396)
		home.pressed.connect(_go_home)
		panel.add_child(home)
		KidUI.pop_in(panel)
		_doel.call("say", "revision_done", "", 5.0)
		var room := MaktabStage.of(_classroom)
		if room:
			room.call("cheer")
	if mixed.is_empty():
		done.call()
	else:
		_show_review(mixed.slice(0, 2), done)


## What was mixed up in the check, one pair after the other, side by side and to
## hear: no question, nothing is counted. "চলো" leads on, at last to the celebration.
func _show_review(pairs: Array, then: Callable = Callable()) -> void:
	_update_dots(MissionSession.step if MissionSession.step == "intro" else "check")
	_open_classroom()
	var page: Control = LessonPage.new().setup_pair(pairs[0], _doel, MaktabStage.of(_classroom))
	page.name = "Review"
	page.connect("go", func() -> void:
		if pairs.size() > 1:
			page.queue_free()   # (the maktab stays)
			_show_review(pairs.slice(1), then)
			return
		if then.is_valid():
			then.call()
			return
		_clear()
		_update_dots("celebrate")
		_show_party())
	_content.add_child(page)
	_lesson = page
	_doel.set("avoid_source", func() -> Array[Rect2]:
		var out: Array[Rect2] = [Rect2(400, 740, 800, 140), Rect2(500, 192, 600, 80)]
		for card: Control in page.get("cards"):
			out.append(Rect2(card.position, card.size))
		return out)
	if MissionSession.step != "intro":
		_doel.call("say", "try_again_1", "", 2.0)
	page.call("arrive")
	page.call("introduce", 1.2)


## The village with what this mission brought, the stars, the prizes and the way on (CelebrationPage).
func _show_party() -> void:
	var id := str(mission.get("id", ""))
	var revision := bool(mission.get("revision", false))
	var passed := revision or Journey.is_passed(id)
	_close_classroom()
	_classroom = Stage3DScript.new()
	_classroom.name = "Party"
	_classroom.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_classroom.set("_board", KidUI.BASE_SIZE)   # (a squarer screen sees as much from side to side)
	add_child(_classroom)
	move_child(_classroom, 1)
	if passed and GameFrame.level > 0:
		var ribbon := _root.get_node("Ribbon")
		var at := ribbon.get_index()
		var high: float = ribbon.position.y
		ribbon.free()
		ribbon = GameFrame.ribbon(Lang.f("লেভেল %s শেষ!", KidUI.bn(GameFrame.level)))
		ribbon.position.y = high
		_root.add_child(ribbon)
		_root.move_child(ribbon, at)
	var has_village := false
	for reward in _new_rewards:
		has_village = has_village or Rewards.kind_of(reward) in ["village", "milestone"]
	var page: Control = CelebrationPage.new().setup(_classroom, _before.merged({"passed": passed, "stars": _stars, "won": _new_rewards,
		"revision": revision, "mission": mission, "village": has_village}))
	_content.add_child(page)
	page.connect("next", func() -> void:
		if _steps[-1] != "celebrate" and passed:
			_doel.call("hush")
			_next_step()
			return
		_finish_session()
		next_requested.emit())
	page.connect("village", func() -> void:
		_finish_session()
		village_requested.emit())
	page.connect("map", _close)
	# One Doel on the screen: she is at the party. Her words stand at the upper left.
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(180, 560))
	_doel.set("bubble_offset", Vector2(-156, -402))
	_doel.call("set_bubble_width", 330.0)
	var done_line := ("revision_done" if revision else "%s_done" % id) if passed else "practice_again"
	if passed and not revision and MissionSession.results.has("check"):
		_doel.call("say", "check_done", "", 2.0)
		_doel.call("say_next", done_line, "", 5.0)
	else:
		_doel.call("say", done_line, "", 5.0)
	_queue_milestone_lines()
	if not _new_rewards.is_empty():
		var new_area := false
		for reward in _new_rewards:
			new_area = new_area or Rewards.kind_of(reward) == "milestone"
		var reward_line := "village_new_area" if new_area else ("reward_village" if has_village else "reward_collection")
		get_tree().create_timer(2.0).timeout.connect(_say_reward_line.bind(reward_line))
	page.call("play")


func _say_reward_line(line: String) -> void:
	if is_inside_tree() and MissionSession.step == "celebrate":
		_doel.call("say_next", line, "", 3.0)


## After the mission's own line: a weak letter that is strong now, a
## finished part of the letter kingdom, or the whole kingdom.
func _queue_milestone_lines() -> void:
	for reward in _new_rewards:
		if reward.begins_with(Rewards.STAR_PREFIX):
			_doel.call("say_next", "weak_improved", reward.substr(Rewards.STAR_PREFIX.length()), 3.0)
			break
	if Curriculum.world_of(mission) != Curriculum.WORLD_LETTERS:
		return
	if bool(mission.get("world_end", false)) and _new_rewards.has("village_house"):
		if not mission.has("feast") or FeastLetters.progress().y == 29:   # ("you know all 29": only when it is true)
			_doel.call("say_next", "world_done", "", 4.0)
	elif bool(mission.get("chapter_end", false)):
		for reward in _new_rewards:
			if Rewards.CHAPTER_REWARDS.values().has(reward):
				_doel.call("say_next", "chapter_done", "", 3.5)
				break


func get_new_rewards() -> Array[String]:
	return _new_rewards


func get_stars() -> int:
	return _stars


func _finish_session() -> void:
	MissionSession.clear()


## Half-way through, leaving asks first: by a slip of the finger the adventure would
## have to begin anew.
func _sure(then: Callable) -> void:
	if _at_home() or _daily() or MissionSession.step in ["intro", "opening", "celebrate"] or not MissionSession.is_active():
		then.call()
		return
	if has_node("ConfirmPopup"):
		return
	var ask := ConfirmPopup.new("এখন চলে যাব?", Lang.f("অভিযানটা এখনো শেষ হয়নি। %s যা শেখা হয়েছে তা থাকবে।", ("পরে এলে এখান থেকেই শুরু হবে।" if mission.has("steps") else "পরে এলে আবার প্রথম থেকে শুরু হবে।")), "চলে যাই")
	ask.set("leaving", true)
	ask.no = "খেলতে থাকি"
	ask.agreed.connect(then)
	add_child(ask)


func _go_home() -> void:
	_sure(func() -> void:
		home_requested.emit()
		_leave())


func _close() -> void:
	_sure(_leave)


func _leave() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	VoiceLines.stop()
	ListenManager.hush_letter()
	if MissionSession.step == "celebrate":
		_finish_session()
	else:
		# Leaving half-way: the letters learned stay (Mastery); the mission starts
		# again from its beginning next time (a level of a stage: where it was).
		MissionSession.clear()
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _activity == null and not has_node("ConfirmPopup"):
		get_viewport().set_input_as_handled()
		_close()

