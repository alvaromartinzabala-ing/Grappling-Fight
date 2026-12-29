class_name MatchController
extends Node2D

const SHIAI_JO_INNER_X: float = 390.0
const SHIAI_JO_OUT_X: float = 440.0
const TATAMI_OUTER_X: float = 680.0
const SPAWN_OFFSET_X: float = 128.0
const MATE_TIME_LIMIT: float = 1.5
const JUDO_DURATION_SEC: float = 120.0
const GRAPPLING_DURATION_SEC: float = 180.0
const WRESTLING_DURATION_SEC: float = 120.0
const WRESTLING_TECH_FALL_DIFF: int = 10
const MATCH_OVER_DELAY_REAL_SEC: float = 0.85
const HITSTOP_SCALE: float = 0.04
const HITSTOP_REAL_SEC: float = 0.065
const IPPON_SLOWMO_SCALE: float = 0.25
const IPPON_SLOWMO_REAL_SEC: float = 0.45
const ROUND_RESET_REAL_SEC: float = 2.0
const TAKEDOWN_RESET_REAL_SEC: float = 1.6
const MATE_RESET_REAL_SEC: float = 1.15
const KUZUSHI_TRACK_W: float = 228.0
const STAMINA_TRACK_W: float = 228.0
const GROUND_TRACK_W: float = 204.0
const MAX_DUST_PARTICLES: int = 48
const MAX_CALLOUTS: int = 3
const CALLOUT_DURATION: float = 0.75

const PTS_TAKEDOWN: int = 2
const PTS_SWEEP: int = 2
const PTS_ESCAPE: int = 1
const PTS_NEAR_FALL: int = 2
const PTS_GUARD_PASS: int = 3
const PTS_MOUNT: int = 4
const PTS_BACK: int = 4

const JUDOKA_SCENE: PackedScene = preload("res://scenes/judoka.tscn")

@onready var camera: Camera2D = $Camera2D
@onready var backdrop: Node2D = $DojoBackdrop
@onready var grip_overlay: Node2D = $GripOverlay
@onready var joints_root: Node2D = $Joints
@onready var sound_fx: SoundFx = $SoundFx
@onready var dojo_music: DojoMusic = $DojoMusic
@onready var world_brightness: CanvasModulate = $WorldBrightness

@onready var top_bar: Control = $HUD/TopBar
@onready var controls_bar: Control = $HUD/ControlsBar
@onready var controls_guide_label: Label = $HUD/ControlsBar/GuideLabel
@onready var p1_score_label: Label = $HUD/TopBar/P1Card/P1Row/P1Panel/HBox/ScoreValue
@onready var p2_name_label: Label = $HUD/TopBar/P2Card/P2Row/P2Panel/HBox/NameLabel
@onready var p2_score_label: Label = $HUD/TopBar/P2Card/P2Row/P2Panel/HBox/ScoreValue
@onready var p1_name_label: Label = $HUD/TopBar/P1Card/P1Row/P1Panel/HBox/NameLabel
@onready var p1_waza_label: Label = $HUD/TopBar/P1Card/P1Row/P1Panel/HBox/WazaPips
@onready var p2_waza_label: Label = $HUD/TopBar/P2Card/P2Row/P2Panel/HBox/WazaPips
@onready var p1_kuzushi_track: Control = $HUD/TopBar/P1Card/P1Row/P1Panel/KuzushiTrack
@onready var p2_kuzushi_track: Control = $HUD/TopBar/P2Card/P2Row/P2Panel/KuzushiTrack
@onready var p1_kuzushi_bar: ColorRect = $HUD/TopBar/P1Card/P1Row/P1Panel/KuzushiTrack/Fill
@onready var p2_kuzushi_bar: ColorRect = $HUD/TopBar/P2Card/P2Row/P2Panel/KuzushiTrack/Fill
@onready var p1_stamina_bar: ColorRect = $HUD/TopBar/P1Card/P1Row/P1Panel/StaminaTrack/Fill
@onready var p2_stamina_bar: ColorRect = $HUD/TopBar/P2Card/P2Row/P2Panel/StaminaTrack/Fill
@onready var mode_label: Label = $HUD/TopBar/CenterCard/CenterPanel/ModeBadge
@onready var clock_label: Label = $HUD/TopBar/CenterCard/CenterPanel/ClockLabel
@onready var round_label: Label = $HUD/TopBar/CenterCard/CenterPanel/RoundInfo
@onready var banner_label: Label = $HUD/BannerLabel
@onready var sub_banner_label: Label = $HUD/SubBannerLabel

@onready var ground_hud: Control = $HUD/TopBar/CenterCard/CenterPanel/GroundHUD
@onready var ground_pos_label: Label = $HUD/TopBar/CenterCard/CenterPanel/GroundHUD/PosLabel
@onready var ground_fill: ColorRect = $HUD/TopBar/CenterCard/CenterPanel/GroundHUD/Track/Fill
@onready var action_dock: Control = $HUD/ActionDock
@onready var dock_row: HBoxContainer = $HUD/ActionDock/DockPanel/Row

const VS_DURATION_REAL_SEC: float = 1.20
const AMBIENT_MOTE_COUNT: int = 24
const BELT_NAMES: Array[String] = ["CINTURÓN BLANCO", "CINTURÓN AZUL", "CINTURÓN VIOLETA", "CINTURÓN NEGRO"]
const BELT_COLORS: Array[Color] = [Color("EAE3D2"), Color("2D6FD4"), Color("7E4EB8"), Color("1D1B18")]

@onready var title_screen: Control = $HUD/TitleScreen
@onready var left_rail: PanelContainer = $HUD/TitleScreen/LeftRail
@onready var records_card: PanelContainer = $HUD/TitleScreen/RecordsCard
@onready var btn_play: Button = $HUD/TitleScreen/LeftRail/VBox/Buttons/PlayBtn
@onready var btn_career: Button = $HUD/TitleScreen/LeftRail/VBox/Buttons/CareerBtn
@onready var btn_practice: Button = $HUD/TitleScreen/LeftRail/VBox/Buttons/PracticeBtn
@onready var btn_title_wardrobe: Button = $HUD/TitleScreen/LeftRail/VBox/Buttons/TitleWardrobeBtn
@onready var btn_title_ach: Button = $HUD/TitleScreen/LeftRail/VBox/Buttons/TitleAchBtn
@onready var btn_title_guide: Button = $HUD/TitleScreen/TitleGuideBtn
@onready var btn_title_options: Button = $HUD/TitleScreen/LeftRail/VBox/Buttons/TitleOptionsBtn
@onready var btn_quit: Button = $HUD/TitleScreen/LeftRail/VBox/Buttons/QuitBtn
@onready var version_label: Label = $HUD/TitleScreen/LeftRail/VBox/BetaRow/VersionLabel
@onready var btn_update: Button = $HUD/TitleScreen/LeftRail/VBox/FooterRow/UpdateBtn
@onready var btn_github: Button = $HUD/TitleScreen/LeftRail/VBox/FooterRow/GithubBtn
@onready var btn_report_issue: Button = $HUD/TitleScreen/LeftRail/VBox/FooterRow/ReportIssueBtn
@onready var btn_lang_pill: Button = $HUD/TitleScreen/LeftRail/VBox/FooterRow/LangPillBtn
@onready var update_status_label: Label = $HUD/TitleScreen/LeftRail/VBox/UpdateStatusLabel
@onready var records_belt_label: Label = $HUD/TitleScreen/RecordsCard/VBox/HeaderRow/RecordsBeltLabel
@onready var records_stats_label: Label = $HUD/TitleScreen/RecordsCard/VBox/RecordsStatsLabel
@onready var btn_records_open: Button = $HUD/TitleScreen/RecordsCard/RecordsOpenBtn

@onready var setup_screen: Control = $HUD/SetupScreen
@onready var btn_rule_judo: Button = $HUD/SetupScreen/Panel/VBox/ModeGrid/RuleJudo
@onready var sub_rule_row: Control = $HUD/SetupScreen/Panel/VBox/SubRuleRow
@onready var btn_rule_classic: Button = $HUD/SetupScreen/Panel/VBox/SubRuleRow/RuleClassic
@onready var btn_rule_sub: Button = $HUD/SetupScreen/Panel/VBox/SubRuleRow/RuleSubOnly
@onready var btn_rule_grappling: Button = $HUD/SetupScreen/Panel/VBox/ModeGrid/RuleGrappling
@onready var btn_rule_wrestling: Button = $HUD/SetupScreen/Panel/VBox/ModeGrid/RuleWrestling
@onready var btn_attire_gi: Button = $HUD/SetupScreen/Panel/VBox/AttireRow/AttireGi
@onready var btn_attire_nogi: Button = $HUD/SetupScreen/Panel/VBox/AttireRow/AttireNoGi
@onready var btn_cos_ivory: Button = $HUD/SetupScreen/Panel/VBox/CosmeticRow/CosIvory
@onready var btn_cos_charcoal: Button = $HUD/SetupScreen/Panel/VBox/CosmeticRow/CosCharcoal
@onready var btn_cos_crimson: Button = $HUD/SetupScreen/Panel/VBox/CosmeticRow/CosCrimson
@onready var btn_cos_gold: Button = $HUD/SetupScreen/Panel/VBox/CosmeticRow/CosGold
@onready var btn_mode_ai: Button = $HUD/SetupScreen/Panel/VBox/ModeRow/ModeVSAI
@onready var btn_mode_2p: Button = $HUD/SetupScreen/Panel/VBox/ModeRow/Mode2P
@onready var btn_mode_tournament: Button = $HUD/SetupScreen/Panel/VBox/ModeRow/ModeTournament
@onready var tournament_section: Control = $HUD/SetupScreen/Panel/VBox/TournamentSection
@onready var btn_tour_4: Button = $HUD/SetupScreen/Panel/VBox/TournamentSection/TourRow/TourSize4
@onready var btn_tour_8: Button = $HUD/SetupScreen/Panel/VBox/TournamentSection/TourRow/TourSize8
@onready var diff_section: Control = $HUD/SetupScreen/Panel/VBox/DiffSection
@onready var btn_diff_0: Button = $HUD/SetupScreen/Panel/VBox/DiffSection/DiffRow/Diff0
@onready var btn_diff_1: Button = $HUD/SetupScreen/Panel/VBox/DiffSection/DiffRow/Diff1
@onready var btn_diff_2: Button = $HUD/SetupScreen/Panel/VBox/DiffSection/DiffRow/Diff2
@onready var btn_diff_3: Button = $HUD/SetupScreen/Panel/VBox/DiffSection/DiffRow/Diff3
@onready var btn_setup_back: Button = $HUD/SetupScreen/Panel/VBox/FooterRow/SetupBackBtn
@onready var btn_start: Button = $HUD/SetupScreen/Panel/VBox/FooterRow/StartBtn

@onready var vs_screen: Control = $HUD/VsScreen
@onready var vs_sash: ColorRect = $HUD/VsScreen/Sash
@onready var vs_p1_name_label: Label = $HUD/VsScreen/Center/VBox/MatchRow/P1Name
@onready var vs_p2_name_label: Label = $HUD/VsScreen/Center/VBox/MatchRow/P2Name
@onready var vs_meta_label: Label = $HUD/VsScreen/Center/VBox/VsMetaLabel

@onready var options_screen: Control = $HUD/OptionsScreen
@onready var tab_video_btn: Button = $HUD/OptionsScreen/Center/Card/VBox/TabRow/TabVideoBtn
@onready var tab_audio_btn: Button = $HUD/OptionsScreen/Center/Card/VBox/TabRow/TabAudioBtn
@onready var tab_controls_btn: Button = $HUD/OptionsScreen/Center/Card/VBox/TabRow/TabControlsBtn
@onready var video_pane: Control = $HUD/OptionsScreen/Center/Card/VBox/VideoPane
@onready var btn_opt_language: Button = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/LanguageBtn
@onready var audio_pane: Control = $HUD/OptionsScreen/Center/Card/VBox/AudioPane
@onready var controls_pane: Control = $HUD/OptionsScreen/Center/Card/VBox/ControlsPane
@onready var fullscreen_toggle: CheckButton = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/FullscreenToggle
@onready var btn_res_1280: Button = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/ResRow/Res1280
@onready var btn_res_1600: Button = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/ResRow/Res1600
@onready var btn_res_1920: Button = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/ResRow/Res1920
@onready var btn_fps_30: Button = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/FpsRow/Fps30
@onready var btn_fps_60: Button = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/FpsRow/Fps60
@onready var btn_fps_120: Button = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/FpsRow/Fps120
@onready var btn_fps_0: Button = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/FpsRow/Fps0
@onready var brightness_slider: HSlider = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/BrightnessRow/BrightnessSlider
@onready var brightness_val_label: Label = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/BrightnessRow/BrightnessVal
@onready var btn_part_0: Button = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/ParticleRow/Part0
@onready var btn_part_1: Button = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/ParticleRow/Part1
@onready var btn_part_2: Button = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/ParticleRow/Part2
@onready var btn_part_3: Button = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/ParticleRow/Part3
@onready var show_fps_toggle: CheckButton = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/TogglesRow/ShowFpsToggle
@onready var skip_intro_toggle: CheckButton = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/TogglesRow/SkipIntroToggle
@onready var dock_toggle: CheckButton = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/MiscTogglesRow/DockToggle
@onready var title_demo_toggle: CheckButton = $HUD/OptionsScreen/Center/Card/VBox/VideoPane/MiscTogglesRow/TitleDemoToggle
@onready var master_slider: HSlider = $HUD/OptionsScreen/Center/Card/VBox/AudioPane/MasterRow/MasterSlider
@onready var master_val_label: Label = $HUD/OptionsScreen/Center/Card/VBox/AudioPane/MasterRow/MasterVal
@onready var music_slider: HSlider = $HUD/OptionsScreen/Center/Card/VBox/AudioPane/MusicRow/MusicSlider
@onready var music_val_label: Label = $HUD/OptionsScreen/Center/Card/VBox/AudioPane/MusicRow/MusicVal
@onready var sfx_slider: HSlider = $HUD/OptionsScreen/Center/Card/VBox/AudioPane/SfxRow/SfxSlider
@onready var sfx_val_label: Label = $HUD/OptionsScreen/Center/Card/VBox/AudioPane/SfxRow/SfxVal
@onready var ui_slider: HSlider = $HUD/OptionsScreen/Center/Card/VBox/AudioPane/UiRow/UiSlider
@onready var ui_val_label: Label = $HUD/OptionsScreen/Center/Card/VBox/AudioPane/UiRow/UiVal
@onready var mute_toggle: CheckButton = $HUD/OptionsScreen/Center/Card/VBox/AudioPane/MuteToggle
@onready var crowd_ambient_toggle: CheckButton = $HUD/OptionsScreen/Center/Card/VBox/AudioPane/CrowdAmbientToggle
@onready var btn_ctrl_mouse: Button = $HUD/OptionsScreen/Center/Card/VBox/ControlsPane/CtrlRow/CtrlMouseBtn
@onready var btn_ctrl_kb: Button = $HUD/OptionsScreen/Center/Card/VBox/ControlsPane/CtrlRow/CtrlKbBtn
@onready var bind_grid: GridContainer = $HUD/OptionsScreen/Center/Card/VBox/ControlsPane/BindGrid
@onready var bind_status_label: Label = $HUD/OptionsScreen/Center/Card/VBox/ControlsPane/BindStatusLabel
@onready var joy_status_label: Label = $HUD/OptionsScreen/Center/Card/VBox/ControlsPane/GamepadRow/JoyStatusLabel
@onready var btn_glyph_mode: Button = $HUD/OptionsScreen/Center/Card/VBox/ControlsPane/GamepadRow/GlyphModeBtn
@onready var btn_reset_binds: Button = $HUD/OptionsScreen/Center/Card/VBox/ControlsPane/ResetBindsBtn
@onready var btn_opt_reset: Button = $HUD/OptionsScreen/Center/Card/VBox/OptFooter/OptResetBtn
@onready var btn_opt_back: Button = $HUD/OptionsScreen/Center/Card/VBox/OptFooter/OptBackBtn

@onready var achievements_overlay: Control = $HUD/AchievementsOverlay
@onready var ach_summary_label: Label = $HUD/AchievementsOverlay/Center/Card/VBox/AchSummaryLabel
@onready var ach_grid: GridContainer = $HUD/AchievementsOverlay/Center/Card/VBox/AchGrid
@onready var btn_ach_close: Button = $HUD/AchievementsOverlay/Center/Card/VBox/AchCloseBtn
@onready var achievement_toast: PanelContainer = $HUD/AchievementToast
@onready var toast_title_label: Label = $HUD/AchievementToast/VBox/ToastTitle
@onready var fps_overlay: PanelContainer = $HUD/FpsOverlay
@onready var fps_label: Label = $HUD/FpsOverlay/FpsLabel

@onready var pause_overlay: Control = $HUD/PauseOverlay
@onready var btn_resume: Button = $HUD/PauseOverlay/Center/PauseCard/Cols/LeftActions/ResumeBtn
@onready var btn_restart_match: Button = $HUD/PauseOverlay/Center/PauseCard/Cols/LeftActions/RestartMatchBtn
@onready var btn_pause_options: Button = $HUD/PauseOverlay/Center/PauseCard/Cols/LeftActions/PauseOptionsBtn
@onready var btn_pause_guide: Button = $HUD/PauseOverlay/Center/PauseCard/Cols/LeftActions/PauseGuideBtn
@onready var btn_menu: Button = $HUD/PauseOverlay/Center/PauseCard/Cols/LeftActions/MenuBtn
@onready var pause_tech_list: VBoxContainer = $HUD/PauseOverlay/Center/PauseCard/Cols/RightTech/PauseTechList
@onready var practice_pause_section: Control = $HUD/PauseOverlay/Center/PauseCard/Cols/RightTech/PracticePauseSection
@onready var btn_dummy_idle: Button = $HUD/PauseOverlay/Center/PauseCard/Cols/RightTech/PracticePauseSection/DummyRow/DummyIdleBtn
@onready var btn_dummy_def: Button = $HUD/PauseOverlay/Center/PauseCard/Cols/RightTech/PracticePauseSection/DummyRow/DummyDefBtn
@onready var btn_dummy_spar: Button = $HUD/PauseOverlay/Center/PauseCard/Cols/RightTech/PracticePauseSection/DummyRow/DummySparBtn
@onready var btn_live_gi: Button = $HUD/PauseOverlay/Center/PauseCard/Cols/RightTech/PracticePauseSection/AttRow/LiveGiBtn
@onready var btn_live_nogi: Button = $HUD/PauseOverlay/Center/PauseCard/Cols/RightTech/PracticePauseSection/AttRow/LiveNoGiBtn

@onready var practice_overlay: Control = $HUD/PracticeOverlay
@onready var btn_start_tutorial: Button = $HUD/PracticeOverlay/Center/Card/VBox/Cols/TutorialCard/VBox/StartTutorialBtn
@onready var btn_fmode_judo: Button = $HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeModeRow/FModeJudo
@onready var free_sub_rule_row: Control = $HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeSubRuleRow
@onready var btn_fmode_classic: Button = $HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeSubRuleRow/FModeClassic
@onready var btn_fmode_sub: Button = $HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeSubRuleRow/FModeSub
@onready var btn_fmode_grap: Button = $HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeModeRow/FModeGrap
@onready var btn_fmode_wrest: Button = $HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeModeRow/FModeWrest
@onready var btn_fatt_gi: Button = $HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeAttRow/FAttGi
@onready var btn_fatt_nogi: Button = $HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeAttRow/FAttNoGi
@onready var btn_fdummy_idle: Button = $HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeDummyRow/FDummyIdle
@onready var btn_fdummy_def: Button = $HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeDummyRow/FDummyDef
@onready var btn_fdummy_spar: Button = $HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeDummyRow/FDummySpar
@onready var btn_start_free: Button = $HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/StartFreeBtn
@onready var btn_practice_back: Button = $HUD/PracticeOverlay/Center/Card/VBox/PracticeBackBtn

@onready var tutorial_banner: Control = $HUD/TutorialBanner
@onready var tut_step_label: Label = $HUD/TutorialBanner/Card/VBox/Header/StepLabel
@onready var tut_title_label: Label = $HUD/TutorialBanner/Card/VBox/Header/TitleLabel
@onready var tut_instr_label: Label = $HUD/TutorialBanner/Card/VBox/InstrLabel
@onready var tut_prog_fill: ColorRect = $HUD/TutorialBanner/Card/VBox/ProgTrack/Fill
@onready var btn_tut_skip: Button = $HUD/TutorialBanner/Card/VBox/Header/SkipBtn
@onready var btn_tut_exit: Button = $HUD/TutorialBanner/Card/VBox/Header/ExitBtn

@onready var tutorial_done_overlay: Control = $HUD/TutorialDoneOverlay
@onready var btn_tut_go_combat: Button = $HUD/TutorialDoneOverlay/Center/Card/VBox/GoCombatBtn
@onready var btn_tut_go_free: Button = $HUD/TutorialDoneOverlay/Center/Card/VBox/GoFreeBtn

@onready var guide_overlay: Control = $HUD/GuideOverlay
@onready var guide_tab_controls: Button = $HUD/GuideOverlay/Center/GuideCard/VBox/GuideTabRow/GTabControls
@onready var guide_tab_throws: Button = $HUD/GuideOverlay/Center/GuideCard/VBox/GuideTabRow/GTabThrows
@onready var guide_tab_ground: Button = $HUD/GuideOverlay/Center/GuideCard/VBox/GuideTabRow/GTabGround
@onready var guide_tab_subs: Button = $HUD/GuideOverlay/Center/GuideCard/VBox/GuideTabRow/GTabSubs
@onready var guide_controls_pane: Control = $HUD/GuideOverlay/Center/GuideCard/VBox/ControlsPane
@onready var guide_tech_pane: Control = $HUD/GuideOverlay/Center/GuideCard/VBox/TechPane
@onready var guide_tech_list: VBoxContainer = $HUD/GuideOverlay/Center/GuideCard/VBox/TechPane/TechList
@onready var guide_tech_preview: TechniquePreview2D = $HUD/GuideOverlay/Center/GuideCard/VBox/TechPane/DetailCol/TechPreview
@onready var guide_tech_name_label: Label = $HUD/GuideOverlay/Center/GuideCard/VBox/TechPane/DetailCol/TechInfoCard/VBox/HeaderRow/TechNameLabel
@onready var guide_tech_badges_row: HBoxContainer = $HUD/GuideOverlay/Center/GuideCard/VBox/TechPane/DetailCol/TechInfoCard/VBox/HeaderRow/TechBadgesRow
@onready var guide_tech_key_label: Label = $HUD/GuideOverlay/Center/GuideCard/VBox/TechPane/DetailCol/TechInfoCard/VBox/TechKeyLabel
@onready var guide_tech_exec_label: Label = $HUD/GuideOverlay/Center/GuideCard/VBox/TechPane/DetailCol/TechInfoCard/VBox/TechExecLabel
@onready var guide_tech_defend_label: Label = $HUD/GuideOverlay/Center/GuideCard/VBox/TechPane/DetailCol/TechInfoCard/VBox/TechDefendLabel
@onready var guide_stand_rows: VBoxContainer = $HUD/GuideOverlay/Center/GuideCard/VBox/ControlsPane/Cols/StandCol/StandRows
@onready var guide_ground_rows: VBoxContainer = $HUD/GuideOverlay/Center/GuideCard/VBox/ControlsPane/Cols/GroundCol/GroundRows
@onready var btn_close_guide: Button = $HUD/GuideOverlay/Center/GuideCard/VBox/CloseGuideBtn

@onready var wardrobe_screen: Control = $HUD/WardrobeScreen
@onready var btn_prev_gi: Button = $HUD/WardrobeScreen/Panel/VBox/PreviewRow/PrevGiBtn
@onready var btn_prev_nogi: Button = $HUD/WardrobeScreen/Panel/VBox/PreviewRow/PrevNoGiBtn
@onready var btn_prev_singlet: Button = $HUD/WardrobeScreen/Panel/VBox/PreviewRow/PrevSingletBtn
@onready var ward_belt_summary: Label = $HUD/WardrobeScreen/Panel/VBox/WardBeltSummary
@onready var ward_belt_fill: ColorRect = $HUD/WardrobeScreen/Panel/VBox/WardBeltTrack/Fill
@onready var btn_belt_auto: Button = $HUD/WardrobeScreen/Panel/VBox/BeltRow/BeltAuto
@onready var btn_belt_white: Button = $HUD/WardrobeScreen/Panel/VBox/BeltRow/BeltWhite
@onready var btn_belt_blue: Button = $HUD/WardrobeScreen/Panel/VBox/BeltRow/BeltBlue
@onready var btn_belt_purple: Button = $HUD/WardrobeScreen/Panel/VBox/BeltRow/BeltPurple
@onready var btn_belt_black: Button = $HUD/WardrobeScreen/Panel/VBox/BeltRow/BeltBlack
@onready var btn_ward_cos_ivory: Button = $HUD/WardrobeScreen/Panel/VBox/WardCosRow/WardCosIvory
@onready var btn_ward_cos_charcoal: Button = $HUD/WardrobeScreen/Panel/VBox/WardCosRow/WardCosCharcoal
@onready var btn_ward_cos_crimson: Button = $HUD/WardrobeScreen/Panel/VBox/WardCosRow/WardCosCrimson
@onready var btn_ward_cos_gold: Button = $HUD/WardrobeScreen/Panel/VBox/WardCosRow/WardCosGold
@onready var ward_cos_req_label: Label = $HUD/WardrobeScreen/Panel/VBox/WardCosReqLabel
@onready var btn_ward_theme_trad: Button = $HUD/WardrobeScreen/Panel/VBox/WardThemeRow/WardThemeTrad
@onready var btn_ward_theme_tourn: Button = $HUD/WardrobeScreen/Panel/VBox/WardThemeRow/WardThemeTourn
@onready var btn_ward_theme_night: Button = $HUD/WardrobeScreen/Panel/VBox/WardThemeRow/WardThemeNight
@onready var ward_theme_req_label: Label = $HUD/WardrobeScreen/Panel/VBox/WardThemeReqLabel
@onready var btn_ward_back: Button = $HUD/WardrobeScreen/Panel/VBox/WardBackBtn

@onready var records_overlay: Control = $HUD/RecordsOverlay
@onready var rec_summary_label: Label = $HUD/RecordsOverlay/Center/Card/VBox/RecSummaryLabel
@onready var disc_stats_list: VBoxContainer = $HUD/RecordsOverlay/Center/Card/VBox/Cols/LeftCol/DiscStatsList
@onready var finish_stats_label: Label = $HUD/RecordsOverlay/Center/Card/VBox/Cols/LeftCol/FinishStatsLabel
@onready var recent_matches_list: VBoxContainer = $HUD/RecordsOverlay/Center/Card/VBox/Cols/RightCol/RecentMatchesList
@onready var btn_rec_reset: Button = $HUD/RecordsOverlay/Center/Card/VBox/Footer/RecResetBtn
@onready var btn_rec_close: Button = $HUD/RecordsOverlay/Center/Card/VBox/Footer/RecCloseBtn

@onready var over_overlay: Control = $HUD/MatchOverOverlay
@onready var winner_label: Label = $HUD/MatchOverOverlay/Center/OverCard/VBox/WinnerLabel
@onready var final_score_label: Label = $HUD/MatchOverOverlay/Center/OverCard/VBox/FinalScoreLabel
@onready var stats_label: Label = $HUD/MatchOverOverlay/Center/OverCard/VBox/StatsLabel
@onready var btn_rematch: Button = $HUD/MatchOverOverlay/Center/OverCard/VBox/RematchBtn
@onready var btn_over_menu: Button = $HUD/MatchOverOverlay/Center/OverCard/VBox/OverMenuBtn

var settings: SettingsManager = SettingsManager.new()
var progression: ProgressionManager = ProgressionManager.new()
var tutorial: TutorialController = TutorialController.new()
var tournament: TournamentManager = TournamentManager.new()
var update_manager: UpdateManager
var practice_free_active: bool = false
var _setup_tournament_mode: bool = false
var _setup_tournament_size: int = 8
var _active_tour_round_label: String = ""
var _active_tour_opp_name: String = ""
var _tournament_overlay: Control
var _tour_title_label: Label
var _tour_round_label: Label
var _tour_status_label: Label
var _tour_bracket_row: HBoxContainer
var _tour_history_row: HBoxContainer
var _btn_tour_primary: Button
var _btn_tour_exit: Button
var _free_ruleset: String = "grappling"
var _free_attire: String = "nogi"
var _free_dummy_mode: String = "idle"

var p1: Judoka
var p2: Judoka
var ai: AiSparring = AiSparring.new()
var ground_judge: GroundJudge = GroundJudge.new()

var match_state: String = "title"
var ruleset_mode: String = "judo"
var attire_mode: String = "gi"
var vs_ai: bool = true
var p1_mouse_enabled: bool = true
var action_dock_enabled: bool = true
var ai_difficulty: int = 1
var target_points: int = 3
var golden_score: bool = false
var draw_result: bool = false
var clock_sec: float = JUDO_DURATION_SEC
var winner_side: int = 0
var win_reason: String = ""

var p1_points: int = 0
var p2_points: int = 0
var p1_waza_ari: int = 0
var p2_waza_ari: int = 0
var round_number: int = 1
var round_active: bool = false

var stats: Dictionary = {
	"p1_ippon": 0, "p2_ippon": 0,
	"p1_waza": 0, "p2_waza": 0,
	"p1_bogyo": 0, "p2_bogyo": 0,
	"p1_kaeshi": 0, "p2_kaeshi": 0,
	"p1_sprawl": 0, "p2_sprawl": 0,
	"p1_pass": 0, "p2_pass": 0,
	"p1_sweep": 0, "p2_sweep": 0,
	"p1_sub": 0, "p2_sub": 0,
	"p1_pin": 0, "p2_pin": 0,
}

var _p1_out_timer: float = 0.0
var _p2_out_timer: float = 0.0
var _hitstop_remaining: float = 0.0
var _pending_slowmo_sec: float = 0.0
var _slowmo_remaining: float = 0.0
var _saved_time_scale: float = 1.0
var _reset_remaining: float = 0.0
var _match_over_delay_remaining: float = 0.0
var _match_over_overlay_pending: bool = false
var _banner_remaining: float = 0.0
var _shake_power: float = 0.0
var _ippon_focus_active: bool = false
var _ippon_focus_pos: Vector2 = Vector2.ZERO
var _last_technique_name: String = ""
var _input_grace_timer: float = 0.0
var _quitting: bool = false
var _quit_remaining: float = 0.0
var _quit_frames: int = 0
var _last_usec: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _vfx_particles: Array[Dictionary] = []
var _vfx_rings: Array[Dictionary] = []
var _vfx_callouts: Array[Dictionary] = []
var _mat_marks: Array[Dictionary] = []
var _ambient_motes: Array[Dictionary] = []
var _options_return_state: String = "title"
var _guide_return_focus: Control
var _vs_remaining: float = 0.0
var _vs_grace: float = 0.0
var _screen_tween: Tween
var _screen_tween_target: Control
var _btn_tweens: Dictionary = {}
var _title_stagger_tweens: Array[Tween] = []
var menu_fx_overlay: MenuFxOverlay
var _title_chrome_bg: Control
var _setup_chrome_bg: Control
var _wardrobe_chrome_bg: Control
var _capture_pilar5_menu: bool = false
var _syncing_options: bool = false
var _ambient_time: float = 0.0
var _last_dock_sig: String = ""
var _last_dock_labels: Array[String] = []
const SLOW_MO_SCALE: float = 0.35
const SLOW_MO_RAMP_SEC: float = 0.12
const FOCUS_MAX: float = 100.0
const FOCUS_DRAIN_PER_SEC: float = 28.0
const FOCUS_REGEN_PER_SEC: float = 14.0

var focus: float = FOCUS_MAX
var slow_mo_active: bool = false
var slow_mo_toggle_practice: bool = false
var _focus_time_scale: float = 1.0
var _vignette_overlay: Control
var _focus_bar_wrap: Control
var _focus_bar_fill: ColorRect
var _focus_hint_label: Label
var _capture_slowmo_forced: bool = false

var _capture_ground_2d: bool = false
var _capture_pilar2: bool = false
var _capture_pilar3: bool = false
var _capture_pilar31: bool = false
var _capture_pilar32: bool = false
var _capture_pilar33: bool = false
var _capture_pilar4: bool = false
var _capture_pilar45: bool = false
var _capture_pilar5: bool = false
var _capture_pilar5_modes: bool = false
var _capture_pilar6_subs: bool = false
var _capture_pilar6_subs_v2: bool = false
var _capture_pilar6_ground: bool = false
var _capture_pilar6_ns: bool = false
var _capture_pilar6_1: bool = false
var _capture_pilar6_2: bool = false
var _capture_pilar6_3: bool = false
var _capture_pilar6_4: bool = false
var _capture_pilar6_5: bool = false
var _capture_pilar6_6: bool = false
var _capture_pilar6_7: bool = false
var _capture_pilar6_8: bool = false
var _capture_pilar6_9: bool = false
var _capture_pilar6_10a: bool = false
var _capture_pilar6_10b: bool = false
var _vs_pro_root: Control
var _vs_p1_card: PanelContainer
var _vs_p2_card: PanelContainer
var _vs_p1_belt: ColorRect
var _vs_p2_belt: ColorRect
var _vs_p1_name: Label
var _vs_p1_sub: Label
var _vs_p2_name: Label
var _vs_p2_sub: Label
var _vs_emblem_label: Label
var _vs_header_label: Label
var _vs_round_pill: PanelContainer
var _vs_round_label: Label
var _vs_skip_label: Label
var _vs_tweens: Array[Tween] = []
var _demo_slowmo_timer: float = 0.0
var _demo_slowmo_cd: float = 0.0
var _demo_zoom_boost: float = 0.0
var _demo_parallax: Vector2 = Vector2.ZERO
var _title_intro_shown_once: bool = false
var _title_intro_active: bool = false
var _title_intro_overlay: Control
var _intro_logo_wrap: Control
var _intro_prompt_label: Label
var _intro_pulse_time: float = 0.0
var _intro_tween: Tween
var _intro_shake_remaining: float = 0.0
var _left_rail_gold_bar: ColorRect
var _gold_bar_tween: Tween
var _title_context_card: PanelContainer
var _ctx_title_label: Label
var _ctx_body_label: Label
var _ctx_extra_label: Label
var _ctx_preview_wrap: Control
var _ctx_preview: TechniquePreview2D
var _ctx_card_tween: Tween
var _title_ctx_slot: String = "play"
var _wardrobe_new_badge: Label
var _records_next_label: Label
var _records_prog_fill: ColorRect
var _title_shortcut_label: Label
var _last_focused_nav_btn: Button
var _keybind_labels: Dictionary = {}
var _stats_hdr_h1: Label
var _stats_hdr_hm: Label
var _stats_hdr_h2: Label
var _free_drill_heading: Label
var _pause_drill_heading: Label
var _last_update_state: String = "idle"
var _last_update_msg: String = ""
var _last_update_prog: float = 0.0
var _active_tour_round_idx: int = -1
var _last_sub_prog_seen: float = 0.0
const DRILL_ORDER: Array[String] = [
	"free",
	"guard_bottom",
	"defend_double_leg",
	"escape_mount",
	"break_dominant_grip",
	"escape_submission",
]
const DRILL_LABELS: Dictionary = {
	"free": "LIBRE",
	"guard_bottom": "GUARDIA ABAJO",
	"defend_double_leg": "DEF. PIERNAS",
	"escape_mount": "ESC. MONTADA",
	"break_dominant_grip": "ROMPER AGARRE",
	"escape_submission": "ESC. SUMISIÓN",
}
const DRILL_SHORT_LABELS: Dictionary = {
	"free": "LIBRE",
	"guard_bottom": "GUARDIA ABAJO",
	"defend_double_leg": "DEFENDER PIERNAS",
	"escape_mount": "ESCAPAR MONTADA",
	"break_dominant_grip": "ROMPER AGARRE",
	"escape_submission": "ESCAPAR SUMISIÓN",
}
var _match_stats: Dictionary = {}
var _prev_stamina: Dictionary = {1: 100.0, 2: 100.0}
var _practice_drill: String = "free"
var _free_drill_buttons: Dictionary = {}
var _pause_drill_buttons: Dictionary = {}
var _stats_card_panel: PanelContainer = null
var _stats_row_refs: Array[Dictionary] = []
var _drill_pill: PanelContainer = null
var _drill_pill_label: Label = null
var _boot_pending_cleared: bool = false
var _capture_release_check: bool = false
var _capture_frame: int = 0
var _capture_phase: int = 0
var _capture_dir: String = "/tmp/gf_ground_2d"
var _capture_shot_timer: float = 0.0
var _capture_saving: bool = false
var _capture_placed_pin: bool = false

const DEMO_ROTATION: Array[Dictionary] = [
	{"ruleset": "judo", "attire": "gi"},
	{"ruleset": "wrestling", "attire": "nogi"},
	{"ruleset": "grappling", "attire": "gi"},
	{"ruleset": "grappling", "attire": "nogi"},
	{"ruleset": "sub_only", "attire": "nogi"},
	{"ruleset": "sub_only", "attire": "gi"},
]

var title_demo_active: bool = false
var _demo_ai_p1: AiSparring = AiSparring.new()
var _demo_ai_p2: AiSparring = AiSparring.new()
var _demo_elapsed: float = 0.0
var _demo_reset_delay: float = 0.0
var _demo_index: int = -1
var _demo_stall_timer: float = 0.0
var _demo_edge_timer: float = 0.0
var _demo_anchor_p1: Vector2 = Vector2.ZERO
var _demo_anchor_p2: Vector2 = Vector2.ZERO
var _demo_last_sub_prog: float = 0.0
var _demo_last_pin_t: float = 0.0
var _demo_saved_ruleset: String = "judo"
var _demo_saved_attire: String = "gi"
var _match_elapsed_sec: float = 0.0
var _last_sub_id_completed: String = ""
var _wardrobe_attire: String = "gi"
var _wardrobe_singlet: bool = false
var _guide_tab: String = "controls"
var _guide_selected_tech: String = "seoi"
var _guide_tech_buttons: Dictionary = {}
var _records_return_focus: Control
var _reset_confirm_armed: bool = false

var _options_tab: String = "video"
var _rebinding_slot: String = ""
var _rebind_buttons: Dictionary = {}
var _ach_return_focus: Control
var _toast_tween: Tween
var _toast_queue: Array[String] = []
var _toast_active: bool = false
var _fps_refresh_timer: float = 0.0


static func build_issue_url(version_lbl: String, build_num: int, os_name: String, arch_name: String, gpu_name: String) -> String:
	var title: String = "[Bug] %s (build %d)" % [version_lbl, build_num]
	var body: String = "Versión: %s (build %d)\nSO: %s (%s)\nGPU/Renderer: %s\n\nPasos para reproducir:\n1. \n2. \n\nComportamiento observado:\n\nComportamiento esperado:\n" % [
		version_lbl,
		build_num,
		os_name,
		arch_name,
		gpu_name if gpu_name.strip_edges() != "" else "Desconocida",
	]
	return "https://github.com/%s/issues/new?title=%s&body=%s" % [AppVersion.REPO_SLUG, title.uri_encode(), body.uri_encode()]


static func evaluate_fall_score(impact_speed: float, back_dot: float) -> String:
	if back_dot >= 0.58 and impact_speed >= 245.0:
		return "ippon"
	if (back_dot >= 0.42 and impact_speed >= 145.0) or (absf(back_dot) >= 0.30 and impact_speed >= 210.0):
		return "waza_ari"
	return ""


static func _format_technique(tech: String) -> String:
	if tech == "seoi":
		return "Seoi-nage"
	if tech == "osoto":
		return "Osoto-gari"
	if tech == "uchi_mata":
		return "Uchi-mata"
	if tech == "suplex":
		return "Suplex"
	if tech == "kaeshi":
		return "Kaeshi-waza"
	if tech == "double_leg":
		return "Double Leg"
	if tech == "single_leg":
		return "Single Leg"
	if tech == "single_leg_trip":
		return "Single Leg Trip"
	return ""


static func _format_clock(seconds: float) -> String:
	var s: int = maxi(0, int(ceilf(seconds)))
	var mins: int = s / 60
	var secs: int = s % 60
	return "%02d:%02d" % [mins, secs]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	_rng.randomize()
	_last_usec = Time.get_ticks_usec()
	_apply_window_icon()
	settings.load_settings()
	progression.load_records()
	p1_mouse_enabled = settings.p1_mouse_enabled
	action_dock_enabled = settings.show_action_dock
	settings.apply_all(sound_fx, dojo_music)
	if not Input.joy_connection_changed.is_connected(_on_joy_connection_changed):
		Input.joy_connection_changed.connect(_on_joy_connection_changed)
	_apply_brightness()
	_apply_fps_overlay()
	_refresh_controls_guide_label()
	_init_ambient_motes()
	_build_mode_cards()
	_build_visual_guide()
	_build_keybind_rows()
	_rebuild_achievements_grid()
	_refresh_records_card()
	_wire_ui()
	_setup_sport_menu_chrome()
	_wire_focus_neighbors()
	backdrop.draw.connect(_draw_dojo)
	grip_overlay.draw.connect(_draw_overlay)
	_build_focus_hud()
	_build_match_stats_card()
	_build_drill_selectors()
	_build_drill_pill()
	_build_tournament_overlay()
	_build_title_pro_ux()
	_build_vs_pro_ui()
	_wire_ground_signals()
	tutorial.lesson_started.connect(_on_tutorial_lesson_started)
	tutorial.lesson_completed.connect(_on_tutorial_lesson_completed)
	tutorial.tutorial_finished.connect(_on_tutorial_finished)
	ai.set_difficulty(ai_difficulty)
	update_manager = UpdateManager.new()
	update_manager.name = "UpdateManager"
	add_child(update_manager)
	update_manager.state_changed.connect(_on_update_state_changed)
	version_label.text = I18n.t("title.version_suffix", [update_manager.get_effective_version_label()])
	apply_localization()
	return_to_title()
	backdrop.queue_redraw()
	var uargs: PackedStringArray = OS.get_cmdline_user_args()
	if "--capture-pilar6-10b" in uargs:
		_capture_pilar6_10b = true
		_capture_dir = "/tmp/gf_pilar6_10b"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_frame = 0
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false
		progression.persistence_enabled = false
	elif "--capture-pilar6-10a" in uargs:
		_capture_pilar6_10a = true
		_capture_dir = "/tmp/gf_pilar6_10a"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_frame = 0
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false
		progression.persistence_enabled = false
	elif "--capture-pilar6-9" in uargs:
		_capture_pilar6_9 = true
		_capture_dir = "/tmp/gf_pilar6_9"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_frame = 0
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false
		progression.persistence_enabled = false
	elif "--capture-pilar6-8" in uargs:
		_capture_pilar6_8 = true
		_capture_dir = "/tmp/gf_pilar6_8"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_frame = 0
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false
		progression.persistence_enabled = false
	elif "--capture-pilar6-7" in uargs:
		_capture_pilar6_7 = true
		_capture_dir = "/tmp/gf_pilar6_7"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_frame = 0
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false
		progression.persistence_enabled = false
	elif "--capture-pilar6-6" in uargs:
		_capture_pilar6_6 = true
		_capture_dir = "/tmp/gf_pilar6_6"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_frame = 0
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false
		progression.persistence_enabled = false
	elif "--capture-pilar6-5" in uargs:
		_capture_pilar6_5 = true
		_capture_dir = "/tmp/gf_pilar6_5"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_frame = 0
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false
		progression.persistence_enabled = false
	elif "--capture-pilar6-4" in uargs:
		_capture_pilar6_4 = true
		_capture_dir = "/tmp/gf_pilar6_4"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_frame = 0
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false
		progression.persistence_enabled = false
		start_match(false, 0, "grappling", "gi", true)
		_banner_remaining = 0.0
	elif "--capture-pilar6-3" in uargs:
		_capture_pilar6_3 = true
		_capture_dir = "/tmp/gf_pilar6_3"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_frame = 0
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false
		progression.persistence_enabled = false
		start_match(false, 0, "judo", "gi", true)
		_banner_remaining = 0.0
	elif "--capture-pilar6-2" in uargs:
		_capture_pilar6_2 = true
		_capture_dir = "/tmp/gf_pilar6_2"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_frame = 0
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false
		progression.persistence_enabled = false
		start_match(false, 0, "judo", "gi", true)
		_banner_remaining = 0.0
	elif "--capture-pilar6-1" in uargs:
		_capture_pilar6_1 = true
		_capture_dir = "/tmp/gf_pilar6_1"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_frame = 0
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false
		progression.persistence_enabled = false
		start_match(false, 0, "judo", "gi", true)
		_banner_remaining = 0.0
	elif "--capture-pilar6-ns" in uargs:
		_capture_pilar6_ns = true
		_capture_dir = "/tmp/gf_pilar6_ns"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_frame = 0
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false
		progression.persistence_enabled = false
		start_match(false, 0, "grappling", "nogi", true)
		_banner_remaining = 0.0
	elif "--capture-pilar6-ground" in uargs:
		_capture_pilar6_ground = true
		_capture_dir = "/tmp/gf_pilar6_ground_poses"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_frame = 0
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false
		progression.persistence_enabled = false
		start_match(false, 0, "grappling", "nogi", true)
		_banner_remaining = 0.0
		banner_label.visible = false
		sub_banner_label.visible = false
	elif "--capture-pilar6-subs-v2" in uargs:
		_capture_pilar6_subs_v2 = true
		_capture_dir = "/tmp/gf_pilar6_subs_v2"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_frame = 0
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false
		progression.persistence_enabled = false
		start_match(false, 0, "sub_only", "nogi", true)
		_banner_remaining = 0.0
		banner_label.visible = false
		sub_banner_label.visible = false
	elif "--capture-pilar6-subs" in uargs:
		_capture_pilar6_subs = true
		_capture_dir = "/tmp/gf_pilar6_subs"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_frame = 0
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false
		progression.persistence_enabled = false
		start_match(false, 0, "sub_only", "nogi", true)
		_banner_remaining = 0.0
		banner_label.visible = false
		sub_banner_label.visible = false
	elif "--capture-pilar5-modes" in uargs:
		_capture_pilar5_modes = true
		_capture_dir = "/tmp/gf_pilar5_modes"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_shot_timer = 0.0
		_capture_saving = false
		progression.persistence_enabled = false
		open_setup_screen()
		_on_select_ruleset("grappling")
		setup_screen.modulate.a = 1.0
		setup_screen.position.y = 0.0
	elif "--capture-pilar5-menu" in uargs:
		_capture_pilar5_menu = true
		_capture_dir = "/tmp/gf_pilar5_menu"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_shot_timer = 0.0
		_capture_saving = false
		progression.persistence_enabled = false
		title_screen.modulate.a = 1.0
	elif "--capture-pilar5" in uargs:
		_capture_pilar5 = true
		_capture_dir = "/tmp/gf_pilar5"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_shot_timer = 0.0
		_capture_saving = false
		progression.persistence_enabled = false
		start_match(false, 1, "judo", "gi")
		_banner_remaining = 0.0
		banner_label.visible = false
		sub_banner_label.visible = false
	elif "--capture-pilar4-5" in uargs:
		_capture_pilar45 = true
		_capture_dir = "/tmp/gf_pilar4_5"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_shot_timer = 0.0
		_capture_saving = false
		progression.persistence_enabled = false
		title_screen.modulate.a = 1.0
	elif "--capture-pilar4" in uargs:
		_capture_pilar4 = true
		_capture_dir = "/tmp/gf_pilar4"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_shot_timer = 0.0
		_capture_saving = false
		title_screen.modulate.a = 1.0
	elif "--capture-release-check" in uargs:
		_capture_release_check = true
		_capture_dir = "/tmp/gf_release_check"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_capture_phase = 0
		_capture_shot_timer = 0.0
		_capture_saving = false
		title_screen.modulate.a = 1.0
	elif "--capture-pilar3-3" in uargs:
		_capture_pilar33 = true
		_capture_dir = "/tmp/gf_pilar3_3"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_start_capture_pilar33()
	elif "--capture-pilar3-2" in uargs:
		_capture_pilar32 = true
		_capture_dir = "/tmp/gf_pilar3_2"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_start_capture_pilar32()
	elif "--capture-pilar3-1" in uargs:
		_capture_pilar31 = true
		_capture_dir = "/tmp/gf_pilar3_1"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_start_capture_pilar31()
	elif "--capture-pilar3" in uargs:
		_capture_pilar3 = true
		_capture_dir = "/tmp/gf_pilar3"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_start_capture_pilar3()
	elif "--capture-pilar2" in uargs:
		_capture_pilar2 = true
		_capture_dir = "/tmp/gf_pilar2"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_start_capture_pilar2()
	elif "--capture-ground-2d" in uargs:
		_capture_ground_2d = true
		_capture_dir = "/tmp/gf_ground_2d"
		DirAccess.make_dir_recursive_absolute(_capture_dir)
		_start_capture_ground_2d()
	if not _title_intro_shown_once and DisplayServer.get_name() != "headless" and not _has_any_capture_arg(uargs):
		show_title_intro()


func _wire_ground_signals() -> void:
	ground_judge.position_changed.connect(_on_ground_position_changed)
	ground_judge.frame_blocked.connect(_on_ground_frame_blocked)
	ground_judge.sweep_completed.connect(_on_ground_sweep)
	ground_judge.escape_completed.connect(_on_ground_escape)
	ground_judge.submission_started.connect(_on_submission_window)
	ground_judge.submission_completed.connect(_on_submission_completed)
	ground_judge.submission_escaped.connect(_on_submission_escaped)
	ground_judge.pin_count_tick.connect(_on_pin_count_tick)
	ground_judge.pin_completed.connect(_on_pin_completed)
	ground_judge.stalling_mate.connect(_on_ground_stalling_mate)
	ground_judge.guard_posture_shifted.connect(_on_guard_posture_shifted)
	ground_judge.scissor_sweep_executed.connect(_on_scissor_sweep_executed)
	ground_judge.submission_active_defense.connect(_on_submission_active_defense)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		request_quit()


func request_quit() -> void:
	if _quitting:
		return
	_quitting = true
	_quit_remaining = 0.14
	_quit_frames = 6
	get_tree().paused = false
	Engine.time_scale = 1.0
	slow_mo_active = false
	slow_mo_toggle_practice = false
	_focus_time_scale = 1.0
	focus = FOCUS_MAX
	if sound_fx != null and is_instance_valid(sound_fx):
		sound_fx.shutdown()
	if dojo_music != null and is_instance_valid(dojo_music):
		dojo_music.shutdown()
	if update_manager != null and is_instance_valid(update_manager):
		update_manager.shutdown()
	if menu_fx_overlay != null and is_instance_valid(menu_fx_overlay):
		menu_fx_overlay.shutdown()


func _build_focus_hud() -> void:
	var hud: CanvasLayer = $HUD as CanvasLayer
	if hud == null:
		return
	_vignette_overlay = Control.new()
	_vignette_overlay.name = "FocusVignette"
	_vignette_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vignette_overlay.visible = false
	_vignette_overlay.draw.connect(_draw_focus_vignette)
	hud.add_child(_vignette_overlay)
	hud.move_child(_vignette_overlay, 0)

	_focus_bar_wrap = Control.new()
	_focus_bar_wrap.name = "FocusBarWrap"
	_focus_bar_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_focus_bar_wrap.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_focus_bar_wrap.offset_left = -84.0
	_focus_bar_wrap.offset_right = 84.0
	_focus_bar_wrap.offset_top = 112.0
	_focus_bar_wrap.offset_bottom = 138.0
	_focus_bar_wrap.visible = false
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.06, 0.05, 0.72)
	bg.position = Vector2(0.0, 0.0)
	bg.size = Vector2(168.0, 6.0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_focus_bar_wrap.add_child(bg)
	_focus_bar_fill = ColorRect.new()
	_focus_bar_fill.color = Color("7CC8E8")
	_focus_bar_fill.position = Vector2(1.0, 1.0)
	_focus_bar_fill.size = Vector2(166.0, 4.0)
	_focus_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_focus_bar_wrap.add_child(_focus_bar_fill)
	_focus_hint_label = Label.new()
	_focus_hint_label.text = I18n.t("hud.focus_hint")
	_focus_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_focus_hint_label.position = Vector2(0.0, 7.0)
	_focus_hint_label.size = Vector2(168.0, 18.0)
	_focus_hint_label.add_theme_font_size_override("font_size", 11)
	_focus_hint_label.add_theme_color_override("font_color", Color("C9DCE6", 0.85))
	_focus_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_focus_bar_wrap.add_child(_focus_hint_label)
	hud.add_child(_focus_bar_wrap)


func _make_empty_fighter_stats() -> Dictionary:
	return {
		"takedowns_attempted": 0,
		"takedowns_landed": 0,
		"top_control_sec": 0.0,
		"ukemi_saved": 0,
		"grip_breaks": 0,
		"chains_landed": 0,
		"feints": 0,
		"sub_attempts": 0,
		"sub_active_defenses": 0,
		"impact_damage": 0.0,
	}


func _reset_match_stats() -> void:
	_match_stats = {
		1: _make_empty_fighter_stats(),
		2: _make_empty_fighter_stats(),
	}


func _can_record_match_stats() -> bool:
	return match_state == "playing" and not title_demo_active


func get_match_stats() -> Dictionary:
	if _match_stats.is_empty():
		_reset_match_stats()
	return {
		1: (_match_stats[1] as Dictionary).duplicate(),
		2: (_match_stats[2] as Dictionary).duplicate(),
	}


func _build_match_stats_card() -> void:
	var over_card: PanelContainer = $HUD/MatchOverOverlay/Center/OverCard as PanelContainer
	var vbox: VBoxContainer = $HUD/MatchOverOverlay/Center/OverCard/VBox as VBoxContainer
	if over_card == null or vbox == null:
		return
	over_card.custom_minimum_size.x = 620.0
	vbox.add_theme_constant_override("separation", 10)
	_stats_card_panel = PanelContainer.new()
	_stats_card_panel.name = "MatchStatsCard"
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.06, 0.05, 0.88)
	sb.border_color = Color(0.851, 0.663, 0.306, 0.45)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	_stats_card_panel.add_theme_stylebox_override("panel", sb)

	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 6)
	_stats_card_panel.add_child(inner)

	var bold_font: Font = UiThemeBuilder.load_font(UiThemeBuilder.FONT_BOLD_PATH)
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	var h1 := Label.new()
	h1.text = I18n.t("fighter.white_p1")
	_stats_hdr_h1 = h1
	h1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h1.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	h1.add_theme_font_override("font", bold_font)
	h1.add_theme_font_size_override("font_size", 14)
	h1.add_theme_color_override("font_color", Color("F2E8D0"))
	var hm := Label.new()
	hm.text = I18n.t("stats.header")
	_stats_hdr_hm = hm
	hm.custom_minimum_size.x = 200.0
	hm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hm.add_theme_font_override("font", bold_font)
	hm.add_theme_font_size_override("font_size", 13)
	hm.add_theme_color_override("font_color", UiThemeBuilder.GOLD)
	var h2 := Label.new()
	h2.text = I18n.t("fighter.blue_p2")
	_stats_hdr_h2 = h2
	h2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h2.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h2.add_theme_font_override("font", bold_font)
	h2.add_theme_font_size_override("font_size", 14)
	h2.add_theme_color_override("font_color", Color("6AA4F5"))
	hdr.add_child(h1)
	hdr.add_child(hm)
	hdr.add_child(h2)
	inner.add_child(hdr)

	var sep := HSeparator.new()
	sep.modulate = Color(1.0, 1.0, 1.0, 0.35)
	inner.add_child(sep)

	_stats_row_refs.clear()
	for _i in range(5):
		var row_wrap := VBoxContainer.new()
		row_wrap.add_theme_constant_override("separation", 2)
		var rline := HBoxContainer.new()
		rline.add_theme_constant_override("separation", 8)
		var v1 := Label.new()
		v1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v1.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		v1.add_theme_font_override("font", bold_font)
		v1.add_theme_font_size_override("font_size", 15)
		var rlbl := Label.new()
		rlbl.custom_minimum_size.x = 200.0
		rlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rlbl.add_theme_font_size_override("font_size", 14)
		rlbl.add_theme_color_override("font_color", Color("C2B69E"))
		var v2 := Label.new()
		v2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v2.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		v2.add_theme_font_override("font", bold_font)
		v2.add_theme_font_size_override("font_size", 15)
		rline.add_child(v1)
		rline.add_child(rlbl)
		rline.add_child(v2)
		row_wrap.add_child(rline)

		var bar_wrap := Control.new()
		bar_wrap.custom_minimum_size = Vector2(0.0, 4.0)
		var bar_bg := ColorRect.new()
		bar_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bar_bg.color = Color(0.18, 0.15, 0.12, 0.85)
		var fill_l := ColorRect.new()
		fill_l.color = Color("F2E8D0", 0.80)
		var fill_r := ColorRect.new()
		fill_r.color = Color("5996F0", 0.85)
		bar_wrap.add_child(bar_bg)
		bar_wrap.add_child(fill_l)
		bar_wrap.add_child(fill_r)
		row_wrap.add_child(bar_wrap)
		inner.add_child(row_wrap)
		_stats_row_refs.append({
			"v1": v1, "lbl": rlbl, "v2": v2,
			"fill_l": fill_l, "fill_r": fill_r, "wrap": bar_wrap,
		})

	vbox.add_child(_stats_card_panel)
	vbox.move_child(_stats_card_panel, stats_label.get_index() + 1)
	stats_label.visible = false
	_reset_match_stats()


func _format_mm_ss(sec_val: float) -> String:
	var whole: int = maxi(0, int(round(sec_val)))
	return "%02d:%02d" % [whole / 60, whole % 60]


func _refresh_match_stats_card() -> void:
	if _stats_row_refs.size() < 5:
		return
	if _match_stats.is_empty():
		_reset_match_stats()
	var s1: Dictionary = _match_stats[1]
	var s2: Dictionary = _match_stats[2]
	var td1_l: int = int(s1["takedowns_landed"])
	var td1_a: int = int(s1["takedowns_attempted"])
	var td2_l: int = int(s2["takedowns_landed"])
	var td2_a: int = int(s2["takedowns_attempted"])
	var c1: float = float(s1["top_control_sec"])
	var c2: float = float(s2["top_control_sec"])
	var uk1: int = int(s1["ukemi_saved"])
	var gb1: int = int(s1["grip_breaks"])
	var uk2: int = int(s2["ukemi_saved"])
	var gb2: int = int(s2["grip_breaks"])
	var use_subs: bool = ruleset_mode == "grappling" or ruleset_mode == "sub_only"
	var m4_lbl: String = I18n.t("stats.subs_hip") if use_subs else I18n.t("stats.chains_feints")
	var m4_1_a: int = int(s1["sub_attempts"]) if use_subs else int(s1["chains_landed"])
	var m4_1_b: int = int(s1["sub_active_defenses"]) if use_subs else int(s1["feints"])
	var m4_2_a: int = int(s2["sub_attempts"]) if use_subs else int(s2["chains_landed"])
	var m4_2_b: int = int(s2["sub_active_defenses"]) if use_subs else int(s2["feints"])
	var dmg1: int = int(round(float(s1["impact_damage"])))
	var dmg2: int = int(round(float(s2["impact_damage"])))

	var rows: Array[Dictionary] = [
		{"lbl": I18n.t("stats.takedowns"), "t1": "%d / %d" % [td1_l, td1_a], "t2": "%d / %d" % [td2_l, td2_a], "n1": float(td1_l) + float(td1_a) * 0.01, "n2": float(td2_l) + float(td2_a) * 0.01},
		{"lbl": I18n.t("stats.top_control"), "t1": _format_mm_ss(c1), "t2": _format_mm_ss(c2), "n1": c1, "n2": c2},
		{"lbl": I18n.t("stats.ukemi_breaks"), "t1": "%d · %d" % [uk1, gb1], "t2": "%d · %d" % [uk2, gb2], "n1": float(uk1 + gb1), "n2": float(uk2 + gb2)},
		{"lbl": m4_lbl, "t1": "%d · %d" % [m4_1_a, m4_1_b], "t2": "%d · %d" % [m4_2_a, m4_2_b], "n1": float(m4_1_a + m4_1_b), "n2": float(m4_2_a + m4_2_b)},
		{"lbl": I18n.t("stats.impact_damage"), "t1": "%d" % dmg1, "t2": "%d" % dmg2, "n1": float(dmg1), "n2": float(dmg2)},
	]
	const BAR_HALF: float = 270.0
	for idx in range(rows.size()):
		var ref: Dictionary = _stats_row_refs[idx]
		var rdata: Dictionary = rows[idx]
		var v1: Label = ref["v1"] as Label
		var rlbl: Label = ref["lbl"] as Label
		var v2: Label = ref["v2"] as Label
		var fl: ColorRect = ref["fill_l"] as ColorRect
		var fr: ColorRect = ref["fill_r"] as ColorRect
		var bwrap: Control = ref["wrap"] as Control
		var n1: float = float(rdata["n1"])
		var n2: float = float(rdata["n2"])
		v1.text = str(rdata["t1"])
		rlbl.text = str(rdata["lbl"])
		v2.text = str(rdata["t2"])
		v1.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT if n1 > n2 + 0.001 else Color("F2E8D0", 0.85))
		v2.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT if n2 > n1 + 0.001 else Color("6AA4F5", 0.90))
		var bar_half: float = bwrap.size.x * 0.5 if bwrap.size.x > 40.0 else BAR_HALF
		var total: float = maxf(0.001, n1 + n2)
		var lw: float = 0.0 if n1 <= 0.001 else clampf((n1 / total) * bar_half, 4.0, bar_half)
		var rw: float = 0.0 if n2 <= 0.001 else clampf((n2 / total) * bar_half, 4.0, bar_half)
		fl.position = Vector2(bar_half - lw, 0.0)
		fl.size = Vector2(lw, 4.0)
		fr.position = Vector2(bar_half, 0.0)
		fr.size = Vector2(rw, 4.0)


func is_drill_allowed(drill_id: String, ruleset: String) -> bool:
	if drill_id == "defend_double_leg":
		return ruleset != "judo"
	if drill_id == "escape_submission":
		return ruleset != "judo" and ruleset != "wrestling"
	return drill_id in DRILL_ORDER


func get_practice_drill() -> String:
	return _practice_drill


func set_practice_drill(drill_id: String, restart_if_live: bool = false) -> void:
	var target_ruleset: String = ruleset_mode if (match_state == "playing" and practice_free_active) else _free_ruleset
	var resolved: String = drill_id if is_drill_allowed(drill_id, target_ruleset) else "free"
	_practice_drill = resolved
	ai.practice_drill = "" if resolved == "free" else resolved
	_refresh_practice_buttons()
	if restart_if_live and match_state == "playing" and practice_free_active:
		reset_round()
	_update_drill_pill()


func _build_drill_selectors() -> void:
	var bold_font: Font = UiThemeBuilder.load_font(UiThemeBuilder.FONT_BOLD_PATH)
	var free_card: PanelContainer = $HUD/PracticeOverlay/Center/Card as PanelContainer
	if free_card != null:
		free_card.custom_minimum_size.x = 880.0
	var free_vbox: VBoxContainer = $HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox as VBoxContainer
	if free_vbox != null:
		var lbl := Label.new()
		lbl.text = I18n.t("practice.drill_heading")
		_free_drill_heading = lbl
		lbl.add_theme_font_override("font", bold_font)
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", UiThemeBuilder.GOLD)
		var grid := GridContainer.new()
		grid.name = "FreeDrillGrid"
		grid.columns = 3
		grid.add_theme_constant_override("h_separation", 6)
		grid.add_theme_constant_override("v_separation", 6)
		_free_drill_buttons.clear()
		for did: String in DRILL_ORDER:
			var b := Button.new()
			b.text = I18n.t("drill." + did)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size.y = 34.0
			b.add_theme_font_size_override("font_size", 12)
			b.pressed.connect(set_practice_drill.bind(did, false))
			grid.add_child(b)
			_free_drill_buttons[did] = b
		var insert_idx: int = btn_start_free.get_index()
		free_vbox.add_child(lbl)
		free_vbox.move_child(lbl, insert_idx)
		free_vbox.add_child(grid)
		free_vbox.move_child(grid, insert_idx + 1)

	if practice_pause_section != null:
		var plbl := Label.new()
		plbl.text = I18n.t("practice.drill_heading")
		_pause_drill_heading = plbl
		plbl.add_theme_font_override("font", bold_font)
		plbl.add_theme_font_size_override("font_size", 14)
		plbl.add_theme_color_override("font_color", UiThemeBuilder.GOLD)
		var pgrid := GridContainer.new()
		pgrid.name = "PauseDrillGrid"
		pgrid.columns = 2
		pgrid.add_theme_constant_override("h_separation", 6)
		pgrid.add_theme_constant_override("v_separation", 6)
		_pause_drill_buttons.clear()
		for did: String in DRILL_ORDER:
			var pb := Button.new()
			pb.text = I18n.t("drill." + did)
			pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			pb.custom_minimum_size.y = 32.0
			pb.add_theme_font_size_override("font_size", 12)
			pb.pressed.connect(set_practice_drill.bind(did, true))
			pgrid.add_child(pb)
			_pause_drill_buttons[did] = pb
		practice_pause_section.add_child(plbl)
		practice_pause_section.add_child(pgrid)


func _build_drill_pill() -> void:
	var hud: CanvasLayer = $HUD as CanvasLayer
	if hud == null:
		return
	_drill_pill = PanelContainer.new()
	_drill_pill.name = "PracticeDrillPill"
	_drill_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_drill_pill.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_drill_pill.offset_left = 24.0
	_drill_pill.offset_top = 98.0
	_drill_pill.visible = false
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.08, 0.06, 0.84)
	sb.border_color = Color(0.851, 0.663, 0.306, 0.72)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	_drill_pill.add_theme_stylebox_override("panel", sb)
	_drill_pill_label = Label.new()
	_drill_pill_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_drill_pill_label.add_theme_font_override("font", UiThemeBuilder.load_font(UiThemeBuilder.FONT_BOLD_PATH))
	_drill_pill_label.add_theme_font_size_override("font_size", 13)
	_drill_pill_label.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT)
	_drill_pill.add_child(_drill_pill_label)
	hud.add_child(_drill_pill)


func _update_drill_pill() -> void:
	if _drill_pill == null or _drill_pill_label == null:
		return
	var show_pill: bool = match_state == "playing" and practice_free_active and _practice_drill != "free"
	_drill_pill.visible = show_pill
	if show_pill:
		_drill_pill_label.text = I18n.t("practice.pill", [I18n.t("drill." + _practice_drill)])


func _apply_practice_drill_setup() -> void:
	if p1 == null or p2 == null:
		return
	p1.stamina = 100.0
	p2.stamina = 100.0
	_prev_stamina = {1: 100.0, 2: 100.0}
	match _practice_drill:
		"guard_bottom":
			p1.place_in_pose(Vector2(-42.0, -22.0), -PI * 0.5)
			p2.place_in_pose(Vector2(48.0, -48.0), -0.72)
			p1.facing = 1
			p2.facing = -1
			ground_judge.active = true
			ground_judge.current_pos = GroundJudge.POS_GUARD
			ground_judge.top_id = 2
			ground_judge.bottom_id = 1
			ground_judge.guard_posture = 0.55
			ground_judge._guard_posture_band = "mid"
			ground_judge._exchange_was_controlled = true
			ground_judge._sync_fighter_ground_state(p1, p2, 90.0, 90.0)
			_show_banner("GUARDIA ABAJO", "Quebrar postura · Raspado de Tijera · Sumisión", Color("f5c556"), 0.85)
		"defend_double_leg":
			p1.place_in_pose(Vector2(-62.0, -96.0), 0.0)
			p2.place_in_pose(Vector2(62.0, -96.0), 0.0)
			p1.facing = 1
			p2.facing = -1
			_show_banner("DEFENDER PIERNAS", "Usa [S] Sprawl cuando ataque", Color("5ad1eb"), 0.85)
		"escape_mount":
			p1.place_in_pose(Vector2(0.0, -22.0), -PI * 0.5)
			p2.place_in_pose(Vector2(-4.0, -52.0), -0.55)
			p1.facing = 1
			p2.facing = -1
			ground_judge.active = true
			ground_judge.current_pos = GroundJudge.POS_MOUNT
			ground_judge.top_id = 2
			ground_judge.bottom_id = 1
			ground_judge._exchange_was_controlled = true
			ground_judge._sync_fighter_ground_state(p1, p2, 30.0, 4.0)
			_show_banner("ESCAPAR MONTADA", "Framing [S] · Puente Upa [Clic Der]", Color("f5c556"), 0.85)
		"break_dominant_grip":
			p1.place_in_pose(Vector2(-28.0, -96.0), 0.0)
			p2.place_in_pose(Vector2(28.0, -96.0), 0.0)
			p1.facing = 1
			p2.facing = -1
			p2.try_grab()
			p2.try_dominant_grip()
			_show_banner("ROMPER AGARRE", "Atrás + [Clic Izq] para soltar", Color("f28c63"), 0.85)
		"escape_submission":
			p1.place_in_pose(Vector2(-10.0, -34.0), -0.34)
			p2.place_in_pose(Vector2(-36.0, -34.0), -0.44)
			p1.facing = 1
			p2.facing = 1
			ground_judge.force_start_submission(2, p1, p2, GroundJudge.POS_BACK_CONTROL, GroundJudge.SUB_RNC)
			ground_judge.sub_progress = 0.35
			ground_judge.sub_def_window_cooldown = 0.85
			_show_banner("ESCAPAR SUMISIÓN", "Espera el destello y pulsa [S]", Color("5EF0C8"), 0.85)


func _draw_focus_vignette() -> void:
	if _vignette_overlay == null:
		return
	var sz: Vector2 = _vignette_overlay.size
	var strength: float = clampf((0.80 - _focus_time_scale) / 0.45, 0.0, 1.0)
	if strength <= 0.01:
		return
	# Cool subtle tint + layered border vignette keeping center crystal clear
	_vignette_overlay.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.08, 0.14, 0.24, strength * 0.13))
	for i in range(6):
		var inset: float = float(i) * 26.0
		var edge_a: float = strength * lerpf(0.28, 0.03, float(i) / 5.0)
		var col := Color(0.04, 0.06, 0.10, edge_a)
		_vignette_overlay.draw_rect(Rect2(inset, inset, sz.x - inset * 2.0, 28.0), col)
		_vignette_overlay.draw_rect(Rect2(inset, sz.y - inset - 28.0, sz.x - inset * 2.0, 28.0), col)
		_vignette_overlay.draw_rect(Rect2(inset, inset + 28.0, 32.0, maxf(0.0, sz.y - inset * 2.0 - 56.0)), col)
		_vignette_overlay.draw_rect(Rect2(sz.x - inset - 32.0, inset + 28.0, 32.0, maxf(0.0, sz.y - inset * 2.0 - 56.0)), col)


func _reset_focus_state() -> void:
	slow_mo_active = false
	slow_mo_toggle_practice = false
	_capture_slowmo_forced = false
	_focus_time_scale = 1.0
	focus = FOCUS_MAX
	if _vignette_overlay != null:
		_vignette_overlay.visible = false
	if _focus_bar_wrap != null:
		_focus_bar_wrap.visible = false


func _exit_tree() -> void:
	if Input.joy_connection_changed.is_connected(_on_joy_connection_changed):
		Input.joy_connection_changed.disconnect(_on_joy_connection_changed)
	if _screen_tween != null and _screen_tween.is_valid():
		_screen_tween.kill()
	_screen_tween = null
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = null
	_kill_title_stagger()
	_kill_all_button_tweens()
	if menu_fx_overlay != null and is_instance_valid(menu_fx_overlay):
		menu_fx_overlay.shutdown()
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = false
		tree.auto_accept_quit = true
	Engine.time_scale = 1.0
	slow_mo_active = false
	slow_mo_toggle_practice = false
	_focus_time_scale = 1.0
	focus = FOCUS_MAX
	if sound_fx != null and is_instance_valid(sound_fx):
		sound_fx.shutdown()
	if dojo_music != null and is_instance_valid(dojo_music):
		dojo_music.shutdown()
	if update_manager != null and is_instance_valid(update_manager):
		update_manager.shutdown()
	if menu_fx_overlay != null and is_instance_valid(menu_fx_overlay):
		menu_fx_overlay.shutdown()


func _init_ambient_motes() -> void:
	_ambient_motes.clear()
	for _i in range(AMBIENT_MOTE_COUNT):
		_ambient_motes.append({
			"x": _rng.randf_range(-560.0, 560.0),
			"y": _rng.randf_range(-340.0, -24.0),
			"vx": _rng.randf_range(5.0, 14.0),
			"vy": _rng.randf_range(-5.0, 4.0),
			"r": _rng.randf_range(1.6, 3.6),
			"phase": _rng.randf_range(0.0, TAU),
		})


func _update_ambient_motes(dt: float) -> void:
	_ambient_time += dt
	for m: Dictionary in _ambient_motes:
		var nx: float = float(m["x"]) + float(m["vx"]) * dt
		var ny: float = float(m["y"]) + (float(m["vy"]) + sin(_ambient_time * 1.1 + float(m["phase"])) * 4.0) * dt
		if nx > 590.0:
			nx = -590.0
		if ny > -16.0:
			ny = -345.0
		elif ny < -350.0:
			ny = -20.0
		m["x"] = nx
		m["y"] = ny


func _build_mode_cards() -> void:
	var cards: Array[Dictionary] = [
		{"btn": btn_rule_judo, "id": "judo", "title": I18n.t("mode.judo"), "desc": I18n.t("mode.judo_desc")},
		{"btn": btn_rule_grappling, "id": "grappling", "title": I18n.t("mode.full_grappling"), "desc": I18n.t("mode.grappling_desc")},
		{"btn": btn_rule_wrestling, "id": "wrestling", "title": I18n.t("mode.wrestling"), "desc": I18n.t("mode.wrestling_desc")},
	]
	for info: Dictionary in cards:
		var btn: Button = info["btn"] as Button
		for c: Node in btn.get_children():
			c.queue_free()
		var hbox := HBoxContainer.new()
		hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		hbox.offset_left = 10.0
		hbox.offset_top = 8.0
		hbox.offset_right = -10.0
		hbox.offset_bottom = -8.0
		hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_theme_constant_override("separation", 8)
		var icon := UiGlyphs.ModeIcon.new(str(info["id"]))
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hbox.add_child(icon)
		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_theme_constant_override("separation", 2)
		var t_lbl := Label.new()
		t_lbl.text = str(info["title"])
		t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t_lbl.add_theme_font_override("font", UiThemeBuilder.load_font(UiThemeBuilder.FONT_BOLD_PATH))
		t_lbl.add_theme_font_size_override("font_size", 15)
		t_lbl.add_theme_color_override("font_color", UiThemeBuilder.WASHI)
		vb.add_child(t_lbl)
		var d_lbl := Label.new()
		d_lbl.text = str(info["desc"])
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		d_lbl.add_theme_font_size_override("font_size", 13)
		d_lbl.add_theme_color_override("font_color", UiThemeBuilder.MUTED)
		vb.add_child(d_lbl)
		hbox.add_child(vb)
		btn.add_child(hbox)


func _make_guide_row(glyphs: Array[Control], desc: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var badge_box := HBoxContainer.new()
	badge_box.custom_minimum_size = Vector2(158.0, 0.0)
	badge_box.add_theme_constant_override("separation", 5)
	for g: Control in glyphs:
		badge_box.add_child(g)
	row.add_child(badge_box)
	var lbl := Label.new()
	lbl.text = desc
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_color", UiThemeBuilder.WASHI)
	row.add_child(lbl)
	return row


func _build_visual_guide() -> void:
	for c: Node in guide_stand_rows.get_children():
		c.queue_free()
	for c: Node in guide_ground_rows.get_children():
		c.queue_free()

	var kl: String = settings.get_key_label("move_left")
	var kr: String = settings.get_key_label("move_right")
	var kd: String = settings.get_key_label("defend")
	var kg: String = settings.get_key_label("grip")
	var kt: String = settings.get_key_label("throw")
	var ks: String = settings.get_key_label("leg_attack")
	var kq: String = settings.get_key_label("slow_mo")

	guide_stand_rows.add_child(_make_guide_row([UiGlyphs.make_keycap(kl), UiGlyphs.make_keycap(kr)], I18n.t("guide.s_move")))
	guide_stand_rows.add_child(_make_guide_row([UiGlyphs.make_keycap(kd, Color("72C79A"))], I18n.t("guide.s_def")))
	guide_stand_rows.add_child(_make_guide_row([UiGlyphs.MouseGlyph.new("left"), UiGlyphs.make_keycap(kg)], I18n.t("guide.s_grab", [kg])))
	guide_stand_rows.add_child(_make_guide_row([UiGlyphs.MouseGlyph.new("right"), UiGlyphs.make_keycap(kt)], I18n.t("guide.s_throw")))
	guide_stand_rows.add_child(_make_guide_row([UiGlyphs.make_keycap(I18n.t("prompt.space")), UiGlyphs.make_keycap(ks)], I18n.t("guide.s_leg")))
	guide_stand_rows.add_child(_make_guide_row([UiGlyphs.make_keycap("L", UiThemeBuilder.MUTED)], I18n.t("guide.s_osoto")))

	guide_ground_rows.add_child(_make_guide_row([UiGlyphs.make_keycap(kl), UiGlyphs.make_keycap(kr)], I18n.t("guide.g_move")))
	guide_ground_rows.add_child(_make_guide_row([UiGlyphs.make_keycap(kd, Color("72C79A"))], I18n.t("guide.g_def")))
	guide_ground_rows.add_child(_make_guide_row([UiGlyphs.MouseGlyph.new("left"), UiGlyphs.make_keycap(kg)], I18n.t("guide.g_grab")))
	guide_ground_rows.add_child(_make_guide_row([UiGlyphs.MouseGlyph.new("right"), UiGlyphs.make_keycap(kt)], I18n.t("guide.g_throw")))
	guide_ground_rows.add_child(_make_guide_row([UiGlyphs.make_keycap(I18n.t("prompt.space")), UiGlyphs.make_keycap(ks)], I18n.t("guide.g_spec")))
	guide_ground_rows.add_child(_make_guide_row([UiGlyphs.make_keycap("L", UiThemeBuilder.MUTED)], I18n.t("guide.g_lsub")))
	guide_ground_rows.add_child(_make_guide_row([UiGlyphs.make_keycap("Shift"), UiGlyphs.make_keycap(kq)], I18n.t("guide.g_focus")))


func _rebuild_pause_tech_list() -> void:
	for c: Node in pause_tech_list.get_children():
		c.queue_free()
	var m_key: String = "%s / %s" % [settings.get_key_label("move_left"), settings.get_key_label("move_right")]
	var d_key: String = settings.get_key_label("defend")
	var g_key: String = (I18n.t("prompt.lmb") + " / " + settings.get_key_label("grip")) if p1_mouse_enabled else settings.get_key_label("grip")
	var t_key: String = (I18n.t("prompt.rmb") + " / " + settings.get_key_label("throw")) if p1_mouse_enabled else settings.get_key_label("throw")
	var s_key: String = (I18n.t("prompt.space") + " / " + settings.get_key_label("leg_attack")) if p1_mouse_enabled else settings.get_key_label("leg_attack")
	var sl_key: String = "Shift / " + settings.get_key_label("slow_mo")
	var rows: Array[Array] = [
		[m_key, I18n.t("pause.row_move")],
		[d_key, I18n.t("pause.row_def")],
		[g_key, I18n.t("pause.row_grip")],
		[t_key, I18n.t("pause.row_throw")],
	]
	if ruleset_mode != "judo":
		rows.append([s_key, I18n.t("pause.row_legs")])
	if ruleset_mode == "wrestling":
		rows.append([g_key + " / L", I18n.t("pause.row_pin")])
	elif ruleset_mode != "judo":
		rows.append([s_key + " / L", I18n.t("pause.row_sub")])
	rows.append(["L", I18n.t("guide.s_osoto")])
	rows.append([sl_key, I18n.t("pause.row_focus")])
	for item: Array in rows:
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)
		var kc := UiGlyphs.make_keycap(str(item[0]))
		kc.custom_minimum_size = Vector2(126.0, 0.0)
		hb.add_child(kc)
		var lbl := Label.new()
		lbl.text = str(item[1])
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 16)
		lbl.add_theme_color_override("font_color", UiThemeBuilder.WASHI)
		hb.add_child(lbl)
		pause_tech_list.add_child(hb)


func _kill_title_stagger() -> void:
	for tw: Tween in _title_stagger_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	_title_stagger_tweens.clear()
	if title_screen != null and is_instance_valid(title_screen):
		for ctrl: Control in _get_title_stagger_items():
			ctrl.modulate.a = 1.0
			ctrl.position.x = 0.0


func _kill_all_button_tweens() -> void:
	for key: Variant in _btn_tweens.keys():
		var tw: Tween = _btn_tweens[key] as Tween
		if tw != null and tw.is_valid():
			tw.kill()
	_btn_tweens.clear()


func _get_title_stagger_items() -> Array[Control]:
	return [btn_play, btn_career, btn_practice, btn_title_wardrobe, btn_title_ach, btn_title_options, btn_quit]


func _play_title_stagger() -> void:
	_kill_title_stagger()
	if DisplayServer.get_name() == "headless":
		return
	var items: Array[Control] = _get_title_stagger_items()
	for i in range(items.size()):
		var item: Control = items[i]
		item.modulate.a = 0.0
		item.position.x = -22.0
		var tw: Tween = item.create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.set_trans(Tween.TRANS_CUBIC)
		tw.set_ease(Tween.EASE_OUT)
		tw.tween_interval(float(i) * 0.036)
		tw.set_parallel(true)
		tw.tween_property(item, "modulate:a", 1.0, 0.17)
		tw.tween_property(item, "position:x", 0.0, 0.21)
		_title_stagger_tweens.append(tw)


func _setup_sport_menu_chrome() -> void:
	var hud: CanvasLayer = $HUD as CanvasLayer
	if hud == null:
		return
	var sport_theme: Theme = UiThemeBuilder.build_dojo_theme()
	for root_ctrl: Control in [title_screen, setup_screen, wardrobe_screen, options_screen, pause_overlay, over_overlay, guide_overlay, achievements_overlay, records_overlay, practice_overlay]:
		if root_ctrl != null:
			root_ctrl.theme = sport_theme

	if _title_chrome_bg == null:
		_title_chrome_bg = Control.new()
		_title_chrome_bg.name = "TitleChromeBg"
		_title_chrome_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_title_chrome_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		_title_chrome_bg.draw.connect(func() -> void:
			MenuFxOverlay.draw_title_rail_chrome(_title_chrome_bg, left_rail.size)
		)
		title_screen.add_child(_title_chrome_bg)
		title_screen.move_child(_title_chrome_bg, 0)
		left_rail.resized.connect(func() -> void: _title_chrome_bg.queue_redraw())

	var setup_panel := setup_screen.get_node_or_null("Panel") as Control
	if setup_panel != null and _setup_chrome_bg == null:
		_setup_chrome_bg = Control.new()
		_setup_chrome_bg.name = "SetupChromeBg"
		_setup_chrome_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_setup_chrome_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		_setup_chrome_bg.draw.connect(func() -> void:
			MenuFxOverlay.draw_side_panel_chrome(_setup_chrome_bg, setup_panel.size)
		)
		setup_screen.add_child(_setup_chrome_bg)
		setup_screen.move_child(_setup_chrome_bg, 0)
		setup_panel.resized.connect(func() -> void: _setup_chrome_bg.queue_redraw())

	var ward_panel := wardrobe_screen.get_node_or_null("Panel") as Control
	if ward_panel != null and _wardrobe_chrome_bg == null:
		_wardrobe_chrome_bg = Control.new()
		_wardrobe_chrome_bg.name = "WardrobeChromeBg"
		_wardrobe_chrome_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_wardrobe_chrome_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		_wardrobe_chrome_bg.draw.connect(func() -> void:
			MenuFxOverlay.draw_side_panel_chrome(_wardrobe_chrome_bg, ward_panel.size)
		)
		wardrobe_screen.add_child(_wardrobe_chrome_bg)
		wardrobe_screen.move_child(_wardrobe_chrome_bg, 0)
		ward_panel.resized.connect(func() -> void: _wardrobe_chrome_bg.queue_redraw())

	if menu_fx_overlay == null:
		menu_fx_overlay = MenuFxOverlay.new()
		menu_fx_overlay.name = "MenuFxOverlay"
		hud.add_child(menu_fx_overlay)


func _fade_in_screen(ctrl: Control) -> void:
	if _screen_tween != null and _screen_tween.is_valid():
		_screen_tween.kill()
		if _screen_tween_target != null and is_instance_valid(_screen_tween_target):
			_screen_tween_target.modulate.a = 1.0
			_screen_tween_target.position.y = 0.0
	_screen_tween_target = ctrl
	ctrl.modulate.a = 0.0
	var use_lift: bool = ctrl != title_screen
	if use_lift:
		ctrl.position.y = 14.0
	ctrl.visible = true
	_screen_tween = create_tween()
	_screen_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_screen_tween.set_trans(Tween.TRANS_CUBIC)
	_screen_tween.set_ease(Tween.EASE_OUT)
	_screen_tween.set_parallel(true)
	_screen_tween.tween_property(ctrl, "modulate:a", 1.0, 0.16)
	if use_lift:
		_screen_tween.tween_property(ctrl, "position:y", 0.0, 0.18)


func _animate_button_hover(btn: Button, active: bool, slide_px: float, target_scale: float) -> void:
	var bid: int = btn.get_instance_id()
	if _btn_tweens.has(bid):
		var prev: Tween = _btn_tweens[bid] as Tween
		if prev != null and prev.is_valid():
			prev.kill()
	if btn.size.x >= 1.0 and btn.size.y >= 1.0:
		btn.pivot_offset = btn.size * 0.5
	var clamped_scale: float = minf(target_scale, 1.015) if target_scale > 1.0 else target_scale
	var tw: Tween = btn.create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_trans(Tween.TRANS_BACK if active else Tween.TRANS_CUBIC)
	tw.set_ease(Tween.EASE_OUT)
	tw.set_parallel(true)
	tw.tween_property(btn, "scale", Vector2(clamped_scale, clamped_scale), 0.14 if active else 0.11)
	if slide_px > 0.0:
		tw.tween_property(btn, "position:x", slide_px if active else 0.0, 0.14 if active else 0.11)
	_btn_tweens[bid] = tw


func _animate_button_click(btn: Button, accent: Color) -> void:
	if btn.size.x >= 1.0 and btn.size.y >= 1.0:
		btn.pivot_offset = btn.size * 0.5
	var bid: int = btn.get_instance_id()
	if _btn_tweens.has(bid):
		var prev: Tween = _btn_tweens[bid] as Tween
		if prev != null and prev.is_valid():
			prev.kill()
	var tw: Tween = btn.create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_trans(Tween.TRANS_CUBIC)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(btn, "scale", Vector2(0.965, 0.965), 0.055)
	tw.tween_property(btn, "scale", Vector2(1.012, 1.012), 0.095)
	_btn_tweens[bid] = tw
	if menu_fx_overlay != null and is_instance_valid(menu_fx_overlay):
		menu_fx_overlay.trigger_click_fx(btn, accent)


func _pulse_button(btn: Button, target_scale: float) -> void:
	_animate_button_hover(btn, target_scale > 1.0, 0.0, target_scale)


func _wire_button_fx(btn: Button, kind: String = "confirm", context_tag: String = "", slide_px: float = 0.0, accent: Color = UiThemeBuilder.GOLD_BRIGHT) -> void:
	btn.resized.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
	)
	btn.mouse_entered.connect(func() -> void:
		sound_fx.play_ui_hover()
		_animate_button_hover(btn, true, slide_px, 1.015)
		if menu_fx_overlay != null and is_instance_valid(menu_fx_overlay):
			menu_fx_overlay.trigger_hover_fx(btn, context_tag, accent)
	)
	btn.focus_entered.connect(func() -> void:
		sound_fx.play_ui_move()
		_animate_button_hover(btn, true, slide_px, 1.015)
		if menu_fx_overlay != null and is_instance_valid(menu_fx_overlay):
			menu_fx_overlay.trigger_hover_fx(btn, context_tag, accent)
	)
	btn.mouse_exited.connect(func() -> void:
		_animate_button_hover(btn, false, slide_px, 1.0)
	)
	btn.focus_exited.connect(func() -> void:
		_animate_button_hover(btn, false, slide_px, 1.0)
	)
	btn.pressed.connect(func() -> void:
		_animate_button_click(btn, UiThemeBuilder.CRIMSON_HOVER if kind == "back" else accent)
		if kind == "back":
			sound_fx.play_ui_back()
		else:
			sound_fx.play_ui_confirm()
	)


func _apply_window_icon() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if not ResourceLoader.exists("res://assets/icon.png"):
		return
	var tex: Texture2D = load("res://assets/icon.png") as Texture2D
	if tex == null:
		return
	var icon_img: Image = tex.get_image()
	if icon_img != null and not icon_img.is_empty():
		DisplayServer.set_icon(icon_img)


func _wire_focus_neighbors() -> void:
	var title_btns: Array[Button] = [btn_play, btn_practice, btn_title_wardrobe, btn_title_ach, btn_title_options, btn_quit]
	for i in range(title_btns.size()):
		title_btns[i].focus_neighbor_top = title_btns[(i - 1 + title_btns.size()) % title_btns.size()].get_path()
		title_btns[i].focus_neighbor_bottom = title_btns[(i + 1) % title_btns.size()].get_path()
		title_btns[i].focus_neighbor_right = btn_title_guide.get_path()
	btn_title_guide.focus_neighbor_left = btn_play.get_path()
	btn_title_guide.focus_neighbor_top = btn_records_open.get_path()
	btn_records_open.focus_neighbor_bottom = btn_title_guide.get_path()
	btn_records_open.focus_neighbor_left = btn_play.get_path()

	btn_rule_judo.focus_neighbor_right = btn_rule_grappling.get_path()
	btn_rule_grappling.focus_neighbor_left = btn_rule_judo.get_path()
	btn_rule_grappling.focus_neighbor_right = btn_rule_wrestling.get_path()
	btn_rule_wrestling.focus_neighbor_left = btn_rule_grappling.get_path()
	btn_rule_classic.focus_neighbor_top = btn_rule_grappling.get_path()
	btn_rule_classic.focus_neighbor_right = btn_rule_sub.get_path()
	btn_rule_sub.focus_neighbor_top = btn_rule_grappling.get_path()
	btn_rule_sub.focus_neighbor_left = btn_rule_classic.get_path()
	btn_attire_gi.focus_neighbor_right = btn_attire_nogi.get_path()
	btn_attire_nogi.focus_neighbor_left = btn_attire_gi.get_path()
	btn_mode_ai.focus_neighbor_right = btn_mode_2p.get_path()
	btn_mode_2p.focus_neighbor_left = btn_mode_ai.get_path()
	btn_mode_2p.focus_neighbor_right = btn_mode_tournament.get_path()
	btn_mode_tournament.focus_neighbor_left = btn_mode_2p.get_path()
	btn_tour_4.focus_neighbor_right = btn_tour_8.get_path()
	btn_tour_8.focus_neighbor_left = btn_tour_4.get_path()
	btn_diff_0.focus_neighbor_right = btn_diff_1.get_path()
	btn_diff_1.focus_neighbor_left = btn_diff_0.get_path()
	btn_diff_1.focus_neighbor_right = btn_diff_2.get_path()
	btn_diff_2.focus_neighbor_left = btn_diff_1.get_path()
	btn_diff_2.focus_neighbor_right = btn_diff_3.get_path()
	btn_diff_3.focus_neighbor_left = btn_diff_2.get_path()
	btn_setup_back.focus_neighbor_right = btn_start.get_path()
	btn_start.focus_neighbor_left = btn_setup_back.get_path()

	var pause_btns: Array[Button] = [btn_resume, btn_restart_match, btn_pause_options, btn_pause_guide, btn_menu]
	for i in range(pause_btns.size()):
		pause_btns[i].focus_neighbor_top = pause_btns[(i - 1 + pause_btns.size()) % pause_btns.size()].get_path()
		pause_btns[i].focus_neighbor_bottom = pause_btns[(i + 1) % pause_btns.size()].get_path()

	btn_ctrl_mouse.focus_neighbor_right = btn_ctrl_kb.get_path()
	btn_ctrl_kb.focus_neighbor_left = btn_ctrl_mouse.get_path()
	btn_opt_reset.focus_neighbor_right = btn_opt_back.get_path()
	btn_opt_back.focus_neighbor_left = btn_opt_reset.get_path()
	btn_rematch.focus_neighbor_bottom = btn_over_menu.get_path()
	btn_over_menu.focus_neighbor_top = btn_rematch.get_path()


func _wire_ui() -> void:
	UiThemeBuilder.apply_primary_button(btn_play)
	UiThemeBuilder.apply_primary_button(btn_start)
	UiThemeBuilder.apply_primary_button(btn_resume)
	UiThemeBuilder.apply_primary_button(btn_rematch)
	UiThemeBuilder.apply_primary_button(btn_close_guide)
	UiThemeBuilder.apply_primary_button(btn_start_tutorial)
	UiThemeBuilder.apply_primary_button(btn_start_free)
	UiThemeBuilder.apply_primary_button(btn_tut_go_combat)

	for nav_btn: Button in [btn_practice, btn_title_wardrobe, btn_title_ach, btn_title_options, btn_quit]:
		UiThemeBuilder.apply_nav_button(nav_btn)

	_wire_button_fx(btn_play, "confirm", "", 10.0, UiThemeBuilder.GOLD_BRIGHT)
	_wire_button_fx(btn_practice, "confirm", "", 10.0, UiThemeBuilder.GOLD_BRIGHT)
	_wire_button_fx(btn_title_wardrobe, "confirm", "", 10.0, Color("6EA8FF"))
	_wire_button_fx(btn_title_ach, "confirm", "", 10.0, UiThemeBuilder.GOLD_BRIGHT)
	_wire_button_fx(btn_title_options, "confirm", "", 10.0, Color("A4AFC2"))
	_wire_button_fx(btn_quit, "back", "", 10.0, UiThemeBuilder.CRIMSON_HOVER)
	for pair: Array in [
		[btn_play, "play"],
		[btn_practice, "practice"],
		[btn_title_wardrobe, "wardrobe"],
		[btn_title_ach, "ach"],
		[btn_title_options, "options"],
		[btn_quit, "quit"],
	]:
		var nav_b: Button = pair[0] as Button
		var nav_id: String = str(pair[1])
		nav_b.focus_entered.connect(_on_title_nav_selected.bind(nav_b, nav_id))
		nav_b.mouse_entered.connect(_on_title_nav_selected.bind(nav_b, nav_id))

	for b: Button in [btn_records_open, btn_title_guide, btn_prev_gi, btn_prev_nogi, btn_prev_singlet, btn_belt_auto, btn_belt_white, btn_belt_blue, btn_belt_purple, btn_belt_black, btn_ward_cos_ivory, btn_ward_cos_charcoal, btn_ward_cos_crimson, btn_ward_cos_gold, btn_ward_theme_trad, btn_ward_theme_tourn, btn_ward_theme_night, guide_tab_controls, guide_tab_throws, guide_tab_ground, guide_tab_subs, btn_rule_judo, btn_rule_classic, btn_rule_sub, btn_rule_grappling, btn_rule_wrestling, btn_attire_gi, btn_attire_nogi, btn_cos_ivory, btn_cos_charcoal, btn_cos_crimson, btn_cos_gold, btn_mode_ai, btn_mode_2p, btn_mode_tournament, btn_tour_4, btn_tour_8, btn_diff_0, btn_diff_1, btn_diff_2, btn_diff_3, btn_start, tab_video_btn, tab_audio_btn, tab_controls_btn, btn_res_1280, btn_res_1600, btn_res_1920, btn_fps_30, btn_fps_60, btn_fps_120, btn_fps_0, btn_part_0, btn_part_1, btn_part_2, btn_part_3, btn_ctrl_mouse, btn_ctrl_kb, btn_resume, btn_restart_match, btn_pause_options, btn_pause_guide, btn_rematch, btn_start_tutorial, btn_start_free, btn_tut_skip, btn_tut_go_combat, btn_tut_go_free, btn_fmode_judo, btn_fmode_classic, btn_fmode_sub, btn_fmode_grap, btn_fmode_wrest, btn_fatt_gi, btn_fatt_nogi, btn_fdummy_idle, btn_fdummy_def, btn_fdummy_spar, btn_dummy_idle, btn_dummy_def, btn_dummy_spar, btn_live_gi, btn_live_nogi]:
		_wire_button_fx(b, "confirm")
	for b: Button in [btn_setup_back, btn_ward_back, btn_rec_close, btn_rec_reset, btn_opt_reset, btn_opt_back, btn_reset_binds, btn_ach_close, btn_menu, btn_over_menu, btn_close_guide, btn_practice_back, btn_tut_exit]:
		_wire_button_fx(b, "back")

	btn_start_tutorial.pressed.connect(start_tutorial)
	btn_fmode_judo.pressed.connect(_on_select_free_mode.bind("judo"))
	btn_fmode_classic.pressed.connect(_on_select_free_mode.bind("grappling"))
	btn_fmode_sub.pressed.connect(_on_select_free_mode.bind("sub_only"))
	btn_fmode_grap.pressed.connect(_on_select_free_full_grappling)
	btn_fmode_wrest.pressed.connect(_on_select_free_mode.bind("wrestling"))
	btn_fatt_gi.pressed.connect(_on_select_free_attire.bind("gi"))
	btn_fatt_nogi.pressed.connect(_on_select_free_attire.bind("nogi"))
	btn_fdummy_idle.pressed.connect(_on_select_free_dummy.bind("idle"))
	btn_fdummy_def.pressed.connect(_on_select_free_dummy.bind("defensive"))
	btn_fdummy_spar.pressed.connect(_on_select_free_dummy.bind("light_sparring"))
	btn_start_free.pressed.connect(func() -> void: start_practice_free(_free_ruleset, _free_attire, _free_dummy_mode, _practice_drill))
	btn_practice_back.pressed.connect(return_to_title)

	btn_dummy_idle.pressed.connect(set_practice_dummy.bind("idle"))
	btn_dummy_def.pressed.connect(set_practice_dummy.bind("defensive"))
	btn_dummy_spar.pressed.connect(set_practice_dummy.bind("light_sparring"))
	btn_live_gi.pressed.connect(set_practice_attire.bind("gi"))
	btn_live_nogi.pressed.connect(set_practice_attire.bind("nogi"))

	btn_tut_skip.pressed.connect(tutorial.skip_lesson)
	btn_tut_exit.pressed.connect(return_to_title)
	btn_tut_go_combat.pressed.connect(func() -> void:
		tutorial_done_overlay.visible = false
		open_setup_screen()
	)
	btn_tut_go_free.pressed.connect(func() -> void:
		tutorial_done_overlay.visible = false
		start_practice_free(_free_ruleset, _free_attire, "idle")
	)

	btn_play.pressed.connect(open_setup_screen)
	btn_practice.pressed.connect(_on_practice_pressed)
	btn_title_ach.pressed.connect(set_achievements_open.bind(true))
	btn_title_wardrobe.pressed.connect(open_wardrobe_screen)
	btn_title_guide.pressed.connect(set_guide_open.bind(true))
	btn_records_open.pressed.connect(set_records_open.bind(true))
	btn_rec_close.pressed.connect(set_records_open.bind(false))
	btn_rec_reset.pressed.connect(_on_records_reset_pressed)
	btn_prev_gi.pressed.connect(_on_wardrobe_preview.bind("gi", false))
	btn_prev_nogi.pressed.connect(_on_wardrobe_preview.bind("nogi", false))
	btn_prev_singlet.pressed.connect(_on_wardrobe_preview.bind("nogi", true))
	btn_belt_auto.pressed.connect(_on_select_belt.bind("auto"))
	btn_belt_white.pressed.connect(_on_select_belt.bind("white"))
	btn_belt_blue.pressed.connect(_on_select_belt.bind("blue"))
	btn_belt_purple.pressed.connect(_on_select_belt.bind("purple"))
	btn_belt_black.pressed.connect(_on_select_belt.bind("black"))
	btn_ward_cos_ivory.pressed.connect(_on_select_cosmetic.bind("ivory"))
	btn_ward_cos_charcoal.pressed.connect(_on_select_cosmetic.bind("charcoal"))
	btn_ward_cos_crimson.pressed.connect(_on_select_cosmetic.bind("crimson"))
	btn_ward_cos_gold.pressed.connect(_on_select_cosmetic.bind("gold_master"))
	btn_ward_theme_trad.pressed.connect(_on_select_dojo_theme.bind("traditional"))
	btn_ward_theme_tourn.pressed.connect(_on_select_dojo_theme.bind("tournament"))
	btn_ward_theme_night.pressed.connect(_on_select_dojo_theme.bind("night"))
	btn_ward_back.pressed.connect(return_to_title)
	guide_tab_controls.pressed.connect(set_guide_tab.bind("controls"))
	guide_tab_throws.pressed.connect(set_guide_tab.bind("throws"))
	guide_tab_ground.pressed.connect(set_guide_tab.bind("ground"))
	guide_tab_subs.pressed.connect(set_guide_tab.bind("subs"))
	title_demo_toggle.toggled.connect(_on_title_demo_toggled)
	btn_title_options.pressed.connect(open_options_screen.bind("title"))
	btn_quit.pressed.connect(_on_quit_pressed)
	btn_update.pressed.connect(_on_update_btn_pressed)
	btn_github.pressed.connect(func() -> void: OS.shell_open("https://github.com/" + AppVersion.REPO_SLUG))
	btn_lang_pill.pressed.connect(_on_toggle_language)
	btn_opt_language.pressed.connect(_on_toggle_language)
	btn_lang_pill.add_theme_stylebox_override("normal", UiThemeBuilder.make_pill_button(false))
	btn_lang_pill.add_theme_stylebox_override("hover", UiThemeBuilder.make_pill_button(true))
	btn_lang_pill.add_theme_stylebox_override("focus", UiThemeBuilder.make_pill_button(true))
	btn_lang_pill.add_theme_font_size_override("font_size", 11)
	btn_opt_language.focus_neighbor_bottom = fullscreen_toggle.get_path()
	fullscreen_toggle.focus_neighbor_top = btn_opt_language.get_path()
	_wire_button_fx(btn_opt_language, "confirm")
	btn_report_issue.pressed.connect(_on_report_issue_pressed)
	btn_career.add_theme_stylebox_override("disabled", UiThemeBuilder.make_locked_button())
	btn_career.add_theme_color_override("font_disabled_color", Color(0.604, 0.639, 0.71, 0.62))
	btn_title_guide.add_theme_stylebox_override("normal", UiThemeBuilder.make_pill_button(false))
	btn_title_guide.add_theme_stylebox_override("hover", UiThemeBuilder.make_pill_button(true))
	btn_title_guide.add_theme_stylebox_override("focus", UiThemeBuilder.make_pill_button(true))
	btn_title_guide.add_theme_font_size_override("font_size", 14)
	for small_btn: Button in [btn_update, btn_github, btn_report_issue, btn_lang_pill]:
		small_btn.add_theme_stylebox_override("normal", UiThemeBuilder.make_mini_normal())
		small_btn.add_theme_stylebox_override("hover", UiThemeBuilder.make_mini_hover())
		small_btn.add_theme_font_size_override("font_size", 11)
	btn_ach_close.pressed.connect(set_achievements_open.bind(false))

	btn_rule_judo.pressed.connect(_on_select_ruleset.bind("judo"))
	btn_rule_classic.pressed.connect(_on_select_ruleset.bind("grappling"))
	btn_rule_sub.pressed.connect(_on_select_ruleset.bind("sub_only"))
	btn_rule_grappling.pressed.connect(_on_select_full_grappling)
	btn_rule_wrestling.pressed.connect(_on_select_ruleset.bind("wrestling"))
	btn_attire_gi.pressed.connect(_on_select_attire.bind("gi"))
	btn_attire_nogi.pressed.connect(_on_select_attire.bind("nogi"))
	btn_cos_ivory.pressed.connect(_on_select_cosmetic.bind("ivory"))
	btn_cos_charcoal.pressed.connect(_on_select_cosmetic.bind("charcoal"))
	btn_cos_crimson.pressed.connect(_on_select_cosmetic.bind("crimson"))
	btn_cos_gold.pressed.connect(_on_select_cosmetic.bind("gold_master"))
	btn_mode_ai.pressed.connect(_on_select_mode.bind(true))
	btn_mode_2p.pressed.connect(_on_select_mode.bind(false))
	btn_mode_tournament.pressed.connect(_on_select_tournament_mode)
	btn_tour_4.pressed.connect(_on_select_tournament_size.bind(4))
	btn_tour_8.pressed.connect(_on_select_tournament_size.bind(8))
	btn_diff_0.pressed.connect(_on_select_diff.bind(0))
	btn_diff_1.pressed.connect(_on_select_diff.bind(1))
	btn_diff_2.pressed.connect(_on_select_diff.bind(2))
	btn_diff_3.pressed.connect(_on_select_diff.bind(3))
	btn_setup_back.pressed.connect(return_to_title)
	btn_start.pressed.connect(open_vs_screen)

	tab_video_btn.pressed.connect(set_options_tab.bind("video"))
	tab_audio_btn.pressed.connect(set_options_tab.bind("audio"))
	tab_controls_btn.pressed.connect(set_options_tab.bind("controls"))
	btn_res_1280.pressed.connect(_on_select_resolution.bind(Vector2i(1280, 720)))
	btn_res_1600.pressed.connect(_on_select_resolution.bind(Vector2i(1600, 900)))
	btn_res_1920.pressed.connect(_on_select_resolution.bind(Vector2i(1920, 1080)))
	btn_fps_30.pressed.connect(_on_select_fps_limit.bind(30))
	btn_fps_60.pressed.connect(_on_select_fps_limit.bind(60))
	btn_fps_120.pressed.connect(_on_select_fps_limit.bind(120))
	btn_fps_0.pressed.connect(_on_select_fps_limit.bind(0))
	brightness_slider.value_changed.connect(_on_brightness_changed)
	btn_part_0.pressed.connect(_on_select_particle_level.bind(0))
	btn_part_1.pressed.connect(_on_select_particle_level.bind(1))
	btn_part_2.pressed.connect(_on_select_particle_level.bind(2))
	btn_part_3.pressed.connect(_on_select_particle_level.bind(3))
	show_fps_toggle.toggled.connect(_on_show_fps_toggled)
	skip_intro_toggle.toggled.connect(_on_skip_intro_toggled)
	master_slider.value_changed.connect(_on_master_slider_changed)
	music_slider.value_changed.connect(_on_music_slider_changed)
	sfx_slider.value_changed.connect(_on_sfx_slider_changed)
	ui_slider.value_changed.connect(_on_ui_slider_changed)
	mute_toggle.toggled.connect(_on_mute_toggled)
	crowd_ambient_toggle.toggled.connect(_on_crowd_ambient_toggled)
	mute_toggle.focus_neighbor_bottom = crowd_ambient_toggle.get_path()
	crowd_ambient_toggle.focus_neighbor_top = mute_toggle.get_path()
	crowd_ambient_toggle.focus_neighbor_bottom = btn_opt_back.get_path()
	fullscreen_toggle.toggled.connect(_on_fullscreen_toggled)
	dock_toggle.toggled.connect(_on_dock_toggled)
	btn_ctrl_mouse.pressed.connect(_on_select_p1_mouse.bind(true))
	btn_ctrl_kb.pressed.connect(_on_select_p1_mouse.bind(false))
	btn_glyph_mode.pressed.connect(_on_cycle_glyph_mode)
	btn_reset_binds.pressed.connect(_on_reset_keybinds)
	btn_ctrl_mouse.focus_neighbor_bottom = btn_glyph_mode.get_path()
	btn_ctrl_kb.focus_neighbor_bottom = btn_glyph_mode.get_path()
	btn_glyph_mode.focus_neighbor_top = btn_ctrl_mouse.get_path()
	btn_glyph_mode.focus_neighbor_bottom = btn_reset_binds.get_path()
	btn_reset_binds.focus_neighbor_top = btn_glyph_mode.get_path()
	btn_reset_binds.focus_neighbor_bottom = btn_opt_back.get_path()
	btn_opt_reset.pressed.connect(_on_options_reset)
	btn_opt_back.pressed.connect(close_options_screen)

	btn_resume.pressed.connect(_on_resume_pressed)
	btn_restart_match.pressed.connect(_on_start_pressed)
	btn_pause_options.pressed.connect(open_options_screen.bind("paused"))
	btn_pause_guide.pressed.connect(set_guide_open.bind(true))
	btn_menu.pressed.connect(return_to_title)

	btn_rematch.pressed.connect(_on_rematch_or_tournament_next)
	btn_over_menu.pressed.connect(_on_over_menu_pressed)
	btn_close_guide.pressed.connect(set_guide_open.bind(false))


func open_setup_screen() -> void:
	stop_title_demo()
	_reset_demo_cinematic()
	_hide_title_context_ui()
	match_state = "setup"
	title_screen.visible = false
	wardrobe_screen.visible = false
	records_overlay.visible = false
	options_screen.visible = false
	vs_screen.visible = false
	guide_overlay.visible = false
	_refresh_setup_buttons()
	_refresh_preview_fighters()
	if menu_fx_overlay != null:
		menu_fx_overlay.clear_ribbon()
		menu_fx_overlay.play_diagonal_wipe(0.28)
	_fade_in_screen(setup_screen)
	btn_start.grab_focus()


func open_wardrobe_screen() -> void:
	stop_title_demo()
	_hide_title_context_ui()
	progression.mark_wardrobe_seen(true)
	_refresh_wardrobe_new_badge()
	if menu_fx_overlay != null:
		menu_fx_overlay.clear_ribbon()
		menu_fx_overlay.play_diagonal_wipe(0.28)
	match_state = "wardrobe"
	title_screen.visible = false
	setup_screen.visible = false
	options_screen.visible = false
	guide_overlay.visible = false
	achievements_overlay.visible = false
	records_overlay.visible = false
	_wardrobe_attire = attire_mode
	_wardrobe_singlet = (ruleset_mode == "wrestling" and attire_mode == "nogi")
	_refresh_wardrobe_ui()
	_refresh_preview_fighters()
	if p2 != null and is_instance_valid(p2):
		p2.visible = false
	_fade_in_screen(wardrobe_screen)
	btn_ward_back.grab_focus()


func open_options_screen(from_state: String = "title") -> void:
	if from_state == "title":
		stop_title_demo()
		_hide_title_context_ui()
	if menu_fx_overlay != null:
		menu_fx_overlay.clear_ribbon()
		if from_state == "title":
			menu_fx_overlay.play_diagonal_wipe(0.28)
	_options_return_state = from_state
	_rebinding_slot = ""
	match_state = "options"
	title_screen.visible = false
	wardrobe_screen.visible = false
	setup_screen.visible = false
	pause_overlay.visible = false
	guide_overlay.visible = false
	achievements_overlay.visible = false
	records_overlay.visible = false
	set_options_tab(_options_tab)
	_sync_options_ui()
	_fade_in_screen(options_screen)
	btn_opt_back.grab_focus()


func close_options_screen() -> void:
	_rebinding_slot = ""
	settings.save_settings()
	options_screen.visible = false
	if _options_return_state == "paused":
		match_state = "paused"
		_rebuild_pause_tech_list()
		_fade_in_screen(pause_overlay)
		btn_resume.grab_focus()
	else:
		return_to_title()


func set_options_tab(tab_id: String) -> void:
	_rebinding_slot = ""
	_options_tab = tab_id
	video_pane.visible = tab_id == "video"
	audio_pane.visible = tab_id == "audio"
	controls_pane.visible = tab_id == "controls"
	UiThemeBuilder.apply_toggle_button(tab_video_btn, tab_id == "video")
	UiThemeBuilder.apply_toggle_button(tab_audio_btn, tab_id == "audio")
	UiThemeBuilder.apply_toggle_button(tab_controls_btn, tab_id == "controls")
	_sync_rebind_buttons()


func set_achievements_open(open: bool) -> void:
	if open:
		if menu_fx_overlay != null:
			menu_fx_overlay.clear_ribbon()
		_ach_return_focus = get_viewport().gui_get_focus_owner()
		_rebuild_achievements_grid()
		_fade_in_screen(achievements_overlay)
		btn_ach_close.grab_focus()
	else:
		achievements_overlay.visible = false
		if _ach_return_focus != null and is_instance_valid(_ach_return_focus) and _ach_return_focus.is_visible_in_tree():
			_ach_return_focus.grab_focus()
		_ach_return_focus = null


func _kill_vs_tweens() -> void:
	for tw: Tween in _vs_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	_vs_tweens.clear()


func _refresh_vs_skip_text() -> void:
	if _vs_skip_label == null:
		return
	var k: String = "vs.skip_btn" if settings.active_input_device == "gamepad" else "vs.skip_key"
	_vs_skip_label.text = I18n.t(k)


func _build_vs_pro_ui() -> void:
	if vs_screen == null:
		return
	var old_center := vs_screen.get_node_or_null("Center") as Control
	if old_center != null:
		old_center.visible = false
	var bold_font: Font = UiThemeBuilder.load_font(UiThemeBuilder.FONT_BOLD_PATH)

	_vs_pro_root = Control.new()
	_vs_pro_root.name = "VsProRoot"
	_vs_pro_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vs_pro_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vs_screen.add_child(_vs_pro_root)

	var top_vb := VBoxContainer.new()
	top_vb.set_anchors_preset(Control.PRESET_CENTER_TOP)
	top_vb.offset_left = -460.0
	top_vb.offset_right = 460.0
	top_vb.offset_top = 86.0
	top_vb.offset_bottom = 186.0
	top_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	top_vb.add_theme_constant_override("separation", 10)
	top_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vs_pro_root.add_child(top_vb)

	_vs_round_pill = PanelContainer.new()
	_vs_round_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_vs_round_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rpsb := StyleBoxFlat.new()
	rpsb.bg_color = Color(0.659, 0.196, 0.157, 0.92)
	rpsb.border_color = UiThemeBuilder.GOLD_BRIGHT
	rpsb.set_border_width_all(2)
	rpsb.set_corner_radius_all(14)
	rpsb.content_margin_left = 18.0
	rpsb.content_margin_right = 18.0
	rpsb.content_margin_top = 4.0
	rpsb.content_margin_bottom = 4.0
	_vs_round_pill.add_theme_stylebox_override("panel", rpsb)
	_vs_round_pill.visible = false
	_vs_round_label = Label.new()
	_vs_round_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_vs_round_label.add_theme_font_override("font", bold_font)
	_vs_round_label.add_theme_font_size_override("font_size", 15)
	_vs_round_label.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT)
	_vs_round_pill.add_child(_vs_round_label)
	top_vb.add_child(_vs_round_pill)

	_vs_header_label = Label.new()
	_vs_header_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_vs_header_label.add_theme_font_override("font", bold_font)
	_vs_header_label.add_theme_font_size_override("font_size", 24)
	_vs_header_label.add_theme_color_override("font_color", UiThemeBuilder.WASHI)
	_vs_header_label.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.06, 0.95))
	_vs_header_label.add_theme_constant_override("outline_size", 5)
	top_vb.add_child(_vs_header_label)

	var make_side_card := func(accent: Color, align_right: bool) -> Dictionary:
		var card := PanelContainer.new()
		card.size = Vector2(396.0, 152.0)
		card.custom_minimum_size = Vector2(396.0, 152.0)
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sb := UiThemeBuilder.make_broadcast_card(accent)
		sb.bg_color = Color(0.065, 0.082, 0.122, 0.96)
		sb.content_margin_left = 18.0
		sb.content_margin_right = 18.0
		sb.content_margin_top = 16.0
		sb.content_margin_bottom = 16.0
		card.add_theme_stylebox_override("panel", sb)
		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 8)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var nm := Label.new()
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if align_right else HORIZONTAL_ALIGNMENT_LEFT
		nm.clip_text = true
		nm.add_theme_font_override("font", bold_font)
		nm.add_theme_font_size_override("font_size", 38)
		nm.add_theme_color_override("font_color", UiThemeBuilder.WASHI if not align_right else Color("7DB0FF"))
		vb.add_child(nm)
		var belt_frame := PanelContainer.new()
		belt_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bfsb := StyleBoxFlat.new()
		bfsb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
		bfsb.border_color = Color(1.0, 0.96, 0.86, 0.42)
		bfsb.set_border_width_all(1)
		bfsb.set_content_margin_all(0)
		belt_frame.add_theme_stylebox_override("panel", bfsb)
		var belt := ColorRect.new()
		belt.custom_minimum_size = Vector2(0.0, 10.0)
		belt.color = accent
		belt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		belt_frame.add_child(belt)
		vb.add_child(belt_frame)
		var sub := Label.new()
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if align_right else HORIZONTAL_ALIGNMENT_LEFT
		sub.add_theme_font_override("font", bold_font)
		sub.add_theme_font_size_override("font_size", 15)
		sub.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT)
		vb.add_child(sub)
		card.add_child(vb)
		_vs_pro_root.add_child(card)
		return {"card": card, "name": nm, "belt": belt, "sub": sub}

	var p1d: Dictionary = make_side_card.call(UiThemeBuilder.WASHI, false)
	_vs_p1_card = p1d["card"] as PanelContainer
	_vs_p1_name = p1d["name"] as Label
	_vs_p1_belt = p1d["belt"] as ColorRect
	_vs_p1_sub = p1d["sub"] as Label

	var p2d: Dictionary = make_side_card.call(Color("3E7FE0"), true)
	_vs_p2_card = p2d["card"] as PanelContainer
	_vs_p2_name = p2d["name"] as Label
	_vs_p2_belt = p2d["belt"] as ColorRect
	_vs_p2_sub = p2d["sub"] as Label

	_vs_emblem_label = Label.new()
	_vs_emblem_label.text = "VS"
	_vs_emblem_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_vs_emblem_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_vs_emblem_label.size = Vector2(180.0, 120.0)
	_vs_emblem_label.pivot_offset = Vector2(90.0, 60.0)
	_vs_emblem_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vs_emblem_label.add_theme_font_override("font", bold_font)
	_vs_emblem_label.add_theme_font_size_override("font_size", 88)
	_vs_emblem_label.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT)
	_vs_emblem_label.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.06, 1.0))
	_vs_emblem_label.add_theme_constant_override("outline_size", 10)
	_vs_pro_root.add_child(_vs_emblem_label)

	_vs_skip_label = Label.new()
	_vs_skip_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_vs_skip_label.offset_left = -360.0
	_vs_skip_label.offset_right = 360.0
	_vs_skip_label.offset_top = -92.0
	_vs_skip_label.offset_bottom = -56.0
	_vs_skip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_vs_skip_label.add_theme_font_override("font", bold_font)
	_vs_skip_label.add_theme_font_size_override("font_size", 16)
	_vs_skip_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.82, 0.88))
	_vs_pro_root.add_child(_vs_skip_label)
	_refresh_vs_skip_text()


func _layout_vs_pro_targets() -> Dictionary:
	var vp: Vector2 = vs_screen.size if vs_screen.size.x > 100.0 else Vector2(1280.0, 720.0)
	var cy: float = vp.y * 0.5 - 76.0
	var cx: float = vp.x * 0.5
	return {
		"p1": Vector2(cx - 88.0 - 396.0, cy),
		"p2": Vector2(cx + 88.0, cy),
		"vs": Vector2(cx - 90.0, vp.y * 0.5 - 60.0),
	}


func open_vs_screen() -> void:
	if _setup_tournament_mode and tournament.state != "in_match":
		start_tournament(_setup_tournament_size, ruleset_mode, attire_mode, ai_difficulty)
		return
	stop_title_demo()
	_hide_title_context_ui()
	_kill_vs_tweens()
	Engine.time_scale = 1.0
	match_state = "vs"
	if menu_fx_overlay != null:
		menu_fx_overlay.clear_ribbon()
		menu_fx_overlay.clear_wipe()
	if dojo_music != null:
		dojo_music.set_intensity_mode("vs_buildup")
	title_screen.visible = false
	setup_screen.visible = false
	options_screen.visible = false
	guide_overlay.visible = false
	pause_overlay.visible = false
	over_overlay.visible = false
	if _tournament_overlay != null:
		_tournament_overlay.visible = false
	top_bar.visible = false
	_vs_remaining = VS_DURATION_REAL_SEC
	_vs_grace = 0.12
	var rule_tag: String = get_mode_display_label(ruleset_mode)
	var att_tag: String = I18n.t("common.nogi") if attire_mode == "nogi" else I18n.t("common.gi")
	var p1_cos_lbl: String = ProgressionManager.get_cosmetic_label(progression.selected_p1_cosmetic).to_upper()
	var p1_belt_col: Color = progression.get_effective_p1_belt_color()
	var is_tour_vs: bool = tournament.state == "in_match"
	vs_p1_name_label.text = I18n.t("fighter.white")
	if _vs_p1_name != null:
		_vs_p1_name.text = I18n.t("fighter.white")
		_vs_p1_belt.color = p1_belt_col
		_vs_p1_sub.text = "%s · %s" % [I18n.t("vs.role_p1"), p1_cos_lbl]

	if is_tour_vs:
		var opp_vs: Dictionary = tournament.get_current_opponent()
		var opp_belt_vs: int = tournament.get_current_opponent_belt()
		var opp_name_vs: String = str(opp_vs.get("name", I18n.t("fighter.blue"))).to_upper()
		var opp_arch_vs: String = TournamentManager.get_archetype_label(ai.archetype).to_upper()
		vs_p2_name_label.text = opp_name_vs
		vs_meta_label.text = "%s · %s · %s · %s" % [tournament.get_round_short_label(), rule_tag, att_tag, opp_arch_vs]
		if _vs_header_label != null:
			_vs_header_label.text = "%s · %s" % [rule_tag, att_tag]
		if _vs_round_pill != null:
			_vs_round_pill.visible = true
			_vs_round_label.text = tournament.get_round_title()
		if _vs_p2_name != null:
			_vs_p2_name.text = opp_name_vs
			_vs_p2_belt.color = BELT_COLORS[clampi(opp_belt_vs, 0, 3)]
			_vs_p2_sub.text = "%s · %s" % [I18n.t("belt.full.%d" % clampi(opp_belt_vs, 0, 3)), opp_arch_vs]
	else:
		var rival_tag: String = I18n.t("belt.full.%d" % clampi(ai_difficulty, 0, 3)) if vs_ai else I18n.t("setup.2p")
		vs_p2_name_label.text = I18n.t("fighter.blue")
		vs_meta_label.text = "%s · %s · %s" % [rule_tag, att_tag, rival_tag]
		if _vs_header_label != null:
			_vs_header_label.text = "%s · %s" % [rule_tag, att_tag]
		if _vs_round_pill != null:
			_vs_round_pill.visible = false
		if _vs_p2_name != null:
			_vs_p2_name.text = I18n.t("fighter.blue")
			_vs_p2_belt.color = BELT_COLORS[clampi(ai_difficulty, 0, 3)] if vs_ai else Color("3E7FE0")
			_vs_p2_sub.text = ("%s · %s" % [I18n.t("vs.role_ai"), rival_tag]) if vs_ai else I18n.t("vs.role_p2")

	_refresh_vs_skip_text()
	vs_sash.scale = Vector2(1.0, 0.2)
	vs_sash.pivot_offset = vs_sash.size * 0.5
	_fade_in_screen(vs_screen)
	var stw: Tween = vs_sash.create_tween()
	stw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	stw.set_trans(Tween.TRANS_CUBIC)
	stw.set_ease(Tween.EASE_OUT)
	stw.tween_property(vs_sash, "scale", Vector2(1.0, 1.0), 0.22)
	_vs_tweens.append(stw)

	if _vs_p1_card != null and _vs_p2_card != null and _vs_emblem_label != null:
		var pos_map: Dictionary = _layout_vs_pro_targets()
		var p1_tgt: Vector2 = pos_map["p1"]
		var p2_tgt: Vector2 = pos_map["p2"]
		var vs_tgt: Vector2 = pos_map["vs"]
		_vs_p1_card.position = p1_tgt + Vector2(-460.0, 0.0)
		_vs_p2_card.position = p2_tgt + Vector2(460.0, 0.0)
		_vs_emblem_label.position = vs_tgt
		_vs_emblem_label.scale = Vector2(1.55, 1.55)
		_vs_emblem_label.modulate.a = 0.0
		var ctw: Tween = create_tween()
		ctw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		ctw.set_parallel(true)
		ctw.set_trans(Tween.TRANS_EXPO)
		ctw.set_ease(Tween.EASE_OUT)
		ctw.tween_property(_vs_p1_card, "position", p1_tgt, 0.28)
		ctw.tween_property(_vs_p2_card, "position", p2_tgt, 0.28)
		_vs_tweens.append(ctw)
		var vtw: Tween = create_tween()
		vtw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		vtw.tween_interval(0.14)
		vtw.tween_callback(func() -> void:
			if match_state == "vs":
				if menu_fx_overlay != null:
					menu_fx_overlay.trigger_vs_flash(UiThemeBuilder.GOLD_BRIGHT, 0.26)
				if sound_fx != null:
					sound_fx.play_intro_impact()
		)
		vtw.set_parallel(true)
		vtw.set_trans(Tween.TRANS_BACK)
		vtw.set_ease(Tween.EASE_OUT)
		vtw.tween_property(_vs_emblem_label, "scale", Vector2(1.0, 1.0), 0.22)
		vtw.tween_property(_vs_emblem_label, "modulate:a", 1.0, 0.12)
		_vs_tweens.append(vtw)
	sound_fx.play_signal("start")


func skip_vs_screen() -> void:
	if match_state != "vs":
		return
	_kill_vs_tweens()
	vs_screen.visible = false
	Engine.time_scale = 1.0
	if sound_fx != null:
		sound_fx.play_ui_confirm()
	start_match(vs_ai, ai_difficulty, ruleset_mode, attire_mode, false, tournament.state == "in_match")


func set_guide_open(open: bool) -> void:
	if open:
		if menu_fx_overlay != null:
			menu_fx_overlay.clear_ribbon()
		_guide_return_focus = get_viewport().gui_get_focus_owner()
		_build_visual_guide()
		set_guide_tab(_guide_tab)
		_fade_in_screen(guide_overlay)
		btn_close_guide.grab_focus()
	else:
		guide_overlay.visible = false
		if _guide_return_focus != null and is_instance_valid(_guide_return_focus) and _guide_return_focus.is_visible_in_tree():
			_guide_return_focus.grab_focus()
		_guide_return_focus = null


func set_guide_tab(tab_id: String) -> void:
	_guide_tab = tab_id
	guide_controls_pane.visible = tab_id == "controls"
	guide_tech_pane.visible = tab_id != "controls"
	UiThemeBuilder.apply_toggle_button(guide_tab_controls, tab_id == "controls")
	UiThemeBuilder.apply_toggle_button(guide_tab_throws, tab_id == "throws")
	UiThemeBuilder.apply_toggle_button(guide_tab_ground, tab_id == "ground")
	UiThemeBuilder.apply_toggle_button(guide_tab_subs, tab_id == "subs")
	if tab_id != "controls":
		_rebuild_guide_tech_list(tab_id)


func _rebuild_guide_tech_list(cat: String) -> void:
	for c: Node in guide_tech_list.get_children():
		c.queue_free()
	_guide_tech_buttons.clear()
	var list: Array[Dictionary] = TechniquePreview2D.get_techniques_by_category(cat)
	if list.is_empty():
		return
	var keep_id: String = ""
	for info: Dictionary in list:
		var tid: String = str(info["id"])
		if tid == _guide_selected_tech:
			keep_id = tid
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 38)
		btn.text = str(info["name"])
		btn.add_theme_font_size_override("font_size", 14)
		btn.pressed.connect(_select_guide_tech.bind(tid))
		_wire_button_fx(btn, "confirm")
		guide_tech_list.add_child(btn)
		_guide_tech_buttons[tid] = btn
	_select_guide_tech(keep_id if keep_id != "" else str(list[0]["id"]))


func _select_guide_tech(tid: String) -> void:
	_guide_selected_tech = tid
	guide_tech_preview.set_technique(tid)
	for k: String in _guide_tech_buttons.keys():
		var b: Button = _guide_tech_buttons[k] as Button
		if b != null and is_instance_valid(b):
			UiThemeBuilder.apply_toggle_button(b, k == tid)
	_refresh_guide_tech_detail(tid)


func _get_guide_key_text(slot: String) -> String:
	match slot:
		"move":
			return "%s / %s" % [settings.get_key_label("move_left"), settings.get_key_label("move_right")]
		"osoto":
			return "L (directo) / %s" % settings.get_key_label("throw")
		"grip":
			return ("Clic Izq / " + settings.get_key_label("grip")) if p1_mouse_enabled else settings.get_key_label("grip")
		"throw":
			return ("Clic Der / " + settings.get_key_label("throw")) if p1_mouse_enabled else settings.get_key_label("throw")
		"leg_attack":
			return ("Espacio / " + settings.get_key_label("leg_attack")) if p1_mouse_enabled else settings.get_key_label("leg_attack")
		_:
			return settings.get_key_label(slot)


func _refresh_guide_tech_detail(tid: String) -> void:
	var info: Dictionary = TechniquePreview2D.get_technique(tid)
	guide_tech_name_label.text = str(info["name"])
	for c: Node in guide_tech_badges_row.get_children():
		c.queue_free()
	for m: Variant in info["modes"]:
		guide_tech_badges_row.add_child(UiGlyphs.make_keycap(str(m), UiThemeBuilder.GOLD))
	for a: Variant in info["attires"]:
		guide_tech_badges_row.add_child(UiGlyphs.make_keycap(str(a), Color("6ea8ff") if str(a) == "NO-GI" else Color("72C79A")))
	guide_tech_key_label.text = I18n.t("guide.key_fmt", [_get_guide_key_text(str(info["key_slot"])), str(info["key_note"])])
	guide_tech_exec_label.text = I18n.t("guide.exec_fmt", [str(info["exec"])])
	guide_tech_defend_label.text = I18n.t("guide.defend_fmt", [str(info["defend"])])


func set_records_open(open: bool) -> void:
	_reset_confirm_armed = false
	btn_rec_reset.text = I18n.t("rec.reset")
	if open:
		if menu_fx_overlay != null:
			menu_fx_overlay.clear_ribbon()
		_records_return_focus = get_viewport().gui_get_focus_owner()
		_rebuild_records_modal()
		_fade_in_screen(records_overlay)
		btn_rec_close.grab_focus()
	else:
		records_overlay.visible = false
		if _records_return_focus != null and is_instance_valid(_records_return_focus) and _records_return_focus.is_visible_in_tree():
			_records_return_focus.grab_focus()
		_records_return_focus = null


func _on_records_reset_pressed() -> void:
	if not _reset_confirm_armed:
		_reset_confirm_armed = true
		btn_rec_reset.text = I18n.t("rec.reset_confirm")
		return
	_reset_confirm_armed = false
	btn_rec_reset.text = I18n.t("rec.reset")
	progression.reset_records(true)
	_refresh_records_card()
	_rebuild_records_modal()
	_rebuild_achievements_grid()
	_refresh_setup_buttons()
	_refresh_wardrobe_ui()
	_apply_p1_cosmetic()
	backdrop.queue_redraw()


func _rebuild_records_modal() -> void:
	var belt_name: String = ProgressionManager.get_highest_belt_label(progression.get_highest_unlocked_belt_idx())
	var avg_s: int = int(round(progression.get_avg_duration_sec()))
	rec_summary_label.text = I18n.t("rec.summary", [
		belt_name,
		progression.total_wins,
		progression.total_losses,
		progression.best_streak,
		_format_clock(float(avg_s)) if avg_s > 0 else I18n.t("common.none_dash"),
	])
	_clear_container_children(disc_stats_list)
	var mode_names: Dictionary = {"judo": I18n.t("mode.judo"), "grappling": I18n.t("mode.grappling"), "sub_only": I18n.t("mode.sub_only"), "wrestling": I18n.t("mode.wrestling")}
	for mid: String in ProgressionManager.MODE_IDS:
		var played: int = int(progression.matches_by_mode.get(mid, 0))
		var won_m: int = int(progression.wins_by_mode.get(mid, 0))
		var pct: float = progression.get_mode_win_rate(mid)
		var row := HBoxContainer.new()
		var nl := Label.new()
		nl.text = str(mode_names[mid])
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.add_theme_font_size_override("font_size", 15)
		row.add_child(nl)
		var vl := Label.new()
		vl.text = "%d/%d  (%.0f%%)" % [won_m, played, pct]
		vl.add_theme_font_size_override("font_size", 15)
		vl.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT if played > 0 else UiThemeBuilder.MUTED)
		row.add_child(vl)
		disc_stats_list.add_child(row)

	finish_stats_label.text = I18n.t("rec.finish_stats", [
		int(progression.finishes.get("ippon", 0)),
		int(progression.finishes.get("submission", 0)),
		int(progression.finishes.get("pin", 0)),
		int(progression.finishes.get("points", 0)),
		int(progression.finishes.get("tech_fall", 0)),
		progression.get_favorite_finish_label(),
		progression.get_top_submission_label(),
	])

	_clear_container_children(recent_matches_list)
	if progression.recent_matches.is_empty():
		var empty_l := Label.new()
		empty_l.text = I18n.t("rec.empty")
		empty_l.add_theme_font_size_override("font_size", 14)
		empty_l.add_theme_color_override("font_color", UiThemeBuilder.MUTED)
		recent_matches_list.add_child(empty_l)
		return
	for entry: Dictionary in progression.recent_matches:
		var card := PanelContainer.new()
		var raw_res: String = str(entry.get("result", "—"))
		var res_key: String = "rec.res_win" if raw_res == "VICTORIA" else ("rec.res_loss" if raw_res == "DERROTA" else "rec.res_draw")
		var res_disp: String = I18n.t(res_key) if raw_res in ["VICTORIA", "DERROTA", "EMPATE"] else raw_res
		card.add_theme_stylebox_override("panel", UiThemeBuilder.make_card_style(raw_res == "VICTORIA"))
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 2)
		var l1 := Label.new()
		l1.text = "%s · %s (%s)" % [res_disp, str(mode_names.get(str(entry.get("mode", "")), entry.get("mode", ""))), str(entry.get("attire", "gi")).to_upper()]
		l1.add_theme_font_size_override("font_size", 14)
		l1.add_theme_color_override("font_color", Color("72C79A") if raw_res == "VICTORIA" else (Color("E07B63") if raw_res == "DERROTA" else UiThemeBuilder.GOLD_BRIGHT))
		vb.add_child(l1)
		var l2 := Label.new()
		var dur_i: int = int(entry.get("duration_sec", 0))
		var m_disp: String = TournamentManager.get_method_label(str(entry.get("method", "—"))) if str(entry.get("method", "")) != "EMPATE" else I18n.t("rec.res_draw")
		l2.text = "%s · %s · %s" % [m_disp, str(entry.get("opponent", "—")), _format_clock(float(dur_i)) if dur_i > 0 else I18n.t("common.none_dash")]
		l2.add_theme_font_size_override("font_size", 13)
		l2.add_theme_color_override("font_color", UiThemeBuilder.WASHI)
		vb.add_child(l2)
		card.add_child(vb)
		recent_matches_list.add_child(card)


func _sync_options_ui() -> void:
	_syncing_options = true
	master_slider.value = roundf(settings.master_volume * 100.0)
	music_slider.value = roundf(settings.music_volume * 100.0)
	sfx_slider.value = roundf(settings.sfx_volume * 100.0)
	ui_slider.value = roundf(settings.ui_volume * 100.0)
	master_val_label.text = "%d %%" % int(roundf(settings.master_volume * 100.0))
	music_val_label.text = "%d %%" % int(roundf(settings.music_volume * 100.0))
	sfx_val_label.text = "%d %%" % int(roundf(settings.sfx_volume * 100.0))
	ui_val_label.text = "%d %%" % int(roundf(settings.ui_volume * 100.0))
	mute_toggle.button_pressed = sound_fx.muted if sound_fx != null else false
	crowd_ambient_toggle.button_pressed = settings.crowd_ambient_enabled
	crowd_ambient_toggle.text = I18n.t("opt.crowd_fmt", [I18n.t("common.on") if settings.crowd_ambient_enabled else I18n.t("common.off")])
	if btn_opt_language != null:
		btn_opt_language.text = I18n.t("opt.lang_btn")
	fullscreen_toggle.button_pressed = settings.fullscreen
	show_fps_toggle.button_pressed = settings.show_fps
	skip_intro_toggle.button_pressed = settings.skip_intro
	dock_toggle.button_pressed = settings.show_action_dock
	title_demo_toggle.button_pressed = settings.title_demo_enabled
	brightness_slider.value = roundf(settings.brightness * 100.0)
	brightness_val_label.text = "%d %%" % int(roundf(settings.brightness * 100.0))
	UiThemeBuilder.apply_toggle_button(btn_res_1280, settings.window_size == Vector2i(1280, 720))
	UiThemeBuilder.apply_toggle_button(btn_res_1600, settings.window_size == Vector2i(1600, 900))
	UiThemeBuilder.apply_toggle_button(btn_res_1920, settings.window_size == Vector2i(1920, 1080))
	UiThemeBuilder.apply_toggle_button(btn_fps_30, settings.fps_limit == 30)
	UiThemeBuilder.apply_toggle_button(btn_fps_60, settings.fps_limit == 60)
	UiThemeBuilder.apply_toggle_button(btn_fps_120, settings.fps_limit == 120)
	UiThemeBuilder.apply_toggle_button(btn_fps_0, settings.fps_limit == 0)
	UiThemeBuilder.apply_toggle_button(btn_part_0, settings.particle_level == 0)
	UiThemeBuilder.apply_toggle_button(btn_part_1, settings.particle_level == 1)
	UiThemeBuilder.apply_toggle_button(btn_part_2, settings.particle_level == 2)
	UiThemeBuilder.apply_toggle_button(btn_part_3, settings.particle_level == 3)
	UiThemeBuilder.apply_toggle_button(btn_ctrl_mouse, settings.p1_mouse_enabled)
	UiThemeBuilder.apply_toggle_button(btn_ctrl_kb, not settings.p1_mouse_enabled)
	joy_status_label.text = settings.get_connected_joypads_status()
	btn_glyph_mode.text = I18n.t("opt.glyph_mode", [settings.get_gamepad_glyph_mode_label()])
	_sync_rebind_buttons()
	_syncing_options = false


func _on_cycle_glyph_mode() -> void:
	settings.cycle_gamepad_glyph_mode()
	settings.save_settings()
	_sync_options_ui()
	_last_dock_sig = ""
	_update_action_dock()
	sound_fx.play_ui_confirm()


func _on_joy_connection_changed(_device: int, _connected: bool) -> void:
	settings.apply_gamepad_bindings()
	if joy_status_label != null:
		joy_status_label.text = settings.get_connected_joypads_status()
	_last_dock_sig = ""
	_update_action_dock()


func _on_master_slider_changed(val: float) -> void:
	if _syncing_options:
		return
	settings.master_volume = clampf(val / 100.0, 0.0, 1.0)
	master_val_label.text = "%d %%" % int(roundf(val))
	settings.apply_to_sound(sound_fx)
	settings.apply_to_music(dojo_music)


func _on_music_slider_changed(val: float) -> void:
	if _syncing_options:
		return
	settings.music_volume = clampf(val / 100.0, 0.0, 1.0)
	music_val_label.text = "%d %%" % int(roundf(val))
	settings.apply_to_music(dojo_music)


func _on_sfx_slider_changed(val: float) -> void:
	if _syncing_options:
		return
	settings.sfx_volume = clampf(val / 100.0, 0.0, 1.0)
	sfx_val_label.text = "%d %%" % int(roundf(val))
	settings.apply_to_sound(sound_fx)


func _on_ui_slider_changed(val: float) -> void:
	if _syncing_options:
		return
	settings.ui_volume = clampf(val / 100.0, 0.0, 1.0)
	ui_val_label.text = "%d %%" % int(roundf(val))
	settings.apply_to_sound(sound_fx)


func _on_mute_toggled(toggled_on: bool) -> void:
	if _syncing_options:
		return
	sound_fx.set_muted(toggled_on)
	if dojo_music != null:
		dojo_music.set_muted(toggled_on)


func _on_crowd_ambient_toggled(toggled_on: bool) -> void:
	if _syncing_options:
		return
	settings.crowd_ambient_enabled = toggled_on
	crowd_ambient_toggle.text = "Ambiente y público — %s" % ("ACTIVADO" if toggled_on else "DESACTIVADO")
	if sound_fx != null:
		sound_fx.set_crowd_ambient_enabled(toggled_on)
	settings.save_settings()


func _on_fullscreen_toggled(toggled_on: bool) -> void:
	if _syncing_options:
		return
	settings.fullscreen = toggled_on
	settings.apply_display()
	settings.save_settings()


func _on_select_resolution(sz: Vector2i) -> void:
	settings.window_size = sz
	settings.apply_display()
	settings.save_settings()
	_sync_options_ui()


func _on_select_fps_limit(limit_val: int) -> void:
	settings.fps_limit = limit_val
	settings.apply_display()
	settings.save_settings()
	_sync_options_ui()


func _on_brightness_changed(val: float) -> void:
	if _syncing_options:
		return
	settings.brightness = clampf(val / 100.0, 0.75, 1.30)
	brightness_val_label.text = "%d %%" % int(roundf(val))
	_apply_brightness()


func _on_select_particle_level(lvl: int) -> void:
	settings.particle_level = clampi(lvl, 0, 3)
	settings.save_settings()
	_sync_options_ui()


func _on_show_fps_toggled(toggled_on: bool) -> void:
	if _syncing_options:
		return
	settings.show_fps = toggled_on
	_apply_fps_overlay()
	settings.save_settings()


func _on_skip_intro_toggled(toggled_on: bool) -> void:
	if _syncing_options:
		return
	settings.skip_intro = toggled_on
	settings.save_settings()


func _on_title_demo_toggled(toggled_on: bool) -> void:
	if _syncing_options:
		return
	settings.title_demo_enabled = toggled_on
	settings.save_settings()


func _on_dock_toggled(toggled_on: bool) -> void:
	if _syncing_options:
		return
	settings.show_action_dock = toggled_on
	action_dock_enabled = toggled_on
	settings.save_settings()
	_update_action_dock()


func _on_select_p1_mouse(enabled: bool) -> void:
	settings.p1_mouse_enabled = enabled
	p1_mouse_enabled = enabled
	_refresh_controls_guide_label()
	_sync_options_ui()
	settings.save_settings()


func _on_reset_keybinds() -> void:
	_rebinding_slot = ""
	settings.reset_keybinds(true)
	bind_status_label.text = I18n.t("opt.bind_reset_done")
	_refresh_controls_guide_label()
	_sync_rebind_buttons()
	_update_action_dock()


func _on_options_reset() -> void:
	_rebinding_slot = ""
	settings.reset_defaults(true)
	p1_mouse_enabled = settings.p1_mouse_enabled
	action_dock_enabled = settings.show_action_dock
	settings.apply_to_sound(sound_fx)
	settings.apply_to_music(dojo_music)
	settings.apply_display()
	_apply_brightness()
	_apply_fps_overlay()
	_refresh_controls_guide_label()
	bind_status_label.text = I18n.t("opt.all_reset_done")
	_sync_options_ui()
	_update_action_dock()


func _apply_brightness() -> void:
	if world_brightness != null:
		var b: float = clampf(settings.brightness, 0.75, 1.30)
		world_brightness.color = Color(b, b, b, 1.0)


func _apply_fps_overlay() -> void:
	if fps_overlay != null:
		fps_overlay.visible = settings.show_fps
		if settings.show_fps and fps_label != null:
			fps_label.text = "%d FPS" % Engine.get_frames_per_second()


func _build_keybind_rows() -> void:
	for c: Node in bind_grid.get_children():
		c.queue_free()
	_rebind_buttons.clear()
	_keybind_labels.clear()
	for slot: String in SettingsManager.KEYBIND_SLOTS:
		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 8)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.text = I18n.t("key." + slot)
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 15)
		lbl.add_theme_color_override("font_color", UiThemeBuilder.WASHI)
		row.add_child(lbl)
		_keybind_labels[slot] = lbl
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(120, 34)
		btn.text = settings.get_key_label(slot)
		btn.add_theme_font_size_override("font_size", 15)
		btn.pressed.connect(_start_rebind.bind(slot))
		_wire_button_fx(btn, "confirm")
		row.add_child(btn)
		bind_grid.add_child(row)
		_rebind_buttons[slot] = btn


func _start_rebind(slot: String) -> void:
	_rebinding_slot = slot
	bind_status_label.text = I18n.t("opt.bind_press", [I18n.t("key." + slot)])
	_sync_rebind_buttons()


func _sync_rebind_buttons() -> void:
	for slot: String in _rebind_buttons.keys():
		var btn: Button = _rebind_buttons[slot] as Button
		if btn == null or not is_instance_valid(btn):
			continue
		if _rebinding_slot == slot:
			btn.text = I18n.t("opt.bind_waiting")
			UiThemeBuilder.apply_toggle_button(btn, true)
		else:
			btn.text = settings.get_key_label(slot)
			UiThemeBuilder.apply_toggle_button(btn, false)


func _refresh_controls_guide_label() -> void:
	if controls_guide_label == null:
		return
	var k_l: String = settings.get_key_label("move_left")
	var k_r: String = settings.get_key_label("move_right")
	var k_d: String = settings.get_key_label("defend")
	var k_g: String = (I18n.t("prompt.lmb") + "/" + settings.get_key_label("grip")) if p1_mouse_enabled else settings.get_key_label("grip")
	var k_t: String = (I18n.t("prompt.rmb") + "/" + settings.get_key_label("throw")) if p1_mouse_enabled else settings.get_key_label("throw")
	var k_s: String = (I18n.t("prompt.space") + "/" + settings.get_key_label("leg_attack")) if p1_mouse_enabled else settings.get_key_label("leg_attack")
	controls_guide_label.text = I18n.t("hud.controls_bar", [k_l, k_r, k_d, k_g, k_t, k_s])


func _refresh_records_card() -> void:
	if records_stats_label == null:
		return
	var belt_idx: int = progression.get_effective_p1_belt_idx()
	var belt_name: String = ProgressionManager.get_highest_belt_label(belt_idx)
	var belt_col: Color = progression.get_effective_p1_belt_color()
	if records_card != null:
		var accent_b: Color = UiThemeBuilder.GOLD if belt_idx == 3 else belt_col
		records_card.add_theme_stylebox_override("panel", UiThemeBuilder.make_broadcast_card(accent_b))
	if records_belt_label != null:
		records_belt_label.text = "● " + belt_name
		records_belt_label.add_theme_color_override("font_color", belt_col.lightened(0.28) if belt_idx == 3 else belt_col)
	var highest_ai_str: String = ProgressionManager.get_highest_belt_label(progression.highest_ai_belt_beaten)
	records_stats_label.text = I18n.t("title.records_stats", [
		progression.total_wins,
		progression.best_streak,
		progression.ippons,
		progression.submissions,
		progression.pins,
		highest_ai_str,
		progression.unlocked_achievements.size(),
		ProgressionManager.ACHIEVEMENTS.size(),
	])
	if _records_next_label != null and _records_prog_fill != null:
		var nxt_info: Dictionary = progression.get_next_unlock_progress()
		if str(nxt_info["kind"]) == "max":
			_records_next_label.text = I18n.t("title.next_max")
		else:
			_records_next_label.text = I18n.t("title.next_unlock", [str(nxt_info["label"]), int(nxt_info["pct"])])
		var parent_tr: Control = _records_prog_fill.get_parent_control()
		var tr_w: float = maxf(180.0, parent_tr.size.x if (parent_tr != null and parent_tr.size.x > 40.0) else 296.0)
		_records_prog_fill.offset_right = tr_w * clampf(float(nxt_info["ratio"]), 0.0, 1.0)
	_refresh_wardrobe_new_badge()


func _rebuild_achievements_grid() -> void:
	if ach_grid == null:
		return
	_clear_container_children(ach_grid)
	ach_summary_label.text = I18n.t("ach.summary", [progression.unlocked_achievements.size(), ProgressionManager.ACHIEVEMENTS.size()])
	for info: Dictionary in ProgressionManager.ACHIEVEMENTS:
		var aid: String = str(info["id"])
		var unlocked: bool = progression.is_achievement_unlocked(aid)
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UiThemeBuilder.make_card_style(unlocked))
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 3)
		var title_lbl := Label.new()
		title_lbl.text = ("%s %s" % ["★" if unlocked else "○", ProgressionManager.get_achievement_title(aid)])
		title_lbl.add_theme_font_size_override("font_size", 16)
		title_lbl.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT if unlocked else UiThemeBuilder.MUTED)
		vb.add_child(title_lbl)
		var desc_lbl := Label.new()
		desc_lbl.text = ProgressionManager.get_achievement_desc(aid)
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 13)
		desc_lbl.add_theme_color_override("font_color", UiThemeBuilder.WASHI if unlocked else UiThemeBuilder.MUTED.darkened(0.2))
		vb.add_child(desc_lbl)
		card.add_child(vb)
		ach_grid.add_child(card)


func _queue_achievement_toasts(ids: Array[String]) -> void:
	for aid: String in ids:
		_toast_queue.append(aid)
	if not _toast_active:
		_show_next_achievement_toast()


func _show_next_achievement_toast() -> void:
	if _toast_queue.is_empty() or achievement_toast == null:
		_toast_active = false
		return
	_toast_active = true
	var aid: String = _toast_queue.pop_front()
	var info: Dictionary = ProgressionManager.get_achievement_info(aid)
	toast_title_label.text = str(info.get("title", aid))
	achievement_toast.modulate.a = 0.0
	achievement_toast.visible = true
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_toast_tween.set_trans(Tween.TRANS_CUBIC)
	_toast_tween.set_ease(Tween.EASE_OUT)
	_toast_tween.tween_property(achievement_toast, "modulate:a", 1.0, 0.25)
	_toast_tween.tween_interval(2.4)
	_toast_tween.tween_property(achievement_toast, "modulate:a", 0.0, 0.35)
	_toast_tween.tween_callback(func() -> void:
		achievement_toast.visible = false
		_show_next_achievement_toast()
	)


func _on_select_cosmetic(cos_id: String) -> void:
	if progression.select_cosmetic(cos_id):
		progression.save_records()
		_refresh_setup_buttons()
		_refresh_wardrobe_ui()
		_apply_p1_cosmetic()


func _on_select_belt(belt_id: String) -> void:
	if progression.equip_belt(belt_id):
		progression.save_records()
		_refresh_wardrobe_ui()
		_refresh_records_card()
		_apply_p1_cosmetic()


func _on_select_dojo_theme(theme_id: String) -> void:
	if progression.select_dojo_theme(theme_id):
		progression.save_records()
		_refresh_wardrobe_ui()
		backdrop.queue_redraw()


func _on_wardrobe_preview(att: String, singlet: bool) -> void:
	_wardrobe_attire = att
	_wardrobe_singlet = singlet
	_refresh_wardrobe_ui()
	_refresh_preview_fighters()
	if p2 != null and is_instance_valid(p2):
		p2.visible = false


func _refresh_wardrobe_ui() -> void:
	if wardrobe_screen == null:
		return
	UiThemeBuilder.apply_toggle_button(btn_prev_gi, _wardrobe_attire == "gi" and not _wardrobe_singlet)
	UiThemeBuilder.apply_toggle_button(btn_prev_nogi, _wardrobe_attire == "nogi" and not _wardrobe_singlet)
	UiThemeBuilder.apply_toggle_button(btn_prev_singlet, _wardrobe_singlet)

	var prog: Dictionary = progression.get_next_belt_progress()
	var cur_i: int = int(prog["current_idx"])
	var nxt_i: int = int(prog["next_idx"])
	if cur_i >= 3:
		ward_belt_summary.text = I18n.t("ward.belt_max", [progression.total_wins])
	else:
		ward_belt_summary.text = I18n.t("ward.belt_prog", [
			I18n.t("belt.%d" % cur_i),
			I18n.t("belt.%d" % nxt_i),
			int(prog["current_wins"]),
			int(prog["target_wins"]),
		])
	var track_w: float = maxf(240.0, ward_belt_fill.get_parent_control().size.x if ward_belt_fill.get_parent_control() != null else 480.0)
	ward_belt_fill.offset_right = track_w * float(prog["ratio"])

	var belt_map: Dictionary = {
		"auto": btn_belt_auto,
		"white": btn_belt_white,
		"blue": btn_belt_blue,
		"purple": btn_belt_purple,
		"black": btn_belt_black,
	}
	for bid: String in ["auto", "white", "blue", "purple", "black"]:
		var bb: Button = belt_map[bid] as Button
		var unlocked_b: bool = progression.is_belt_unlocked(bid)
		bb.disabled = not unlocked_b
		var base_lbl: String = I18n.t("common.auto") if bid == "auto" else I18n.t("belt.%d" % ProgressionManager.BELT_IDS.find(bid)).to_upper()
		bb.text = base_lbl if unlocked_b else ("🔒 " + base_lbl)
		UiThemeBuilder.apply_toggle_button(bb, progression.equipped_p1_belt == bid and unlocked_b)

	var cos_map: Dictionary = {
		"ivory": btn_ward_cos_ivory,
		"charcoal": btn_ward_cos_charcoal,
		"crimson": btn_ward_cos_crimson,
		"gold_master": btn_ward_cos_gold,
	}
	var locked_notes: Array[String] = []
	for info: Dictionary in ProgressionManager.COSMETICS:
		var cid: String = str(info["id"])
		var cb: Button = cos_map[cid] as Button
		var unlocked_c: bool = progression.is_cosmetic_unlocked(cid)
		var c_lbl: String = ProgressionManager.get_cosmetic_label(cid)
		cb.disabled = not unlocked_c
		cb.text = c_lbl.to_upper() if unlocked_c else ("🔒 " + c_lbl.to_upper())
		UiThemeBuilder.apply_toggle_button(cb, progression.selected_p1_cosmetic == cid and unlocked_c)
		if not unlocked_c:
			locked_notes.append("%s: %s" % [c_lbl, ProgressionManager.get_cosmetic_req_label(cid)])
	ward_cos_req_label.text = (" → ".join(["🔒", " · ".join(locked_notes)])) if not locked_notes.is_empty() else ""

	var th_map: Dictionary = {
		"traditional": btn_ward_theme_trad,
		"tournament": btn_ward_theme_tourn,
		"night": btn_ward_theme_night,
	}
	var th_notes: Array[String] = []
	for tinfo: Dictionary in ProgressionManager.DOJO_THEMES:
		var tid: String = str(tinfo["id"])
		var tb: Button = th_map[tid] as Button
		var unlocked_t: bool = progression.is_dojo_theme_unlocked(tid)
		var t_lbl: String = ProgressionManager.get_theme_label(tid)
		tb.disabled = not unlocked_t
		tb.text = t_lbl.to_upper() if unlocked_t else ("🔒 " + t_lbl.to_upper())
		UiThemeBuilder.apply_toggle_button(tb, progression.selected_dojo_theme == tid and unlocked_t)
		if not unlocked_t:
			th_notes.append("%s: %s" % [t_lbl, ProgressionManager.get_theme_req_label(tid)])
	ward_theme_req_label.text = (" → ".join(["🔒", " · ".join(th_notes)])) if not th_notes.is_empty() else ""


func _apply_p1_cosmetic() -> void:
	if p1 == null or not is_instance_valid(p1):
		return
	var pal: Dictionary = ProgressionManager.get_cosmetic_palette(progression.selected_p1_cosmetic, p1.attire_mode, p1.wrestling_singlet)
	p1._gi_main = pal["gi_main"]
	p1._gi_shade = pal["gi_shade"]
	p1._gi_lapel = pal["gi_lapel"]
	p1._gi_outline = pal["gi_outline"]
	p1._accent_col = pal["accent_col"]
	p1._shorts_col = pal["shorts_col"]
	if not title_demo_active:
		p1._belt_color = progression.get_effective_p1_belt_color()


func _on_report_issue_pressed() -> void:
	var eff_ver: String = update_manager.get_effective_version_label() if update_manager != null else AppVersion.get_display_version()
	var eff_build: int = update_manager.get_effective_build() if update_manager != null else AppVersion.BUILD_NUMBER
	var url: String = build_issue_url(eff_ver, eff_build, OS.get_name(), Engine.get_architecture_name(), RenderingServer.get_video_adapter_name())
	OS.shell_open(url)


func _refresh_preview_fighters() -> void:
	if match_state in ["title", "setup", "options", "wardrobe"]:
		_destroy_judokas()
		var prev_att: String = attire_mode
		var prev_rule: String = ruleset_mode
		if match_state == "wardrobe":
			attire_mode = _wardrobe_attire
			ruleset_mode = "wrestling" if _wardrobe_singlet else ("judo" if _wardrobe_attire == "gi" else "grappling")
		_spawn_judokas()
		attire_mode = prev_att
		ruleset_mode = prev_rule
		p1.set_controls_enabled(false)
		p2.set_controls_enabled(false)
		p1.ambient_idle = true
		p2.ambient_idle = true
		p2.visible = match_state != "wardrobe"


static func get_mode_display_label(mode: String) -> String:
	match mode:
		"judo": return I18n.t("mode.judo")
		"grappling": return I18n.t("mode.grappling")
		"sub_only": return I18n.t("mode.sub_only")
		"wrestling": return I18n.t("mode.wrestling")
		_: return I18n.t("mode.judo")


func _on_select_full_grappling() -> void:
	if ruleset_mode != "grappling" and ruleset_mode != "sub_only":
		ruleset_mode = "grappling"
	_refresh_setup_buttons()
	_refresh_preview_fighters()


func _on_select_ruleset(mode: String) -> void:
	ruleset_mode = mode
	if mode == "wrestling":
		attire_mode = "nogi"
	elif mode == "judo":
		attire_mode = "gi"
	_refresh_setup_buttons()
	_refresh_preview_fighters()


func _on_select_attire(attire: String) -> void:
	if ruleset_mode == "wrestling":
		attire_mode = "nogi"
	else:
		attire_mode = "nogi" if attire == "nogi" else "gi"
	_refresh_setup_buttons()
	_refresh_preview_fighters()


func _on_select_mode(use_ai: bool) -> void:
	_setup_tournament_mode = false
	vs_ai = use_ai
	_refresh_setup_buttons()


func _on_select_tournament_mode() -> void:
	_setup_tournament_mode = true
	vs_ai = true
	_refresh_setup_buttons()


func _on_select_tournament_size(sz: int) -> void:
	_setup_tournament_size = 4 if sz == 4 else 8
	_refresh_setup_buttons()


func _on_select_diff(level: int) -> void:
	ai_difficulty = clampi(level, 0, 3)
	ai.set_difficulty(ai_difficulty)
	_refresh_setup_buttons()
	if p2 != null and vs_ai and attire_mode == "gi":
		p2._belt_color = BELT_COLORS[ai_difficulty]


func _on_practice_pressed() -> void:
	open_practice_overlay()


func open_practice_overlay() -> void:
	_hide_title_context_ui()
	match_state = "practice_select"
	title_screen.visible = false
	setup_screen.visible = false
	options_screen.visible = false
	guide_overlay.visible = false
	over_overlay.visible = false
	tutorial_done_overlay.visible = false
	_refresh_practice_buttons()
	if menu_fx_overlay != null:
		menu_fx_overlay.play_diagonal_wipe(0.28)
	_fade_in_screen(practice_overlay)
	btn_start_tutorial.grab_focus()


func _on_select_free_full_grappling() -> void:
	if _free_ruleset != "grappling" and _free_ruleset != "sub_only":
		_free_ruleset = "grappling"
	if not is_drill_allowed(_practice_drill, _free_ruleset):
		_practice_drill = "free"
	_refresh_practice_buttons()


func _on_select_free_mode(mode: String) -> void:
	_free_ruleset = mode
	if mode == "wrestling":
		_free_attire = "nogi"
	elif mode == "judo":
		_free_attire = "gi"
	if not is_drill_allowed(_practice_drill, _free_ruleset):
		_practice_drill = "free"
	_refresh_practice_buttons()


func _on_select_free_attire(attire: String) -> void:
	_free_attire = "nogi" if _free_ruleset == "wrestling" else ("nogi" if attire == "nogi" else "gi")
	_refresh_practice_buttons()


func _on_select_free_dummy(mode: String) -> void:
	_free_dummy_mode = mode
	_refresh_practice_buttons()


func _refresh_practice_buttons() -> void:
	var free_full: bool = _free_ruleset == "grappling" or _free_ruleset == "sub_only"
	var free_wrest: bool = _free_ruleset == "wrestling"
	if free_wrest:
		_free_attire = "nogi"
	UiThemeBuilder.apply_toggle_button(btn_fmode_judo, _free_ruleset == "judo")
	UiThemeBuilder.apply_toggle_button(btn_fmode_grap, free_full)
	UiThemeBuilder.apply_toggle_button(btn_fmode_wrest, free_wrest)
	free_sub_rule_row.visible = free_full
	UiThemeBuilder.apply_toggle_button(btn_fmode_classic, _free_ruleset == "grappling")
	UiThemeBuilder.apply_toggle_button(btn_fmode_sub, _free_ruleset == "sub_only")
	btn_fatt_gi.visible = not free_wrest
	btn_fatt_gi.disabled = free_wrest
	btn_fatt_nogi.text = I18n.t("common.nogi_singlet") if free_wrest else I18n.t("common.nogi")
	UiThemeBuilder.apply_toggle_button(btn_fatt_gi, _free_attire == "gi" and not free_wrest)
	UiThemeBuilder.apply_toggle_button(btn_fatt_nogi, _free_attire == "nogi" or free_wrest)
	UiThemeBuilder.apply_toggle_button(btn_fdummy_idle, _free_dummy_mode == "idle")
	UiThemeBuilder.apply_toggle_button(btn_fdummy_def, _free_dummy_mode == "defensive")
	UiThemeBuilder.apply_toggle_button(btn_fdummy_spar, _free_dummy_mode == "light_sparring")
	UiThemeBuilder.apply_toggle_button(btn_dummy_idle, ai.practice_mode == "idle")
	UiThemeBuilder.apply_toggle_button(btn_dummy_def, ai.practice_mode == "defensive")
	UiThemeBuilder.apply_toggle_button(btn_dummy_spar, ai.practice_mode == "light_sparring")
	var live_wrest: bool = ruleset_mode == "wrestling"
	btn_live_gi.visible = not live_wrest
	btn_live_gi.disabled = live_wrest
	btn_live_nogi.text = I18n.t("common.nogi_singlet") if live_wrest else I18n.t("common.nogi")
	UiThemeBuilder.apply_toggle_button(btn_live_gi, attire_mode == "gi" and not live_wrest)
	UiThemeBuilder.apply_toggle_button(btn_live_nogi, attire_mode == "nogi" or live_wrest)
	for did: String in DRILL_ORDER:
		var fb: Button = _free_drill_buttons.get(did, null) as Button
		if fb != null:
			var allowed_f: bool = is_drill_allowed(did, _free_ruleset)
			fb.disabled = not allowed_f
			UiThemeBuilder.apply_toggle_button(fb, _practice_drill == did and allowed_f)
		var pb: Button = _pause_drill_buttons.get(did, null) as Button
		if pb != null:
			var allowed_p: bool = is_drill_allowed(did, ruleset_mode)
			pb.disabled = not allowed_p
			UiThemeBuilder.apply_toggle_button(pb, _practice_drill == did and allowed_p)


func start_tutorial() -> void:
	_clear_tournament_state()
	practice_free_active = false
	_practice_drill = "free"
	ai.practice_drill = ""
	practice_overlay.visible = false
	tutorial_done_overlay.visible = false
	ai.practice_mode = "idle"
	_update_drill_pill()
	tutorial.start(p1_mouse_enabled)
	_apply_tutorial_lesson_scene(0)


func start_practice_free(ruleset: String = "grappling", attire: String = "nogi", dummy_mode: String = "idle", drill: String = "free") -> void:
	_clear_tournament_state()
	tutorial.stop()
	tutorial_banner.visible = false
	tutorial_done_overlay.visible = false
	practice_overlay.visible = false
	_free_ruleset = ruleset
	_free_attire = attire
	_free_dummy_mode = dummy_mode
	_practice_drill = drill if is_drill_allowed(drill, ruleset) else "free"
	practice_free_active = true
	ai.practice_mode = dummy_mode
	ai.practice_drill = "" if _practice_drill == "free" else _practice_drill
	start_match(true, 0, ruleset, attire, true)
	_refresh_practice_buttons()
	_update_drill_pill()


func set_practice_dummy(mode: String) -> void:
	_free_dummy_mode = mode
	ai.practice_mode = mode
	_refresh_practice_buttons()


func set_practice_attire(attire: String) -> void:
	attire_mode = "nogi" if (ruleset_mode == "wrestling" or attire == "nogi") else "gi"
	_free_attire = attire_mode
	if p1 != null and p2 != null:
		ground_judge.cancel_submission(p1, p2)
		_clear_all_grips()
		p1.attire_mode = attire_mode
		p2.attire_mode = attire_mode
		p1.wrestling_singlet = ruleset_mode == "wrestling" and attire_mode == "nogi"
		p2.wrestling_singlet = ruleset_mode == "wrestling" and attire_mode == "nogi"
		p1._setup_palette()
		p2._setup_palette()
		_apply_p1_cosmetic()
	ground_judge.configure(ruleset_mode, attire_mode)
	_refresh_practice_buttons()


func _place_pair_on_mat(center_x: float, top_side: int, _bot_side: int) -> void:
	if p1 == null or p2 == null:
		return
	var top_j: Judoka = p1 if top_side == 1 else p2
	var bot_j: Judoka = p2 if top_side == 1 else p1
	var bot_rot: float = -PI * 0.5 if bot_j.facing > 0 else PI * 0.5
	bot_j.place_in_pose(Vector2(center_x + 22.0, -22.0), bot_rot)
	top_j.place_in_pose(Vector2(center_x - 30.0, -68.0), 0.50 if top_j.facing > 0 else -0.50)
	bot_j.in_ground_exchange = true
	top_j.in_ground_exchange = true
	bot_j.ground_role = "bottom"
	top_j.ground_role = "top"
	bot_j.is_downed = false
	top_j.is_downed = false
	bot_j.stun_timer = 0.0
	top_j.stun_timer = 0.0


func _apply_tutorial_lesson_scene(idx: int) -> void:
	if idx == 3:
		start_match(true, 0, "grappling", "nogi", true)
	elif idx == 4:
		start_match(true, 0, "grappling", "nogi", true)
		p2.place_in_pose(Vector2(42.0, -22.0), PI * 0.5)
		p1.place_in_pose(Vector2(-48.0, -48.0), 0.72)
		p1.in_ground_exchange = true
		p2.in_ground_exchange = true
		p1.ground_role = "top"
		p2.ground_role = "bottom"
		ground_judge.mark_takedown_scored(1)
		for _i in range(40):
			ground_judge.step(1.0 / 60.0, p1, p2)
		ai.practice_mode = "defensive"
	elif idx == 5:
		start_match(true, 0, "sub_only", "nogi", true)
		_place_pair_on_mat(0.0, 1, 2)
		ground_judge.force_start_submission(1, p1, p2, GroundJudge.POS_BACK_CONTROL)
		p1.stamina = 100.0
		p2.stamina = 100.0
	else:
		start_match(true, 0, "judo", "gi", true)
	if idx != 4:
		ai.practice_mode = "idle"
	top_bar.visible = false
	tutorial_banner.visible = true
	_refresh_tutorial_banner()


func _refresh_tutorial_banner() -> void:
	tut_step_label.text = I18n.t("practice.step_fmt", [tutorial.lesson_index + 1, TutorialController.TOTAL_LESSONS])
	tut_title_label.text = tutorial.get_current_title()
	if tutorial.lesson_flash > 0.0:
		tut_instr_label.text = I18n.t("practice.achieved")
		tut_prog_fill.color = Color("72C79A")
		tut_prog_fill.size.x = 580.0
	else:
		tut_instr_label.text = tutorial.get_current_instruction(
			p1_mouse_enabled,
			settings.get_key_label("grip"),
			settings.get_key_label("throw"),
			settings.get_key_label("leg_attack"),
			settings.get_key_label("defend")
		)
		tut_prog_fill.color = UiThemeBuilder.GOLD
		tut_prog_fill.size.x = 580.0 * clampf(tutorial.progress, 0.0, 1.0)


func _on_tutorial_lesson_started(idx: int, _title: String, _instr: String) -> void:
	sound_fx.play_ui_confirm()
	if idx > 0 and match_state == "playing":
		_apply_tutorial_lesson_scene(idx)


func _on_tutorial_lesson_completed(_idx: int, _title: String) -> void:
	sound_fx.play_signal("waza_ari")
	_refresh_tutorial_banner()


func _on_tutorial_finished() -> void:
	sound_fx.play_signal("ippon")
	ground_judge.reset()
	ground_hud.visible = false
	tutorial_banner.visible = false
	action_dock.visible = false
	round_active = false
	match_state = "tutorial_done"
	_fade_in_screen(tutorial_done_overlay)
	btn_tut_go_combat.grab_focus()


func _on_start_pressed() -> void:
	if tournament.state == "in_match":
		return
	if practice_free_active:
		start_practice_free(_free_ruleset, _free_attire, _free_dummy_mode)
		return
	if tutorial.active:
		start_tutorial()
		return
	start_match(vs_ai, ai_difficulty, ruleset_mode, attire_mode)


func _on_rematch_or_tournament_next() -> void:
	if tournament.state == "bracket" or tournament.state == "champion" or tournament.state == "eliminated":
		over_overlay.visible = false
		open_tournament_overlay()
		return
	_on_start_pressed()


func _on_over_menu_pressed() -> void:
	return_to_title()


func _on_resume_pressed() -> void:
	set_paused(false)


func _on_quit_pressed() -> void:
	request_quit()


func _refresh_setup_buttons() -> void:
	var is_full_grap: bool = ruleset_mode == "grappling" or ruleset_mode == "sub_only"
	var is_wrest: bool = ruleset_mode == "wrestling"
	if is_wrest:
		attire_mode = "nogi"
	btn_rule_judo.add_theme_stylebox_override("normal", UiThemeBuilder.make_card_style(ruleset_mode == "judo"))
	btn_rule_judo.add_theme_stylebox_override("hover", UiThemeBuilder.make_card_style(true))
	btn_rule_grappling.add_theme_stylebox_override("normal", UiThemeBuilder.make_card_style(is_full_grap))
	btn_rule_grappling.add_theme_stylebox_override("hover", UiThemeBuilder.make_card_style(true))
	btn_rule_wrestling.add_theme_stylebox_override("normal", UiThemeBuilder.make_card_style(is_wrest))
	btn_rule_wrestling.add_theme_stylebox_override("hover", UiThemeBuilder.make_card_style(true))

	sub_rule_row.visible = is_full_grap
	UiThemeBuilder.apply_toggle_button(btn_rule_classic, ruleset_mode == "grappling")
	UiThemeBuilder.apply_toggle_button(btn_rule_sub, ruleset_mode == "sub_only")
	var bottom_target: NodePath = btn_rule_classic.get_path() if is_full_grap else (btn_attire_nogi.get_path() if is_wrest else btn_attire_gi.get_path())
	btn_rule_judo.focus_neighbor_bottom = bottom_target
	btn_rule_grappling.focus_neighbor_bottom = bottom_target
	btn_rule_wrestling.focus_neighbor_bottom = btn_rule_sub.get_path() if is_full_grap else btn_attire_nogi.get_path()

	btn_attire_gi.visible = not is_wrest
	btn_attire_gi.disabled = is_wrest
	btn_attire_nogi.text = I18n.t("common.nogi_singlet") if is_wrest else I18n.t("common.nogi")
	UiThemeBuilder.apply_toggle_button(btn_attire_gi, attire_mode == "gi" and not is_wrest)
	UiThemeBuilder.apply_toggle_button(btn_attire_nogi, attire_mode == "nogi" or is_wrest)
	var cos_map: Dictionary = {
		"ivory": btn_cos_ivory,
		"charcoal": btn_cos_charcoal,
		"crimson": btn_cos_crimson,
		"gold_master": btn_cos_gold,
	}
	for info: Dictionary in ProgressionManager.COSMETICS:
		var cid: String = str(info["id"])
		var cb: Button = cos_map[cid] as Button
		var unlocked: bool = progression.is_cosmetic_unlocked(cid)
		var c_lbl: String = ProgressionManager.get_cosmetic_label(cid)
		cb.disabled = not unlocked
		cb.text = c_lbl.to_upper() if unlocked else ("🔒 " + c_lbl.to_upper())
		UiThemeBuilder.apply_toggle_button(cb, progression.selected_p1_cosmetic == cid and unlocked)
	UiThemeBuilder.apply_toggle_button(btn_mode_ai, vs_ai and not _setup_tournament_mode)
	UiThemeBuilder.apply_toggle_button(btn_mode_2p, not vs_ai and not _setup_tournament_mode)
	UiThemeBuilder.apply_toggle_button(btn_mode_tournament, _setup_tournament_mode)
	tournament_section.visible = _setup_tournament_mode
	UiThemeBuilder.apply_toggle_button(btn_tour_4, _setup_tournament_size == 4)
	UiThemeBuilder.apply_toggle_button(btn_tour_8, _setup_tournament_size == 8)
	diff_section.visible = vs_ai or _setup_tournament_mode
	btn_start.text = I18n.t("setup.start_tournament") if _setup_tournament_mode else I18n.t("setup.start_match")
	var belt_btns: Array[Button] = [btn_diff_0, btn_diff_1, btn_diff_2, btn_diff_3]
	for i in range(4):
		var sel_b: bool = ai_difficulty == i
		belt_btns[i].text = I18n.t("belt.%d" % i).to_upper()
		belt_btns[i].add_theme_stylebox_override("normal", UiThemeBuilder.make_belt_style(BELT_COLORS[i], sel_b))
		belt_btns[i].add_theme_stylebox_override("hover", UiThemeBuilder.make_belt_style(BELT_COLORS[i], true))
		belt_btns[i].add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT if sel_b else UiThemeBuilder.WASHI)


func _reset_stats() -> void:
	stats = {
		"p1_ippon": 0, "p2_ippon": 0,
		"p1_waza": 0, "p2_waza": 0,
		"p1_bogyo": 0, "p2_bogyo": 0,
		"p1_kaeshi": 0, "p2_kaeshi": 0,
		"p1_sprawl": 0, "p2_sprawl": 0,
		"p1_pass": 0, "p2_pass": 0,
		"p1_sweep": 0, "p2_sweep": 0,
		"p1_sub": 0, "p2_sub": 0,
		"p1_pin": 0, "p2_pin": 0,
	}


func start_match(use_ai: bool, ai_diff: int, ruleset: String = "judo", attire: String = "gi", keep_training: bool = false, keep_tournament: bool = false) -> void:
	_kill_vs_tweens()
	stop_title_demo()
	_reset_demo_cinematic()
	if menu_fx_overlay != null:
		menu_fx_overlay.clear_wipe()
	wardrobe_screen.visible = false
	records_overlay.visible = false
	if _tournament_overlay != null:
		_tournament_overlay.visible = false
	if not keep_tournament:
		_clear_tournament_state()
	_match_elapsed_sec = 0.0
	_last_sub_id_completed = ""
	if not keep_training:
		practice_free_active = false
		_practice_drill = "free"
		tutorial.stop()
		ai.practice_mode = ""
		ai.practice_drill = ""
		tutorial_banner.visible = false
		tutorial_done_overlay.visible = false
		practice_overlay.visible = false
	_update_drill_pill()
	get_tree().paused = false
	Engine.time_scale = 1.0
	_saved_time_scale = 1.0
	_reset_focus_state()
	_hitstop_remaining = 0.0
	_pending_slowmo_sec = 0.0
	_slowmo_remaining = 0.0
	_reset_remaining = 0.0
	_match_over_delay_remaining = 0.0
	_match_over_overlay_pending = false
	_ippon_focus_active = false

	vs_ai = use_ai
	ai_difficulty = clampi(ai_diff, 0, 3)
	ai.set_difficulty(ai_difficulty)
	ruleset_mode = ruleset if ruleset in ["judo", "sub_only", "grappling", "wrestling"] else "judo"
	attire_mode = "nogi" if (ruleset_mode == "wrestling" or attire == "nogi") else "gi"
	target_points = 3 if ruleset_mode == "judo" else 0
	golden_score = false
	draw_result = false
	winner_side = 0
	win_reason = ""
	clock_sec = JUDO_DURATION_SEC if ruleset_mode == "judo" else (WRESTLING_DURATION_SEC if ruleset_mode == "wrestling" else GRAPPLING_DURATION_SEC)
	p1_points = 0
	p2_points = 0
	p1_waza_ari = 0
	p2_waza_ari = 0
	round_number = 0
	_reset_stats()
	_reset_match_stats()
	if sound_fx != null:
		sound_fx.set_atmosphere_profile(ruleset_mode)
		sound_fx.set_atmosphere_duck(1.0)
		sound_fx.set_atmosphere_active(true)

	match_state = "playing"
	_input_grace_timer = 0.14
	title_screen.visible = false
	setup_screen.visible = false
	vs_screen.visible = false
	options_screen.visible = false
	pause_overlay.visible = false
	over_overlay.visible = false
	guide_overlay.visible = false
	top_bar.visible = true
	controls_bar.visible = false
	reset_round()


func _is_static_capture_flag() -> bool:
	var uargs: PackedStringArray = OS.get_cmdline_user_args()
	for arg: String in uargs:
		if arg.begins_with("--capture-") and arg != "--capture-pilar4-5" and arg != "--capture-pilar5-menu" and arg != "--capture-pilar5-modes":
			return true
	return false


func start_title_demo(preset_idx: int = -1) -> void:
	if match_state != "title":
		return
	if not title_demo_active:
		_demo_saved_ruleset = ruleset_mode
		_demo_saved_attire = attire_mode
	title_demo_active = true
	_demo_elapsed = 0.0
	_demo_reset_delay = 0.0
	_demo_stall_timer = 0.0
	_demo_edge_timer = 0.0
	_demo_last_sub_prog = 0.0
	_demo_last_pin_t = 0.0
	if preset_idx >= 0:
		_demo_index = preset_idx % DEMO_ROTATION.size()
	else:
		_demo_index = (_demo_index + 1) % DEMO_ROTATION.size()
	var preset: Dictionary = DEMO_ROTATION[_demo_index]
	var demo_ruleset: String = str(preset["ruleset"])
	var demo_attire: String = "nogi" if demo_ruleset == "wrestling" else str(preset["attire"])
	ruleset_mode = demo_ruleset
	attire_mode = demo_attire
	ground_judge.reset()
	ground_judge.configure(demo_ruleset, demo_attire)
	Engine.time_scale = 1.0
	_hitstop_remaining = 0.0
	_slowmo_remaining = 0.0
	_pending_slowmo_sec = 0.0
	_vfx_particles.clear()
	_vfx_rings.clear()
	_vfx_callouts.clear()
	_mat_marks.clear()
	_destroy_judokas()
	_spawn_judokas()
	p1.set_controls_enabled(true)
	p2.set_controls_enabled(true)
	p1.ambient_idle = false
	p2.ambient_idle = false
	p1.visible = true
	p2.visible = true
	_demo_anchor_p1 = p1.torso.global_position
	_demo_anchor_p2 = p2.torso.global_position
	_demo_ai_p1.set_difficulty(1)
	_demo_ai_p2.set_difficulty(2)
	_demo_ai_p1.practice_drill = ""
	_demo_ai_p2.practice_drill = ""
	ai.practice_drill = ""
	_demo_ai_p1.reset()
	_demo_ai_p2.reset()
	if sound_fx != null:
		sound_fx.set_atmosphere_active(false)
	round_active = false
	top_bar.visible = false
	ground_hud.visible = false
	action_dock.visible = false
	controls_bar.visible = false
	banner_label.visible = false
	sub_banner_label.visible = false


func trigger_demo_anti_stall() -> void:
	if not title_demo_active:
		return
	_demo_stall_timer = 0.0
	_demo_edge_timer = 0.0
	_demo_reset_delay = 0.45
	if p1 != null and is_instance_valid(p1):
		p1.set_controls_enabled(false)
	if p2 != null and is_instance_valid(p2):
		p2.set_controls_enabled(false)
	_clear_all_grips()


func trigger_demo_cinematic() -> void:
	if not title_demo_active or _demo_slowmo_cd > 0.0:
		return
	_demo_slowmo_timer = 0.42
	_demo_slowmo_cd = 3.2
	_demo_zoom_boost = 0.08
	if not get_tree().paused:
		Engine.time_scale = 0.58


func _reset_demo_cinematic() -> void:
	_demo_slowmo_timer = 0.0
	_demo_slowmo_cd = 0.0
	_demo_zoom_boost = 0.0
	_demo_parallax = Vector2.ZERO
	if not get_tree().paused:
		Engine.time_scale = 1.0


func stop_title_demo() -> void:
	if not title_demo_active:
		_reset_demo_cinematic()
		return
	title_demo_active = false
	_demo_elapsed = 0.0
	_demo_reset_delay = 0.0
	ruleset_mode = _demo_saved_ruleset
	attire_mode = _demo_saved_attire
	ground_judge.reset()
	_clear_all_grips()
	_reset_demo_cinematic()
	if p1 != null and is_instance_valid(p1):
		p1.set_controls_enabled(false)
		p1.ambient_idle = true
	if p2 != null and is_instance_valid(p2):
		p2.set_controls_enabled(false)
		p2.ambient_idle = true


func return_to_title() -> void:
	var came_from_menu: bool = match_state in ["setup", "wardrobe", "options", "practice_select", "tournament"]
	stop_title_demo()
	get_tree().paused = false
	Engine.time_scale = 1.0
	_saved_time_scale = 1.0
	_reset_focus_state()
	_hitstop_remaining = 0.0
	_pending_slowmo_sec = 0.0
	_slowmo_remaining = 0.0
	_reset_remaining = 0.0
	_banner_remaining = 0.0
	_match_over_delay_remaining = 0.0
	_match_over_overlay_pending = false
	_ippon_focus_active = false
	_last_technique_name = ""
	_shake_power = 0.0
	_p1_out_timer = 0.0
	_p2_out_timer = 0.0
	p1_points = 0
	p2_points = 0
	p1_waza_ari = 0
	p2_waza_ari = 0
	winner_side = 0
	win_reason = ""
	_reset_stats()
	_reset_match_stats()
	golden_score = false
	draw_result = false
	round_active = false
	match_state = "title"
	ground_judge.reset()
	ground_hud.visible = false
	guide_overlay.visible = false
	achievements_overlay.visible = false
	records_overlay.visible = false
	wardrobe_screen.visible = false
	setup_screen.visible = false
	vs_screen.visible = false
	options_screen.visible = false
	practice_overlay.visible = false
	tutorial_banner.visible = false
	tutorial_done_overlay.visible = false
	practice_free_active = false
	_practice_drill = "free"
	tutorial.stop()
	ai.practice_mode = ""
	ai.practice_drill = ""
	_clear_tournament_state()
	_update_drill_pill()
	if sound_fx != null:
		sound_fx.set_atmosphere_active(false)
		sound_fx.set_atmosphere_duck(1.0)
	_vfx_particles.clear()
	_vfx_rings.clear()
	_vfx_callouts.clear()
	_mat_marks.clear()
	_destroy_judokas()
	round_number = 1
	_spawn_judokas()
	p1.set_controls_enabled(false)
	p2.set_controls_enabled(false)
	p1.ambient_idle = true
	p2.ambient_idle = true
	p1.visible = true
	p2.visible = true

	pause_overlay.visible = false
	over_overlay.visible = false
	top_bar.visible = false
	action_dock.visible = false
	controls_bar.visible = false
	banner_label.visible = false
	sub_banner_label.visible = false
	_refresh_records_card()
	_refresh_setup_buttons()
	_refresh_title_shortcut_strip()
	if menu_fx_overlay != null:
		menu_fx_overlay.clear_ribbon()
		if came_from_menu:
			menu_fx_overlay.play_diagonal_wipe(0.28)
		else:
			menu_fx_overlay.clear_wipe()
	_fade_in_screen(title_screen)
	if not _title_intro_active:
		if _title_chrome_bg != null:
			_title_chrome_bg.visible = true
		left_rail.visible = true
		if records_card != null:
			records_card.visible = true
		btn_title_guide.visible = true
		if _title_context_card != null:
			_title_context_card.visible = true
		if _title_shortcut_label != null:
			_title_shortcut_label.visible = true
		_update_title_context_card(_title_ctx_slot, false)
		_play_title_stagger()
		btn_play.grab_focus()
		_move_left_rail_indicator(btn_play, true)
	if menu_fx_overlay != null:
		menu_fx_overlay.clear_ribbon()
	if settings.title_demo_enabled and DisplayServer.get_name() != "headless" and not _is_static_capture_flag():
		start_title_demo()
	if dojo_music != null:
		dojo_music.set_intensity_mode("menu")
	if not _boot_pending_cleared and DisplayServer.get_name() != "headless":
		_boot_pending_cleared = true
		BootLoader.clear_boot_pending()
	if update_manager != null and not _capture_pilar6_10b and not _capture_pilar6_10a and not _capture_pilar6_9 and not _capture_pilar6_8 and not _capture_pilar6_7 and not _capture_pilar6_6 and not _capture_pilar6_5 and not _capture_pilar6_4 and not _capture_pilar6_3 and not _capture_pilar6_2 and not _capture_pilar6_1 and not _capture_pilar6_ns and not _capture_pilar6_ground and not _capture_pilar6_subs_v2 and not _capture_pilar6_subs and not _capture_pilar5_modes and not _capture_pilar5_menu and not _capture_pilar5 and not _capture_pilar45 and not _capture_pilar4 and not _capture_release_check and not _capture_pilar33 and not _capture_pilar32 and not _capture_pilar31 and not _capture_pilar3 and not _capture_pilar2 and not _capture_ground_2d:
		if update_manager.status == "idle":
			update_manager.start_auto_check_if_allowed()


func set_paused(paused: bool) -> void:
	if paused:
		if match_state != "playing":
			return
		_demo_slowmo_timer = 0.0
		_demo_zoom_boost = 0.0
		_saved_time_scale = Engine.time_scale
		Engine.time_scale = 1.0
		get_tree().paused = true
		match_state = "paused"
		ground_hud.visible = false
		if _vignette_overlay != null:
			_vignette_overlay.visible = false
		if _focus_bar_wrap != null:
			_focus_bar_wrap.visible = false
		practice_pause_section.visible = practice_free_active
		btn_restart_match.disabled = tournament.state == "in_match"
		if practice_free_active:
			_refresh_practice_buttons()
		_rebuild_pause_tech_list()
		if sound_fx != null:
			sound_fx.set_atmosphere_duck(0.32)
		_fade_in_screen(pause_overlay)
		btn_resume.grab_focus()
	else:
		if match_state != "paused":
			return
		get_tree().paused = false
		if _hitstop_remaining > 0.0 or _slowmo_remaining > 0.0:
			Engine.time_scale = _saved_time_scale
		else:
			Engine.time_scale = _focus_time_scale
		_saved_time_scale = 1.0
		match_state = "playing"
		_input_grace_timer = 0.14
		guide_overlay.visible = false
		options_screen.visible = false
		pause_overlay.visible = false
		if sound_fx != null:
			sound_fx.set_atmosphere_duck(1.0)
		_update_hud()


func _on_toggle_mute() -> void:
	var m: bool = sound_fx.toggle_mute()
	if dojo_music != null:
		dojo_music.set_muted(m)
	if options_screen.visible:
		_sync_options_ui()


func _leg_takedowns_enabled() -> bool:
	return ruleset_mode != "judo"


func _spawn_judokas() -> void:
	var allow_legs: bool = _leg_takedowns_enabled()
	p1 = JUDOKA_SCENE.instantiate() as Judoka
	p2 = JUDOKA_SCENE.instantiate() as Judoka
	p1.name = "JudokaP1_R%d" % round_number
	p2.name = "JudokaP2_R%d" % round_number
	p1.process_mode = Node.PROCESS_MODE_PAUSABLE
	p2.process_mode = Node.PROCESS_MODE_PAUSABLE
	p1.judoka_id = 1
	p1.facing = 1
	p1.attire_mode = attire_mode
	p1.wrestling_singlet = ruleset_mode == "wrestling" and attire_mode == "nogi"
	p1.leg_takedowns_allowed = allow_legs
	p1.opponent = p2
	p1.joint_container = joints_root
	p1.position = Vector2(-SPAWN_OFFSET_X, 0.0)
	p2.judoka_id = 2
	p2.facing = -1
	p2.attire_mode = attire_mode
	p2.wrestling_singlet = ruleset_mode == "wrestling" and attire_mode == "nogi"
	p2.leg_takedowns_allowed = allow_legs
	p2.opponent = p1
	p2.joint_container = joints_root
	p2.position = Vector2(SPAWN_OFFSET_X, 0.0)
	add_child(p1)
	add_child(p2)
	_apply_p1_cosmetic()
	if vs_ai and attire_mode == "gi":
		p2._belt_color = BELT_COLORS[clampi(ai_difficulty, 0, 3)]
	p1.impact_reported.connect(_on_judoka_impact)
	p2.impact_reported.connect(_on_judoka_impact)
	p1.impact_consequence.connect(_on_impact_consequence)
	p2.impact_consequence.connect(_on_impact_consequence)
	p1.grip_changed.connect(_on_grip_changed)
	p2.grip_changed.connect(_on_grip_changed)
	p1.grip_broken.connect(_on_grip_broken)
	p2.grip_broken.connect(_on_grip_broken)
	p1.grip_state_changed.connect(_on_grip_state_changed)
	p2.grip_state_changed.connect(_on_grip_state_changed)
	p1.feint_chain_event.connect(_on_feint_chain_event)
	p2.feint_chain_event.connect(_on_feint_chain_event)
	p1.tsukuri_started.connect(_on_tsukuri_started)
	p2.tsukuri_started.connect(_on_tsukuri_started)
	p1.shoot_started.connect(_on_shoot_started)
	p2.shoot_started.connect(_on_shoot_started)
	p1.shoot_blocked_illegal.connect(_on_shoot_blocked_illegal)
	p2.shoot_blocked_illegal.connect(_on_shoot_blocked_illegal)
	p1.sprawl_executed.connect(_on_sprawl_executed)
	p2.sprawl_executed.connect(_on_sprawl_executed)
	p1.throw_executed.connect(_on_throw_executed)
	p2.throw_executed.connect(_on_throw_executed)
	p1.throw_blocked.connect(_on_throw_blocked)
	p2.throw_blocked.connect(_on_throw_blocked)
	p1.kaeshi_executed.connect(_on_kaeshi_executed)
	p2.kaeshi_executed.connect(_on_kaeshi_executed)
	p1.footstep_triggered.connect(_on_footstep)
	p2.footstep_triggered.connect(_on_footstep)
	p1.upa_executed.connect(_on_upa_executed)
	p2.upa_executed.connect(_on_upa_executed)
	p1.ground_step_executed.connect(_on_ground_step_executed)
	p2.ground_step_executed.connect(_on_ground_step_executed)


func _clear_all_grips() -> void:
	if joints_root == null:
		return
	for child: Node in joints_root.get_children():
		if child is Joint2D:
			var j := child as Joint2D
			j.node_a = NodePath()
			j.node_b = NodePath()
		joints_root.remove_child(child)
		child.queue_free()


func _destroy_judokas() -> void:
	_clear_all_grips()
	for j: Judoka in [p1, p2]:
		if j == null or not is_instance_valid(j):
			continue
		if j.impact_reported.is_connected(_on_judoka_impact):
			j.impact_reported.disconnect(_on_judoka_impact)
		if j.impact_consequence.is_connected(_on_impact_consequence):
			j.impact_consequence.disconnect(_on_impact_consequence)
		if j.grip_changed.is_connected(_on_grip_changed):
			j.grip_changed.disconnect(_on_grip_changed)
		if j.grip_broken.is_connected(_on_grip_broken):
			j.grip_broken.disconnect(_on_grip_broken)
		if j.grip_state_changed.is_connected(_on_grip_state_changed):
			j.grip_state_changed.disconnect(_on_grip_state_changed)
		if j.feint_chain_event.is_connected(_on_feint_chain_event):
			j.feint_chain_event.disconnect(_on_feint_chain_event)
		if j.tsukuri_started.is_connected(_on_tsukuri_started):
			j.tsukuri_started.disconnect(_on_tsukuri_started)
		if j.shoot_started.is_connected(_on_shoot_started):
			j.shoot_started.disconnect(_on_shoot_started)
		if j.shoot_blocked_illegal.is_connected(_on_shoot_blocked_illegal):
			j.shoot_blocked_illegal.disconnect(_on_shoot_blocked_illegal)
		if j.sprawl_executed.is_connected(_on_sprawl_executed):
			j.sprawl_executed.disconnect(_on_sprawl_executed)
		if j.throw_executed.is_connected(_on_throw_executed):
			j.throw_executed.disconnect(_on_throw_executed)
		if j.throw_blocked.is_connected(_on_throw_blocked):
			j.throw_blocked.disconnect(_on_throw_blocked)
		if j.kaeshi_executed.is_connected(_on_kaeshi_executed):
			j.kaeshi_executed.disconnect(_on_kaeshi_executed)
		if j.footstep_triggered.is_connected(_on_footstep):
			j.footstep_triggered.disconnect(_on_footstep)
		if j.upa_executed.is_connected(_on_upa_executed):
			j.upa_executed.disconnect(_on_upa_executed)
		if j.ground_step_executed.is_connected(_on_ground_step_executed):
			j.ground_step_executed.disconnect(_on_ground_step_executed)
		j.prepare_for_removal()
		if j.get_parent() == self:
			remove_child(j)
		j.queue_free()
	p1 = null
	p2 = null


func _input(event: InputEvent) -> void:
	if _quitting:
		return
	if event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		if settings.active_input_device != "gamepad":
			settings.set_active_input_device("gamepad")
			_last_dock_sig = ""
			_update_action_dock()
			_refresh_title_shortcut_strip()
			_refresh_intro_prompt_text()
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > SettingsManager.JOY_HOTSWAP_THRESHOLD:
		if settings.active_input_device != "gamepad":
			settings.set_active_input_device("gamepad")
			_last_dock_sig = ""
			_update_action_dock()
			_refresh_title_shortcut_strip()
			_refresh_intro_prompt_text()
	elif (event is InputEventKey and (event as InputEventKey).pressed and not event.is_echo()) or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed):
		if settings.active_input_device != "kbm":
			settings.set_active_input_device("kbm")
			_last_dock_sig = ""
			_update_action_dock()
			_refresh_title_shortcut_strip()
			_refresh_intro_prompt_text()


func _unhandled_input(event: InputEvent) -> void:
	if _quitting or event.is_echo():
		return
	if _title_intro_active:
		var dismiss_ev: bool = (
			(event is InputEventKey and (event as InputEventKey).pressed)
			or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed)
			or (event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed)
			or (event is InputEventAction and event.is_pressed())
		)
		if dismiss_ev:
			get_viewport().set_input_as_handled()
			dismiss_title_intro(true)
			return
	if _rebinding_slot != "" and event is InputEventKey:
		var rk := event as InputEventKey
		if rk.pressed:
			get_viewport().set_input_as_handled()
			if rk.physical_keycode == KEY_ESCAPE:
				_rebinding_slot = ""
				bind_status_label.text = I18n.t("opt.bind_cancelled")
				_sync_rebind_buttons()
				sound_fx.play_ui_back()
				return
			var res: Dictionary = settings.rebind_p1_action(_rebinding_slot, rk.physical_keycode)
			if bool(res.get("ok", false)):
				var swapped: String = str(res.get("swapped_with", ""))
				if swapped != "":
					bind_status_label.text = I18n.t("opt.bind_swapped", [SettingsManager.format_key_label(rk.physical_keycode), I18n.t("key." + swapped)])
				else:
					bind_status_label.text = I18n.t("opt.bind_assigned", [SettingsManager.format_key_label(rk.physical_keycode)])
				_rebinding_slot = ""
				settings.save_settings()
				_refresh_controls_guide_label()
				_sync_rebind_buttons()
				_update_action_dock()
				sound_fx.play_ui_confirm()
			else:
				var bad_reason: String = str(res.get("reason", ""))
				if bad_reason == "conflict_p2":
					bind_status_label.text = I18n.t("opt.bind_conflict_p2", [str(res.get("key_label", ""))])
				else:
					bind_status_label.text = I18n.t("opt.bind_reserved", [str(res.get("key_label", ""))])
				sound_fx.play_ui_back()
			return
	if event is InputEventKey:
		var fk := event as InputEventKey
		if fk.pressed and match_state == "title" and not _title_stagger_tweens.is_empty():
			_kill_title_stagger()
		if fk.pressed and fk.physical_keycode == KEY_F11:
			settings.fullscreen = not settings.fullscreen
			settings.apply_display()
			settings.save_settings()
			if options_screen.visible:
				_sync_options_ui()
			return
		if fk.pressed and fk.physical_keycode == KEY_F3:
			settings.show_fps = not settings.show_fps
			_apply_fps_overlay()
			settings.save_settings()
			if options_screen.visible:
				_sync_options_ui()
			return
	if event.is_action_pressed("toggle_mute"):
		_on_toggle_mute()
		return
	if match_state == "vs":
		if _vs_grace <= 0.0 and (
			(event is InputEventKey and (event as InputEventKey).pressed)
			or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed)
			or (event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed)
			or (event is InputEventAction and event.is_pressed())
		):
			get_viewport().set_input_as_handled()
			skip_vs_screen()
		return
	if event.is_action_pressed("pause_game"):
		if records_overlay.visible:
			sound_fx.play_ui_back()
			set_records_open(false)
			return
		if achievements_overlay.visible:
			sound_fx.play_ui_back()
			set_achievements_open(false)
			return
		if guide_overlay.visible:
			sound_fx.play_ui_back()
			set_guide_open(false)
			return
		if match_state == "options":
			sound_fx.play_ui_back()
			close_options_screen()
			return
		if match_state == "setup" or match_state == "wardrobe" or match_state == "practice_select" or match_state == "tutorial_done" or match_state == "tournament":
			sound_fx.play_ui_back()
			return_to_title()
			return
		if match_state == "playing":
			set_paused(true)
		elif match_state == "paused":
			set_paused(false)
		return
	if guide_overlay.visible and event is InputEventKey:
		var gk := event as InputEventKey
		if gk.pressed:
			var tab_ids: Array[String] = ["controls", "throws", "ground", "subs"]
			if gk.physical_keycode == KEY_TAB or gk.physical_keycode == KEY_RIGHT:
				var cur_t: int = tab_ids.find(_guide_tab)
				set_guide_tab(tab_ids[(cur_t + 1) % tab_ids.size()])
				get_viewport().set_input_as_handled()
				return
			elif gk.physical_keycode == KEY_LEFT:
				var cur_tl: int = tab_ids.find(_guide_tab)
				set_guide_tab(tab_ids[(cur_tl - 1 + tab_ids.size()) % tab_ids.size()])
				get_viewport().set_input_as_handled()
				return
			elif _guide_tab != "controls" and (gk.physical_keycode == KEY_DOWN or gk.physical_keycode == KEY_UP):
				var tlist: Array[Dictionary] = TechniquePreview2D.get_techniques_by_category(_guide_tab)
				if not tlist.is_empty():
					var ci: int = 0
					for idx_t in range(tlist.size()):
						if str(tlist[idx_t]["id"]) == _guide_selected_tech:
							ci = idx_t
							break
					var step_t: int = 1 if gk.physical_keycode == KEY_DOWN else -1
					_select_guide_tech(str(tlist[(ci + step_t + tlist.size()) % tlist.size()]["id"]))
					get_viewport().set_input_as_handled()
					return
	if match_state == "setup" and not guide_overlay.visible and event.is_action_pressed("ui_accept"):
		open_vs_screen()
		return
	if match_state != "playing":
		return
	if event is InputEventKey:
		var key_ev := event as InputEventKey
		if key_ev.pressed and key_ev.physical_keycode == KEY_F1:
			action_dock_enabled = not action_dock_enabled
			settings.show_action_dock = action_dock_enabled
			_update_action_dock()
			return
	if event.is_action_pressed("toggle_ai"):
		if practice_free_active:
			slow_mo_toggle_practice = not slow_mo_toggle_practice
			_spawn_callout(Vector2(0.0, -180.0), I18n.t("hud.focus_on") if slow_mo_toggle_practice else I18n.t("hud.focus_off"), Color("7CC8E8"))
			return
		if tutorial.active:
			vs_ai = not vs_ai
			ai.reset()
			_update_hud()
			_spawn_callout(Vector2(0.0, -180.0), "VS IA" if vs_ai else "2P LOCAL", Color("f2dfb8"))
			return
		return
	elif event.is_action_pressed("restart_round"):
		if practice_free_active or tutorial.active:
			reset_round()


func _process(_delta: float) -> void:
	var now_us: int = Time.get_ticks_usec()
	var real_dt: float = clampf(float(now_us - _last_usec) / 1000000.0, 0.0, 0.1)
	_last_usec = now_us

	if _quitting:
		_quit_remaining -= real_dt
		_quit_frames -= 1
		if _quit_remaining <= 0.0 and _quit_frames <= 0:
			get_tree().quit()
		return

	_update_ambient_motes(real_dt)
	if _title_intro_active:
		_intro_pulse_time += real_dt
		if _intro_prompt_label != null:
			_intro_prompt_label.modulate.a = 0.45 + 0.55 * (0.5 + 0.5 * sin(_intro_pulse_time * 4.2))
		if _intro_shake_remaining > 0.0 and _title_intro_overlay != null:
			_intro_shake_remaining = maxf(0.0, _intro_shake_remaining - real_dt)
			var mag_i: float = (_intro_shake_remaining / 0.16) * 3.8
			_title_intro_overlay.position = Vector2(_rng.randf_range(-mag_i, mag_i), _rng.randf_range(-mag_i, mag_i))
		elif _title_intro_overlay != null:
			_title_intro_overlay.position = Vector2.ZERO
	elif title_screen != null and title_screen.visible and records_belt_label != null:
		records_belt_label.modulate.a = 0.86 + 0.14 * sin(Time.get_ticks_msec() * 0.004)
	if match_state == "title" and title_demo_active:
		_demo_slowmo_cd = maxf(0.0, _demo_slowmo_cd - real_dt)
		if _demo_slowmo_timer > 0.0:
			_demo_slowmo_timer = maxf(0.0, _demo_slowmo_timer - real_dt)
			var p_demo: float = _demo_slowmo_timer / 0.42
			if not get_tree().paused:
				Engine.time_scale = lerpf(1.0, 0.58, clampf(p_demo * 1.4, 0.0, 1.0))
			_demo_zoom_boost = lerpf(0.0, 0.08, clampf(p_demo * 1.3, 0.0, 1.0))
		else:
			if not get_tree().paused:
				Engine.time_scale = 1.0
			_demo_zoom_boost = lerpf(_demo_zoom_boost, 0.0, minf(1.0, real_dt * 3.5))
		var vp_d: Vector2 = get_viewport_rect().size
		var mp_d: Vector2 = get_viewport().get_mouse_position()
		var norm_d := Vector2(clampf((mp_d.x / maxf(1.0, vp_d.x)) * 2.0 - 1.0, -1.0, 1.0), clampf((mp_d.y / maxf(1.0, vp_d.y)) * 2.0 - 1.0, -1.0, 1.0))
		_demo_parallax = _demo_parallax.lerp(norm_d * 5.0, minf(1.0, real_dt * 4.0))
	if dojo_music != null:
		if match_state == "vs":
			dojo_music.set_intensity_mode("vs_buildup")
		elif match_state != "playing":
			dojo_music.set_intensity_mode("menu")
		elif ground_judge.sub_active or golden_score or (ground_judge.pin_enabled and ground_judge.pin_timer > 0.4) or (not practice_free_active and not tutorial.active and clock_sec <= 30.0):
			dojo_music.set_intensity_mode("tension")
		elif ground_judge.active:
			dojo_music.set_intensity_mode("ground")
		else:
			dojo_music.set_intensity_mode("standing")
	if fps_overlay != null and fps_overlay.visible:
		_fps_refresh_timer += real_dt
		if _fps_refresh_timer >= 0.25:
			_fps_refresh_timer = 0.0
			fps_label.text = "%d FPS" % Engine.get_frames_per_second()

	if match_state == "vs":
		_vs_grace = maxf(0.0, _vs_grace - real_dt)
		_vs_remaining -= real_dt
		if _vs_remaining <= 0.0:
			skip_vs_screen()

	if match_state == "playing" or _match_over_overlay_pending:
		if _hitstop_remaining > 0.0:
			_hitstop_remaining -= real_dt
			if _hitstop_remaining <= 0.0:
				if _pending_slowmo_sec > 0.0:
					Engine.time_scale = IPPON_SLOWMO_SCALE
					_slowmo_remaining = _pending_slowmo_sec
					_pending_slowmo_sec = 0.0
				else:
					Engine.time_scale = _focus_time_scale
		elif _slowmo_remaining > 0.0:
			_slowmo_remaining -= real_dt
			if _slowmo_remaining <= 0.0:
				Engine.time_scale = _focus_time_scale
		elif match_state == "playing" and not get_tree().paused:
			_update_slow_mo(real_dt)

	if _match_over_overlay_pending:
		_match_over_delay_remaining -= real_dt
		if _match_over_delay_remaining <= 0.0:
			flush_match_over_overlay()

	if match_state == "playing":
		if _input_grace_timer > 0.0:
			_input_grace_timer = maxf(0.0, _input_grace_timer - real_dt)
		if tutorial.active:
			tutorial.set_mouse_enabled(p1_mouse_enabled)
			tutorial.step(real_dt)
			if p1 != null and p2 != null:
				if not (ground_judge.sub_active and ground_judge.sub_attacker_id == 1 and ground_judge.is_attacker_squeezing(1)):
					p1.stamina = minf(Judoka.MAX_STAMINA, p1.stamina + 42.0 * real_dt)
				if not (ground_judge.sub_active and ground_judge.sub_attacker_id == 2 and ground_judge.is_attacker_squeezing(2)):
					p2.stamina = minf(Judoka.MAX_STAMINA, p2.stamina + 42.0 * real_dt)
				if tutorial.lesson_index == 1:
					tutorial.notify_kuzushi(absf(p2.kuzushi))
				if tutorial.lesson_index == 0 and tutorial.lesson_flash <= 0.0 and round_active:
					var dist0: float = p1.torso.global_position.distance_to(p2.torso.global_position)
					if dist0 > 74.0:
						var dir0: float = signf(p1.torso.global_position.x - p2.torso.global_position.x)
						p2.set_input(dir0, 0.0, false, false, false, false)
					elif tutorial.dummy_attack_timer <= 0.0:
						tutorial.dummy_attack_timer = 2.4
						if not p2.is_gripping:
							p2.try_grab()
						p2.throw_cooldown = 0.0
						p2.kuzushi = 0.0
						p1.kuzushi = 0.0
						p2.try_seoi_nage()
			if ground_judge.active and not (ground_judge.sub_active and ground_judge.sub_attacker_id == 1 and ground_judge.is_attacker_squeezing(1)):
				p1.stamina = minf(Judoka.MAX_STAMINA, p1.stamina + 35.0 * real_dt)
			_refresh_tutorial_banner()
		elif practice_free_active and p1 != null and p2 != null and not (ground_judge.sub_active and ground_judge.sub_attacker_id == 1 and ground_judge.is_attacker_squeezing(1)):
			p1.stamina = minf(Judoka.MAX_STAMINA, p1.stamina + 36.0 * real_dt)
		if round_active:
			_tick_clock(real_dt)

		if _banner_remaining > 0.0:
			_banner_remaining -= real_dt
			var pop: float = 1.0 + maxf(0.0, _banner_remaining - 0.8) * 0.18
			banner_label.scale = Vector2(pop, pop)
			if _banner_remaining <= 0.0 and round_active:
				banner_label.visible = false
				sub_banner_label.visible = false

		if _reset_remaining > 0.0:
			_reset_remaining -= real_dt
			if _reset_remaining <= 0.0:
				reset_round()

	if match_state == "playing" or (match_state == "title" and title_demo_active):
		_update_vfx(real_dt)
	if sound_fx != null:
		sound_fx.update_atmosphere(real_dt)
	_update_camera(real_dt)
	_update_hud()
	backdrop.queue_redraw()
	grip_overlay.queue_redraw()
	if _capture_pilar6_10b:
		_step_capture_pilar6_10b(real_dt)
	elif _capture_pilar6_10a:
		_step_capture_pilar6_10a(real_dt)
	elif _capture_pilar6_9:
		_step_capture_pilar6_9(real_dt)
	elif _capture_pilar6_8:
		_step_capture_pilar6_8(real_dt)
	elif _capture_pilar6_7:
		_step_capture_pilar6_7(real_dt)
	elif _capture_pilar6_6:
		_step_capture_pilar6_6(real_dt)
	elif _capture_pilar6_5:
		_step_capture_pilar6_5(real_dt)
	elif _capture_pilar6_4:
		_step_capture_pilar6_4(real_dt)
	elif _capture_pilar6_3:
		_step_capture_pilar6_3(real_dt)
	elif _capture_pilar6_2:
		_step_capture_pilar6_2(real_dt)
	elif _capture_pilar6_1:
		_step_capture_pilar6_1(real_dt)
	elif _capture_pilar6_ns:
		_step_capture_pilar6_ns(real_dt)
	elif _capture_pilar6_ground:
		_step_capture_pilar6_ground(real_dt)
	elif _capture_pilar6_subs_v2:
		_step_capture_pilar6_subs_v2(real_dt)
	elif _capture_pilar6_subs:
		_step_capture_pilar6_subs(real_dt)
	elif _capture_pilar5_modes:
		_step_capture_pilar5_modes(real_dt)
	elif _capture_pilar5_menu:
		_step_capture_pilar5_menu(real_dt)
	elif _capture_pilar5:
		_step_capture_pilar5(real_dt)
	elif _capture_pilar45:
		_step_capture_pilar45(real_dt)
	elif _capture_pilar4:
		_step_capture_pilar4(real_dt)
	elif _capture_release_check:
		_step_capture_release_check(real_dt)
	elif _capture_pilar33:
		_step_capture_pilar33(real_dt)
	elif _capture_pilar32:
		_step_capture_pilar32(real_dt)
	elif _capture_pilar31:
		_step_capture_pilar31(real_dt)
	elif _capture_pilar3:
		_step_capture_pilar3(real_dt)
	elif _capture_pilar2:
		_step_capture_pilar2(real_dt)
	elif _capture_ground_2d:
		_step_capture_ground_2d(real_dt)


func _update_slow_mo(real_dt: float) -> void:
	var wants_slow: bool = Input.is_action_pressed("slow_mo") or (practice_free_active and slow_mo_toggle_practice) or _capture_slowmo_forced
	if wants_slow and (practice_free_active or focus > 1.0):
		slow_mo_active = true
		if not practice_free_active and not _capture_slowmo_forced:
			focus = maxf(0.0, focus - FOCUS_DRAIN_PER_SEC * real_dt)
		_focus_time_scale = move_toward(_focus_time_scale, SLOW_MO_SCALE, (1.0 - SLOW_MO_SCALE) / SLOW_MO_RAMP_SEC * real_dt)
	else:
		slow_mo_active = false
		focus = minf(FOCUS_MAX, focus + FOCUS_REGEN_PER_SEC * real_dt)
		_focus_time_scale = move_toward(_focus_time_scale, 1.0, (1.0 - SLOW_MO_SCALE) / SLOW_MO_RAMP_SEC * real_dt)
	Engine.time_scale = _focus_time_scale
	if _vignette_overlay != null:
		var show_v: bool = _focus_time_scale < 0.78
		_vignette_overlay.visible = show_v
		if show_v:
			_vignette_overlay.queue_redraw()
	if _focus_bar_wrap != null:
		var show_bar: bool = match_state == "playing" and (slow_mo_active or focus < 99.5 or _focus_time_scale < 0.99 or practice_free_active)
		_focus_bar_wrap.visible = show_bar
		if show_bar:
			var ratio: float = 1.0 if practice_free_active else clampf(focus / FOCUS_MAX, 0.0, 1.0)
			_focus_bar_fill.size.x = 166.0 * ratio
			_focus_bar_fill.color = Color("7CC8E8") if slow_mo_active else Color("D9A94E")
			var focus_lbl: String = settings.get_action_prompt_label("focus", p1_mouse_enabled)
			_focus_hint_label.text = "FOCO %.2f×" % _focus_time_scale if slow_mo_active else (("[Tab/%s] Foco" % focus_lbl) if (practice_free_active and settings.active_input_device != "gamepad") else ("[%s] Foco" % focus_lbl))


func _tick_clock(dt: float) -> void:
	if practice_free_active or tutorial.active:
		return
	if golden_score:
		clock_sec += dt
		return
	clock_sec = maxf(0.0, clock_sec - dt)
	if clock_sec <= 0.0:
		_on_clock_expired()


func _on_clock_expired() -> void:
	if match_state != "playing" or not round_active:
		return
	if ruleset_mode == "sub_only":
		_finish_draw()
		return
	if p1_points > p2_points:
		_finish_match(1, "")
	elif p2_points > p1_points:
		_finish_match(2, "")
	elif ruleset_mode == "judo" and p1_waza_ari > p2_waza_ari:
		_finish_match(1, "WAZA-ARI — DECISIÓN")
	elif ruleset_mode == "judo" and p2_waza_ari > p1_waza_ari:
		_finish_match(2, "WAZA-ARI — DECISIÓN")
	else:
		golden_score = true
		clock_sec = 0.0
		if not title_demo_active:
			sound_fx.play_referee_cue("golden_score", ruleset_mode)
		_show_banner("GOLDEN SCORE", "El próximo punto gana el combate", Color("f5c556"), 1.6)
		_update_hud()


func _mouse_blocked_by_grace() -> bool:
	return _input_grace_timer > 0.0 and (
		Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or
		Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or
		Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE) or
		Input.is_mouse_button_pressed(MOUSE_BUTTON_XBUTTON1)
	)


func _p1_just_pressed(uni_action: String, kb_action: String) -> bool:
	if Input.is_action_just_pressed(kb_action):
		return true
	if p1_mouse_enabled and not _mouse_blocked_by_grace():
		return Input.is_action_just_pressed(uni_action)
	return false


func _p1_pressed(uni_action: String, kb_action: String) -> bool:
	if Input.is_action_pressed(kb_action):
		return true
	if p1_mouse_enabled and not _mouse_blocked_by_grace():
		return Input.is_action_pressed(uni_action)
	return false


func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return
	if match_state == "title" and title_demo_active:
		if p1 == null or p2 == null:
			return
		if _demo_reset_delay > 0.0:
			_demo_reset_delay -= delta
			if _demo_reset_delay <= 0.0:
				start_title_demo()
			return
		_demo_elapsed += delta
		var moved1: float = p1.torso.global_position.distance_to(_demo_anchor_p1)
		var moved2: float = p2.torso.global_position.distance_to(_demo_anchor_p2)
		var sub_prog_delta: float = absf(ground_judge.sub_progress - _demo_last_sub_prog)
		var pin_delta: float = absf(ground_judge.pin_timer - _demo_last_pin_t)
		_demo_last_sub_prog = ground_judge.sub_progress
		_demo_last_pin_t = ground_judge.pin_timer
		if moved1 < 20.0 and moved2 < 20.0 and sub_prog_delta < 0.02 and pin_delta < 0.05:
			_demo_stall_timer += delta
		else:
			_demo_stall_timer = 0.0
			_demo_anchor_p1 = p1.torso.global_position
			_demo_anchor_p2 = p2.torso.global_position
		if absf(p1.torso.global_position.x) > 330.0 or absf(p2.torso.global_position.x) > 330.0:
			_demo_edge_timer += delta
		else:
			_demo_edge_timer = maxf(0.0, _demo_edge_timer - delta * 2.0)

		if _demo_elapsed >= 24.0 or _demo_stall_timer >= 4.0 or _demo_edge_timer >= 1.8 or absf(p1.torso.global_position.x) > SHIAI_JO_OUT_X or absf(p2.torso.global_position.x) > SHIAI_JO_OUT_X:
			trigger_demo_anti_stall()
			return
		if ground_judge.active:
			_demo_ai_p1.update_ground_controls(p1, p2, ground_judge, delta)
			_demo_ai_p2.update_ground_controls(p2, p1, ground_judge, delta)
		else:
			_demo_ai_p1.update_controls(p1, p2, delta, ruleset_mode == "wrestling", ruleset_mode == "sub_only")
			_demo_ai_p2.update_controls(p2, p1, delta, ruleset_mode == "wrestling", ruleset_mode == "sub_only")
		ground_judge.step(delta, p1, p2)
		return
	if match_state != "playing":
		return
	if p1 == null or p2 == null:
		return
	if round_active and not practice_free_active and not tutorial.active:
		_match_elapsed_sec += delta

	if _capture_pilar5 and _capture_phase == 3:
		_apply_capture_pilar5_inputs()
		if round_active:
			ground_judge.step(delta, p1, p2)
		return
	if round_active:
		if _capture_pilar33:
			_apply_capture_pilar33_inputs()
			ground_judge.step(delta, p1, p2)
			return
		if _capture_pilar32:
			_apply_capture_pilar32_inputs()
			ground_judge.step(delta, p1, p2)
			return
		if _capture_pilar31:
			_apply_capture_pilar31_inputs()
			ground_judge.step(delta, p1, p2)
			return
		if _capture_pilar3:
			_apply_capture_pilar3_inputs()
			ground_judge.step(delta, p1, p2)
			return
		if _capture_pilar2:
			_apply_capture_pilar2_inputs()
			ground_judge.step(delta, p1, p2)
			return
		if _capture_ground_2d:
			_apply_capture_inputs()
			ground_judge.step(delta, p1, p2)
			return

		var p1_x: float = Input.get_axis("p1_left", "p1_right")
		var p1_y: float = Input.get_axis("p1_up", "p1_down")
		var p1_stand_held: bool = Input.is_action_pressed("p1_up")
		var p1_def_just: bool = Input.is_action_just_pressed("p1_down")
		var p1_grab_just: bool = _p1_just_pressed("p1_primary", "p1_grab")
		var p1_grab_held: bool = _p1_pressed("p1_primary", "p1_grab")
		var p1_seoi_just: bool = _p1_just_pressed("p1_secondary", "p1_seoi")
		var p1_osoto_just: bool = Input.is_action_just_pressed("p1_osoto")
		var p1_osoto_held: bool = Input.is_action_pressed("p1_osoto")
		var p1_shoot_just: bool = _p1_just_pressed("p1_special", "p1_shoot")
		var p1_shoot_held: bool = _p1_pressed("p1_special", "p1_shoot")

		if ground_judge.sub_active:
			ground_judge.set_submission_input(1, p1_x, p1_y, p1_grab_held or p1_osoto_held or p1_shoot_held, p1_seoi_just, p1_def_just)
			p1.set_input(0.0, 0.0, false, false, false, false, false, false)
		else:
			var p1_send_grab: bool = p1_grab_just
			var p1_send_burst: bool = p1_seoi_just
			if ground_judge.active and ground_judge.current_pos == GroundJudge.POS_GUARD and ground_judge.bottom_id == 1:
				if p1_grab_just and ground_judge.try_break_guard_posture(1, p1, p2):
					p1_send_grab = not p1.is_gripping
				if p1_seoi_just and ground_judge.try_guard_scissor_sweep(1, p1, p2):
					p1_send_burst = false
			if ground_judge.active and (p1_osoto_just or p1_shoot_just) and ground_judge.can_attempt_submission(1, p1, p2):
				ground_judge.try_start_submission(1, p1, p2)
			p1.set_input(
				p1_x,
				p1_y,
				p1_send_grab,
				false,
				p1_osoto_just and not ground_judge.active,
				p1_shoot_just and not ground_judge.active,
				p1_send_burst,
				p1_stand_held
			)

		if vs_ai:
			if ground_judge.active:
				ai.update_ground_controls(p2, p1, ground_judge, delta)
			else:
				ai.update_controls(p2, p1, delta, ruleset_mode == "wrestling")
		else:
			var p2_x: float = Input.get_axis("p2_left", "p2_right")
			var p2_y: float = Input.get_axis("p2_up", "p2_down")
			var p2_stand_held: bool = Input.is_action_pressed("p2_up")
			var p2_def_just: bool = Input.is_action_just_pressed("p2_down")
			var p2_grab_just: bool = Input.is_action_just_pressed("p2_grab")
			var p2_grab_held: bool = Input.is_action_pressed("p2_grab")
			var p2_seoi_just: bool = Input.is_action_just_pressed("p2_seoi")
			var p2_osoto_just: bool = Input.is_action_just_pressed("p2_osoto")
			var p2_osoto_held: bool = Input.is_action_pressed("p2_osoto")
			var p2_shoot_just: bool = Input.is_action_just_pressed("p2_shoot")
			var p2_shoot_held: bool = Input.is_action_pressed("p2_shoot")
			if ground_judge.sub_active:
				ground_judge.set_submission_input(2, p2_x, p2_y, p2_grab_held or p2_osoto_held or p2_shoot_held, p2_seoi_just, p2_def_just)
				p2.set_input(0.0, 0.0, false, false, false, false, false, false)
			else:
				var p2_send_grab: bool = p2_grab_just
				var p2_send_burst: bool = p2_seoi_just
				if ground_judge.active and ground_judge.current_pos == GroundJudge.POS_GUARD and ground_judge.bottom_id == 2:
					if p2_grab_just and ground_judge.try_break_guard_posture(2, p1, p2):
						p2_send_grab = not p2.is_gripping
					if p2_seoi_just and ground_judge.try_guard_scissor_sweep(2, p1, p2):
						p2_send_burst = false
				if ground_judge.active and (p2_osoto_just or p2_shoot_just) and ground_judge.can_attempt_submission(2, p1, p2):
					ground_judge.try_start_submission(2, p1, p2)
				p2.set_input(
					p2_x,
					p2_y,
					p2_send_grab,
					false,
					p2_osoto_just and not ground_judge.active,
					p2_shoot_just and not ground_judge.active,
					p2_send_burst,
					p2_stand_held
				)

		if ground_judge.sub_active:
			_last_sub_prog_seen = ground_judge.sub_progress
		ground_judge.step(delta, p1, p2)
		if round_active and _can_record_match_stats() and ground_judge.active and ground_judge.top_id in [1, 2]:
			if ground_judge.current_pos in [GroundJudge.POS_GUARD, GroundJudge.POS_NORTH_SOUTH, GroundJudge.POS_MOUNT, GroundJudge.POS_BACK_CONTROL]:
				var t_stat: Dictionary = _match_stats[ground_judge.top_id]
				t_stat["top_control_sec"] = float(t_stat["top_control_sec"]) + delta
		if practice_free_active and _practice_drill == "defend_double_leg" and p2 != null:
			p2.stamina = minf(Judoka.MAX_STAMINA, p2.stamina + 28.0 * delta)
		if p1 != null and p2 != null:
			_prev_stamina[1] = p1.stamina
			_prev_stamina[2] = p2.stamina
		if not ground_judge.active:
			_check_out_of_bounds(delta)


func _check_out_of_bounds(delta: float) -> void:
	if absf(p1.torso.global_position.x) > SHIAI_JO_OUT_X:
		_p1_out_timer += delta
	else:
		_p1_out_timer = maxf(0.0, _p1_out_timer - delta * 2.0)

	if absf(p2.torso.global_position.x) > SHIAI_JO_OUT_X:
		_p2_out_timer += delta
	else:
		_p2_out_timer = maxf(0.0, _p2_out_timer - delta * 2.0)

	if _p1_out_timer > MATE_TIME_LIMIT or _p2_out_timer > MATE_TIME_LIMIT:
		trigger_mate()


func _spawn_dust(pos: Vector2, count: int, speed_scale: float, size_scale: float, dir_vel: Vector2 = Vector2.ZERO) -> void:
	var p_mult: float = settings.get_particle_mult()
	if p_mult <= 0.0:
		return
	var scaled_count: int = maxi(1, int(round(float(count) * p_mult)))
	for _i in range(scaled_count):
		if _vfx_particles.size() >= MAX_DUST_PARTICLES:
			_vfx_particles.remove_at(0)
		var base_vx: float = _rng.randf_range(-105.0, 105.0) * speed_scale + clampf(dir_vel.x * 0.42, -160.0, 160.0)
		var base_vy: float = _rng.randf_range(-78.0, -18.0) * speed_scale - minf(48.0, absf(dir_vel.y) * 0.14)
		_vfx_particles.append({
			"pos": pos + Vector2(_rng.randf_range(-10.0, 10.0), _rng.randf_range(-4.0, 2.0)),
			"vel": Vector2(base_vx, base_vy),
			"r": _rng.randf_range(3.5, 7.5) * size_scale,
			"life": 0.0,
			"max_life": _rng.randf_range(0.28, 0.56),
			"color": Color("dfd5bc") if _rng.randf() < 0.6 else Color("c7b996"),
		})


func _spawn_mat_mark(world_x: float, width: float, strength: float = 1.0) -> void:
	if _mat_marks.size() >= 28:
		_mat_marks.remove_at(0)
	_mat_marks.append({
		"x": world_x,
		"w": clampf(width, 14.0, 52.0),
		"alpha": clampf(0.18 * strength, 0.10, 0.28),
		"life": 0.0,
		"max_life": 2.5,
	})


func _spawn_ring(pos: Vector2, r_end: float, col: Color, dur: float) -> void:
	_vfx_rings.append({
		"pos": pos,
		"r0": 10.0,
		"r1": r_end,
		"color": col,
		"life": 0.0,
		"max_life": dur,
	})


func _spawn_callout(world_pos: Vector2, text: String, col: Color, duration: float = CALLOUT_DURATION) -> void:
	if _vfx_callouts.size() >= MAX_CALLOUTS:
		_vfx_callouts.remove_at(0)
	var adjusted: Vector2 = world_pos
	for _attempt in range(3):
		var clash: bool = false
		for co: Dictionary in _vfx_callouts:
			var cp: Vector2 = co["pos"]
			if absf(cp.x - adjusted.x) < 92.0 and absf(cp.y - adjusted.y) < 22.0:
				clash = true
				break
		if not clash:
			break
		adjusted.y -= 24.0
	_vfx_callouts.append({
		"pos": adjusted,
		"text": text,
		"color": col,
		"life": 0.0,
		"max_life": duration,
	})


func _update_vfx(real_dt: float) -> void:
	var idx: int = _vfx_particles.size() - 1
	while idx >= 0:
		var pt: Dictionary = _vfx_particles[idx]
		var life: float = float(pt["life"]) + real_dt
		var max_life: float = float(pt["max_life"])
		if life >= max_life:
			_vfx_particles.remove_at(idx)
		else:
			var vel: Vector2 = pt["vel"]
			pt["pos"] = Vector2(pt["pos"]) + vel * real_dt
			pt["vel"] = vel * maxf(0.0, 1.0 - real_dt * 3.8)
			pt["life"] = life
		idx -= 1

	idx = _vfx_rings.size() - 1
	while idx >= 0:
		var rg: Dictionary = _vfx_rings[idx]
		var life_r: float = float(rg["life"]) + real_dt
		if life_r >= float(rg["max_life"]):
			_vfx_rings.remove_at(idx)
		else:
			rg["life"] = life_r
		idx -= 1

	idx = _vfx_callouts.size() - 1
	while idx >= 0:
		var co: Dictionary = _vfx_callouts[idx]
		var life_c: float = float(co["life"]) + real_dt
		if life_c >= float(co["max_life"]):
			_vfx_callouts.remove_at(idx)
		else:
			co["pos"] = Vector2(co["pos"]) + Vector2(0.0, -36.0 * real_dt)
			co["life"] = life_c
		idx -= 1

	idx = _mat_marks.size() - 1
	while idx >= 0:
		var mk: Dictionary = _mat_marks[idx]
		var life_m: float = float(mk["life"]) + real_dt
		if life_m >= float(mk["max_life"]):
			_mat_marks.remove_at(idx)
		else:
			mk["life"] = life_m
		idx -= 1


func _trigger_hitstop(chain_slowmo: bool) -> void:
	Engine.time_scale = HITSTOP_SCALE
	_hitstop_remaining = HITSTOP_REAL_SEC
	_pending_slowmo_sec = IPPON_SLOWMO_REAL_SEC if chain_slowmo else 0.0


func _on_footstep(judoka_id: int, intensity: float) -> void:
	if match_state != "playing":
		return
	sound_fx.play_footstep(intensity)
	var j: Judoka = p1 if judoka_id == 1 else p2
	if j != null:
		_spawn_dust(Vector2(j.torso.global_position.x, -1.0), 2, 0.35 * intensity, 0.65, -j.torso.linear_velocity * 0.5)
		if intensity > 0.65:
			_spawn_mat_mark(j.torso.global_position.x, 20.0 * intensity, 0.65)


func _on_grip_changed(_judoka_id: int, active: bool) -> void:
	if active and match_state == "playing":
		sound_fx.play_grip()


func _on_feint_chain_event(player_id: int, event_type: String, _from_tech: String, _to_tech: String) -> void:
	if match_state != "playing":
		return
	var j: Judoka = p1 if player_id == 1 else p2
	if j == null:
		return
	if event_type == "feint":
		if round_active and _can_record_match_stats() and player_id in [1, 2]:
			(_match_stats[player_id] as Dictionary)["feints"] = int((_match_stats[player_id] as Dictionary)["feints"]) + 1
		sound_fx.play_feint_step()
		_spawn_dust(Vector2(j.torso.global_position.x, -2.0), 6, 0.72, 0.75, Vector2(-float(j.facing) * 85.0, -35.0))
		var call_y_f: float = (minf(j.head.global_position.y, j.opponent.head.global_position.y) if j.opponent != null else j.head.global_position.y) - 48.0
		_spawn_callout(Vector2(j.torso.global_position.x, call_y_f), "FINTA", Color("8fd8eb"), 0.42)
	elif event_type == "baited":
		_spawn_ring(j.torso.global_position + Vector2(0.0, -6.0), 34.0, Color("f0b454", 0.65), 0.30)
	elif event_type == "chain":
		if round_active and _can_record_match_stats() and player_id in [1, 2]:
			(_match_stats[player_id] as Dictionary)["chains_landed"] = int((_match_stats[player_id] as Dictionary)["chains_landed"]) + 1
		sound_fx.play_chain_whoosh()
		if not title_demo_active:
			sound_fx.trigger_crowd_reaction("renraku" if ruleset_mode == "judo" else "chain", 0.55)
		_shake_power = maxf(_shake_power, 3.0)
		var ci: int = _vfx_callouts.size() - 1
		while ci >= 0:
			if str(_vfx_callouts[ci].get("text", "")) == "FINTA":
				_vfx_callouts.remove_at(ci)
			ci -= 1
		var is_judo: bool = ruleset_mode == "judo"
		var c_col: Color = Color("f6c959") if is_judo else Color("f27a57")
		_spawn_ring(j.torso.global_position, 44.0, c_col, 0.28)
		var call_y_c: float = (minf(j.head.global_position.y, j.opponent.head.global_position.y) if j.opponent != null else j.head.global_position.y) - 52.0
		_spawn_callout(Vector2(j.torso.global_position.x, call_y_c), "RENRAKU!" if is_judo else "CADENA!", c_col, 0.55)


func _on_grip_state_changed(player_id: int, event_type: String, tier: int) -> void:
	if match_state != "playing" or event_type != "dominant" or tier != 2:
		return
	var is_gi: bool = attire_mode == "gi"
	sound_fx.play_grip_dominant(is_gi)
	_shake_power = maxf(_shake_power, 2.5)
	var j: Judoka = p1 if player_id == 1 else p2
	if j != null and j.opponent != null:
		var pt: Vector2 = j.get_dominant_contact_world_pos()
		_spawn_ring(pt, 28.0, Color("f5c556", 0.80), 0.26)
		var call_y: float = minf(j.head.global_position.y, j.opponent.head.global_position.y) - 48.0
		_spawn_callout(Vector2(pt.x, call_y), "DOMINIO" if is_gi else "UNDERHOOK", Color("f5c556"), 0.55)


func _on_grip_broken(breaker_id: int) -> void:
	if match_state != "playing":
		return
	if round_active and _can_record_match_stats() and breaker_id in [1, 2]:
		(_match_stats[breaker_id] as Dictionary)["grip_breaks"] = int((_match_stats[breaker_id] as Dictionary)["grip_breaks"]) + 1
	sound_fx.play_grip_break(attire_mode == "gi")
	_shake_power = maxf(_shake_power, 4.0)
	var ci: int = _vfx_callouts.size() - 1
	while ci >= 0:
		var ct: String = str(_vfx_callouts[ci].get("text", ""))
		if ct == "DOMINIO" or ct == "UNDERHOOK":
			_vfx_callouts.remove_at(ci)
		ci -= 1
	var j: Judoka = p1 if breaker_id == 1 else p2
	if j != null:
		var contact: Vector2 = j.torso.global_position
		var call_y: float = j.head.global_position.y - 48.0
		if j.opponent != null:
			contact = (j.torso.global_position + j.opponent.torso.global_position) * 0.5 + Vector2(0.0, -14.0)
			call_y = minf(j.head.global_position.y, j.opponent.head.global_position.y) - 48.0
		_spawn_ring(contact, 44.0, Color("f08a5d"), 0.30)
		_spawn_dust(contact, 5, 0.75, 0.8)
		_spawn_callout(Vector2(contact.x, call_y), "ROTO!", Color("f28c63"), 0.48)


func _on_tsukuri_started(judoka_id: int, technique: String) -> void:
	if match_state != "playing":
		return
	if round_active and _can_record_match_stats() and judoka_id in [1, 2]:
		(_match_stats[judoka_id] as Dictionary)["takedowns_attempted"] = int((_match_stats[judoka_id] as Dictionary)["takedowns_attempted"]) + 1
	sound_fx.play_entry()
	_last_technique_name = _format_technique(technique)


func _on_shoot_started(judoka_id: int, technique: String) -> void:
	if match_state != "playing":
		return
	if round_active and _can_record_match_stats() and judoka_id in [1, 2]:
		(_match_stats[judoka_id] as Dictionary)["takedowns_attempted"] = int((_match_stats[judoka_id] as Dictionary)["takedowns_attempted"]) + 1
	sound_fx.play_entry()
	_last_technique_name = _format_technique(technique)


func _on_shoot_blocked_illegal(judoka_id: int) -> void:
	if round_active and match_state == "playing":
		var j: Judoka = p1 if judoka_id == 1 else p2
		var pos: Vector2 = j.torso.global_position + Vector2(0.0, -78.0) if j != null else Vector2(0.0, -140.0)
		_spawn_callout(pos, "SIN PIERNAS", Color("e07b63"))


func _on_sprawl_executed(defender_id: int, _attacker_id: int) -> void:
	if match_state != "playing" or not round_active:
		return
	var key: String = "p1_sprawl" if defender_id == 1 else "p2_sprawl"
	stats[key] = int(stats[key]) + 1
	sound_fx.play_block()
	_shake_power = maxf(_shake_power, 8.5)
	var def_j: Judoka = p1 if defender_id == 1 else p2
	if def_j != null:
		_spawn_ring(Vector2(def_j.torso.global_position.x, -10.0), 68.0, Color("48c2e0"), 0.36)
		_spawn_dust(Vector2(def_j.torso.global_position.x, -2.0), 8, 0.9, 1.0)
		_spawn_callout(def_j.torso.global_position + Vector2(0.0, -78.0), "SPRAWL!", Color("5ad1eb"))
	if defender_id == 1:
		tutorial.notify_bogyo_or_sprawl()


func _on_throw_executed(_judoka_id: int, technique: String, power: float) -> void:
	if title_demo_active:
		if power >= 0.55:
			trigger_demo_cinematic()
		return
	if match_state != "playing":
		return
	if power > 0.0:
		_last_technique_name = _format_technique(technique)
		var j: Judoka = p1 if _judoka_id == 1 else p2
		if technique == "uchi_mata" or technique == "single_leg_trip" or technique == "suplex":
			sound_fx.play_signature_throw(technique)
			if not title_demo_active:
				if technique == "uchi_mata":
					sound_fx.trigger_crowd_reaction("uchi_mata", 0.62)
					if ruleset_mode == "judo":
						sound_fx.play_kiai_accent()
				elif technique == "suplex":
					sound_fx.trigger_crowd_reaction("suplex", 0.85)
			var base_shake: float = 8.5 if technique == "suplex" else clampf(power * 5.6, 4.0, 9.5)
			_shake_power = maxf(_shake_power, base_shake)
			var ci_s: int = _vfx_callouts.size() - 1
			while ci_s >= 0:
				var ct_s: String = str(_vfx_callouts[ci_s].get("text", ""))
				if ct_s == "DOMINIO" or ct_s == "UNDERHOOK" or ct_s == "FINTA":
					_vfx_callouts.remove_at(ci_s)
				ci_s -= 1
			if j != null:
				var call_y_s: float = (minf(j.head.global_position.y, j.opponent.head.global_position.y) if j.opponent != null else j.head.global_position.y) - 52.0
				var lbl_s: String = "UCHI-MATA!" if technique == "uchi_mata" else ("TRIP!" if technique == "single_leg_trip" else "SUPLEX!")
				var col_s: Color = Color("f6c959") if technique == "uchi_mata" else (Color("5ad1eb") if technique == "single_leg_trip" else Color("e85c4a"))
				_spawn_callout(Vector2(j.torso.global_position.x, call_y_s), lbl_s, col_s, 0.62)
				if technique == "suplex":
					_spawn_dust(Vector2(j.torso.global_position.x, -2.0), 8, 0.95, 1.0)
				_spawn_ring(j.torso.global_position, 48.0 if technique == "suplex" else 40.0, col_s, 0.30)
		else:
			sound_fx.play_entry()
			if not title_demo_active and ruleset_mode == "judo" and power >= 0.72:
				sound_fx.play_kiai_accent()
			_shake_power = maxf(_shake_power, clampf(power * 4.8, 2.5, 9.5))
		if _judoka_id == 1:
			tutorial.notify_throw(power)


func _on_throw_blocked(_attacker_id: int, defender_id: int, _technique: String) -> void:
	if match_state != "playing" or not round_active:
		return
	var key: String = "p1_bogyo" if defender_id == 1 else "p2_bogyo"
	stats[key] = int(stats[key]) + 1
	sound_fx.play_block()
	_shake_power = maxf(_shake_power, 5.0)
	var def_j: Judoka = p1 if defender_id == 1 else p2
	if def_j != null:
		_spawn_ring(def_j.torso.global_position, 56.0, Color("72c79a"), 0.32)
		_spawn_dust(Vector2(def_j.torso.global_position.x, -2.0), 5, 0.65, 0.85)
		_spawn_callout(def_j.torso.global_position + Vector2(0.0, -76.0), "BOGYO", Color("8cd6ad"))
	if defender_id == 1:
		tutorial.notify_bogyo_or_sprawl()


func _on_kaeshi_executed(defender_id: int, _attacker_id: int, technique: String) -> void:
	if match_state != "playing" or not round_active:
		return
	var key: String = "p1_kaeshi" if defender_id == 1 else "p2_kaeshi"
	stats[key] = int(stats[key]) + 1
	_last_technique_name = "Kaeshi — %s" % _format_technique(technique)
	sound_fx.play_signal("waza_ari")
	if not title_demo_active:
		sound_fx.trigger_crowd_reaction("kaeshi", 0.72)
	_shake_power = maxf(_shake_power, 12.0)
	_trigger_hitstop(false)
	var def_j: Judoka = p1 if defender_id == 1 else p2
	if def_j != null:
		_spawn_ring(def_j.torso.global_position, 82.0, Color("f5c556"), 0.42)
		_spawn_dust(Vector2(def_j.torso.global_position.x, -2.0), 7, 0.85, 1.0)
		_spawn_callout(def_j.torso.global_position + Vector2(0.0, -82.0), "KAESHI!", Color("f5c556"))


func _on_impact_consequence(judoka_id: int, kind: String, intensity: float, world_pos: Vector2) -> void:
	if title_demo_active:
		if kind == "head_slam" or kind == "heavy_fall":
			_spawn_dust(Vector2(world_pos.x, -2.0), 6, 0.75, 0.9)
		return
	if match_state != "playing":
		return
	if kind == "head_slam":
		if _can_record_match_stats() and judoka_id in [1, 2]:
			var vic_hs: Judoka = p1 if judoka_id == 1 else p2
			var att_hs: int = 2 if judoka_id == 1 else 1
			var dr_hs: float = maxf(0.0, float(_prev_stamina.get(judoka_id, 0.0)) - (vic_hs.stamina if vic_hs != null else 0.0))
			if dr_hs <= 0.01:
				dr_hs = lerpf(Judoka.STAMINA_HEAD_MIN, Judoka.STAMINA_HEAD_MAX, intensity)
			(_match_stats[att_hs] as Dictionary)["impact_damage"] = float((_match_stats[att_hs] as Dictionary)["impact_damage"]) + dr_hs
		if round_active and not _ippon_focus_active and _hitstop_remaining <= 0.0 and _slowmo_remaining <= 0.0:
			Engine.time_scale = HITSTOP_SCALE
			_hitstop_remaining = 0.042
			_pending_slowmo_sec = 0.0
		sound_fx.play_head_slam(intensity)
		_shake_power = maxf(_shake_power, lerpf(11.0, 19.5, intensity))
		_spawn_dust(Vector2(world_pos.x, -2.0), int(round(lerpf(9.0, 16.0, intensity))), lerpf(0.95, 1.45, intensity), lerpf(1.05, 1.45, intensity))
		_spawn_mat_mark(world_pos.x, 42.0, 1.35)
		_spawn_ring(Vector2(world_pos.x, -10.0), 64.0, Color("e06a4a", 0.72), 0.34)
	elif kind == "heavy_fall":
		if _can_record_match_stats() and judoka_id in [1, 2]:
			var vic_hf: Judoka = p1 if judoka_id == 1 else p2
			var att_hf: int = 2 if judoka_id == 1 else 1
			var dr_hf: float = maxf(0.0, float(_prev_stamina.get(judoka_id, 0.0)) - (vic_hf.stamina if vic_hf != null else 0.0))
			if dr_hf <= 0.01:
				dr_hf = lerpf(Judoka.STAMINA_HEAVY_MIN, Judoka.STAMINA_HEAVY_MAX, intensity)
			(_match_stats[att_hf] as Dictionary)["impact_damage"] = float((_match_stats[att_hf] as Dictionary)["impact_damage"]) + dr_hf
		sound_fx.play_tatami_slam(lerpf(0.55, 0.90, intensity))
		_shake_power = maxf(_shake_power, lerpf(6.0, 11.5, intensity))
		_spawn_dust(Vector2(world_pos.x, -2.0), 8, 0.95, 1.1)
	elif kind == "ukemi":
		if _can_record_match_stats() and judoka_id in [1, 2]:
			(_match_stats[judoka_id] as Dictionary)["ukemi_saved"] = int((_match_stats[judoka_id] as Dictionary)["ukemi_saved"]) + 1
		sound_fx.play_ukemi_slap()
		_spawn_dust(Vector2(world_pos.x, -2.0), 8, 0.9, 0.92)
		_spawn_ring(Vector2(world_pos.x, -6.0), 46.0, Color("8cd6ad", 0.78), 0.30)
		_spawn_callout(Vector2(world_pos.x, -76.0), "UKEMI", Color("8cd6ad"))


func _on_judoka_impact(judoka_id: int, impact_speed: float, back_dot: float, _body_part: String) -> void:
	if title_demo_active:
		var fallen_d: Judoka = p1 if judoka_id == 1 else p2
		if fallen_d != null and impact_speed >= 120.0:
			_spawn_dust(Vector2(fallen_d.torso.global_position.x, -2.0), 5, 0.7, 0.9, fallen_d.last_torso_vel)
		if impact_speed >= 150.0:
			trigger_demo_cinematic()
		return
	if match_state != "playing":
		return
	var intensity: float = clampf((impact_speed - 80.0) / 360.0, 0.2, 1.0)
	sound_fx.play_tatami_slam(intensity)
	_shake_power = maxf(_shake_power, intensity * 14.5)
	var fallen: Judoka = p1 if judoka_id == 1 else p2
	if fallen != null:
		_spawn_dust(Vector2(fallen.torso.global_position.x, -2.0), int(round(lerpf(4.0, 12.0, intensity))), lerpf(0.5, 1.35, intensity), lerpf(0.8, 1.35, intensity), fallen.last_torso_vel)
		_spawn_mat_mark(fallen.torso.global_position.x, lerpf(22.0, 48.0, intensity), lerpf(0.8, 1.4, intensity))
	if not round_active:
		return
	if fallen == null or not fallen.can_score_from_fall():
		return

	var winner_id: int = 2 if judoka_id == 1 else 1
	if ruleset_mode == "grappling" or ruleset_mode == "sub_only" or ruleset_mode == "wrestling":
		if ground_judge.has_scored_takedown():
			return
		var valid_takedown: bool = impact_speed >= 95.0 and (absf(back_dot) >= 0.22 or absf(fallen.torso.rotation) >= 0.85 or (fallen.thrown_timer > 0.0 and fallen.torso.global_position.y >= -52.0))
		if not valid_takedown:
			return
		var fall_x: float = fallen.torso.global_position.x
		ground_judge.mark_takedown_scored(winner_id)
		if _can_record_match_stats() and winner_id in [1, 2]:
			(_match_stats[winner_id] as Dictionary)["takedowns_landed"] = int((_match_stats[winner_id] as Dictionary)["takedowns_landed"]) + 1
		if ruleset_mode == "grappling" or ruleset_mode == "wrestling":
			award_grappling_points(winner_id, PTS_TAKEDOWN, "Takedown", true)
		else:
			_trigger_hitstop(false)
			sound_fx.play_signal("waza_ari")
			_spawn_callout(Vector2(fall_x, -92.0), "TAKEDOWN", Color("5ad1eb"))
		_spawn_dust(Vector2(fall_x, -2.0), 10, 1.1, 1.15)
		_spawn_ring(Vector2(fall_x, -10.0), 82.0, Color("f0c45d"), 0.40)
		if winner_id == 1:
			tutorial.notify_takedown_to_ground()
		return

	var result: String = evaluate_fall_score(impact_speed, back_dot)
	if result == "":
		return
	if result == "ippon":
		_award_ippon(winner_id, "IPPON")
	elif result == "waza_ari":
		_award_waza_ari(winner_id, impact_speed)


func _on_upa_executed(judoka_id: int) -> void:
	if match_state != "playing":
		return
	var j: Judoka = p1 if judoka_id == 1 else p2
	var cx: float = j.torso.global_position.x if j != null else ground_judge.origin_x
	var top_y: float = minf(p1.torso.global_position.y, p2.torso.global_position.y) - 64.0 if (p1 != null and p2 != null) else -92.0
	_spawn_dust(Vector2(cx, -2.0), 8, 1.0, 1.05)
	_spawn_ring(Vector2(cx, -18.0), 66.0, Color("5ad1eb"), 0.34)
	_spawn_callout(Vector2(cx, top_y), "UPA!", Color("5ad1eb"))
	sound_fx.play_entry()
	_shake_power = maxf(_shake_power, 6.5)
	if judoka_id == 1:
		tutorial.notify_pass_or_frame()


func _on_ground_step_executed(judoka_id: int) -> void:
	if match_state != "playing":
		return
	var att: Judoka = p1 if judoka_id == 1 else p2
	var opp: Judoka = p2 if judoka_id == 1 else p1
	if att == null or opp == null:
		return
	if opp.framing_active and att.torso.global_position.distance_to(opp.torso.global_position) <= 112.0:
		var push_x: float = -signf(opp.torso.global_position.x - att.torso.global_position.x)
		if push_x == 0.0:
			push_x = -float(att.facing)
		att.torso.apply_central_impulse(Vector2(push_x * 185.0, -90.0))
		att.stamina = maxf(0.0, att.stamina - 8.0)
		ground_judge.notify_frame_block(opp.judoka_id, judoka_id)
		return
	_spawn_dust(Vector2(att.torso.global_position.x, -2.0), 5, 0.72, 0.85)
	sound_fx.play_footstep(0.9)


func _on_ground_position_changed(new_pos: String, top_id: int, _bottom_id: int, pts: int, reason: String) -> void:
	if match_state != "playing" or not round_active:
		return
	_spawn_ring(Vector2(ground_judge.origin_x, -18.0), 58.0, Color("f5c556", 0.72), 0.28)
	_spawn_dust(Vector2(ground_judge.origin_x, -2.0), 7, 0.85, 0.95)
	sound_fx.play_signal("waza_ari")
	_shake_power = maxf(_shake_power, 7.5)
	if reason == "Pase de Guardia":
		var pk: String = "p1_pass" if top_id == 1 else "p2_pass"
		stats[pk] = int(stats[pk]) + 1
	elif reason == "Barrido":
		var sk: String = "p1_sweep" if top_id == 1 else "p2_sweep"
		stats[sk] = int(stats[sk]) + 1
	if pts > 0 and (ruleset_mode == "grappling" or ruleset_mode == "wrestling"):
		var award_pts: int = pts
		var award_reason: String = reason
		if ruleset_mode == "wrestling" and (new_pos == GroundJudge.POS_MOUNT or new_pos == GroundJudge.POS_NORTH_SOUTH or new_pos == GroundJudge.POS_BACK_CONTROL):
			award_pts = PTS_NEAR_FALL
			award_reason = "Near Fall"
		award_grappling_points(top_id, award_pts, award_reason, true)
	elif pts == 0 and new_pos == GroundJudge.POS_GUARD and not ground_judge.has_scored_takedown() and (ruleset_mode == "grappling" or ruleset_mode == "wrestling"):
		var bot_j: Judoka = p2 if top_id == 1 else p1
		if bot_j != null and (bot_j.thrown_timer > 0.0 or bot_j.stun_timer > 0.0):
			ground_judge.mark_takedown_scored(top_id)
			award_grappling_points(top_id, PTS_TAKEDOWN, "Takedown", true)
			if top_id == 1:
				tutorial.notify_takedown_to_ground()
		else:
			var lbl_g: String = GroundJudge.get_position_label(new_pos)
			_spawn_callout(Vector2(ground_judge.origin_x, -108.0), lbl_g, Color("f0c45d"))
	else:
		var lbl: String = GroundJudge.get_position_label(new_pos)
		_spawn_callout(Vector2(ground_judge.origin_x, -108.0), lbl, Color("f0c45d"))
	if top_id == 1 and reason == "Pase de Guardia":
		tutorial.notify_pass_or_frame()
	_update_hud()


func _on_ground_frame_blocked(_defender_id: int, _attacker_id: int) -> void:
	if match_state != "playing":
		return
	sound_fx.play_block()
	_shake_power = maxf(_shake_power, 4.5)
	_spawn_ring(Vector2(ground_judge.origin_x, -26.0), 56.0, Color("72c79a"), 0.30)
	_spawn_callout(Vector2(ground_judge.origin_x, -92.0), "FRAME!", Color("8cd6ad"))
	tutorial.notify_pass_or_frame()


func _on_ground_sweep(_new_top_id: int, _new_bottom_id: int) -> void:
	if match_state != "playing":
		return
	_spawn_dust(Vector2(ground_judge.origin_x, -2.0), 9, 1.0, 1.05)
	_shake_power = maxf(_shake_power, 9.0)


func _on_ground_escape(escaper_id: int) -> void:
	if match_state != "playing":
		return
	_spawn_callout(Vector2(ground_judge.origin_x, -96.0), "DE PIE", Color("5ad1eb"))
	if ruleset_mode == "wrestling":
		award_grappling_points(escaper_id, PTS_ESCAPE, "Escape", true)


func _on_submission_window(attacker_id: int, _defender_id: int, _sub_id: String) -> void:
	if match_state != "playing":
		return
	if _can_record_match_stats() and attacker_id in [1, 2]:
		(_match_stats[attacker_id] as Dictionary)["sub_attempts"] = int((_match_stats[attacker_id] as Dictionary)["sub_attempts"]) + 1
	sound_fx.play_entry()
	_shake_power = maxf(_shake_power, 4.5)


func _on_submission_completed(attacker_id: int, _defender_id: int, sub_id: String) -> void:
	if title_demo_active:
		_demo_reset_delay = 1.0
		_clear_all_grips()
		return
	if match_state != "playing":
		return
	_last_sub_id_completed = sub_id
	var key: String = "p1_sub" if attacker_id == 1 else "p2_sub"
	stats[key] = int(stats[key]) + 1
	sound_fx.play_tap()
	if not title_demo_active:
		sound_fx.trigger_crowd_reaction("tap", 0.88)
	_spawn_dust(Vector2(ground_judge.origin_x, -2.0), 10, 1.0, 1.1)
	_spawn_ring(Vector2(ground_judge.origin_x, -14.0), 96.0, Color("f5b942"), 0.48)
	_spawn_callout(Vector2(ground_judge.origin_x, -116.0), "TAP!", Color("f56c54"))
	_trigger_hitstop(false)
	if tutorial.active:
		tutorial.notify_submission_tap()
		return
	if practice_free_active:
		ground_judge.reset()
		ground_hud.visible = false
		reset_round()
		return
	award_submission(attacker_id, GroundJudge.get_submission_label(sub_id))


func _on_submission_escaped(_defender_id: int, _attacker_id: int, _sub_id: String) -> void:
	if match_state != "playing":
		return
	var clutch: bool = _last_sub_prog_seen >= 0.65
	_last_sub_prog_seen = 0.0
	sound_fx.play_grip_break()
	if clutch and not title_demo_active:
		sound_fx.trigger_crowd_reaction("sub_escape_clutch", 0.78)
	_shake_power = maxf(_shake_power, 6.0)
	_spawn_ring(Vector2(ground_judge.origin_x, -24.0), 62.0, Color("72c79a"), 0.34)
	_spawn_callout(Vector2(ground_judge.origin_x, -102.0), "ESCAPA!", Color("8cd6ad"))


func _on_pin_count_tick(count: int) -> void:
	if match_state != "playing" or not round_active:
		return
	sound_fx.play_block()
	if not title_demo_active:
		sound_fx.trigger_crowd_reaction("pin_tick", 0.52 + float(count) * 0.16)
	_shake_power = maxf(_shake_power, 6.0)
	_spawn_callout(Vector2(ground_judge.origin_x, -112.0), "%d!" % count, Color("f56c54"))


func _on_pin_completed(top_id: int, _bottom_id: int) -> void:
	if title_demo_active:
		_demo_reset_delay = 1.0
		_clear_all_grips()
		return
	if match_state != "playing" or not round_active:
		return
	var key: String = "p1_pin" if top_id == 1 else "p2_pin"
	stats[key] = int(stats[key]) + 1
	sound_fx.play_tap()
	sound_fx.trigger_crowd_reaction("pin", 0.95)
	_spawn_dust(Vector2(ground_judge.origin_x, -2.0), 12, 1.15, 1.15)
	_spawn_ring(Vector2(ground_judge.origin_x, -14.0), 104.0, Color("f56c54"), 0.50)
	_trigger_hitstop(false)
	if practice_free_active or tutorial.active:
		ground_judge.reset()
		ground_hud.visible = false
		reset_round()
		return
	_finish_match(top_id, "PIN — TOQUE DE ESPALDA")


func _on_ground_stalling_mate() -> void:
	if match_state != "playing":
		return
	trigger_mate()


func _on_guard_posture_shifted(state_label: String, _top_id: int) -> void:
	if match_state != "playing" or not round_active or p1 == null or p2 == null:
		return
	var top_y: float = minf(p1.head.global_position.y, p2.head.global_position.y) - 52.0
	if state_label == "high":
		_spawn_callout(Vector2(ground_judge.origin_x, top_y), "POSTURA ALTA", Color("f5c556"), 0.55)
	elif state_label == "broken":
		_spawn_callout(Vector2(ground_judge.origin_x, top_y), "POSTURA ROTA", Color("f08a4b"), 0.55)


func _on_scissor_sweep_executed(sweeper_id: int) -> void:
	if match_state != "playing" or not round_active:
		return
	sound_fx.play_guard_sweep()
	if not title_demo_active:
		sound_fx.trigger_crowd_reaction("sweep", 0.68)
	_shake_power = maxf(_shake_power, 9.5)
	_spawn_dust(Vector2(ground_judge.origin_x, -2.0), 10, 1.05, 1.05)
	_spawn_ring(Vector2(ground_judge.origin_x, -18.0), 68.0, Color("5ad1eb", 0.85), 0.34)
	for idx_c in range(_vfx_callouts.size() - 1, -1, -1):
		var ct: String = str(_vfx_callouts[idx_c]["text"])
		if ct == "POSTURA ROTA" or ct == "POSTURA ALTA":
			_vfx_callouts.remove_at(idx_c)
	var call_y: float = minf(p1.head.global_position.y, p2.head.global_position.y) - 54.0 if (p1 != null and p2 != null) else -108.0
	_spawn_callout(Vector2(ground_judge.origin_x, call_y), "TIJERA!", Color("5ad1eb"), 0.65)
	var sk: String = "p1_sweep" if sweeper_id == 1 else "p2_sweep"
	stats[sk] = int(stats[sk]) + 1
	if ruleset_mode == "grappling":
		award_grappling_points(sweeper_id, GroundJudge.PTS_SWEEP, "Raspado de Tijera", true)
	elif ruleset_mode == "wrestling" and ground_judge.can_claim_wrestling_scissor_score(sweeper_id):
		award_grappling_points(sweeper_id, PTS_ESCAPE, "Escape", true)
	_update_hud()


func _on_submission_active_defense(defender_id: int, perfect_dir: bool) -> void:
	if match_state != "playing":
		return
	if _can_record_match_stats() and defender_id in [1, 2]:
		(_match_stats[defender_id] as Dictionary)["sub_active_defenses"] = int((_match_stats[defender_id] as Dictionary)["sub_active_defenses"]) + 1
	sound_fx.play_sub_active_defense()
	if not title_demo_active:
		sound_fx.trigger_crowd_reaction("active_defense", 0.58 if perfect_dir else 0.42)
	_shake_power = maxf(_shake_power, 5.2)
	var def_j: Judoka = p1 if defender_id == 1 else p2
	if def_j != null:
		_spawn_ring(def_j.get_anatomical_anchor("hip"), 46.0, Color("38E8B5") if perfect_dir else Color("72C79A"), 0.30)
	var call_y: float = minf(p1.head.global_position.y, p2.head.global_position.y) - 54.0 if (p1 != null and p2 != null) else -108.0
	_spawn_callout(Vector2(ground_judge.origin_x, call_y), "CADERA!", Color("5EF0C8") if perfect_dir else Color("7EDBB8"), 0.48)


func award_grappling_points(winner_id: int, pts: int, reason: String, keep_ground: bool = false) -> void:
	if match_state != "playing" or not round_active:
		return
	if winner_id == 1:
		p1_points += pts
	else:
		p2_points += pts
	sound_fx.play_signal("waza_ari")
	if not title_demo_active and reason == "Near Fall":
		sound_fx.trigger_crowd_reaction("near_fall", 0.70)
	_shake_power = maxf(_shake_power, 11.0)
	if not practice_free_active and not tutorial.active:
		if golden_score:
			ground_judge.reset()
			ground_hud.visible = false
			_finish_match(winner_id, reason)
			return
		var diff_pts: int = absi(p1_points - p2_points)
		if ruleset_mode == "wrestling" and diff_pts >= WRESTLING_TECH_FALL_DIFF:
			if not title_demo_active:
				sound_fx.trigger_crowd_reaction("tech_fall", 0.98)
			_trigger_hitstop(false)
			_finish_match(1 if p1_points > p2_points else 2, "TECH FALL — +%d PTS" % diff_pts)
			return
	var cx: float = ground_judge.origin_x
	if not keep_ground:
		var target_j: Judoka = p2 if winner_id == 1 else p1
		cx = target_j.torso.global_position.x if target_j != null else 0.0
	_spawn_callout(Vector2(cx, -112.0), "+%d %s" % [pts, reason.to_upper()], Color("f5c556"))
	if not keep_ground:
		round_active = false
		if p1 != null and p2 != null:
			p1.set_round_ended(winner_id)
			p2.set_round_ended(winner_id)
		_clear_all_grips()
		_trigger_hitstop(false)
		_reset_remaining = TAKEDOWN_RESET_REAL_SEC
	_update_hud()


func award_submission(winner_id: int, sub_name: String) -> void:
	if match_state != "playing":
		return
	sound_fx.play_signal("ippon")
	_shake_power = maxf(_shake_power, 18.0)
	_finish_match(winner_id, "SUMISIÓN — %s" % sub_name)


func _award_waza_ari(winner_id: int, impact_speed: float = 180.0) -> void:
	if match_state != "playing" or not round_active:
		return
	var fallen: Judoka = p2 if winner_id == 1 else p1
	if fallen != null:
		_spawn_ring(Vector2(fallen.torso.global_position.x, -8.0), 76.0, Color("f0c45d"), 0.42)
	var stat_key: String = "p1_waza" if winner_id == 1 else "p2_waza"
	stats[stat_key] = int(stats[stat_key]) + 1
	if _can_record_match_stats() and winner_id in [1, 2]:
		(_match_stats[winner_id] as Dictionary)["takedowns_landed"] = int((_match_stats[winner_id] as Dictionary)["takedowns_landed"]) + 1
	if winner_id == 1:
		p1_waza_ari += 1
		if golden_score:
			p1_points += 1
			_finish_match(1, "WAZA-ARI — GOLDEN SCORE")
			return
		if p1_waza_ari >= 2:
			_award_ippon(1, "IPPON")
			if match_state == "playing":
				sub_banner_label.text = "Waza-ari Awasete Ippon — BLANCO"
			return
	else:
		p2_waza_ari += 1
		if golden_score:
			p2_points += 1
			_finish_match(2, "WAZA-ARI — GOLDEN SCORE")
			return
		if p2_waza_ari >= 2:
			_award_ippon(2, "IPPON")
			if match_state == "playing":
				sub_banner_label.text = "Waza-ari Awasete Ippon — AZUL"
			return
	if impact_speed >= 190.0:
		_trigger_hitstop(false)
	sound_fx.play_signal("waza_ari")
	var side_name: String = "BLANCO" if winner_id == 1 else "AZUL"
	var sub: String = side_name if _last_technique_name == "" else "%s · %s" % [side_name, _last_technique_name]
	_show_banner("WAZA-ARI", sub, Color("f0c45d"), 1.25)
	_update_hud()


func _award_ippon(winner_id: int, title: String) -> void:
	if match_state != "playing" or not round_active:
		return
	round_active = false
	var stat_key: String = "p1_ippon" if winner_id == 1 else "p2_ippon"
	stats[stat_key] = int(stats[stat_key]) + 1
	if _can_record_match_stats() and winner_id in [1, 2] and p1_waza_ari < 2 and p2_waza_ari < 2:
		(_match_stats[winner_id] as Dictionary)["takedowns_landed"] = int((_match_stats[winner_id] as Dictionary)["takedowns_landed"]) + 1
	var fallen: Judoka = p2 if winner_id == 1 else p1
	if fallen != null:
		_ippon_focus_active = true
		_ippon_focus_pos = fallen.torso.global_position
		_spawn_ring(Vector2(fallen.torso.global_position.x, -8.0), 120.0, Color("f5c556"), 0.56)
		_spawn_dust(Vector2(fallen.torso.global_position.x, -2.0), 12, 1.35, 1.35)
	p1.set_round_ended(winner_id)
	p2.set_round_ended(winner_id)
	_clear_all_grips()
	if winner_id == 1:
		p1_points += 1
	else:
		p2_points += 1

	sound_fx.play_signal("ippon")
	if not title_demo_active:
		sound_fx.trigger_crowd_reaction("ippon", 0.90)
	_shake_power = maxf(_shake_power, 20.0)
	if not practice_free_active and not tutorial.active and ruleset_mode == "judo":
		_finish_match(winner_id, "")
		return

	_trigger_hitstop(true)
	_reset_remaining = ROUND_RESET_REAL_SEC
	var side_name: String = "BLANCO" if winner_id == 1 else "AZUL"
	var sub: String = "Punto para %s" % side_name if _last_technique_name == "" else "%s · %s" % [side_name, _last_technique_name]
	_show_banner(title, sub, Color("f5c556"), 2.0)
	_update_hud()


func _finish_draw() -> void:
	if match_state == "match_over":
		return
	if tournament.state == "in_match":
		var p1_s: float = p1.stamina if p1 != null else 0.0
		var p2_s: float = p2.stamina if p2 != null else 0.0
		_finish_match(1 if p1_s >= p2_s else 2, "DECISIÓN")
		return
	ground_judge.reset()
	ground_hud.visible = false
	round_active = false
	winner_side = 0
	draw_result = true
	win_reason = "Sin sumisión"
	match_state = "match_over"
	if not title_demo_active and sound_fx != null:
		sound_fx.play_referee_cue("finish", ruleset_mode)
	Engine.time_scale = 1.0
	_saved_time_scale = 1.0
	_reset_focus_state()
	_hitstop_remaining = 0.0
	_pending_slowmo_sec = 0.0
	_slowmo_remaining = 0.0
	_reset_remaining = 0.0
	if p1 != null and p2 != null:
		p1.set_round_ended(0)
		p2.set_round_ended(0)
	_clear_all_grips()
	_vfx_callouts.clear()
	banner_label.visible = false
	sub_banner_label.visible = false
	winner_label.text = I18n.t("hud.draw_title")
	final_score_label.text = "SUBMISSION ONLY"
	_write_stats_text()
	over_overlay.visible = true
	if not practice_free_active and not tutorial.active:
		var unlocked_draw: Array[String] = progression.record_match(false, true, ruleset_mode, "EMPATE", vs_ai, ai_difficulty, true, ProgressionManager.DEFAULT_PATH, attire_mode, _match_elapsed_sec, "")
		_refresh_records_card()
		if not unlocked_draw.is_empty():
			_queue_achievement_toasts(unlocked_draw)
	_update_hud()


func _finish_match(win_id: int, reason: String) -> void:
	if match_state == "match_over":
		return
	ground_judge.reset()
	ground_hud.visible = false
	round_active = false
	winner_side = win_id
	draw_result = false
	win_reason = reason
	match_state = "match_over"
	if not title_demo_active and sound_fx != null:
		sound_fx.play_referee_cue("finish", ruleset_mode)
	_reset_focus_state()
	_reset_remaining = 0.0
	if p1 != null and p2 != null:
		p1.set_round_ended(win_id)
		p2.set_round_ended(win_id)
	_clear_all_grips()
	_vfx_callouts.clear()

	var win_name: String = I18n.t("fighter.white") if win_id == 1 else (_active_tour_opp_name if _active_tour_opp_name != "" else I18n.t("fighter.blue"))
	if reason.begins_with("SUMISIÓN"):
		winner_label.text = I18n.t("hud.win_sub", [win_name])
		final_score_label.text = reason
	elif reason.begins_with("PIN"):
		winner_label.text = I18n.t("hud.win_pin", [win_name])
		final_score_label.text = reason
	elif reason.begins_with("TECH FALL"):
		winner_label.text = I18n.t("hud.win_tech", [win_name])
		final_score_label.text = "%d — %d  ·  %s" % [p1_points, p2_points, reason]
	else:
		winner_label.text = I18n.t("hud.win_default", [win_name])
		var score_line: String = "%d — %d" % [p1_points, p2_points]
		if reason.begins_with("WAZA-ARI"):
			score_line += "  ·  %s" % reason
		elif golden_score:
			score_line += "  ·  GOLDEN SCORE"
		final_score_label.text = score_line
	if tournament.state == "in_match":
		var rem_stam_ratio: float = clampf(p1.stamina / Judoka.MAX_STAMINA, 0.0, 1.0) if p1 != null else 0.5
		var dmg_taken: float = float((_match_stats.get(2, {}) as Dictionary).get("impact_damage", 0.0))
		var method_str: String = _map_reason_to_method(reason)
		var method_disp: String = TournamentManager.get_method_label(method_str)
		tournament.report_p1_result(win_id == 1, method_str, rem_stam_ratio, dmg_taken)
		if tournament.state == "champion":
			if not practice_free_active and not tutorial.active:
				progression.record_tournament_win(true, ProgressionManager.DEFAULT_PATH)
			winner_label.text = I18n.t("tour.over_champion")
			final_score_label.text = "%s · %s" % [get_mode_display_label(ruleset_mode), method_disp]
			btn_rematch.text = I18n.t("tour.btn_view_trophy")
			btn_over_menu.text = I18n.t("tour.btn_menu")
		elif tournament.state == "bracket":
			winner_label.text = I18n.t("tour.over_next", [tournament.get_round_title()])
			final_score_label.text = I18n.t("tour.over_next_sub", [method_disp, int(round(tournament.p1_stamina_carry * 100.0))])
			btn_rematch.text = I18n.t("tour.btn_view_bracket")
			btn_over_menu.text = I18n.t("tour.btn_leave")
		elif tournament.state == "eliminated":
			var hist: Array[Dictionary] = tournament.get_p1_history()
			var elim_round: String = _loc_tour_round_label(str(hist.back().get("round", "")), false) if not hist.is_empty() else I18n.t("tour.elim_fallback")
			winner_label.text = I18n.t("tour.over_elim", [elim_round])
			final_score_label.text = I18n.t("tour.over_elim_sub", [method_disp])
			btn_rematch.text = I18n.t("tour.btn_view_bracket")
			btn_over_menu.text = I18n.t("tour.btn_menu")
	else:
		btn_rematch.text = I18n.t("over.rematch")
		btn_over_menu.text = I18n.t("over.menu")
	_write_stats_text()
	if not practice_free_active and not tutorial.active:
		var unlocked_ids: Array[String] = progression.record_match(win_id == 1, false, ruleset_mode, reason, vs_ai, ai_difficulty, true, ProgressionManager.DEFAULT_PATH, attire_mode, _match_elapsed_sec, _last_sub_id_completed)
		_refresh_records_card()
		if not unlocked_ids.is_empty():
			_queue_achievement_toasts(unlocked_ids)
	_update_hud()

	var dramatic_finish: bool = reason.begins_with("SUMISIÓN") or reason.begins_with("PIN") or reason.begins_with("TECH FALL")
	if dramatic_finish:
		var title_txt: String = "SUMISIÓN" if reason.begins_with("SUMISIÓN") else ("PIN!" if reason.begins_with("PIN") else "TECH FALL")
		_show_banner(title_txt, "%s · %s" % [win_name, reason], Color("f5c556"), MATCH_OVER_DELAY_REAL_SEC)
		over_overlay.visible = false
		_match_over_delay_remaining = MATCH_OVER_DELAY_REAL_SEC
		_match_over_overlay_pending = true
	else:
		flush_match_over_overlay()


func flush_match_over_overlay() -> void:
	_match_over_delay_remaining = 0.0
	_match_over_overlay_pending = false
	_hitstop_remaining = 0.0
	_pending_slowmo_sec = 0.0
	_slowmo_remaining = 0.0
	_saved_time_scale = 1.0
	Engine.time_scale = 1.0
	_reset_focus_state()
	banner_label.visible = false
	sub_banner_label.visible = false
	_refresh_match_stats_card()
	over_overlay.visible = true
	call_deferred("_refresh_match_stats_card")
	if btn_rematch != null:
		btn_rematch.grab_focus()


func _write_stats_text() -> void:
	stats_label.text = I18n.t("stats.legacy_summary", [
		I18n.t("fighter.white"), I18n.t("fighter.blue"),
		int(stats["p1_sub"]), int(stats["p2_sub"]),
		int(stats["p1_pin"]), int(stats["p2_pin"]),
		int(stats["p1_ippon"]), int(stats["p2_ippon"]),
		int(stats["p1_waza"]), int(stats["p2_waza"]),
		int(stats["p1_sprawl"]), int(stats["p2_sprawl"]),
		int(stats["p1_bogyo"]), int(stats["p2_bogyo"]),
		int(stats["p1_kaeshi"]), int(stats["p2_kaeshi"]),
		int(stats["p1_pass"]), int(stats["p2_pass"]),
		int(stats["p1_sweep"]), int(stats["p2_sweep"]),
	])
	_refresh_match_stats_card()


func trigger_mate() -> void:
	if match_state != "playing" or not round_active:
		return
	round_active = false
	p1.set_controls_enabled(false)
	p2.set_controls_enabled(false)
	_clear_all_grips()
	_reset_remaining = MATE_RESET_REAL_SEC
	if not title_demo_active:
		sound_fx.play_referee_cue("mate", ruleset_mode)
	_show_banner(I18n.t("hud.mate_title"), I18n.t("hud.mate_sub"), Color("ef8e63"), 1.15)


func reset_round() -> void:
	if match_state != "playing":
		return
	ground_judge.reset()
	ground_judge.configure(ruleset_mode, attire_mode)
	ground_hud.visible = false
	Engine.time_scale = 1.0
	_saved_time_scale = 1.0
	_hitstop_remaining = 0.0
	_pending_slowmo_sec = 0.0
	_slowmo_remaining = 0.0
	_reset_remaining = 0.0
	_match_over_delay_remaining = 0.0
	_match_over_overlay_pending = false
	_shake_power = 0.0
	_ippon_focus_active = false
	_last_technique_name = ""
	_p1_out_timer = 0.0
	_p2_out_timer = 0.0
	_reset_focus_state()
	_vfx_particles.clear()
	_vfx_rings.clear()
	_vfx_callouts.clear()
	_mat_marks.clear()
	round_number += 1
	round_active = true
	_destroy_judokas()
	_spawn_judokas()
	if tournament.state == "in_match":
		p1.stamina = Judoka.MAX_STAMINA * clampf(tournament.p1_stamina_carry, TournamentManager.FATIGUE_MIN, 1.0)
		var opp_r: Dictionary = tournament.get_current_opponent()
		var opp_carry_r: float = float(opp_r.get("stamina_carry", 1.0)) if not opp_r.is_empty() else 1.0
		p2.stamina = Judoka.MAX_STAMINA * clampf(opp_carry_r, TournamentManager.FATIGUE_MIN, 1.0)
	_prev_stamina = {1: p1.stamina, 2: p2.stamina}
	ai.reset()
	if practice_free_active:
		if not is_drill_allowed(_practice_drill, ruleset_mode):
			_practice_drill = "free"
		ai.practice_drill = "" if _practice_drill == "free" else _practice_drill
		if _practice_drill != "free":
			_apply_practice_drill_setup()
		else:
			if not title_demo_active:
				sound_fx.play_referee_cue("start", ruleset_mode)
			_show_banner(I18n.t("hud.hajime_title"), I18n.t("hud.hajime_sub", [round_number]), Color("f4ead4"), 0.9)
	else:
		ai.practice_drill = ""
		if not title_demo_active:
			sound_fx.play_referee_cue("start", ruleset_mode)
		_show_banner(I18n.t("hud.hajime_title"), I18n.t("hud.hajime_sub", [round_number]), Color("f4ead4"), 0.9)
	_update_drill_pill()
	_update_hud()


func _show_banner(title: String, subtitle: String, color: Color, duration: float) -> void:
	banner_label.text = title
	banner_label.modulate = color
	banner_label.visible = true
	banner_label.pivot_offset = banner_label.size * 0.5
	sub_banner_label.text = subtitle
	sub_banner_label.visible = subtitle != ""
	_banner_remaining = duration


func _update_camera(real_dt: float) -> void:
	if p1 == null or p2 == null:
		return
	var target_pos: Vector2
	var desired_zoom: float
	if match_state == "title":
		if title_demo_active:
			var d_mid: Vector2 = (p1.get_center_world_pos() + p2.get_center_world_pos()) * 0.5
			var d_dist: float = absf(p1.torso.global_position.x - p2.torso.global_position.x)
			target_pos = Vector2(clampf(d_mid.x - 195.0, -410.0, 50.0), clampf(d_mid.y * 0.35 - 98.0, -180.0, -76.0)) + _demo_parallax
			desired_zoom = clampf(1.16 - maxf(0.0, d_dist - 200.0) / 860.0 + _demo_zoom_boost, 0.88, 1.24)
		else:
			target_pos = Vector2(-132.0, -102.0) + _demo_parallax
			desired_zoom = 1.18 + _demo_zoom_boost
	elif match_state == "wardrobe":
		target_pos = Vector2(p1.torso.global_position.x - 210.0, -90.0)
		desired_zoom = 1.62
	elif match_state == "setup":
		target_pos = Vector2(-345.0, -98.0)
		desired_zoom = 0.96
	elif _ippon_focus_active and match_state == "playing":
		target_pos = Vector2(clampf(_ippon_focus_pos.x, -300.0, 300.0), clampf(_ippon_focus_pos.y - 38.0, -190.0, -68.0))
		desired_zoom = 1.24
	else:
		var p1_pos: Vector2 = p1.get_center_world_pos()
		var p2_pos: Vector2 = p2.get_center_world_pos()
		var avg_h: float = (p1.get_torso_height_above_mat() + p2.get_torso_height_above_mat()) * 0.5
		var ground_blend: float = clampf((88.0 - avg_h) / 56.0, 0.0, 1.0)
		var midpoint_x: float = clampf((p1_pos.x + p2_pos.x) * 0.5, -260.0, 260.0)
		var stand_y: float = clampf(minf(p1_pos.y, p2_pos.y) * 0.38 - 108.0, -210.0, -82.0)
		var ground_y: float = clampf((p1_pos.y + p2_pos.y) * 0.42 - 36.0, -110.0, -56.0)
		target_pos = Vector2(midpoint_x, lerpf(stand_y, ground_y, ground_blend))
		var dist: float = absf(p1_pos.x - p2_pos.x)
		var stand_zoom: float = clampf(1.18 - maxf(0.0, dist - 220.0) / 900.0, 0.78, 1.12)
		var ground_zoom: float = clampf(1.32 - maxf(0.0, dist - 110.0) / 420.0, 1.02, 1.32)
		desired_zoom = lerpf(stand_zoom, ground_zoom, ground_blend)

	camera.position = camera.position.lerp(target_pos, minf(1.0, real_dt * 6.5))
	var z: float = lerpf(camera.zoom.x, desired_zoom, minf(1.0, real_dt * 4.8))
	camera.zoom = Vector2(z, z)

	if _shake_power > 0.05 and match_state == "playing":
		camera.offset = Vector2(
			_rng.randf_range(-_shake_power, _shake_power),
			_rng.randf_range(-_shake_power * 0.7, _shake_power * 0.7)
		)
		_shake_power = lerpf(_shake_power, 0.0, minf(1.0, real_dt * 11.0))
	else:
		camera.offset = Vector2.ZERO
		if match_state != "paused":
			_shake_power = 0.0


func _update_hud() -> void:
	if p1 == null or p2 == null:
		return
	var show_waza: bool = ruleset_mode == "judo"
	p1_waza_label.visible = show_waza
	p2_waza_label.visible = show_waza
	if ruleset_mode == "sub_only":
		p1_score_label.text = "SUB"
		p2_score_label.text = "SUB"
	else:
		p1_score_label.text = str(p1_points)
		p2_score_label.text = str(p2_points)
	p1_waza_label.text = _format_waza_pips(p1_waza_ari)
	p2_waza_label.text = _format_waza_pips(p2_waza_ari)

	var rule_tag: String = get_mode_display_label(ruleset_mode)
	var att_tag: String = I18n.t("common.nogi") if attire_mode == "nogi" else I18n.t("common.gi")
	mode_label.text = "%s · %s" % [rule_tag, att_tag]
	if p1_name_label != null:
		p1_name_label.text = I18n.t("fighter.white")
	p2_name_label.text = _active_tour_opp_name if _active_tour_opp_name != "" else I18n.t("fighter.blue")
	round_label.visible = not ground_judge.active
	if match_state == "match_over" and (win_reason.begins_with("SUMISIÓN") or win_reason.begins_with("PIN") or win_reason.begins_with("TECH FALL")):
		var fin_tag: String = I18n.t("tour.method_sub").to_upper() if win_reason.begins_with("SUMISIÓN") else (I18n.t("tour.method_pin").to_upper() if win_reason.begins_with("PIN") else I18n.t("tour.method_tech").to_upper())
		round_label.text = I18n.t("hud.final_tag", [fin_tag])
	elif _active_tour_round_idx >= 0:
		round_label.text = I18n.t("hud.tour_standing", [tournament.get_round_short_label(_active_tour_round_idx)])
	else:
		round_label.text = I18n.t("hud.round_standing", [round_number])

	if practice_free_active or tutorial.active:
		clock_label.text = I18n.t("common.free_clock")
		clock_label.add_theme_color_override("font_color", Color("72C79A"))
	elif golden_score:
		clock_label.text = I18n.t("common.golden_clock", [_format_clock(clock_sec)])
		clock_label.add_theme_color_override("font_color", Color("f5c556"))
	else:
		clock_label.text = _format_clock(clock_sec)
		clock_label.add_theme_color_override("font_color", Color("e86d54") if clock_sec <= 15.0 else Color("f7f0db"))

	p1_kuzushi_track.visible = not ground_judge.active
	p2_kuzushi_track.visible = not ground_judge.active
	if not ground_judge.active:
		_apply_kuzushi_bar(p1_kuzushi_bar, p1.kuzushi, 1.0, p2.is_gripping and absf(p1.kuzushi) >= 0.35)
		_apply_kuzushi_bar(p2_kuzushi_bar, p2.kuzushi, -1.0, p1.is_gripping and absf(p2.kuzushi) >= 0.35)
	var s1_ratio: float = clampf(p1.stamina / Judoka.MAX_STAMINA, 0.0, 1.0)
	var s2_ratio: float = clampf(p2.stamina / Judoka.MAX_STAMINA, 0.0, 1.0)
	p1_stamina_bar.size.x = STAMINA_TRACK_W * s1_ratio
	p2_stamina_bar.size.x = STAMINA_TRACK_W * s2_ratio
	var blink_low: bool = sin(_ambient_time * 12.0) > 0.0
	p1_stamina_bar.color = (Color("D94B3B") if blink_low else Color("E3A84B")) if s1_ratio < 0.25 else Color("F2E8D0")
	p2_stamina_bar.color = (Color("D94B3B") if blink_low else Color("E3A84B")) if s2_ratio < 0.25 else Color("5996F0")

	ground_hud.visible = ground_judge.active and match_state == "playing"
	if ground_judge.active:
		var track_ctrl: CanvasItem = ground_fill.get_parent() as CanvasItem
		if ground_judge.sub_active:
			ground_pos_label.text = I18n.t("sub." + ground_judge.sub_id)
			var danger: float = clampf(ground_judge.sub_progress, 0.0, 1.0)
			ground_pos_label.add_theme_color_override("font_color", Color("f26f55") if danger > 0.65 else Color("f5c556"))
			# Hide duplicate top red bar — diegetic joint arc is the sole progress indicator
			if track_ctrl != null:
				track_ctrl.visible = false
		elif ground_judge.pin_enabled and ground_judge.pin_timer > 0.0:
			if track_ctrl != null:
				track_ctrl.visible = true
			var p_ratio: float = clampf(ground_judge.pin_timer / GroundJudge.PIN_DURATION, 0.0, 1.0)
			ground_pos_label.text = I18n.t("hud.pin_bang")
			ground_pos_label.add_theme_color_override("font_color", Color("f26f55") if p_ratio > 0.55 else Color("f5c556"))
			ground_fill.position.x = 0.0
			ground_fill.size.x = maxf(2.0, GROUND_TRACK_W * p_ratio)
			ground_fill.color = Color("f2b84b").lerp(Color("c93b2e"), p_ratio)
		else:
			if track_ctrl != null:
				track_ctrl.visible = true
			ground_pos_label.text = I18n.t("pos.%s" % ground_judge.current_pos)
			ground_pos_label.add_theme_color_override("font_color", Color("f2c75c"))
			var half_g: float = GROUND_TRACK_W * 0.5
			var p1_adv: float = ground_judge.dominance
			var mag_g: float = clampf(absf(p1_adv), 0.0, 1.0)
			var gw: float = maxf(2.0, mag_g * half_g)
			ground_fill.size.x = gw
			if p1_adv >= 0.0:
				ground_fill.position.x = half_g - gw
				ground_fill.color = Color("f2ede0")
			else:
				ground_fill.position.x = half_g
				ground_fill.color = Color("4b84db")
	_update_action_dock()


func get_action_dock_labels() -> Array[String]:
	return _last_dock_labels.duplicate()


func _get_action_dock_items() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	var k_move: String = settings.get_action_prompt_label("move", p1_mouse_enabled)
	var k_up: String = settings.get_action_prompt_label("up", p1_mouse_enabled)
	var k_def: String = settings.get_action_prompt_label("down", p1_mouse_enabled)
	var k_grab: String = settings.get_action_prompt_label("grab", p1_mouse_enabled)
	var k_throw: String = settings.get_action_prompt_label("seoi", p1_mouse_enabled)
	var k_spec: String = settings.get_action_prompt_label("leg", p1_mouse_enabled)
	var k_break: String = settings.get_action_prompt_label("back_grab", p1_mouse_enabled)
	var k_back_throw: String = settings.get_action_prompt_label("back_seoi", p1_mouse_enabled)
	if ground_judge.active and p1 != null:
		var s1: float = p1.stamina
		if ground_judge.sub_active:
			if ground_judge.sub_attacker_id == 1:
				items.append({"k": k_move, "lbl": I18n.t("dock.align"), "ready": true, "hi": true})
				items.append({"k": k_grab, "lbl": I18n.t("dock.squeeze"), "ready": s1 > 4.0, "hi": true})
			else:
				items.append({"k": k_move, "lbl": I18n.t("dock.break_angle"), "ready": true, "hi": false})
				if ground_judge.sub_def_window_timer > 0.0:
					items.append({"k": k_def, "lbl": I18n.t("dock.hip_escape"), "ready": true, "hi": true})
				else:
					items.append({"k": k_def, "lbl": I18n.t("dock.defend"), "ready": s1 > 4.0, "hi": true})
				items.append({"k": k_throw, "lbl": I18n.t("dock.escape"), "ready": s1 >= GroundJudge.SUB_ESCAPE_COST, "hi": false})
		elif p1.ground_role == "top":
			var can_pin: bool = ground_judge.pin_enabled and ground_judge.pin_active
			if ground_judge.current_pos == GroundJudge.POS_GUARD:
				items.append({"k": k_up, "lbl": I18n.t("dock.posture"), "ready": s1 > 4.0, "hi": ground_judge.guard_posture < GroundJudge.GUARD_POSTURE_HIGH})
			else:
				items.append({"k": k_move, "lbl": I18n.t("dock.drive"), "ready": true, "hi": false})
			items.append({"k": k_def, "lbl": I18n.t("dock.sprawl"), "ready": true, "hi": can_pin})
			items.append({"k": k_throw, "lbl": I18n.t("dock.heavy_step"), "ready": s1 >= Judoka.GROUND_STEP_COST and p1.upa_cooldown <= 0.0, "hi": false})
			if not ground_judge.pin_enabled:
				var sub_rdy: bool = ground_judge.can_attempt_submission(1, p1, p2)
				items.append({"k": k_spec, "lbl": I18n.t("dock.submit"), "ready": sub_rdy, "hi": sub_rdy})
		else:
			items.append({"k": k_def, "lbl": I18n.t("dock.framing"), "ready": true, "hi": ground_judge.pin_active})
			if ground_judge.current_pos == GroundJudge.POS_GUARD:
				if ground_judge.guard_posture > GroundJudge.GUARD_POSTURE_BROKEN:
					items.append({"k": k_grab, "lbl": I18n.t("dock.break_posture"), "ready": s1 >= GroundJudge.GUARD_POSTURE_BREAK_MIN_STAM and ground_judge._guard_posture_break_cd <= 0.0, "hi": true})
				if ground_judge.guard_posture <= GroundJudge.GUARD_POSTURE_SWEEP_MAX:
					items.append({"k": k_throw, "lbl": I18n.t("dock.scissor"), "ready": ground_judge.can_scissor_sweep(1, p1, p2), "hi": true})
				else:
					items.append({"k": k_throw, "lbl": I18n.t("dock.upa"), "ready": s1 >= Judoka.UPA_COST and p1.upa_cooldown <= 0.0, "hi": p1.top_pressure_on_me > 0.35})
			else:
				items.append({"k": k_throw, "lbl": I18n.t("dock.upa"), "ready": s1 >= Judoka.UPA_COST and p1.upa_cooldown <= 0.0, "hi": p1.top_pressure_on_me > 0.35})
			items.append({"k": k_up, "lbl": I18n.t("dock.stand_up"), "ready": s1 > 8.0, "hi": p1.top_pressure_on_me < 0.35})
			if not ground_judge.pin_enabled and ground_judge.can_attempt_submission(1, p1, p2):
				items.append({"k": k_spec, "lbl": I18n.t("dock.submit"), "ready": true, "hi": true})
	elif p1 != null:
		if p1.can_feint_cancel():
			items.append({"k": k_def, "lbl": I18n.t("dock.feint"), "ready": true, "hi": true})
		elif p1.feint_chain_window > 0.0:
			var k_chain: String = k_throw if ruleset_mode == "judo" else (k_throw + "/" + k_spec)
			items.append({"k": k_chain, "lbl": I18n.t("dock.chain"), "ready": p1.throw_cooldown <= 0.0, "hi": true})
			items.append({"k": k_def, "lbl": I18n.t("dock.defend"), "ready": true, "hi": false})
		elif p1.is_gripping:
			items.append({"k": k_move, "lbl": I18n.t("dock.offbalance"), "ready": true, "hi": false})
			var throw_rdy: bool = p1.throw_cooldown <= 0.0 and p1.stamina >= Judoka.OSOTO_COST
			if p1.can_suplex():
				items.append({"k": k_back_throw, "lbl": I18n.t("dock.suplex"), "ready": true, "hi": true})
			elif p1.can_uchi_mata() and p1.grip_tier == 2:
				items.append({"k": k_throw, "lbl": I18n.t("dock.uchi_mata"), "ready": true, "hi": true})
			else:
				items.append({"k": k_throw, "lbl": I18n.t("dock.throw"), "ready": throw_rdy, "hi": throw_rdy and absf(p2.kuzushi) >= 0.30})
			if p2 != null and p2.is_gripping:
				items.append({"k": k_break, "lbl": I18n.t("dock.break_grip"), "ready": p1.grip_break_cooldown <= 0.0, "hi": absf(p1.kuzushi) > 0.25 or p2.grip_tier == 2})
			elif p1.grip_tier == 1 and p1.can_upgrade_grip():
				items.append({"k": k_grab, "lbl": I18n.t("dock.dominate"), "ready": true, "hi": true})
			if p2 != null and p2.tsukuri_timer > 0.0:
				items.append({"k": k_def, "lbl": I18n.t("dock.defend"), "ready": true, "hi": true})
			elif not (p2 != null and p2.is_gripping) and not (p1.grip_tier == 1 and p1.can_upgrade_grip()):
				items.append({"k": k_def, "lbl": I18n.t("dock.defend"), "ready": true, "hi": false})
		else:
			items.append({"k": k_grab, "lbl": I18n.t("dock.grab"), "ready": p1.grip_break_immunity_timer <= 0.0, "hi": false})
			if p2 != null and p2.is_gripping:
				items.append({"k": k_break, "lbl": I18n.t("dock.break_grip"), "ready": p1.grip_break_cooldown <= 0.0, "hi": p2.grip_tier == 2})
			items.append({"k": k_def, "lbl": I18n.t("dock.defend"), "ready": true, "hi": p2.shoot_timer > 0.0 or p2.tsukuri_timer > 0.0})
			if ruleset_mode != "judo":
				items.append({"k": k_spec, "lbl": I18n.t("dock.legs"), "ready": p1.throw_cooldown <= 0.0 and p1.stamina >= Judoka.SHOOT_COST, "hi": false})
	return items


func _update_action_dock() -> void:
	var show_dock: bool = action_dock_enabled and match_state == "playing" and round_active
	action_dock.visible = show_dock
	var items: Array[Dictionary] = _get_action_dock_items()
	var sig: String = ""
	_last_dock_labels.clear()
	for it: Dictionary in items:
		var lbl_s: String = str(it["lbl"])
		_last_dock_labels.append(lbl_s)
		sig += "%s:%s:%s:%s|" % [str(it["k"]), lbl_s, str(it["ready"]), str(it["hi"])]
	if sig == _last_dock_sig:
		return
	_last_dock_sig = sig
	for c: Node in dock_row.get_children():
		c.queue_free()
	for it: Dictionary in items:
		var rdy: bool = bool(it["ready"])
		var hi: bool = bool(it["hi"])
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		var is_active_def_pill: bool = hi and str(it["lbl"]) == I18n.t("dock.hip_escape")
		var border_col: Color = Color("38E8B5") if is_active_def_pill else (Color("72C79A") if (hi and str(it["k"]) == settings.get_action_prompt_label("down", p1_mouse_enabled)) else (UiThemeBuilder.GOLD_BRIGHT if hi else UiThemeBuilder.GOLD.darkened(0.35)))
		var kc := UiGlyphs.make_keycap(str(it["k"]), border_col)
		hb.add_child(kc)
		var lbl := Label.new()
		lbl.text = str(it["lbl"])
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 16)
		lbl.add_theme_color_override("font_color", Color("5EF0C8") if is_active_def_pill else (UiThemeBuilder.GOLD_BRIGHT if hi else UiThemeBuilder.WASHI))
		hb.add_child(lbl)
		hb.modulate.a = 1.0 if rdy else 0.42
		dock_row.add_child(hb)


func _format_waza_pips(count: int) -> String:
	return "%s %s" % ["●" if count >= 1 else "○", "●" if count >= 2 else "○"]


func _apply_kuzushi_bar(fill: ColorRect, val: float, dir_sign: float, vulnerable_window: bool = false) -> void:
	var half_w: float = KUZUSHI_TRACK_W * 0.5
	var mag: float = clampf(absf(val), 0.0, 1.0)
	var bar_w: float = maxf(2.0, mag * half_w)
	fill.size.x = bar_w
	if val * dir_sign >= 0.0:
		fill.position.x = half_w
	else:
		fill.position.x = half_w - bar_w
	if vulnerable_window:
		fill.color = Color("F5C556").lerp(Color("FFF0B8"), 0.4 + 0.4 * sin(_ambient_time * 10.0))
	elif mag < 0.32:
		fill.color = Color("7fb069")
	elif mag < 0.62:
		fill.color = Color("e3b24c")
	else:
		fill.color = Color("cc4d3b")


func _draw_dojo() -> void:
	const BG_X0: float = -2400.0
	const BG_W: float = 4800.0
	const BG_TOP: float = -900.0
	const BG_WALL_H: float = 900.0
	const BG_FLOOR_H: float = 900.0
	var theme_id: String = progression.selected_dojo_theme
	if theme_id == "tournament":
		# Official Championship Tournament Arena (slate blue wall, crisp spotlights, warm amber/royal blue mat)
		backdrop.draw_rect(Rect2(BG_X0, BG_TOP, BG_W, BG_WALL_H), Color("161E2B"))
		backdrop.draw_rect(Rect2(BG_X0, -480.0, BG_W, 390.0), Color("1F2A3B"))
		for row_i in range(4):
			var by: float = -360.0 + float(row_i) * 58.0
			backdrop.draw_rect(Rect2(BG_X0, by, BG_W, 26.0), Color("28354A") if row_i % 2 == 0 else Color("1B2433"))
		var spot_l := PackedVector2Array([Vector2(-380.0, -760.0), Vector2(-180.0, -760.0), Vector2(-20.0, 0.0), Vector2(-560.0, 0.0)])
		var spot_r := PackedVector2Array([Vector2(180.0, -760.0), Vector2(380.0, -760.0), Vector2(560.0, 0.0), Vector2(20.0, 0.0)])
		backdrop.draw_colored_polygon(spot_l, Color(0.86, 0.92, 1.0, 0.075))
		backdrop.draw_colored_polygon(spot_r, Color(0.86, 0.92, 1.0, 0.075))
		backdrop.draw_rect(Rect2(-76.0, -308.0, 152.0, 168.0), Color("121924"))
		backdrop.draw_rect(Rect2(-76.0, -308.0, 152.0, 168.0), Color("D9A94E", 0.72), false, 3.0)
		backdrop.draw_arc(Vector2(0.0, -224.0), 34.0, 0.15, TAU - 0.15, 32, Color("D9A94E"), 4.2)
		backdrop.draw_rect(Rect2(BG_X0, -90.0, BG_W, 90.0), Color("111722"))
		backdrop.draw_rect(Rect2(BG_X0, -92.0, BG_W, 5.0), Color("D9A94E", 0.65))
		backdrop.draw_rect(Rect2(BG_X0, 0.0, BG_W, BG_FLOOR_H), Color("0D111A"))
		backdrop.draw_rect(Rect2(BG_X0, 0.0, BG_W, 44.0), Color("17305C"))
		backdrop.draw_rect(Rect2(-TATAMI_OUTER_X, 0.0, TATAMI_OUTER_X * 2.0, 44.0), Color("1F4582"))
		backdrop.draw_rect(Rect2(-SHIAI_JO_OUT_X, 0.0, SHIAI_JO_OUT_X * 2.0, 44.0), Color("A83228"))
		backdrop.draw_rect(Rect2(-SHIAI_JO_INNER_X, 0.0, SHIAI_JO_INNER_X * 2.0, 44.0), Color("C9B56B"))
		var mat_wt: float = 130.0
		for i in range(-3, 3):
			var mxt: float = float(i) * mat_wt
			backdrop.draw_rect(Rect2(mxt, 0.0, mat_wt, 44.0), Color("CFC078") if (i % 2 == 0) else Color("BEA95F"))
			backdrop.draw_line(Vector2(mxt, 0.0), Vector2(mxt, 44.0), Color("4E4630"), 2.0)
		backdrop.draw_rect(Rect2(BG_X0, 0.0, BG_W, 3.0), Color("D9A94E", 0.65))
	elif theme_id == "night":
		# Nocturnal Traditional Dojo (indigo-charcoal wood, lantern-lit amber shoji, high-contrast dark tatami)
		backdrop.draw_rect(Rect2(BG_X0, BG_TOP, BG_W, BG_WALL_H), Color("1A171C"))
		backdrop.draw_rect(Rect2(BG_X0, BG_TOP, BG_W, 260.0), Color("131116"))
		var panel_xn: Array[float] = [-1420.0, -1200.0, -980.0, -760.0, -540.0, -320.0, 120.0, 340.0, 560.0, 780.0, 1000.0, 1220.0]
		for px: float in panel_xn:
			backdrop.draw_rect(Rect2(px, -360.0, 200.0, 270.0), Color("3A2C22"))
			backdrop.draw_rect(Rect2(px, -360.0, 200.0, 270.0), Color("D9A94E", 0.42), false, 4.0)
			for gx in range(1, 4):
				var lx: float = px + float(gx) * 50.0
				backdrop.draw_line(Vector2(lx, -360.0), Vector2(lx, -90.0), Color("6B513B"), 2.0)
			for gy in range(1, 5):
				var ly: float = -360.0 + float(gy) * 54.0
				backdrop.draw_line(Vector2(px, ly), Vector2(px + 200.0, ly), Color("6B513B"), 2.0)
		var moon_ray := PackedVector2Array([Vector2(140.0, -360.0), Vector2(460.0, -360.0), Vector2(360.0, 0.0), Vector2(-40.0, 0.0)])
		backdrop.draw_colored_polygon(moon_ray, Color(0.95, 0.78, 0.46, 0.075))
		var pillar_xn: Array[float] = [-1560.0, -1090.0, -670.0, -100.0, 80.0, 650.0, 1110.0, 1540.0]
		for px: float in pillar_xn:
			backdrop.draw_rect(Rect2(px, BG_TOP, 22.0, BG_WALL_H), Color("282022"))
			backdrop.draw_rect(Rect2(px + 15.0, BG_TOP, 7.0, BG_WALL_H), Color("1B1517"))
		backdrop.draw_rect(Rect2(BG_X0, -90.0, BG_W, 90.0), Color("141013"))
		backdrop.draw_rect(Rect2(BG_X0, -92.0, BG_W, 5.0), Color("D9A94E", 0.50))
		backdrop.draw_rect(Rect2(-56.0, -310.0, 112.0, 184.0), Color("2B231C"))
		backdrop.draw_rect(Rect2(-44.0, -294.0, 88.0, 150.0), Color("3E3228"))
		backdrop.draw_rect(Rect2(-64.0, -316.0, 128.0, 8.0), Color("D9A94E", 0.65))
		backdrop.draw_rect(Rect2(-64.0, -128.0, 128.0, 9.0), Color("D9A94E", 0.65))
		backdrop.draw_arc(Vector2(0.0, -242.0), 21.0, 0.25, TAU - 0.15, 28, Color("E8BE66"), 4.0)
		backdrop.draw_rect(Rect2(16.0, -168.0, 10.0, 10.0), Color("C43E32"))
		backdrop.draw_rect(Rect2(BG_X0, 0.0, BG_W, BG_FLOOR_H), Color("100D0E"))
		backdrop.draw_rect(Rect2(BG_X0, 0.0, BG_W, 44.0), Color("2A2622"))
		backdrop.draw_rect(Rect2(-TATAMI_OUTER_X, 0.0, TATAMI_OUTER_X * 2.0, 44.0), Color("36312C"))
		backdrop.draw_rect(Rect2(-SHIAI_JO_OUT_X, 0.0, SHIAI_JO_OUT_X * 2.0, 44.0), Color("9E3026"))
		backdrop.draw_rect(Rect2(-SHIAI_JO_INNER_X, 0.0, SHIAI_JO_INNER_X * 2.0, 44.0), Color("4A443C"))
		var mat_wn: float = 130.0
		for i in range(-3, 3):
			var mxn: float = float(i) * mat_wn
			backdrop.draw_rect(Rect2(mxn, 0.0, mat_wn, 44.0), Color("524B42") if (i % 2 == 0) else Color("453F37"))
			backdrop.draw_line(Vector2(mxn, 0.0), Vector2(mxn, 44.0), Color("211D19"), 2.2)
		backdrop.draw_line(Vector2(BG_X0, 0.0), Vector2(BG_X0 + BG_W, 0.0), Color("D9A94E", 0.72), 2.5)
	else:
		# Classic warm Traditional Dojo with lit shoji windows and sunlight beams
		backdrop.draw_rect(Rect2(BG_X0, BG_TOP, BG_W, BG_WALL_H), Color("efe5d1"))
		backdrop.draw_rect(Rect2(BG_X0, BG_TOP, BG_W, 260.0), Color("e2d4b8"))
		var panel_xs: Array[float] = [-1420.0, -1200.0, -980.0, -760.0, -540.0, -320.0, 120.0, 340.0, 560.0, 780.0, 1000.0, 1220.0]
		for px: float in panel_xs:
			backdrop.draw_rect(Rect2(px, -360.0, 200.0, 270.0), Color("fbf5e6"))
			backdrop.draw_rect(Rect2(px, -360.0, 200.0, 270.0), Color("6e4c36"), false, 5.0)
			for gx in range(1, 4):
				var lx: float = px + float(gx) * 50.0
				backdrop.draw_line(Vector2(lx, -360.0), Vector2(lx, -90.0), Color("9a7759"), 2.0)
			for gy in range(1, 5):
				var ly: float = -360.0 + float(gy) * 54.0
				backdrop.draw_line(Vector2(px, ly), Vector2(px + 200.0, ly), Color("9a7759"), 2.0)
		var ray1 := PackedVector2Array([Vector2(120.0, -360.0), Vector2(320.0, -360.0), Vector2(180.0, 0.0), Vector2(-110.0, 0.0)])
		var ray2 := PackedVector2Array([Vector2(340.0, -360.0), Vector2(540.0, -360.0), Vector2(420.0, 0.0), Vector2(140.0, 0.0)])
		backdrop.draw_colored_polygon(ray1, Color(1.0, 0.94, 0.76, 0.14))
		backdrop.draw_colored_polygon(ray2, Color(1.0, 0.94, 0.76, 0.11))
		var pillar_xs: Array[float] = [-1560.0, -1090.0, -670.0, -100.0, 80.0, 650.0, 1110.0, 1540.0]
		for px: float in pillar_xs:
			backdrop.draw_rect(Rect2(px, BG_TOP, 22.0, BG_WALL_H), Color("5b3d2b"))
			backdrop.draw_rect(Rect2(px + 15.0, BG_TOP, 7.0, BG_WALL_H), Color("462d1f"))
		backdrop.draw_rect(Rect2(BG_X0, -90.0, BG_W, 90.0), Color("4b3324"))
		backdrop.draw_rect(Rect2(BG_X0, -92.0, BG_W, 6.0), Color("704f37"))
		backdrop.draw_rect(Rect2(-56.0, -310.0, 112.0, 184.0), Color("c4b28f"))
		backdrop.draw_rect(Rect2(-44.0, -294.0, 88.0, 150.0), Color("f7f2e6"))
		backdrop.draw_rect(Rect2(-64.0, -316.0, 128.0, 8.0), Color("3c281b"))
		backdrop.draw_rect(Rect2(-64.0, -128.0, 128.0, 9.0), Color("3c281b"))
		backdrop.draw_arc(Vector2(0.0, -242.0), 21.0, 0.25, TAU - 0.15, 28, Color("29231f"), 4.2)
		backdrop.draw_line(Vector2(-16.0, -200.0), Vector2(18.0, -200.0), Color("29231f"), 3.6)
		backdrop.draw_line(Vector2(0.0, -212.0), Vector2(0.0, -162.0), Color("29231f"), 4.0)
		backdrop.draw_line(Vector2(-14.0, -174.0), Vector2(14.0, -174.0), Color("29231f"), 3.2)
		backdrop.draw_rect(Rect2(16.0, -168.0, 10.0, 10.0), Color("b83a2d"))
		backdrop.draw_rect(Rect2(BG_X0, 0.0, BG_W, BG_FLOOR_H), Color("3e2b1f"))
		backdrop.draw_rect(Rect2(BG_X0, 0.0, BG_W, 44.0), Color("766946"))
		backdrop.draw_rect(Rect2(-TATAMI_OUTER_X, 0.0, TATAMI_OUTER_X * 2.0, 44.0), Color("8d7f55"))
		backdrop.draw_rect(Rect2(-SHIAI_JO_OUT_X, 0.0, SHIAI_JO_OUT_X * 2.0, 44.0), Color("A83228"))
		backdrop.draw_rect(Rect2(-SHIAI_JO_INNER_X, 0.0, SHIAI_JO_INNER_X * 2.0, 44.0), Color("b3b473"))
		var mat_w: float = 130.0
		for i in range(-3, 3):
			var mx: float = float(i) * mat_w
			var shade: Color = Color("b7b878") if (i % 2 == 0) else Color("a6a868")
			backdrop.draw_rect(Rect2(mx, 0.0, mat_w, 44.0), shade)
			backdrop.draw_line(Vector2(mx, 0.0), Vector2(mx, 44.0), Color("4f593b"), 2.4)
			for wy in range(1, 5):
				var yy: float = float(wy) * 8.0
				backdrop.draw_line(Vector2(mx + 2.0, yy), Vector2(mx + mat_w - 2.0, yy), Color("96985e", 0.45), 1.0)
		backdrop.draw_line(Vector2(BG_X0, 0.0), Vector2(BG_X0 + BG_W, 0.0), Color("454c33"), 2.0)

	# Continuous wood plank lines below tatami
	for plank_y: float in [110.0, 210.0, 340.0, 500.0]:
		backdrop.draw_line(Vector2(BG_X0, plank_y), Vector2(BG_X0 + BG_W, plank_y), Color(0.06, 0.045, 0.035, 0.25), 2.0)

	if ground_judge.active:
		var marker_alpha: float = 0.25 if ground_judge.sub_active else 0.72
		if p1 != null:
			backdrop.draw_rect(Rect2(p1.torso.global_position.x - 20.0, 2.0, 40.0, 5.0), Color(0.96, 0.95, 0.92, marker_alpha))
		if p2 != null:
			backdrop.draw_rect(Rect2(p2.torso.global_position.x - 20.0, 2.0, 40.0, 5.0), Color(0.16, 0.35, 0.68, marker_alpha))
	elif match_state != "match_over":
		backdrop.draw_rect(Rect2(-SPAWN_OFFSET_X - 24.0, 1.0, 48.0, 6.0), Color("f5f2ea"))
		backdrop.draw_rect(Rect2(SPAWN_OFFSET_X - 24.0, 1.0, 48.0, 6.0), Color("2859ad"))
	backdrop.draw_line(Vector2(BG_X0, 44.0), Vector2(BG_X0 + BG_W, 44.0), Color("2e2016"), 3.0)

	if match_state in ["title", "setup", "wardrobe", "options", "practice_select", "tournament"]:
		var pulse_l: float = 0.068 + 0.015 * sin(_ambient_time * 0.45)
		var shaft_col: Color = Color(1.0, 0.90, 0.65, pulse_l) if theme_id != "night" else Color(0.68, 0.82, 1.0, pulse_l * 0.85)
		var p_shift: float = _demo_parallax.x * 0.6
		for sx_base: float in [-260.0, -10.0, 220.0]:
			var sx0: float = sx_base + p_shift
			var shaft := PackedVector2Array([
				Vector2(sx0, -420.0),
				Vector2(sx0 + 130.0, -420.0),
				Vector2(sx0 + 275.0, 88.0),
				Vector2(sx0 + 105.0, 88.0),
			])
			backdrop.draw_colored_polygon(shaft, shaft_col)

	var mote_col: Color = Color("F7E9C4", 0.34) if theme_id == "traditional" else (Color("BFD5FF", 0.28) if theme_id == "tournament" else Color("F5CA6E", 0.44))
	var mote_limit: int = int(round(float(_ambient_motes.size()) * settings.get_particle_mult()))
	for mi in range(mini(mote_limit, _ambient_motes.size())):
		var m: Dictionary = _ambient_motes[mi]
		backdrop.draw_circle(Vector2(float(m["x"]), float(m["y"])), float(m["r"]), mote_col)

	for mk: Dictionary in _mat_marks:
		var t_m: float = clampf(float(mk["life"]) / maxf(float(mk["max_life"]), 0.001), 0.0, 1.0)
		var ma: float = float(mk["alpha"]) * (1.0 - t_m)
		var mx: float = float(mk["x"])
		var mw: float = float(mk["w"])
		backdrop.draw_rect(Rect2(mx - mw * 0.5, 2.0, mw, 5.5), Color(0.10, 0.08, 0.06, ma))

	if p1 != null:
		_draw_shadow(p1)
	if p2 != null:
		_draw_shadow(p2)
	_draw_weight_vector()


func _draw_shadow(j: Judoka) -> void:
	var h: float = maxf(0.0, -j.torso.global_position.y - 30.0)
	var scale_s: float = clampf(1.0 - h / 320.0, 0.35, 1.0)
	var rx: float = 34.0 * scale_s
	var ry: float = 6.5 * scale_s
	var cx: float = j.torso.global_position.x
	var pts := PackedVector2Array()
	for i in range(18):
		var a: float = TAU * float(i) / 18.0
		pts.append(Vector2(cx + cos(a) * rx, 5.0 + sin(a) * ry))
	backdrop.draw_colored_polygon(pts, Color(0.14, 0.11, 0.08, 0.28 * scale_s))


func _draw_overlay() -> void:
	_draw_vfx()
	if p1 == null or p2 == null:
		return
	if match_state != "playing" or p1.round_ended or p2.round_ended:
		return
	_draw_grip_link(p1, p2)
	_draw_grip_link(p2, p1)
	_draw_tsukuri_ring(p1)
	_draw_tsukuri_ring(p2)
	_draw_shoot_ring(p1)
	_draw_shoot_ring(p2)
	_draw_daze_arc(p1)
	_draw_daze_arc(p2)
	if not ground_judge.active:
		_draw_kuzushi_hint(p1, p2)
		_draw_kuzushi_hint(p2, p1)
		_draw_out_warning(p1, _p1_out_timer)
		_draw_out_warning(p2, _p2_out_timer)
	else:
		_draw_ground_telemetry()


func _draw_ground_telemetry() -> void:
	var ox: float = ground_judge.origin_x
	var top_j: Judoka = p1 if ground_judge.top_id == 1 else (p2 if ground_judge.top_id == 2 else null)
	var bot_j: Judoka = p2 if ground_judge.top_id == 1 else (p1 if ground_judge.top_id == 2 else null)
	if ground_judge.pin_enabled and ground_judge.pin_active and bot_j != null:
		var pulse_r: float = 34.0 + sin(_ambient_time * 16.0) * 4.0
		grip_overlay.draw_arc(bot_j.torso.global_position, pulse_r, 0.0, TAU, 24, Color("F56C54", 0.68), 2.8)
	if top_j != null and bot_j != null and not ground_judge.sub_active and ground_judge.sweep_flash <= 0.0:
		if top_j.upa_cooldown > 0.28 or ground_judge.pin_active:
			var badge_x: float = (p1.head.global_position.x + p2.head.global_position.x) * 0.5
			var badge_y: float = minf(p1.head.global_position.y, p2.head.global_position.y) - 36.0
			_draw_defend_badge(Vector2(badge_x, badge_y))
	if ground_judge.frame_flash > 0.0:
		grip_overlay.draw_arc(Vector2(ox, -36.0), 46.0, -PI, 0.0, 22, Color("72c79a", ground_judge.frame_flash * 2.2), 4.2)
	if ground_judge.position_flash > 0.0 or ground_judge.sweep_flash > 0.0:
		var fl: float = maxf(ground_judge.position_flash, ground_judge.sweep_flash)
		var fcol: Color = Color("f5c556") if ground_judge.position_flash >= ground_judge.sweep_flash else Color("5ad1eb")
		grip_overlay.draw_arc(Vector2(ox, -36.0), 58.0, 0.0, TAU, 28, Color(fcol, fl * 2.0), 4.0)
	if ground_judge.sub_escape_flash > 0.0:
		grip_overlay.draw_arc(Vector2(ox, -40.0), 52.0, 0.0, TAU, 24, Color("5ad1eb", ground_judge.sub_escape_flash * 2.2), 3.8)
	if ground_judge.sub_active_def_flash > 0.0:
		var def_ad: Judoka = p1 if ground_judge.sub_defender_id == 1 else p2
		var hip_ad: Vector2 = def_ad.get_anatomical_anchor("hip") if def_ad != null else Vector2(ox, -36.0)
		grip_overlay.draw_arc(hip_ad, 30.0 + (0.48 - ground_judge.sub_active_def_flash) * 52.0, 0.0, TAU, 24, Color("38E8B5", ground_judge.sub_active_def_flash * 2.0), 3.4)
	if ground_judge.sub_active:
		var def_j: Judoka = p2 if ground_judge.sub_attacker_id == 1 else p1
		var target_pt: Vector2 = def_j.get_joint_target_pos(ground_judge.sub_id)
		_draw_diegetic_submission_arc(target_pt)


func _draw_weight_vector() -> void:
	if match_state != "playing" or not ground_judge.active or ground_judge.sub_active or ground_judge.weight_magnitude <= 0.05:
		return
	var ox: float = ground_judge.weight_origin.x
	var shift_x: float = ground_judge.weight_vector_x * 26.0
	var mag: float = clampf(ground_judge.weight_magnitude, 0.0, 1.0)
	var sh_pts := PackedVector2Array()
	var rx: float = lerpf(36.0, 62.0, mag)
	var ry: float = lerpf(6.0, 9.5, mag)
	for i in range(18):
		var a: float = TAU * float(i) / 18.0
		sh_pts.append(Vector2(ox + shift_x + cos(a) * rx, 6.0 + sin(a) * ry))
	backdrop.draw_colored_polygon(sh_pts, Color(0.08, 0.06, 0.04, 0.24 + mag * 0.24))

	var dir_s: float = signf(ground_judge.weight_vector_x)
	if absf(ground_judge.weight_vector_x) < 0.08:
		return
	var arrow_len: float = lerpf(18.0, 48.0, mag)
	var p0 := Vector2(ox, 16.0)
	var p1_pt := Vector2(ox + dir_s * arrow_len, 16.0)
	var arrow_col := Color("F5C556", 0.36 + mag * 0.32)
	backdrop.draw_line(p0, p1_pt, arrow_col, 3.0)
	backdrop.draw_line(p1_pt, p1_pt + Vector2(-dir_s * 8.0, -5.0), arrow_col, 2.5)
	backdrop.draw_line(p1_pt, p1_pt + Vector2(-dir_s * 8.0, 5.0), arrow_col, 2.5)


func _draw_diegetic_submission_arc(joint_pos: Vector2) -> void:
	var attacker: Judoka = p1 if ground_judge.sub_attacker_id == 1 else p2
	var defender: Judoka = p2 if ground_judge.sub_attacker_id == 1 else p1
	var is_limb_sub: bool = ground_judge.sub_id == GroundJudge.SUB_ARMBAR or ground_judge.sub_id == GroundJudge.SUB_ANKLE_LOCK
	var arc_offset: Vector2 = Vector2(0.0, -34.0)
	if ground_judge.sub_id == GroundJudge.SUB_GUILLOTINE:
		arc_offset = Vector2(float(attacker.facing) * 14.0, -48.0)
	elif ground_judge.sub_id == GroundJudge.SUB_ANKLE_LOCK:
		arc_offset = Vector2(-float(attacker.facing) * 4.0, -40.0)
	elif is_limb_sub:
		arc_offset = Vector2(-float(attacker.facing) * 12.0, -28.0)
	var arc_center: Vector2 = joint_pos + arc_offset
	if ground_judge.sub_def_window_timer > 0.0 and attacker != null and defender != null:
		var heads_top: float = minf(attacker.head.global_position.y, defender.head.global_position.y)
		arc_center.y = minf(arc_center.y, heads_top - 32.0)
	if camera != null:
		var vp_half: Vector2 = get_viewport_rect().size * 0.5 / camera.zoom
		var cam_pos: Vector2 = camera.global_position
		arc_center.x = clampf(arc_center.x, cam_pos.x - vp_half.x + 48.0, cam_pos.x + vp_half.x - 48.0)
		arc_center.y = clampf(arc_center.y, cam_pos.y - vp_half.y + 108.0, cam_pos.y + vp_half.y - 68.0)
	var r: float = 12.5
	var prog: float = clampf(ground_judge.sub_progress, 0.0, 1.0)
	var fill_col: Color = Color("F5C556").lerp(Color("E04636"), prog)
	grip_overlay.draw_arc(arc_center, r, 0.0, TAU, 24, Color(0.08, 0.06, 0.04, 0.65), 3.2)
	grip_overlay.draw_arc(arc_center, r, -PI * 0.5, -PI * 0.5 + TAU * maxf(0.02, prog), 24, fill_col, 2.4)

	# Compact leverage ticks sit outside the hands-on contact point.
	var a_min: float = -PI * 0.88
	var a_max: float = -PI * 0.12
	var sweet_a: float = lerpf(a_min, a_max, ground_judge.sub_sweet_pos * 0.5 + 0.5)
	var aligned: bool = absf(ground_judge.sub_attacker_cursor - ground_judge.sub_sweet_pos) < 0.24
	grip_overlay.draw_arc(arc_center, r + 4.0, sweet_a - 0.18, sweet_a + 0.18, 10, Color("FFE482", 0.95) if aligned else Color("D9A94E", 0.72), 2.0)

	var att_a: float = lerpf(a_min, a_max, ground_judge.sub_attacker_cursor * 0.5 + 0.5)
	var att_col: Color = Color("F2E8D0") if ground_judge.sub_attacker_id == 1 else Color("5996F0")
	grip_overlay.draw_line(arc_center + Vector2.from_angle(att_a) * (r + 1.5), arc_center + Vector2.from_angle(att_a) * (r + 7.0), att_col, 2.0)

	var def_a: float = lerpf(a_min, a_max, ground_judge.sub_defender_cursor * 0.5 + 0.5)
	grip_overlay.draw_line(arc_center + Vector2.from_angle(def_a) * (r + 1.5), arc_center + Vector2.from_angle(def_a) * (r + 6.5), Color("72C79A"), 1.8)

	var lbl: String = GroundJudge.get_submission_label(ground_judge.sub_id)
	var font: Font = UiThemeBuilder.load_font(UiThemeBuilder.FONT_BOLD_PATH)
	var sz: Vector2 = font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
	var txt_pos := Vector2(arc_center.x - sz.x * 0.5, arc_center.y - r - 11.0)
	if attacker != null:
		var lbl_rect := Rect2(txt_pos.x - 4.0, txt_pos.y - 14.0, sz.x + 8.0, 18.0)
		var head_rect := Rect2(attacker.head.global_position - Vector2(20.0, 20.0), Vector2(40.0, 40.0))
		if lbl_rect.intersects(head_rect):
			var push_dir: float = 1.0 if joint_pos.x >= attacker.head.global_position.x else -1.0
			txt_pos.y = minf(txt_pos.y, attacker.head.global_position.y - 26.0)
			txt_pos.x = maxf(txt_pos.x, attacker.head.global_position.x + 16.0) if push_dir > 0.0 else minf(txt_pos.x, attacker.head.global_position.x - sz.x - 16.0)
	if camera != null:
		var top_limit: float = camera.global_position.y - get_viewport_rect().size.y * 0.5 / camera.zoom.y + 92.0
		txt_pos.y = maxf(txt_pos.y, top_limit)
	grip_overlay.draw_string_outline(font, txt_pos, lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 2, Color(0.08, 0.06, 0.04, 0.92))
	grip_overlay.draw_string(font, txt_pos, lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, fill_col.lightened(0.22))

	if ground_judge.sub_def_window_timer > 0.0:
		var w_ratio: float = clampf(ground_judge.sub_def_window_timer / GroundJudge.SUB_DEF_WIN_DURATION, 0.0, 1.0)
		var pulse_w: float = 0.65 + 0.35 * sin(_ambient_time * 28.0)
		var win_col: Color = Color("38E8B5").lerp(Color("72F7E8"), pulse_w)
		win_col.a = 0.55 + 0.45 * pulse_w
		grip_overlay.draw_arc(arc_center, r + 8.5, -PI * 0.5, -PI * 0.5 + TAU * w_ratio, 24, win_col, 3.0)
		var dir_w: float = -1.0 if ground_judge.sub_def_window_dir < 0 else 1.0
		var ax0 := Vector2(arc_center.x + dir_w * (r + 13.0), arc_center.y)
		var ax1 := Vector2(arc_center.x + dir_w * (r + 29.0), arc_center.y)
		grip_overlay.draw_line(ax0, ax1, Color(0.06, 0.05, 0.04, 0.92), 4.6)
		grip_overlay.draw_line(ax0, ax1, win_col, 2.8)
		grip_overlay.draw_line(ax1, ax1 + Vector2(-dir_w * 7.0, -5.5), Color(0.06, 0.05, 0.04, 0.92), 4.2)
		grip_overlay.draw_line(ax1, ax1 + Vector2(-dir_w * 7.0, 5.5), Color(0.06, 0.05, 0.04, 0.92), 4.2)
		grip_overlay.draw_line(ax1, ax1 + Vector2(-dir_w * 7.0, -5.5), win_col, 2.5)
		grip_overlay.draw_line(ax1, ax1 + Vector2(-dir_w * 7.0, 5.5), win_col, 2.5)
		var def_hint: String = "[%s]" % settings.get_action_prompt_label("down", p1_mouse_enabled)
		var dsz: Vector2 = font.get_string_size(def_hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
		var dpos := Vector2(ax1.x + 6.0 if dir_w > 0.0 else ax1.x - dsz.x - 6.0, arc_center.y + 4.0)
		if camera != null:
			var vp_half_d: Vector2 = get_viewport_rect().size * 0.5 / camera.zoom
			var cam_d: Vector2 = camera.global_position
			dpos.x = clampf(dpos.x, cam_d.x - vp_half_d.x + 12.0, cam_d.x + vp_half_d.x - dsz.x - 12.0)
			dpos.y = clampf(dpos.y, cam_d.y - vp_half_d.y + 92.0, cam_d.y + vp_half_d.y - 62.0)
		grip_overlay.draw_string_outline(font, dpos, def_hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 3, Color(0.06, 0.05, 0.04, 0.95))
		grip_overlay.draw_string(font, dpos, def_hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, win_col.lightened(0.20))


func _draw_daze_arc(j: Judoka) -> void:
	if j == null or j.round_ended:
		return
	if j.feint_baited_timer > 0.0:
		var ba: float = clampf(j.feint_baited_timer / Judoka.FEINT_BAITED_DURATION, 0.20, 0.90)
		var bc: Vector2 = j.torso.global_position
		grip_overlay.draw_arc(bc, 30.0, -PI * 0.2, PI * 0.65, 14, Color("f0b454", 0.62 * ba), 2.6)
	if j.chain_flash_timer > 0.0:
		var ca: float = clampf(j.chain_flash_timer / 0.35, 0.20, 1.0)
		var f_c: float = float(j.facing)
		var p0: Vector2 = j.torso.global_position + Vector2(-f_c * 32.0, -10.0)
		var p1_c: Vector2 = j.torso.global_position + Vector2(-f_c * 14.0, -10.0)
		grip_overlay.draw_line(p0, p1_c, Color("f6c959", 0.72 * ca), 3.0)
		grip_overlay.draw_line(p0 + Vector2(2.0, 14.0), p1_c + Vector2(2.0, 14.0), Color("f27a57", 0.62 * ca), 2.4)
	if j.dazed_timer <= 0.0:
		return
	var a: float = clampf(j.dazed_timer / 0.65, 0.25, 1.0)
	var center: Vector2 = j.head.global_position + Vector2(0.0, -24.0)
	var spin: float = _ambient_time * 5.2 + float(j.judoka_id)
	grip_overlay.draw_arc(center, 15.0, spin, spin + 1.45, 10, Color("f0b454", 0.78 * a), 2.2)
	grip_overlay.draw_arc(center, 15.0, spin + PI, spin + PI + 1.15, 10, Color("e06a4a", 0.72 * a), 2.0)


func _draw_defend_badge(pos: Vector2) -> void:
	var pulse: float = 0.72 + 0.28 * sin(_ambient_time * 18.0)
	var shield := PackedVector2Array([
		pos + Vector2(-12.0, -14.0),
		pos + Vector2(12.0, -14.0),
		pos + Vector2(12.0, 2.0),
		pos + Vector2(0.0, 14.0),
		pos + Vector2(-12.0, 2.0),
	])
	grip_overlay.draw_colored_polygon(shield, Color(0.11, 0.22, 0.16, 0.92 * pulse))
	var ring := PackedVector2Array([shield[0], shield[1], shield[2], shield[3], shield[4], shield[0]])
	grip_overlay.draw_polyline(ring, Color("72C79A", pulse), 2.4)
	var font: Font = UiThemeBuilder.load_font(UiThemeBuilder.FONT_BOLD_PATH)
	var def_lbl: String = settings.get_action_prompt_label("down", p1_mouse_enabled)
	var sz: Vector2 = font.get_string_size(def_lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
	grip_overlay.draw_string(font, pos + Vector2(-sz.x * 0.5, 5.0), def_lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("F2E8D0", pulse))


func _on_update_btn_pressed() -> void:
	if update_manager == null:
		return
	match update_manager.status:
		"update_available":
			update_manager.start_download()
		"ready_to_restart":
			if update_manager.restart_to_apply():
				request_quit()
			else:
				update_status_label.text = "Cierra y abre el juego para aplicar la actualización."
				update_status_label.visible = true
		"base_required":
			update_manager.open_release_page()
		"checking", "downloading":
			return
		_:
			update_manager.check_for_updates(false)


func _on_update_state_changed(st: String, msg: String, prog: float) -> void:
	_last_update_state = st
	_last_update_msg = msg
	_last_update_prog = prog
	if msg != "":
		update_status_label.text = msg
		update_status_label.visible = true
	else:
		update_status_label.visible = false
	match st:
		"checking":
			btn_update.disabled = true
			btn_update.text = I18n.t("upd.checking")
		"downloading":
			btn_update.disabled = true
			btn_update.text = I18n.t("upd.downloading", [int(round(prog * 100.0))])
		"update_available":
			btn_update.disabled = false
			btn_update.text = I18n.t("upd.available")
		"ready_to_restart":
			btn_update.disabled = false
			btn_update.text = I18n.t("upd.restart")
		"base_required":
			btn_update.disabled = false
			btn_update.text = I18n.t("upd.base_required")
		"up_to_date":
			btn_update.disabled = false
			btn_update.text = I18n.t("upd.up_to_date")
		_:
			btn_update.disabled = false
			btn_update.text = I18n.t("upd.default")


func _apply_capture_pilar5_inputs() -> void:
	if p1 == null or p2 == null:
		return
	var dist: float = absf(p1.torso.global_position.x - p2.torso.global_position.x)
	if _capture_frame == 0 and dist > 142.0:
		p1.set_input(1.0, 0.0, false, false, false, false)
	elif _capture_frame == 0:
		_capture_frame = 1
		p1.try_leg_takedown()
		p1.set_input(0.0, 0.0, false, false, false, false)
	else:
		p1.set_input(0.0, 0.0, false, false, false, false)
	p2.set_input(0.0, 0.0, false, false, false, false)


func _step_capture_pilar5_modes(real_dt: float) -> void:
	if _capture_saving:
		return
	_capture_shot_timer += real_dt
	if _capture_phase == 0 and _capture_shot_timer >= 0.45:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img0: Image = get_viewport().get_texture().get_image()
		if img0 != null:
			img0.save_png("%s/01_setup_full_grappling.png" % _capture_dir)
		print("CAP_P5MODES 01_setup_full_grappling.png mode=%s sub_row=%s" % [ruleset_mode, str(sub_rule_row.visible)])
		_on_select_ruleset("wrestling")
		_capture_phase = 1
		_capture_shot_timer = 0.0
		_capture_saving = false
	elif _capture_phase == 1 and _capture_shot_timer >= 0.45:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img1: Image = get_viewport().get_texture().get_image()
		if img1 != null:
			img1.save_png("%s/02_setup_wrestling_nogi.png" % _capture_dir)
		print("CAP_P5MODES 02_setup_wrestling_nogi.png mode=%s att=%s gi_vis=%s sub_row=%s" % [ruleset_mode, attire_mode, str(btn_attire_gi.visible), str(sub_rule_row.visible)])
		return_to_title()
		_kill_title_stagger()
		title_screen.modulate.a = 1.0
		start_title_demo(1)
		_capture_phase = 2
		_capture_shot_timer = 0.0
		_capture_saving = false
	elif _capture_phase == 2 and _capture_shot_timer >= 1.25:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img2: Image = get_viewport().get_texture().get_image()
		if img2 != null:
			img2.save_png("%s/03_title_demo_wrestling.png" % _capture_dir)
		print("CAP_P5MODES 03_title_demo_wrestling.png mode=%s att=%s singlet=%s" % [ruleset_mode, attire_mode, str(p1.wrestling_singlet)])
		start_title_demo(3)
		_capture_phase = 3
		_capture_shot_timer = 0.0
		_capture_saving = false
	elif _capture_phase == 3 and _capture_shot_timer >= 1.35:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img3: Image = get_viewport().get_texture().get_image()
		if img3 != null:
			img3.save_png("%s/04_title_demo_grappling_nogi.png" % _capture_dir)
		print("CAP_P5MODES 04_title_demo_grappling_nogi.png mode=%s att=%s" % [ruleset_mode, attire_mode])
		_capture_saving = false
		request_quit()


func _step_capture_pilar5_menu(real_dt: float) -> void:
	if _capture_saving:
		return
	_capture_shot_timer += real_dt
	if _capture_phase == 0 and _capture_shot_timer >= 1.55:
		_capture_saving = true
		_kill_title_stagger()
		if menu_fx_overlay != null:
			menu_fx_overlay.clear_ribbon()
		title_screen.modulate.a = 1.0
		await RenderingServer.frame_post_draw
		var img0: Image = get_viewport().get_texture().get_image()
		if img0 != null:
			img0.save_png("%s/01_title_sport_idle.png" % _capture_dir)
		print("CAP_P5M 01_title_sport_idle.png demo=%s" % str(title_demo_active))
		btn_practice.grab_focus()
		_animate_button_hover(btn_practice, true, 10.0, 1.015)
		if menu_fx_overlay != null:
			menu_fx_overlay.trigger_hover_fx(btn_practice, "DOJO DE ENTRENAMIENTO · 6 LECCIONES", UiThemeBuilder.GOLD_BRIGHT)
		_capture_phase = 1
		_capture_shot_timer = 0.0
		_capture_saving = false
	elif _capture_phase == 1 and _capture_shot_timer >= 0.14:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img1: Image = get_viewport().get_texture().get_image()
		if img1 != null:
			img1.save_png("%s/02_title_button_hover_fx.png" % _capture_dir)
		print("CAP_P5M 02_title_button_hover_fx.png focus=%s" % btn_practice.name)
		_animate_button_hover(btn_practice, false, 10.0, 1.0)
		btn_play.grab_focus()
		_animate_button_click(btn_play, UiThemeBuilder.GOLD_BRIGHT)
		_capture_phase = 2
		_capture_shot_timer = 0.0
		_capture_saving = false
	elif _capture_phase == 2 and _capture_shot_timer >= 0.07:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img2: Image = get_viewport().get_texture().get_image()
		if img2 != null:
			img2.save_png("%s/03_title_button_click_fx.png" % _capture_dir)
		print("CAP_P5M 03_title_button_click_fx.png")
		open_setup_screen()
		setup_screen.modulate.a = 1.0
		setup_screen.position.y = 0.0
		_capture_phase = 3
		_capture_shot_timer = 0.0
		_capture_saving = false
	elif _capture_phase == 3 and _capture_shot_timer >= 0.45:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img3: Image = get_viewport().get_texture().get_image()
		if img3 != null:
			img3.save_png("%s/04_setup_sport.png" % _capture_dir)
		print("CAP_P5M 04_setup_sport.png")
		_capture_saving = false
		request_quit()


func _step_capture_pilar5(real_dt: float) -> void:
	if _capture_saving:
		return
	_capture_shot_timer += real_dt
	if _capture_phase == 0 and _capture_shot_timer >= 0.70:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img0: Image = get_viewport().get_texture().get_image()
		if img0 != null:
			img0.save_png("%s/01_stance_weight.png" % _capture_dir)
		print("CAP_P5 01_stance_weight.png p1_y=%.1f p2_y=%.1f" % [p1.torso.global_position.y, p2.torso.global_position.y])
		start_match(false, 1, "grappling", "nogi")
		_banner_remaining = 0.0
		banner_label.visible = false
		sub_banner_label.visible = false
		p2.age_timer = 1.0
		p2.stun_timer = 0.9
		p2.thrown_timer = 1.2
		p2.thrown_power = 0.9
		p2.place_in_pose(Vector2(140.0, -148.0), -1.25)
		for part: RigidBody2D in p2._get_all_parts():
			part.linear_velocity = Vector2(0.0, 265.0)
		_capture_phase = 1
		_capture_shot_timer = 0.0
		_capture_frame = 0
		_capture_saving = false
	elif _capture_phase == 1:
		if p2.last_impact_kind == "head_slam" and _capture_frame == 0:
			_capture_frame = 1
			_capture_shot_timer = 0.0
		if (_capture_frame == 1 and _capture_shot_timer >= 0.08) or _capture_shot_timer >= 1.2:
			_capture_saving = true
			await RenderingServer.frame_post_draw
			var img1: Image = get_viewport().get_texture().get_image()
			if img1 != null:
				img1.save_png("%s/02_head_slam_impact.png" % _capture_dir)
			print("CAP_P5 02_head_slam_impact.png kind=%s daze=%.2f stam=%.1f" % [p2.last_impact_kind, p2.dazed_timer, p2.stamina])
			reset_round()
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p2.age_timer = 1.0
			p2.stun_timer = 0.9
			p2.thrown_timer = 1.2
			p2.thrown_power = 0.9
			p2.place_in_pose(Vector2(140.0, -148.0), -1.25)
			for part: RigidBody2D in p2._get_all_parts():
				part.linear_velocity = Vector2(0.0, 265.0)
			_capture_phase = 2
			_capture_shot_timer = 0.0
			_capture_frame = 0
			_capture_saving = false
	elif _capture_phase == 2:
		if p2.torso.global_position.y >= -78.0 and not Input.is_action_pressed("p2_down"):
			Input.action_press("p2_down")
		if p2.last_impact_kind == "ukemi" and _capture_frame == 0:
			_capture_frame = 1
			_capture_shot_timer = 0.0
		if (_capture_frame == 1 and _capture_shot_timer >= 0.05) or _capture_shot_timer >= 1.2:
			_capture_saving = true
			await RenderingServer.frame_post_draw
			var img2: Image = get_viewport().get_texture().get_image()
			if img2 != null:
				img2.save_png("%s/03_ukemi_breakfall.png" % _capture_dir)
			Input.action_release("p2_down")
			print("CAP_P5 03_ukemi_breakfall.png kind=%s daze=%.2f stam=%.1f uk=%.2f" % [p2.last_impact_kind, p2.dazed_timer, p2.stamina, p2.ukemi_timer])
			start_match(false, 1, "grappling", "nogi")
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			_capture_phase = 3
			_capture_shot_timer = 0.0
			_capture_frame = 0
			_capture_saving = false
	elif _capture_phase == 3:
		if _capture_frame == 1:
			_capture_frame = 2
			_capture_shot_timer = 0.0
		if (_capture_frame == 2 and _capture_shot_timer >= 0.34) or _capture_shot_timer >= 2.2:
			_capture_saving = true
			await RenderingServer.frame_post_draw
			var img3: Image = get_viewport().get_texture().get_image()
			if img3 != null:
				img3.save_png("%s/04_double_leg_weight.png" % _capture_dir)
			print("CAP_P5 04_double_leg_weight.png p1=%s p2=%s jerr=%.3f" % [str(p1.torso.global_position), str(p2.torso.global_position), maxf(p1.get_max_joint_deviation(), p2.get_max_joint_deviation())])
			_capture_saving = false
			request_quit()


func _step_capture_pilar45(real_dt: float) -> void:
	if _capture_saving:
		return
	_capture_shot_timer += real_dt
	if _capture_phase == 0 and _capture_shot_timer >= 1.85:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img0: Image = get_viewport().get_texture().get_image()
		if img0 != null:
			img0.save_png("%s/01_title_live_sparring.png" % _capture_dir)
		print("CAP_P45 01_title_live_sparring.png demo=%s" % str(title_demo_active))
		open_wardrobe_screen()
		wardrobe_screen.modulate.a = 1.0
		_capture_phase = 1
		_capture_shot_timer = 0.0
		_capture_saving = false
	elif _capture_phase == 1 and _capture_shot_timer >= 0.90:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img1: Image = get_viewport().get_texture().get_image()
		if img1 != null:
			img1.save_png("%s/02_wardrobe_dojo.png" % _capture_dir)
		print("CAP_P45 02_wardrobe_dojo.png")
		return_to_title()
		set_guide_open(true)
		set_guide_tab("subs")
		_select_guide_tech("armbar")
		guide_overlay.modulate.a = 1.0
		_capture_phase = 2
		_capture_shot_timer = 0.0
		_capture_saving = false
	elif _capture_phase == 2 and _capture_shot_timer >= 0.65:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img2: Image = get_viewport().get_texture().get_image()
		if img2 != null:
			img2.save_png("%s/03_technique_encyclopedia.png" % _capture_dir)
		print("CAP_P45 03_technique_encyclopedia.png")
		set_guide_open(false)
		progression.persistence_enabled = false
		progression.record_match(true, false, "judo", "", true, 1, false, ProgressionManager.DEFAULT_PATH, "gi", 42.0, "")
		progression.record_match(true, false, "sub_only", "SUMISIÓN — MATALEÓN", true, 2, false, ProgressionManager.DEFAULT_PATH, "nogi", 68.0, "rear_naked_choke")
		progression.record_match(true, false, "wrestling", "PIN — TOQUE DE ESPALDA", true, 1, false, ProgressionManager.DEFAULT_PATH, "nogi", 51.0, "")
		_refresh_records_card()
		set_records_open(true)
		records_overlay.modulate.a = 1.0
		_capture_phase = 3
		_capture_shot_timer = 0.0
		_capture_saving = false
	elif _capture_phase == 3 and _capture_shot_timer >= 0.45:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img3: Image = get_viewport().get_texture().get_image()
		if img3 != null:
			img3.save_png("%s/04_records_modal.png" % _capture_dir)
		print("CAP_P45 04_records_modal.png")
		set_records_open(false)
		progression.selected_dojo_theme = "night"
		backdrop.queue_redraw()
		_capture_phase = 4
		_capture_shot_timer = 0.0
		_capture_saving = false
	elif _capture_phase == 4 and _capture_shot_timer >= 0.90:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img4: Image = get_viewport().get_texture().get_image()
		if img4 != null:
			img4.save_png("%s/05_dojo_night_theme.png" % _capture_dir)
		print("CAP_P45 05_dojo_night_theme.png")
		_capture_pilar45 = false
		request_quit()


func _step_capture_pilar4(real_dt: float) -> void:
	if _capture_saving:
		return
	_capture_shot_timer += real_dt
	if _capture_phase == 0 and _capture_shot_timer >= 0.40:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img0: Image = get_viewport().get_texture().get_image()
		if img0 != null:
			img0.save_png("%s/01_title_pilar4.png" % _capture_dir)
		print("CAP_P4 01_title_pilar4.png")
		set_guide_open(true)
		guide_overlay.modulate.a = 1.0
		_capture_phase = 1
		_capture_shot_timer = 0.0
		_capture_saving = false
	elif _capture_phase == 1 and _capture_shot_timer >= 0.35:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img_g: Image = get_viewport().get_texture().get_image()
		if img_g != null:
			img_g.save_png("%s/04_guide_popup.png" % _capture_dir)
		print("CAP_P4 04_guide_popup.png")
		set_guide_open(false)
		_capture_pilar4 = false
		request_quit()


func _step_capture_release_check(real_dt: float) -> void:
	if _capture_saving:
		return
	_capture_shot_timer += real_dt
	if _capture_phase == 0 and _capture_shot_timer >= 0.35:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/01_title_beta_updater.png" % _capture_dir)
		print("CAP_REL 01_title_beta_updater.png ver=%s btn=%s" % [version_label.text, btn_update.text])
		_capture_phase = 1
		_capture_saving = false
	elif _capture_phase >= 1:
		_capture_release_check = false
		request_quit()


func _start_capture_pilar33() -> void:
	start_match(false, 1, "sub_only", "nogi", true)
	_banner_remaining = 0.0
	banner_label.visible = false
	sub_banner_label.visible = false
	_capture_phase = 0
	_capture_frame = 0
	_capture_shot_timer = 0.0
	_capture_saving = false
	_capture_placed_pin = false


func _apply_capture_pilar33_inputs() -> void:
	if p1 == null or p2 == null:
		return
	_capture_frame += 1
	p1.set_input(0.0, 0.0, false, false, false, false, false, false)
	p2.set_input(0.0, 0.0, false, false, false, false, false, false)
	if (_capture_phase == 0 or _capture_phase == 1) and ground_judge.sub_active:
		ground_judge.set_submission_input(1, 0.0, 0.0, true, false)
	elif _capture_phase == 3:
		p1.set_input(0.35, 0.72, false, false, false, false, false, false)
		p2.set_input(0.0, 0.85, false, false, false, false, false, false)


func _step_capture_pilar33(real_dt: float) -> void:
	if _capture_saving or p1 == null or p2 == null:
		return
	_capture_shot_timer += real_dt
	var save_name: String = ""
	if _capture_phase == 0:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 1, "sub_only", "nogi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p2.place_in_pose(Vector2(22.0, -18.0), PI * 0.5)
			p1.place_in_pose(Vector2(10.0, -48.0), 1.05)
			ground_judge.force_start_submission(1, p1, p2, GroundJudge.POS_MOUNT, GroundJudge.SUB_ARM_TRIANGLE)
			ground_judge.sub_progress = 0.62
			ground_judge.sub_sweet_pos = 0.04
			ground_judge.sub_attacker_cursor = 0.06
			ground_judge.step(0.016, p1, p2)
		elif _capture_shot_timer >= 0.42:
			save_name = "01_arm_triangle_mount.png"
	elif _capture_phase == 1:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 1, "sub_only", "nogi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p2.place_in_pose(Vector2(50.0, -22.0), PI * 0.5)
			p1.place_in_pose(Vector2(10.0, -28.0), -0.72)
			ground_judge.force_start_submission(1, p1, p2, GroundJudge.POS_GUARD, GroundJudge.SUB_ANKLE_LOCK)
			ground_judge.sub_progress = 0.58
			ground_judge.sub_sweet_pos = 0.04
			ground_judge.sub_attacker_cursor = 0.06
			ground_judge.step(0.016, p1, p2)
		elif _capture_shot_timer >= 0.46:
			save_name = "02_ankle_lock_2d.png"
	elif _capture_phase == 2:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			return_to_title()
			open_setup_screen()
			_on_select_ruleset("judo")
			_on_select_mode(true)
			_on_select_diff(1)
			setup_screen.modulate.a = 1.0
		elif _capture_shot_timer >= 0.30:
			save_name = "03_belt_selector_4belts.png"
	elif _capture_phase == 3:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(true, 1, "grappling", "gi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p2.place_in_pose(Vector2(22.0, -20.0), PI * 0.5)
			p1.place_in_pose(Vector2(-8.0, -52.0), 0.72)
			ground_judge.mark_takedown_scored(1)
			ground_judge.current_pos = GroundJudge.POS_MOUNT
			p1.ground_role = "top"
			p2.ground_role = "bottom"
			p1.try_grab()
			p1.try_secondary_grab()
		elif _capture_shot_timer >= 0.48:
			save_name = "04_ground_mount_clean.png"
	elif _capture_phase >= 4:
		_capture_pilar33 = false
		_reset_focus_state()
		request_quit()
		return

	if save_name != "":
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, save_name])
		print("CAP33 %s state=%s pos=%s sub=%s diff=%d jt=%s p1=%s p2=%s" % [
			save_name, match_state, ground_judge.current_pos,
			ground_judge.sub_id if ground_judge.sub_active else "none", ai_difficulty,
			str(p2.get_joint_target_pos(ground_judge.sub_id)) if ground_judge.sub_active else "na",
			str(p1.torso.global_position), str(p2.torso.global_position)
		])
		_capture_phase += 1
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false


func _start_capture_pilar32() -> void:
	start_match(false, 0, "wrestling", "nogi", true)
	_banner_remaining = 0.0
	banner_label.visible = false
	sub_banner_label.visible = false
	_capture_phase = 0
	_capture_frame = 0
	_capture_shot_timer = 0.0
	_capture_saving = false
	_capture_placed_pin = false


func _apply_capture_pilar32_inputs() -> void:
	if p1 == null or p2 == null:
		return
	_capture_frame += 1
	p1.set_input(0.0, 0.0, false, false, false, false, false, false)
	p2.set_input(0.0, 0.0, false, false, false, false, false, false)
	if _capture_phase == 4:
		p1.set_input(0.35, 0.72, false, false, false, false, false, false)
		p2.set_input(0.0, 0.85, false, false, false, false, false, false)
	elif _capture_phase == 5 and ground_judge.sub_active:
		ground_judge.set_submission_input(1, 0.0, 0.0, true, false)


func _step_capture_pilar32(real_dt: float) -> void:
	if _capture_saving or p1 == null or p2 == null:
		return
	_capture_shot_timer += real_dt
	var save_name: String = ""
	if _capture_phase == 0:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 0, "wrestling", "nogi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p1.place_in_pose(Vector2(-32.0, -84.0), 0.56)
			p2.place_in_pose(Vector2(24.0, -96.0), 0.0)
			p1.shoot_technique = "double_leg"
			p1.active_technique = "double_leg"
			p1.tech_phase = 2
			p1.tech_elapsed = 0.24
			p1.tech_duration = 0.78
			p1.action_timer = 0.56
			p1.shoot_timer = 0.04
			p1._set_throw_passthrough(0.42)
		elif _capture_shot_timer >= 0.72:
			save_name = "01_double_leg_top_finish.png"
	elif _capture_phase == 1:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 0, "grappling", "nogi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p1.place_in_pose(Vector2(-24.0, -80.0), 0.36)
			p2.place_in_pose(Vector2(30.0, -96.0), -0.10)
			p1._set_throw_passthrough(0.45)
			p1.active_technique = "single_leg"
			p1.shoot_technique = "single_leg"
			p1.tech_phase = 2
			p1.tech_elapsed = 0.24
			p1.tech_duration = 0.80
			p1.action_timer = 0.56
			p1.shoot_timer = 0.38
			p1._attach_tech_tether(p1._get_lead_arm(), p2._get_lead_leg(), 12.0, 40.0, 8.5)
			var lead_l2: RigidBody2D = p2._get_lead_leg()
			lead_l2.apply_torque_impulse(-7500.0)
			lead_l2.apply_central_impulse(Vector2(-100.0, -280.0) * lead_l2.mass)
			p2._get_trail_leg().apply_central_impulse(Vector2(0.0, 180.0) * p2._get_trail_leg().mass)
		elif _capture_shot_timer >= 0.16:
			save_name = "02_single_leg_clear_lift.png"
	elif _capture_phase == 2:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 0, "judo", "gi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p1.place_in_pose(Vector2(-16.0, -92.0), 0.42)
			p2.place_in_pose(Vector2(28.0, -96.0), 0.34)
			p1._set_throw_passthrough(0.40)
			p1.try_grab()
			p1.active_technique = "osoto"
			p1.tech_phase = 2
			p1.tech_elapsed = 0.28
			p1.tech_duration = 0.85
			p1.action_timer = 0.58
			p1.torso.apply_torque_impulse(6200.0)
			p1._get_lead_leg().apply_torque_impulse(-8800.0)
			p2.torso.apply_torque_impulse(5800.0)
		elif _capture_shot_timer >= 0.16:
			save_name = "03_osoto_back_tilt.png"
	elif _capture_phase == 3:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 0, "judo", "gi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p1.place_in_pose(Vector2(-16.0, -58.0), 0.85)
			p2.place_in_pose(Vector2(14.0, -112.0), -1.70)
			p1.active_technique = "seoi"
			p1.tech_phase = 2
			p1.tech_elapsed = 0.30
			p1.tech_duration = 0.85
			p1.action_timer = 0.55
			p2.thrown_timer = 1.0
			p2.thrown_power = 0.95
			p2.torso.apply_central_impulse(Vector2(-240.0, -60.0) * p2.torso.mass)
			p2.torso.apply_torque_impulse(-7400.0)
			_spawn_dust(Vector2(-18.0, -2.0), 8, 1.0, 1.0, Vector2(-180.0, -40.0))
		elif _capture_shot_timer >= 0.07:
			save_name = "04_seoi_over_back.png"
	elif _capture_phase == 4:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 0, "grappling", "gi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p2.place_in_pose(Vector2(24.0, -22.0), PI * 0.5)
			p1.place_in_pose(Vector2(-20.0, -48.0), 1.05)
			ground_judge.mark_takedown_scored(1)
			ground_judge.current_pos = GroundJudge.POS_MOUNT
			p1.ground_role = "top"
			p2.ground_role = "bottom"
			p1.try_grab()
			p1.try_secondary_grab()
		elif _capture_shot_timer >= 0.48:
			save_name = "05_mount_clean.png"
	elif _capture_phase == 5:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 0, "sub_only", "nogi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p2.place_in_pose(Vector2(36.0, -20.0), PI * 0.5)
			p1.place_in_pose(Vector2(-16.0, -24.0), -0.62)
			p1._set_throw_passthrough(0.55)
			ground_judge.force_start_submission(1, p1, p2, GroundJudge.POS_MOUNT)
			ground_judge.sub_progress = 0.64
			ground_judge.sub_sweet_pos = 0.05
			ground_judge.sub_attacker_cursor = 0.08
			ground_judge.step(0.016, p1, p2)
		elif _capture_shot_timer >= 0.46:
			save_name = "06_armbar_clean_silhouette.png"
	elif _capture_phase == 6:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 0, "wrestling", "nogi", false)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			_capture_slowmo_forced = true
			focus = 68.0
			_focus_time_scale = SLOW_MO_SCALE
			Engine.time_scale = SLOW_MO_SCALE
			p1.place_in_pose(Vector2(-18.0, -64.0), 0.78)
			p2.place_in_pose(Vector2(28.0, -96.0), -0.18)
			p1.active_technique = "double_leg"
			p1.shoot_technique = "double_leg"
			p1.tech_phase = 2
			p1.shoot_timer = 0.18
			p1._set_throw_passthrough(0.40)
			p1._attach_tech_tether(p1._get_lead_arm(), p2._get_lead_leg(), 12.0, 32.0, 8.0)
			p1._attach_tech_tether(p1._get_trail_arm(), p2._get_trail_leg(), 12.0, 32.0, 8.0)
		elif _capture_shot_timer >= 0.18:
			save_name = "07_slowmo_halfsword_fx.png"
	elif _capture_phase >= 7:
		_capture_pilar32 = false
		_reset_focus_state()
		request_quit()
		return

	if save_name != "":
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, save_name])
		print("CAP32 %s dx=%.1f ts=%.2f p1=(%.0f,%.0f) p2=(%.0f,%.0f) r2=%.2f sub=%s" % [
			save_name, absf(p1.torso.global_position.x - p2.torso.global_position.x),
			Engine.time_scale, p1.torso.global_position.x, p1.torso.global_position.y,
			p2.torso.global_position.x, p2.torso.global_position.y, p2.torso.rotation,
			ground_judge.sub_id if ground_judge.sub_active else "none"
		])
		_capture_phase += 1
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false


func _start_capture_pilar31() -> void:
	start_match(false, 0, "wrestling", "nogi", true)
	_banner_remaining = 0.0
	banner_label.visible = false
	sub_banner_label.visible = false
	_capture_phase = 0
	_capture_frame = 0
	_capture_shot_timer = 0.0
	_capture_saving = false
	_capture_placed_pin = false


func _apply_capture_pilar31_inputs() -> void:
	if p1 == null or p2 == null:
		return
	_capture_frame += 1
	p1.set_input(0.0, 0.0, false, false, false, false, false, false)
	p2.set_input(0.0, 0.0, false, false, false, false, false, false)
	if _capture_phase == 5 and ground_judge.sub_active:
		ground_judge.set_submission_input(1, 0.0, 0.0, true, false)


func _step_capture_pilar31(real_dt: float) -> void:
	if _capture_saving or p1 == null or p2 == null:
		return
	_capture_shot_timer += real_dt
	var save_name: String = ""
	if _capture_phase == 0:
		# 01: Double Leg real wrap on both knees with deep level change
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 0, "wrestling", "nogi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p1.place_in_pose(Vector2(-24.0, -56.0), 0.72)
			p2.place_in_pose(Vector2(28.0, -96.0), 0.0)
			p1._set_throw_passthrough(0.45)
			p1.shoot_technique = "double_leg"
			p1.active_technique = "double_leg"
			p1.tech_phase = 2
			p1.tech_elapsed = 0.22
			p1.tech_duration = 0.78
			p1.action_timer = 0.56
			p1.shoot_timer = 0.28
			p1._attach_tech_tether(p1._get_lead_arm(), p2._get_lead_leg(), 12.0, 46.0, 9.5)
			p1._attach_tech_tether(p1._get_trail_arm(), p2._get_trail_leg(), 12.0, 46.0, 9.5)
		elif _capture_shot_timer >= 0.14:
			save_name = "01_double_leg_grab.png"
	elif _capture_phase == 1:
		# 02: Double Leg follow-through landing cleanly on top
		if not _capture_placed_pin:
			_capture_placed_pin = true
			p1.shoot_timer = 0.01
			p1.shoot_technique = "double_leg"
		elif _capture_shot_timer >= 0.72:
			save_name = "02_double_leg_top_finish.png"
	elif _capture_phase == 2:
		# 03: Single Leg holding ONE elevated leg with BOTH hands
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 0, "grappling", "nogi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p1.place_in_pose(Vector2(-24.0, -78.0), 0.36)
			p2.place_in_pose(Vector2(30.0, -96.0), -0.10)
			p1._set_throw_passthrough(0.45)
			p1.active_technique = "single_leg"
			p1.shoot_technique = "single_leg"
			p1.tech_phase = 2
			p1.tech_elapsed = 0.24
			p1.tech_duration = 0.80
			p1.action_timer = 0.56
			p1.shoot_timer = 0.38
			p1._attach_tech_tether(p1._get_lead_arm(), p2._get_lead_leg(), 12.0, 50.0, 9.5)
			var lead_l2: RigidBody2D = p2._get_lead_leg()
			lead_l2.apply_torque_impulse(-11000.0)
			lead_l2.apply_central_impulse(Vector2(-120.0, -480.0) * lead_l2.mass)
		elif _capture_shot_timer >= 0.16:
			save_name = "03_single_leg_lift.png"
	elif _capture_phase == 3:
		# 04: Osoto-gari leg-on-leg reap + forward "T" counterbalance
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 0, "judo", "gi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p1.place_in_pose(Vector2(-16.0, -92.0), 0.36)
			p2.place_in_pose(Vector2(28.0, -96.0), -0.22)
			p1._set_throw_passthrough(0.40)
			p1.try_grab()
			p1.active_technique = "osoto"
			p1.tech_phase = 2
			p1.tech_elapsed = 0.28
			p1.tech_duration = 0.85
			p1.action_timer = 0.58
			p1.torso.apply_torque_impulse(6200.0)
			p1._get_lead_leg().apply_torque_impulse(-8800.0)
			p2.torso.apply_torque_impulse(5200.0)
		elif _capture_shot_timer >= 0.18:
			save_name = "04_osoto_leg_reap.png"
	elif _capture_phase == 4:
		# 05: Seoi-nage low hip + hooked arm + rival flipping cleanly over shoulder
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 0, "judo", "gi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p1.place_in_pose(Vector2(-18.0, -64.0), 0.62)
			p2.place_in_pose(Vector2(18.0, -138.0), -1.45)
			p1.active_technique = "seoi"
			p1.tech_phase = 2
			p1.tech_elapsed = 0.30
			p1.tech_duration = 0.85
			p1.action_timer = 0.55
			p2.thrown_timer = 1.0
			p2.thrown_power = 0.95
			p2.torso.apply_central_impulse(Vector2(-220.0, -80.0) * p2.torso.mass)
			p2.torso.apply_torque_impulse(-6800.0)
			_spawn_dust(Vector2(-18.0, -2.0), 8, 1.0, 1.0, Vector2(-180.0, -40.0))
		elif _capture_shot_timer >= 0.08:
			save_name = "05_seoi_shoulder_arc.png"
	elif _capture_phase == 5:
		# 06: Real Armbar posture with hips planted low on mat, defender arm extended, leg crossing chest
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 0, "sub_only", "nogi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p2.place_in_pose(Vector2(28.0, -22.0), PI * 0.5)
			p1.place_in_pose(Vector2(-24.0, -24.0), -0.78)
			p1._set_throw_passthrough(0.50)
			ground_judge.force_start_submission(1, p1, p2, GroundJudge.POS_MOUNT)
			ground_judge.sub_progress = 0.64
			ground_judge.sub_sweet_pos = 0.05
			ground_judge.sub_attacker_cursor = 0.08
			ground_judge.step(0.016, p1, p2)
		elif _capture_shot_timer >= 0.24:
			save_name = "06_armbar_real_posture.png"
	elif _capture_phase >= 6:
		_capture_pilar31 = false
		request_quit()
		return

	if save_name != "":
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, save_name])
		print("CAP31 %s tech=%s/ph%d sub=%s p1=(%.0f,%.0f) p2=(%.0f,%.0f) joints=%d" % [
			save_name, p1.active_technique, p1.tech_phase,
			ground_judge.sub_id if ground_judge.sub_active else "none",
			p1.torso.global_position.x, p1.torso.global_position.y,
			p2.torso.global_position.x, p2.torso.global_position.y,
			joints_root.get_child_count()
		])
		_capture_phase += 1
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false


func _start_capture_pilar3() -> void:
	start_match(false, 0, "judo", "gi", true)
	_banner_remaining = 0.0
	banner_label.visible = false
	sub_banner_label.visible = false
	_capture_phase = 0
	_capture_frame = 0
	_capture_shot_timer = 0.0
	_capture_saving = false
	_capture_placed_pin = false


func _apply_capture_pilar3_inputs() -> void:
	if p1 == null or p2 == null:
		return
	_capture_frame += 1
	if _capture_phase == 0:
		p1.set_input(0.35 if p1.torso.global_position.distance_to(p2.torso.global_position) > 84.0 else 0.0, 0.0, false, false, false, false, false, false)
		p2.set_input(-0.25 if p1.torso.global_position.distance_to(p2.torso.global_position) > 84.0 else 0.0, 0.0, false, false, false, false, false, false)
	elif _capture_phase == 1:
		p1.set_input(0.35 if p1.torso.global_position.distance_to(p2.torso.global_position) > 84.0 else 0.0, 0.0, false, false, false, false, false, false)
		p2.set_input(-0.25 if p1.torso.global_position.distance_to(p2.torso.global_position) > 84.0 else 0.0, 0.0, false, false, false, false, false, false)
	elif _capture_phase == 2:
		p1.set_input(0.0, 0.0, false, false, false, false, false, false)
		p2.set_input(0.0, 0.0, false, false, false, false, false, false)
	elif _capture_phase == 3:
		p1.set_input(0.45, 0.8, false, false, false, false, false, false)
		p2.set_input(0.0, 0.0, false, false, false, false, false, false)
	elif _capture_phase == 4:
		ground_judge.set_submission_input(1, 0.0, 0.0, true, false)
		ground_judge.set_submission_input(2, 0.0, 0.0, false, false)
		p1.set_input(0.0, 0.0, false, false, false, false, false, false)
		p2.set_input(0.0, 0.0, false, false, false, false, false, false)


func _step_capture_pilar3(real_dt: float) -> void:
	if _capture_saving or p1 == null or p2 == null:
		return
	_capture_shot_timer += real_dt
	var save_name: String = ""
	if _capture_phase == 0 and _capture_shot_timer >= 0.72:
		save_name = "01_standing_gi_lighting.png"
	elif _capture_phase == 1:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 0, "wrestling", "nogi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
		elif _capture_shot_timer >= 0.70:
			save_name = "02_standing_nogi_singlet.png"
	elif _capture_phase == 2:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 0, "judo", "gi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p1.place_in_pose(Vector2(-32.0, -92.0), 0.36)
			p2.place_in_pose(Vector2(18.0, -142.0), -0.95)
			p1.active_technique = "seoi"
			p2.thrown_timer = 1.0
			p2.thrown_power = 0.9
			p1.torso.apply_central_impulse(Vector2(1600.0, -400.0))
			p1.torso.apply_torque_impulse(9500.0)
			p2.torso.apply_central_impulse(Vector2(-1800.0, -800.0))
			p2.torso.apply_torque_impulse(-11000.0)
			_spawn_dust(Vector2(-12.0, -2.0), 10, 1.1, 1.1, Vector2(-190.0, -60.0))
			_spawn_mat_mark(-18.0, 36.0, 1.2)
		elif _capture_shot_timer >= 0.24:
			save_name = "03_seoi_verlet_belt.png"
	elif _capture_phase == 3:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 0, "grappling", "gi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p2.place_in_pose(Vector2(24.0, -22.0), PI * 0.5)
			p1.place_in_pose(Vector2(-18.0, -50.0), 1.24)
			ground_judge.mark_takedown_scored(1)
			ground_judge.current_pos = GroundJudge.POS_MOUNT
			p1.ground_role = "top"
			p2.ground_role = "bottom"
			p1.try_grab()
			p1.try_secondary_grab()
			_spawn_mat_mark(18.0, 44.0, 1.2)
		elif _capture_shot_timer >= 0.65:
			save_name = "04_ground_dual_skeleton.png"
	elif _capture_phase == 4:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			start_match(false, 0, "sub_only", "nogi", true)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p2.place_in_pose(Vector2(22.0, -22.0), PI * 0.5)
			p1.place_in_pose(Vector2(-8.0, -56.0), 0.78)
			ground_judge.force_start_submission(1, p1, p2, GroundJudge.POS_MOUNT)
			ground_judge.sub_progress = 0.62
			ground_judge.sub_sweet_pos = 0.08
			ground_judge.sub_attacker_cursor = 0.10
		elif _capture_shot_timer >= 0.32:
			save_name = "05_submission_final_look.png"
	elif _capture_phase >= 5:
		_capture_pilar3 = false
		request_quit()
		return

	if save_name != "":
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, save_name])
		print("CAP3 %s mode=%s/%s pos=%s sub=%s marks=%d" % [
			save_name, ruleset_mode, attire_mode, ground_judge.current_pos,
			ground_judge.sub_id if ground_judge.sub_active else "none", _mat_marks.size()
		])
		_capture_phase += 1
		_capture_shot_timer = 0.0
		_capture_placed_pin = false
		_capture_saving = false


func _start_capture_pilar2() -> void:
	start_match(false, 0, "grappling", "gi", true)
	_banner_remaining = 0.0
	banner_label.visible = false
	sub_banner_label.visible = false
	_capture_phase = 0
	_capture_frame = 0
	_capture_shot_timer = 0.0
	_capture_saving = false
	_capture_placed_pin = false


func _apply_capture_pilar2_inputs() -> void:
	if p1 == null or p2 == null:
		return
	_capture_frame += 1
	if _capture_phase == 0:
		var d: float = p1.torso.global_position.distance_to(p2.torso.global_position)
		if d > 66.0:
			p1.set_input(1.0, 0.0, false, false, false, false, false, false)
			p2.set_input(-0.5, 0.0, false, false, false, false, false, false)
		else:
			p1.set_input(0.0, 0.15, false, false, false, false, false, false)
			p2.set_input(0.0, 0.15, false, false, false, false, false, false)
			if not p1.is_gripping:
				p1.try_grab()
			elif not p1.is_secondary_gripping:
				p1.try_secondary_grab()
			if not p2.is_gripping:
				p2.try_grab()
	elif _capture_phase == 1:
		p1.set_input(0.55, 0.85, false, false, false, false, false, false)
		p2.set_input(0.0, 0.0, false, false, false, false, false, false)
	elif _capture_phase == 2:
		ground_judge.set_submission_input(1, 0.0, 0.0, true, false)
		ground_judge.set_submission_input(2, 0.0, 0.0, false, false)
		p1.set_input(0.0, 0.0, false, false, false, false, false, false)
		p2.set_input(0.0, 0.0, false, false, false, false, false, false)


func _step_capture_pilar2(real_dt: float) -> void:
	if _capture_saving or p1 == null or p2 == null:
		return
	_capture_shot_timer += real_dt
	var save_name: String = ""
	if _capture_phase == 0 and p1.is_gripping and p1.is_secondary_gripping and _capture_shot_timer > 0.7:
		save_name = "01_dual_tether_clinch.png"
	elif _capture_phase == 0 and _capture_shot_timer > 2.2:
		save_name = "01_dual_tether_clinch.png"
	elif _capture_phase == 1:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			p1.release_grip(false)
			p2.release_grip(false)
			p2.place_in_pose(Vector2(24.0, -22.0), PI * 0.5)
			p1.place_in_pose(Vector2(-18.0, -50.0), 1.24)
			ground_judge.mark_takedown_scored(1)
			ground_judge.current_pos = GroundJudge.POS_MOUNT
			p1.ground_role = "top"
			p2.ground_role = "bottom"
			p1.try_grab()
			p1.try_secondary_grab()
		elif _capture_shot_timer >= 0.72:
			save_name = "02_weight_vector_ground.png"
	elif _capture_phase == 2:
		if not ground_judge.sub_active:
			p1.release_grip(false)
			p2.release_grip(false)
			p2.place_in_pose(Vector2(22.0, -22.0), PI * 0.5)
			p1.place_in_pose(Vector2(-8.0, -56.0), 0.78)
			ground_judge.force_start_submission(1, p1, p2, GroundJudge.POS_MOUNT)
			ground_judge.sub_progress = 0.58
			ground_judge.sub_sweet_pos = 0.10
			ground_judge.sub_attacker_cursor = 0.12
		elif _capture_shot_timer >= 0.35:
			save_name = "03_diegetic_submission_arc.png"
	elif _capture_phase >= 3:
		_capture_pilar2 = false
		request_quit()
		return

	if save_name != "":
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, save_name])
		print("CAP2 %s grips=%d/%d sub=%s prog=%.2f wvec=(%.2f,%.2f)" % [
			save_name, p1.get_active_grip_count(), p2.get_active_grip_count(),
			ground_judge.sub_id if ground_judge.sub_active else "none",
			ground_judge.sub_progress, ground_judge.weight_vector_x, ground_judge.weight_magnitude
		])
		_capture_phase += 1
		_capture_shot_timer = 0.0
		_capture_saving = false


func _start_capture_ground_2d() -> void:
	start_match(false, 0, "wrestling", "nogi", true)
	_banner_remaining = 0.0
	banner_label.visible = false
	sub_banner_label.visible = false
	_capture_phase = 0
	_capture_frame = 0
	_capture_shot_timer = 0.0
	_capture_saving = false
	_capture_placed_pin = false


func _apply_capture_inputs() -> void:
	if p1 == null or p2 == null:
		return
	_capture_frame += 1
	if _capture_phase == 0:
		var dist: float = p1.torso.global_position.distance_to(p2.torso.global_position)
		if dist > 118.0:
			p1.set_input(1.0, 0.2, false, false, false, false, false, false)
			p2.set_input(-0.3, 0.0, false, false, false, false, false, false)
		else:
			p1.set_input(1.0, 0.2, false, false, false, _capture_frame % 18 == 0, false, false)
			p2.set_input(0.0, 0.0, false, false, false, false, false, false)
	elif _capture_phase == 1:
		p1.set_input(0.5, 0.0, not p1.is_gripping and _capture_frame % 20 == 0, false, false, false, _capture_frame % 40 == 0, false)
		p2.set_input(-0.4, 0.0, false, false, false, false, false, false)
	elif _capture_phase == 2:
		p1.set_input(0.15, 0.9, not p1.is_gripping and _capture_frame % 20 == 0, false, false, false, false, false)
		p2.set_input(0.0, 0.0, false, false, false, false, false, false)
	elif _capture_phase == 3:
		p1.set_input(0.0, 0.0, false, false, false, false, false, false)
		var do_upa: bool = _capture_shot_timer < 0.05
		p2.set_input(-0.85, 0.0, false, false, false, false, do_upa, true)


func _setup_pilar6_sub_case(phase: int) -> void:
	match phase:
		0:
			start_match(false, 0, "sub_only", "nogi", true)
			p1.facing = 1
			p2.facing = -1
			p2.place_in_pose(Vector2(20.0, -18.0), PI * 0.5)
			p1.place_in_pose(Vector2(18.0, -34.0), 1.22)
			ground_judge.force_start_submission(1, p1, p2, GroundJudge.POS_MOUNT, GroundJudge.SUB_ARM_TRIANGLE)
		1:
			start_match(false, 0, "sub_only", "nogi", true)
			p1.facing = 1
			p2.facing = -1
			p1.place_in_pose(Vector2(-24.0, -26.0), -0.80)
			p2.place_in_pose(Vector2(24.0, -26.0), -1.24)
			ground_judge.force_start_submission(1, p1, p2, GroundJudge.POS_GUARD, GroundJudge.SUB_GUILLOTINE)
		2:
			start_match(false, 0, "sub_only", "nogi", true)
			p1.facing = 1
			p2.facing = 1
			p1.place_in_pose(Vector2(-16.0, -28.0), 0.28)
			p2.place_in_pose(Vector2(10.0, -28.0), 0.42)
			ground_judge.force_start_submission(1, p1, p2, GroundJudge.POS_BACK_CONTROL, GroundJudge.SUB_RNC)
		3:
			start_match(false, 0, "sub_only", "nogi", true)
			p1.facing = 1
			p2.facing = -1
			p2.place_in_pose(Vector2(28.0, -20.0), PI * 0.5)
			p1.place_in_pose(Vector2(-26.0, -28.0), -0.62)
			ground_judge.force_start_submission(1, p1, p2, GroundJudge.POS_MOUNT, GroundJudge.SUB_ARMBAR)
		4:
			start_match(false, 0, "sub_only", "nogi", true)
			p1.facing = 1
			p2.facing = -1
			p2.place_in_pose(Vector2(44.0, -22.0), PI * 0.5)
			p1.place_in_pose(Vector2(-36.0, -34.0), -0.72)
			ground_judge.force_start_submission(1, p1, p2, GroundJudge.POS_GUARD, GroundJudge.SUB_ANKLE_LOCK)
		5:
			start_match(false, 0, "sub_only", "gi", true)
			p1.facing = 1
			p2.facing = -1
			p2.place_in_pose(Vector2(20.0, -18.0), PI * 0.5)
			p1.place_in_pose(Vector2(10.0, -46.0), 0.92)
			ground_judge.force_start_submission(1, p1, p2, GroundJudge.POS_MOUNT, GroundJudge.SUB_COLLAR)
		6:
			_on_submission_completed(1, 2, GroundJudge.SUB_GUILLOTINE)
	if phase < 6:
		_banner_remaining = 0.0
		banner_label.visible = false
		sub_banner_label.visible = false
		p1.stamina = 100.0
		p2.stamina = 100.0
		ground_judge.set_submission_input(1, 0.0, 0.0, true, false)


func _clear_tournament_state() -> void:
	tournament.reset()
	ai.archetype = "balanced"
	_active_tour_round_label = ""
	_active_tour_opp_name = ""
	_active_tour_round_idx = -1
	if p2_name_label != null:
		p2_name_label.text = I18n.t("fighter.blue")
	if vs_p2_name_label != null:
		vs_p2_name_label.text = I18n.t("fighter.blue")
	if btn_rematch != null:
		btn_rematch.text = I18n.t("over.rematch")
	if btn_over_menu != null:
		btn_over_menu.text = I18n.t("over.menu")
	if btn_restart_match != null:
		btn_restart_match.disabled = false
	if _tournament_overlay != null:
		_tournament_overlay.visible = false


func _map_reason_to_method(reason: String) -> String:
	if reason.begins_with("SUMISIÓN"):
		return "Sumisión"
	if reason.begins_with("PIN"):
		return "Pin"
	if reason.begins_with("TECH FALL"):
		return "Tech Fall"
	if reason.begins_with("IPPON"):
		return "Ippon"
	if reason.begins_with("WAZA-ARI"):
		return "Waza-ari"
	return "Puntos"


func _build_tournament_overlay() -> void:
	var hud: CanvasLayer = $HUD as CanvasLayer
	if hud == null:
		return
	var bold_font: Font = UiThemeBuilder.load_font(UiThemeBuilder.FONT_BOLD_PATH)
	_tournament_overlay = Control.new()
	_tournament_overlay.name = "TournamentOverlay"
	_tournament_overlay.visible = false
	_tournament_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tournament_overlay.theme = UiThemeBuilder.get_dojo_theme()
	hud.add_child(_tournament_overlay)

	var dimmer := ColorRect.new()
	dimmer.color = Color(0.03, 0.04, 0.06, 0.88)
	dimmer.set_anchors_preset(Control.PRESET_FULL_RECT)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	_tournament_overlay.add_child(dimmer)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tournament_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(1140.0, 620.0)
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	card.add_child(vb)

	var hdr := HBoxContainer.new()
	vb.add_child(hdr)
	_tour_title_label = Label.new()
	_tour_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tour_title_label.add_theme_font_override("font", bold_font)
	_tour_title_label.add_theme_font_size_override("font_size", 24)
	_tour_title_label.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT)
	hdr.add_child(_tour_title_label)

	_tour_round_label = Label.new()
	_tour_round_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_tour_round_label.add_theme_font_override("font", bold_font)
	_tour_round_label.add_theme_font_size_override("font_size", 16)
	_tour_round_label.add_theme_color_override("font_color", UiThemeBuilder.WASHI)
	hdr.add_child(_tour_round_label)

	vb.add_child(HSeparator.new())

	_tour_status_label = Label.new()
	_tour_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tour_status_label.add_theme_font_override("font", bold_font)
	_tour_status_label.add_theme_font_size_override("font_size", 15)
	_tour_status_label.add_theme_color_override("font_color", UiThemeBuilder.GOLD)
	vb.add_child(_tour_status_label)

	_tour_bracket_row = HBoxContainer.new()
	_tour_bracket_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tour_bracket_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_tour_bracket_row.add_theme_constant_override("separation", 18)
	vb.add_child(_tour_bracket_row)

	_tour_history_row = HBoxContainer.new()
	_tour_history_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_tour_history_row.add_theme_constant_override("separation", 10)
	_tour_history_row.visible = false
	vb.add_child(_tour_history_row)

	vb.add_child(HSeparator.new())

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 16)
	vb.add_child(footer)

	_btn_tour_exit = Button.new()
	_btn_tour_exit.custom_minimum_size = Vector2(230.0, 46.0)
	_btn_tour_exit.text = "ABANDONAR TORNEO"
	_btn_tour_exit.pressed.connect(return_to_title)
	_wire_button_fx(_btn_tour_exit, "back")
	footer.add_child(_btn_tour_exit)

	_btn_tour_primary = Button.new()
	_btn_tour_primary.custom_minimum_size = Vector2(280.0, 46.0)
	_btn_tour_primary.text = "PELEAR RONDA"
	UiThemeBuilder.apply_primary_button(_btn_tour_primary)
	_btn_tour_primary.pressed.connect(_on_tour_primary_pressed)
	_wire_button_fx(_btn_tour_primary, "confirm")
	footer.add_child(_btn_tour_primary)

	_btn_tour_exit.focus_neighbor_right = _btn_tour_primary.get_path()
	_btn_tour_primary.focus_neighbor_left = _btn_tour_exit.get_path()


func _on_tour_primary_pressed() -> void:
	if tournament.state == "bracket":
		start_next_tournament_match(false)
	elif tournament.state == "champion" or tournament.state == "eliminated":
		start_tournament(tournament.size, tournament.ruleset_mode, tournament.attire_mode, tournament.base_belt)


func start_tournament(p_size: int, p_ruleset: String, p_attire: String, p_base_belt: int, seed_val: int = 0) -> void:
	stop_title_demo()
	practice_free_active = false
	tutorial.stop()
	ai.practice_mode = ""
	ai.practice_drill = ""
	ai.archetype = "balanced"
	_active_tour_round_label = ""
	_active_tour_opp_name = ""
	ruleset_mode = p_ruleset if p_ruleset in ["judo", "sub_only", "grappling", "wrestling"] else "judo"
	attire_mode = "nogi" if (ruleset_mode == "wrestling" or p_attire == "nogi") else "gi"
	vs_ai = true
	ai_difficulty = clampi(p_base_belt, 0, 3)
	tournament.start_tournament(p_size, ruleset_mode, attire_mode, ai_difficulty, seed_val)
	open_tournament_overlay()


func open_tournament_overlay() -> void:
	_hide_title_context_ui()
	match_state = "tournament"
	if menu_fx_overlay != null:
		menu_fx_overlay.clear_ribbon()
		menu_fx_overlay.play_diagonal_wipe(0.28)
	title_screen.visible = false
	setup_screen.visible = false
	vs_screen.visible = false
	options_screen.visible = false
	guide_overlay.visible = false
	pause_overlay.visible = false
	over_overlay.visible = false
	top_bar.visible = false
	ground_hud.visible = false
	action_dock.visible = false
	controls_bar.visible = false
	banner_label.visible = false
	sub_banner_label.visible = false
	_refresh_tournament_overlay()
	_fade_in_screen(_tournament_overlay)
	if _btn_tour_primary != null:
		_btn_tour_primary.grab_focus()


func _make_tour_fighter_row(f: Dictionary, is_winner: bool, is_loser: bool, bold_font: Font, show_p1_energy: bool = false, belt_override: int = -1) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var pip := ColorRect.new()
	pip.custom_minimum_size = Vector2(7.0, 20.0)
	if f.is_empty():
		pip.color = Color(0.28, 0.32, 0.40, 0.45)
	else:
		var b_idx: int = belt_override if belt_override >= 0 else int(f.get("belt_level", 0))
		pip.color = BELT_COLORS[clampi(b_idx, 0, 3)]
	row.add_child(pip)

	var name_l := Label.new()
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.clip_text = true
	name_l.add_theme_font_override("font", bold_font)
	name_l.add_theme_font_size_override("font_size", 13)
	if f.is_empty():
		name_l.text = I18n.t("tour.tbd")
		name_l.add_theme_color_override("font_color", UiThemeBuilder.MUTED)
	else:
		var is_p1: bool = bool(f.get("is_player", false))
		var nm: String = I18n.t("fighter.you") if is_p1 else str(f.get("name", ""))
		if is_winner:
			nm = "★ " + nm
		name_l.text = nm
		if is_p1:
			name_l.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT if not is_loser else UiThemeBuilder.CRIMSON_HOVER)
		elif is_loser:
			name_l.add_theme_color_override("font_color", Color(0.55, 0.59, 0.67, 0.65))
		else:
			name_l.add_theme_color_override("font_color", UiThemeBuilder.WASHI)
	row.add_child(name_l)

	var arch_l := Label.new()
	arch_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	arch_l.add_theme_font_size_override("font_size", 11)
	if f.is_empty():
		arch_l.text = ""
	elif bool(f.get("is_player", false)):
		arch_l.text = ("E:%d%%" % int(round(tournament.p1_stamina_carry * 100.0))) if show_p1_energy else ""
		arch_l.add_theme_color_override("font_color", UiThemeBuilder.GOLD)
	else:
		arch_l.text = TournamentManager.get_archetype_label(str(f.get("archetype", "balanced")))
		arch_l.add_theme_color_override("font_color", Color(0.65, 0.70, 0.79, 0.78 if not is_loser else 0.42))
	row.add_child(arch_l)
	return row


func _clear_container_children(container: Node) -> void:
	if container == null:
		return
	for ch: Node in container.get_children():
		container.remove_child(ch)
		ch.queue_free()


func _loc_tour_round_label(raw_round: String, short_form: bool = true) -> String:
	var up: String = raw_round.to_upper()
	if "CUARTOS" in up or "QUARTER" in up or up == "QF":
		return I18n.t("tour.qf_short" if short_form else "tour.qf")
	if "SEMI" in up:
		return I18n.t("tour.sf_short" if short_form else "tour.sf")
	return I18n.t("tour.final_short" if short_form else "tour.final")


func _refresh_tournament_overlay() -> void:
	if _tournament_overlay == null:
		return
	var bold_font: Font = UiThemeBuilder.load_font(UiThemeBuilder.FONT_BOLD_PATH)
	var rule_tag: String = get_mode_display_label(tournament.ruleset_mode)
	var att_tag: String = I18n.t("common.nogi") if tournament.attire_mode == "nogi" else I18n.t("common.gi")
	_tour_title_label.text = I18n.t("tour.title", [tournament.size])
	_tour_round_label.text = "%s · %s · %s" % [
		tournament.get_round_title() if tournament.state == "bracket" else (I18n.t("tour.champion_tag") if tournament.state == "champion" else I18n.t("tour.finished_tag")),
		rule_tag,
		att_tag,
	]

	if tournament.state == "champion":
		_tour_status_label.text = I18n.t("tour.status_champion", [progression.tournaments_won])
		_tour_status_label.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT)
		_btn_tour_primary.text = I18n.t("tour.btn_new")
		_btn_tour_exit.text = I18n.t("tour.btn_menu")
	elif tournament.state == "eliminated":
		var hist_e: Array[Dictionary] = tournament.get_p1_history()
		var elim_r: String = _loc_tour_round_label(str(hist_e.back().get("round", "")), false) if not hist_e.is_empty() else I18n.t("tour.elim_fallback")
		var elim_m: String = TournamentManager.get_method_label(str(hist_e.back().get("method", ""))) if not hist_e.is_empty() else ""
		_tour_status_label.text = I18n.t("tour.status_eliminated", [elim_r, elim_m])
		_tour_status_label.add_theme_color_override("font_color", UiThemeBuilder.CRIMSON_HOVER)
		_btn_tour_primary.text = I18n.t("tour.btn_new")
		_btn_tour_exit.text = I18n.t("tour.btn_menu")
	else:
		var opp: Dictionary = tournament.get_current_opponent()
		var opp_belt: int = tournament.get_current_opponent_belt()
		var opp_nm: String = str(opp.get("name", "Rival"))
		var opp_arch: String = TournamentManager.get_archetype_label(str(opp.get("archetype", "balanced")))
		var belt_nm: String = I18n.t("belt.%d" % opp_belt).to_upper()
		_tour_status_label.text = I18n.t("tour.status_next", [
			opp_nm,
			opp_arch,
			belt_nm,
			int(round(tournament.p1_stamina_carry * 100.0)),
		])
		_tour_status_label.add_theme_color_override("font_color", UiThemeBuilder.GOLD)
		_btn_tour_primary.text = I18n.t("tour.btn_fight", [tournament.get_round_short_label()])
		_btn_tour_exit.text = I18n.t("tour.btn_leave")

	_clear_container_children(_tour_bracket_row)
	for r_idx in range(tournament.rounds.size()):
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 10)
		_tour_bracket_row.add_child(col)

		var col_hdr := Label.new()
		col_hdr.text = tournament.get_round_title(r_idx)
		col_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col_hdr.add_theme_font_override("font", bold_font)
		col_hdr.add_theme_font_size_override("font_size", 14)
		col_hdr.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT if (tournament.state == "bracket" and r_idx == tournament.current_round_idx) else UiThemeBuilder.MUTED)
		col.add_child(col_hdr)

		var r_matches: Array = tournament.rounds[r_idx]
		for m: Dictionary in r_matches:
			var played: bool = bool(m.get("played", false))
			var is_p1_m: bool = bool(m.get("is_p1_match", false))
			var is_active_p1: bool = (tournament.state == "bracket" and r_idx == tournament.current_round_idx and is_p1_m and not played)
			var m_card := PanelContainer.new()
			var bg_c: Color = Color(0.18, 0.145, 0.07, 0.96) if is_active_p1 else (Color(0.10, 0.125, 0.175, 0.94) if is_p1_m else Color(0.075, 0.095, 0.135, 0.88))
			var bd_c: Color = UiThemeBuilder.GOLD_BRIGHT if is_active_p1 else (UiThemeBuilder.GOLD if is_p1_m else Color(0.32, 0.37, 0.48, 0.52))
			var sb := StyleBoxFlat.new()
			sb.bg_color = bg_c
			sb.border_color = bd_c
			sb.border_width_left = 4 if is_p1_m else 2
			sb.border_width_top = 1
			sb.border_width_right = 1
			sb.border_width_bottom = 2
			sb.corner_radius_top_left = 4
			sb.corner_radius_top_right = 4
			sb.corner_radius_bottom_right = 4
			sb.corner_radius_bottom_left = 4
			sb.content_margin_left = 10.0
			sb.content_margin_top = 7.0
			sb.content_margin_right = 10.0
			sb.content_margin_bottom = 7.0
			m_card.add_theme_stylebox_override("panel", sb)
			col.add_child(m_card)

			var mvb := VBoxContainer.new()
			mvb.add_theme_constant_override("separation", 4)
			m_card.add_child(mvb)

			var fa: Dictionary = m["a"]
			var fb: Dictionary = m["b"]
			var wid: int = int(m.get("winner_id", -1))
			var a_win: bool = played and not fa.is_empty() and int(fa.get("id", -2)) == wid
			var b_win: bool = played and not fb.is_empty() and int(fb.get("id", -2)) == wid
			var a_belt_ov: int = tournament.get_current_opponent_belt() if (is_active_p1 and not fa.is_empty() and not bool(fa.get("is_player", false))) else -1
			var b_belt_ov: int = tournament.get_current_opponent_belt() if (is_active_p1 and not fb.is_empty() and not bool(fb.get("is_player", false))) else -1
			mvb.add_child(_make_tour_fighter_row(fa, a_win, played and not a_win, bold_font, is_active_p1, a_belt_ov))
			mvb.add_child(_make_tour_fighter_row(fb, b_win, played and not b_win, bold_font, is_active_p1, b_belt_ov))

			var foot_l := Label.new()
			foot_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			foot_l.add_theme_font_size_override("font_size", 11)
			if played:
				var w_disp: String = I18n.t("fighter.you") if wid == 0 else str(m.get("winner_name", ""))
				foot_l.text = I18n.t("tour.winner_line", [w_disp, TournamentManager.get_method_label(str(m.get("method", "")))])
				foot_l.add_theme_color_override("font_color", Color("72C79A") if (is_p1_m and wid == 0) else UiThemeBuilder.MUTED)
			elif is_active_p1:
				foot_l.text = I18n.t("tour.next_match")
				foot_l.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT)
			else:
				foot_l.text = I18n.t("tour.waiting")
				foot_l.add_theme_color_override("font_color", Color(0.45, 0.50, 0.60, 0.68))
			mvb.add_child(foot_l)

	_clear_container_children(_tour_history_row)
	var hist: Array[Dictionary] = tournament.get_p1_history()
	_tour_history_row.visible = not hist.is_empty()
	for entry: Dictionary in hist:
		var badge := PanelContainer.new()
		var ok_e: bool = bool(entry.get("won", false))
		var bsb := StyleBoxFlat.new()
		bsb.bg_color = Color(0.10, 0.19, 0.14, 0.90) if ok_e else Color(0.22, 0.09, 0.09, 0.90)
		bsb.border_color = Color("72C79A") if ok_e else UiThemeBuilder.CRIMSON_HOVER
		bsb.border_width_left = 3
		bsb.border_width_bottom = 1
		bsb.corner_radius_top_left = 3
		bsb.corner_radius_top_right = 3
		bsb.corner_radius_bottom_right = 3
		bsb.corner_radius_bottom_left = 3
		bsb.content_margin_left = 10.0
		bsb.content_margin_top = 4.0
		bsb.content_margin_right = 10.0
		bsb.content_margin_bottom = 4.0
		badge.add_theme_stylebox_override("panel", bsb)
		var bl := Label.new()
		bl.add_theme_font_override("font", bold_font)
		bl.add_theme_font_size_override("font_size", 12)
		bl.text = "%s: %s vs %s (%s)" % [
			_loc_tour_round_label(str(entry.get("round", "")), true),
			"✓" if ok_e else "✕",
			str(entry.get("opponent", "")),
			TournamentManager.get_method_label(str(entry.get("method", ""))),
		]
		bl.add_theme_color_override("font_color", Color("D7F5E3") if ok_e else Color("F7C6C2"))
		badge.add_child(bl)
		_tour_history_row.add_child(badge)


func start_next_tournament_match(skip_vs: bool = false) -> void:
	if tournament.state != "bracket":
		return
	var opp: Dictionary = tournament.get_current_opponent()
	if opp.is_empty():
		return
	var opp_belt: int = tournament.get_current_opponent_belt()
	vs_ai = true
	ruleset_mode = tournament.ruleset_mode
	attire_mode = tournament.attire_mode
	ai_difficulty = opp_belt
	ai.set_difficulty(opp_belt)
	ai.archetype = str(opp.get("archetype", "balanced"))
	_active_tour_round_idx = tournament.current_round_idx
	_active_tour_round_label = tournament.get_round_short_label()
	_active_tour_opp_name = str(opp.get("name", I18n.t("fighter.blue"))).to_upper()
	p2_name_label.text = _active_tour_opp_name
	vs_p2_name_label.text = _active_tour_opp_name
	tournament.begin_current_p1_match()
	if skip_vs:
		start_match(true, opp_belt, ruleset_mode, attire_mode, false, true)
	else:
		open_vs_screen()


func _set_node_text(path: String, text: String) -> void:
	var n: Node = get_node_or_null(path)
	if n == null:
		return
	if n is Label:
		(n as Label).text = text
	elif n is Button:
		(n as Button).text = text
	elif n is CheckButton:
		(n as CheckButton).text = text


func _on_toggle_language() -> void:
	settings.cycle_language()
	settings.save_settings()
	apply_localization()
	sound_fx.play_ui_confirm()


func apply_localization() -> void:
	I18n.set_locale(settings.language)
	# TitleScreen
	_set_node_text("HUD/TitleScreen/LeftRail/VBox/SubtitleLabel", I18n.t("title.subtitle"))
	if update_manager != null:
		version_label.text = I18n.t("title.version_suffix", [update_manager.get_effective_version_label()])
	_set_node_text("HUD/TitleScreen/LeftRail/VBox/Buttons/PlayBtn", I18n.t("title.play"))
	_set_node_text("HUD/TitleScreen/LeftRail/VBox/Buttons/CareerBtn", I18n.t("title.career"))
	btn_career.tooltip_text = I18n.t("title.career_tip")
	_set_node_text("HUD/TitleScreen/LeftRail/VBox/Buttons/CareerBtn/SoonBadge", I18n.t("common.soon"))
	_set_node_text("HUD/TitleScreen/LeftRail/VBox/Buttons/PracticeBtn", I18n.t("title.practice"))
	_set_node_text("HUD/TitleScreen/LeftRail/VBox/Buttons/TitleWardrobeBtn", I18n.t("title.wardrobe"))
	_set_node_text("HUD/TitleScreen/LeftRail/VBox/Buttons/TitleAchBtn", I18n.t("title.achievements"))
	_set_node_text("HUD/TitleScreen/LeftRail/VBox/Buttons/TitleOptionsBtn", I18n.t("title.options"))
	_set_node_text("HUD/TitleScreen/LeftRail/VBox/Buttons/QuitBtn", I18n.t("title.quit"))
	_set_node_text("HUD/TitleScreen/LeftRail/VBox/FooterRow/ReportIssueBtn", I18n.t("title.report_issue"))
	_set_node_text("HUD/TitleScreen/LeftRail/VBox/FooterRow/LangPillBtn", I18n.t("title.lang_pill"))
	_set_node_text("HUD/TitleScreen/RecordsCard/VBox/HeaderRow/RecordsTitle", I18n.t("title.records_title"))
	_set_node_text("HUD/TitleScreen/RecordsCard/VBox/RecordsHint", I18n.t("title.records_hint"))
	btn_records_open.tooltip_text = I18n.t("title.records_tip")
	_set_node_text("HUD/TitleScreen/TitleGuideBtn", I18n.t("title.guide"))
	_on_update_state_changed(_last_update_state, _last_update_msg, _last_update_prog)
	_refresh_records_card()

	# SetupScreen & VsScreen
	_set_node_text("HUD/SetupScreen/Panel/VBox/HeaderLabel", I18n.t("setup.header"))
	_set_node_text("HUD/SetupScreen/Panel/VBox/ModeHeading", I18n.t("setup.discipline"))
	_set_node_text("HUD/SetupScreen/Panel/VBox/SubRuleRow/SubRuleLabel", I18n.t("setup.rules"))
	_set_node_text("HUD/SetupScreen/Panel/VBox/SubRuleRow/RuleClassic", I18n.t("mode.classic_setup"))
	_set_node_text("HUD/SetupScreen/Panel/VBox/SubRuleRow/RuleSubOnly", I18n.t("mode.sub_only_short"))
	_set_node_text("HUD/SetupScreen/Panel/VBox/AttireHeading", I18n.t("setup.attire"))
	_set_node_text("HUD/SetupScreen/Panel/VBox/AttireRow/AttireGi", I18n.t("common.gi_kimono"))
	_set_node_text("HUD/SetupScreen/Panel/VBox/CosmeticHeading", I18n.t("setup.style_p1"))
	_set_node_text("HUD/SetupScreen/Panel/VBox/RivalHeading", I18n.t("setup.rival"))
	_set_node_text("HUD/SetupScreen/Panel/VBox/ModeRow/ModeVSAI", I18n.t("setup.vs_ai"))
	_set_node_text("HUD/SetupScreen/Panel/VBox/ModeRow/Mode2P", I18n.t("setup.2p"))
	_set_node_text("HUD/SetupScreen/Panel/VBox/ModeRow/ModeTournament", I18n.t("setup.tournament"))
	_set_node_text("HUD/SetupScreen/Panel/VBox/TournamentSection/TourHeading", I18n.t("setup.tour_size"))
	_set_node_text("HUD/SetupScreen/Panel/VBox/TournamentSection/TourRow/TourSize4", I18n.t("setup.tour_4"))
	_set_node_text("HUD/SetupScreen/Panel/VBox/TournamentSection/TourRow/TourSize8", I18n.t("setup.tour_8"))
	_set_node_text("HUD/SetupScreen/Panel/VBox/DiffSection/DiffHeading", I18n.t("setup.ai_level"))
	_set_node_text("HUD/SetupScreen/Panel/VBox/FooterRow/SetupBackBtn", I18n.t("common.back"))
	_build_mode_cards()
	_refresh_setup_buttons()
	if vs_p1_name_label != null:
		vs_p1_name_label.text = I18n.t("fighter.white")
	if vs_p2_name_label != null and _active_tour_opp_name == "":
		vs_p2_name_label.text = I18n.t("fighter.blue")
	_set_node_text("HUD/VsScreen/Center/VBox/VsSkipHint", I18n.t("vs.skip_hint"))

	# OptionsScreen
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/OptTitle", I18n.t("opt.title"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/TabRow/TabVideoBtn", I18n.t("opt.tab_video"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/TabRow/TabAudioBtn", I18n.t("opt.tab_audio"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/TabRow/TabControlsBtn", I18n.t("opt.tab_controls"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/VideoPane/LanguageBtn", I18n.t("opt.lang_btn"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/VideoPane/FullscreenToggle", I18n.t("opt.fullscreen"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/VideoPane/ResRow/Lbl", I18n.t("opt.resolution"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/VideoPane/FpsRow/Lbl", I18n.t("opt.fps_limit"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/VideoPane/FpsRow/Fps0", I18n.t("opt.fps_unlimited"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/VideoPane/BrightnessRow/Lbl", I18n.t("opt.brightness"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/VideoPane/ParticleRow/Lbl", I18n.t("opt.particles"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/VideoPane/ParticleRow/Part0", I18n.t("opt.part_0"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/VideoPane/ParticleRow/Part1", I18n.t("opt.part_1"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/VideoPane/ParticleRow/Part2", I18n.t("opt.part_2"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/VideoPane/ParticleRow/Part3", I18n.t("opt.part_3"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/VideoPane/TogglesRow/ShowFpsToggle", I18n.t("opt.show_fps"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/VideoPane/TogglesRow/SkipIntroToggle", I18n.t("opt.skip_intro"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/VideoPane/MiscTogglesRow/DockToggle", I18n.t("opt.show_dock"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/VideoPane/MiscTogglesRow/TitleDemoToggle", I18n.t("opt.title_demo"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/AudioPane/MasterRow/Lbl", I18n.t("opt.master"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/AudioPane/MusicRow/Lbl", I18n.t("opt.music"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/AudioPane/SfxRow/Lbl", I18n.t("opt.sfx"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/AudioPane/UiRow/Lbl", I18n.t("opt.ui"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/AudioPane/MuteToggle", I18n.t("opt.mute"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/AudioPane/AudioNote", I18n.t("opt.audio_note"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/ControlsPane/CtrlRow/CtrlMouseBtn", I18n.t("opt.ctrl_mouse"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/ControlsPane/CtrlRow/CtrlKbBtn", I18n.t("opt.ctrl_kb"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/ControlsPane/BindStatusLabel", I18n.t("opt.bind_hint"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/ControlsPane/ResetBindsBtn", I18n.t("opt.reset_binds"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/OptFooter/OptResetBtn", I18n.t("opt.reset_all"))
	_set_node_text("HUD/OptionsScreen/Center/Card/VBox/OptFooter/OptBackBtn", I18n.t("common.back_plain"))
	for slot_k: String in _keybind_labels.keys():
		var kl_n: Label = _keybind_labels[slot_k] as Label
		if kl_n != null and is_instance_valid(kl_n):
			kl_n.text = I18n.t("key." + slot_k)
	_sync_options_ui()

	# PauseOverlay
	_set_node_text("HUD/PauseOverlay/Center/PauseCard/Cols/LeftActions/PauseTitle", I18n.t("pause.title"))
	_set_node_text("HUD/PauseOverlay/Center/PauseCard/Cols/LeftActions/ResumeBtn", I18n.t("pause.resume"))
	_set_node_text("HUD/PauseOverlay/Center/PauseCard/Cols/LeftActions/RestartMatchBtn", I18n.t("pause.restart"))
	_set_node_text("HUD/PauseOverlay/Center/PauseCard/Cols/LeftActions/PauseOptionsBtn", I18n.t("pause.options"))
	_set_node_text("HUD/PauseOverlay/Center/PauseCard/Cols/LeftActions/PauseGuideBtn", I18n.t("pause.guide"))
	_set_node_text("HUD/PauseOverlay/Center/PauseCard/Cols/LeftActions/MenuBtn", I18n.t("pause.menu"))
	_set_node_text("HUD/PauseOverlay/Center/PauseCard/Cols/RightTech/TechTitle", I18n.t("pause.tech_title"))
	_set_node_text("HUD/PauseOverlay/Center/PauseCard/Cols/RightTech/PracticePauseSection/DummyLbl", I18n.t("pause.dummy_lbl"))
	_set_node_text("HUD/PauseOverlay/Center/PauseCard/Cols/RightTech/PracticePauseSection/DummyRow/DummyIdleBtn", I18n.t("practice.dummy_idle"))
	_set_node_text("HUD/PauseOverlay/Center/PauseCard/Cols/RightTech/PracticePauseSection/DummyRow/DummyDefBtn", I18n.t("practice.dummy_def"))
	_set_node_text("HUD/PauseOverlay/Center/PauseCard/Cols/RightTech/PracticePauseSection/DummyRow/DummySparBtn", I18n.t("practice.dummy_spar"))
	_set_node_text("HUD/PauseOverlay/Center/PauseCard/Cols/RightTech/PracticePauseSection/AttRow/LiveGiBtn", I18n.t("common.gi"))
	_rebuild_pause_tech_list()

	# MatchOver & Stats card
	if _stats_hdr_h1 != null:
		_stats_hdr_h1.text = I18n.t("fighter.white_p1")
	if _stats_hdr_hm != null:
		_stats_hdr_hm.text = I18n.t("stats.header")
	if _stats_hdr_h2 != null:
		_stats_hdr_h2.text = I18n.t("fighter.blue_p2")
	if tournament.state == "inactive":
		btn_rematch.text = I18n.t("over.rematch")
		btn_over_menu.text = I18n.t("over.menu")
	_refresh_match_stats_card()

	# GuideOverlay
	_set_node_text("HUD/GuideOverlay/Center/GuideCard/VBox/GuideTitle", I18n.t("guide.title"))
	_set_node_text("HUD/GuideOverlay/Center/GuideCard/VBox/GuideTabRow/GTabControls", I18n.t("guide.tab_controls"))
	_set_node_text("HUD/GuideOverlay/Center/GuideCard/VBox/GuideTabRow/GTabThrows", I18n.t("guide.tab_throws"))
	_set_node_text("HUD/GuideOverlay/Center/GuideCard/VBox/GuideTabRow/GTabGround", I18n.t("guide.tab_ground"))
	_set_node_text("HUD/GuideOverlay/Center/GuideCard/VBox/GuideTabRow/GTabSubs", I18n.t("guide.tab_subs"))
	_set_node_text("HUD/GuideOverlay/Center/GuideCard/VBox/ControlsPane/Cols/StandCol/StandTitle", I18n.t("guide.stand_title"))
	_set_node_text("HUD/GuideOverlay/Center/GuideCard/VBox/ControlsPane/Cols/GroundCol/GroundTitle", I18n.t("guide.ground_title"))
	_set_node_text("HUD/GuideOverlay/Center/GuideCard/VBox/ControlsPane/P2Footer", I18n.t("guide.p2_footer"))
	_set_node_text("HUD/GuideOverlay/Center/GuideCard/VBox/CloseGuideBtn", I18n.t("common.back_plain"))
	_build_visual_guide()
	if guide_overlay.visible:
		_refresh_guide_tech_detail(_guide_selected_tech)

	# Practice, Drills & Tutorial
	_set_node_text("HUD/PracticeOverlay/Center/Card/VBox/Title", I18n.t("practice.title"))
	_set_node_text("HUD/PracticeOverlay/Center/Card/VBox/Cols/TutorialCard/VBox/TutTitle", I18n.t("practice.tut_title"))
	_set_node_text("HUD/PracticeOverlay/Center/Card/VBox/Cols/TutorialCard/VBox/TutDesc", I18n.t("practice.tut_desc"))
	_set_node_text("HUD/PracticeOverlay/Center/Card/VBox/Cols/TutorialCard/VBox/StartTutorialBtn", I18n.t("practice.start_tut"))
	_set_node_text("HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeTitle", I18n.t("practice.free_title"))
	_set_node_text("HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeDesc", I18n.t("practice.free_desc"))
	_set_node_text("HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeModeRow/FModeGrap", I18n.t("mode.full_grappling"))
	_set_node_text("HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeSubRuleRow/FModeClassic", I18n.t("mode.classic_short"))
	_set_node_text("HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeSubRuleRow/FModeSub", I18n.t("mode.sub_only_short"))
	_set_node_text("HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeAttRow/FAttGi", I18n.t("common.gi"))
	_set_node_text("HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeDummyRow/FDummyIdle", I18n.t("practice.dummy_idle"))
	_set_node_text("HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeDummyRow/FDummyDef", I18n.t("practice.dummy_def"))
	_set_node_text("HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/FreeDummyRow/FDummySpar", I18n.t("practice.dummy_spar"))
	_set_node_text("HUD/PracticeOverlay/Center/Card/VBox/Cols/FreeCard/VBox/StartFreeBtn", I18n.t("practice.start_free"))
	_set_node_text("HUD/PracticeOverlay/Center/Card/VBox/PracticeBackBtn", I18n.t("common.back"))
	if _free_drill_heading != null:
		_free_drill_heading.text = I18n.t("practice.drill_heading")
	if _pause_drill_heading != null:
		_pause_drill_heading.text = I18n.t("practice.drill_heading")
	for did_l: String in DRILL_ORDER:
		var fb_l: Button = _free_drill_buttons.get(did_l, null) as Button
		if fb_l != null:
			fb_l.text = I18n.t("drill." + did_l)
		var pb_l: Button = _pause_drill_buttons.get(did_l, null) as Button
		if pb_l != null:
			pb_l.text = I18n.t("drill." + did_l)
	_refresh_practice_buttons()
	_update_drill_pill()
	_set_node_text("HUD/TutorialBanner/Card/VBox/Header/SkipBtn", I18n.t("practice.skip_step"))
	_set_node_text("HUD/TutorialBanner/Card/VBox/Header/ExitBtn", I18n.t("common.exit"))
	if tutorial.active:
		_refresh_tutorial_banner()
	_set_node_text("HUD/TutorialDoneOverlay/Center/Card/VBox/DoneTitle", I18n.t("practice.done_title"))
	_set_node_text("HUD/TutorialDoneOverlay/Center/Card/VBox/DoneSub", I18n.t("practice.done_sub"))
	_set_node_text("HUD/TutorialDoneOverlay/Center/Card/VBox/GoCombatBtn", I18n.t("practice.go_combat"))
	_set_node_text("HUD/TutorialDoneOverlay/Center/Card/VBox/GoFreeBtn", I18n.t("practice.go_free"))

	# Achievements, Wardrobe, Records & Tournament
	_set_node_text("HUD/AchievementsOverlay/Center/Card/VBox/AchTitle", I18n.t("ach.title"))
	_set_node_text("HUD/AchievementsOverlay/Center/Card/VBox/AchCloseBtn", I18n.t("common.back_plain"))
	_set_node_text("HUD/AchievementToast/VBox/ToastTag", I18n.t("ach.toast_tag"))
	_rebuild_achievements_grid()

	_set_node_text("HUD/WardrobeScreen/Panel/VBox/HeaderLabel", I18n.t("ward.title"))
	_set_node_text("HUD/WardrobeScreen/Panel/VBox/PreviewHeading", I18n.t("ward.preview_heading"))
	_set_node_text("HUD/WardrobeScreen/Panel/VBox/PreviewRow/PrevGiBtn", I18n.t("common.gi_kimono"))
	_set_node_text("HUD/WardrobeScreen/Panel/VBox/PreviewRow/PrevNoGiBtn", I18n.t("common.nogi"))
	_set_node_text("HUD/WardrobeScreen/Panel/VBox/PreviewRow/PrevSingletBtn", I18n.t("common.singlet"))
	_set_node_text("HUD/WardrobeScreen/Panel/VBox/BeltHeading", I18n.t("ward.belt_heading"))
	_set_node_text("HUD/WardrobeScreen/Panel/VBox/StyleHeading", I18n.t("ward.style_heading"))
	_set_node_text("HUD/WardrobeScreen/Panel/VBox/ThemeHeading", I18n.t("ward.theme_heading"))
	_set_node_text("HUD/WardrobeScreen/Panel/VBox/WardBackBtn", I18n.t("common.back"))
	_refresh_wardrobe_ui()

	_set_node_text("HUD/RecordsOverlay/Center/Card/VBox/RecTitle", I18n.t("rec.title"))
	_set_node_text("HUD/RecordsOverlay/Center/Card/VBox/Cols/LeftCol/DiscHeading", I18n.t("rec.disc_heading"))
	_set_node_text("HUD/RecordsOverlay/Center/Card/VBox/Cols/LeftCol/FinishHeading", I18n.t("rec.finish_heading"))
	_set_node_text("HUD/RecordsOverlay/Center/Card/VBox/Cols/RightCol/HistHeading", I18n.t("rec.hist_heading"))
	_set_node_text("HUD/RecordsOverlay/Center/Card/VBox/Footer/RecResetBtn", I18n.t("rec.reset_confirm") if _reset_confirm_armed else I18n.t("rec.reset"))
	_set_node_text("HUD/RecordsOverlay/Center/Card/VBox/Footer/RecCloseBtn", I18n.t("common.back_plain"))
	_rebuild_records_modal()

	if tournament.state != "inactive":
		_refresh_tournament_overlay()

	# Live combat HUD & ActionDock
	if _focus_hint_label != null:
		_focus_hint_label.text = I18n.t("hud.focus_hint")
	_refresh_intro_prompt_text()
	_refresh_vs_skip_text()
	_refresh_wardrobe_new_badge()
	_refresh_title_shortcut_strip()
	if _title_context_card != null and match_state == "title" and not _title_intro_active:
		_update_title_context_card(_title_ctx_slot, false)
	_refresh_controls_guide_label()
	_last_dock_sig = ""
	_update_hud()


func _has_any_capture_arg(uargs: PackedStringArray) -> bool:
	for a: String in uargs:
		if a.begins_with("--capture-"):
			return true
	return false


func _build_title_pro_ux() -> void:
	if title_screen == null:
		return
	var bold_font: Font = UiThemeBuilder.load_font(UiThemeBuilder.FONT_BOLD_PATH)

	# 1) RecordsCard compact next-unlock progress bar
	var rec_vbox: VBoxContainer = $HUD/TitleScreen/RecordsCard/VBox as VBoxContainer
	if rec_vbox != null:
		_records_next_label = Label.new()
		_records_next_label.name = "RecordsNextLabel"
		_records_next_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_records_next_label.add_theme_font_override("font", bold_font)
		_records_next_label.add_theme_font_size_override("font_size", 11)
		_records_next_label.add_theme_color_override("font_color", UiThemeBuilder.GOLD)
		var rec_track := ColorRect.new()
		rec_track.name = "RecordsProgTrack"
		rec_track.custom_minimum_size = Vector2(0.0, 5.0)
		rec_track.color = Color(0.06, 0.08, 0.11, 0.96)
		rec_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_records_prog_fill = ColorRect.new()
		_records_prog_fill.name = "Fill"
		_records_prog_fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
		_records_prog_fill.offset_right = 0.0
		_records_prog_fill.color = UiThemeBuilder.GOLD_BRIGHT
		_records_prog_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rec_track.add_child(_records_prog_fill)
		var hint_node: Node = rec_vbox.get_node_or_null("RecordsHint")
		var ins_idx: int = hint_node.get_index() if hint_node != null else rec_vbox.get_child_count()
		rec_vbox.add_child(_records_next_label)
		rec_vbox.move_child(_records_next_label, ins_idx)
		rec_vbox.add_child(rec_track)
		rec_vbox.move_child(rec_track, ins_idx + 1)

	# 2) Wardrobe NEW badge inside Wardrobe button (mirrors SoonBadge on Career)
	_wardrobe_new_badge = Label.new()
	_wardrobe_new_badge.name = "NewBadge"
	_wardrobe_new_badge.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	_wardrobe_new_badge.offset_left = -76.0
	_wardrobe_new_badge.offset_right = -10.0
	_wardrobe_new_badge.offset_top = -10.0
	_wardrobe_new_badge.offset_bottom = 10.0
	_wardrobe_new_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_wardrobe_new_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_wardrobe_new_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wardrobe_new_badge.add_theme_font_override("font", bold_font)
	_wardrobe_new_badge.add_theme_font_size_override("font_size", 11)
	_wardrobe_new_badge.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT)
	_wardrobe_new_badge.visible = false
	btn_title_wardrobe.add_child(_wardrobe_new_badge)

	# 3) Sliding golden indicator bar on LeftRail
	_left_rail_gold_bar = ColorRect.new()
	_left_rail_gold_bar.name = "LeftRailGoldBar"
	_left_rail_gold_bar.color = UiThemeBuilder.GOLD_BRIGHT
	_left_rail_gold_bar.size = Vector2(5.0, 44.0)
	_left_rail_gold_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_screen.add_child(_left_rail_gold_bar)

	# 4) Contextual preview card (bottom-right, below ? Guide, clear of fighters)
	_title_context_card = PanelContainer.new()
	_title_context_card.name = "TitleContextCard"
	_title_context_card.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_title_context_card.offset_left = -356.0
	_title_context_card.offset_right = -24.0
	_title_context_card.offset_top = -270.0
	_title_context_card.offset_bottom = -50.0
	_title_context_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_context_card.add_theme_stylebox_override("panel", UiThemeBuilder.make_broadcast_card(UiThemeBuilder.GOLD))
	title_screen.add_child(_title_context_card)

	var ctx_vb := VBoxContainer.new()
	ctx_vb.add_theme_constant_override("separation", 5)
	ctx_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_context_card.add_child(ctx_vb)

	_ctx_title_label = Label.new()
	_ctx_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ctx_title_label.add_theme_font_override("font", bold_font)
	_ctx_title_label.add_theme_font_size_override("font_size", 14)
	_ctx_title_label.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT)
	ctx_vb.add_child(_ctx_title_label)

	_ctx_body_label = Label.new()
	_ctx_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ctx_body_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ctx_body_label.add_theme_font_size_override("font_size", 12)
	_ctx_body_label.add_theme_color_override("font_color", UiThemeBuilder.WASHI)
	ctx_vb.add_child(_ctx_body_label)

	_ctx_extra_label = Label.new()
	_ctx_extra_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ctx_extra_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ctx_extra_label.add_theme_font_override("font", bold_font)
	_ctx_extra_label.add_theme_font_size_override("font_size", 12)
	_ctx_extra_label.add_theme_color_override("font_color", UiThemeBuilder.GOLD)
	_ctx_extra_label.visible = false
	ctx_vb.add_child(_ctx_extra_label)

	_ctx_preview_wrap = Control.new()
	_ctx_preview_wrap.custom_minimum_size = Vector2(300.0, 124.0)
	_ctx_preview_wrap.clip_contents = true
	_ctx_preview_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ctx_preview_wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ctx_vb.add_child(_ctx_preview_wrap)

	_ctx_preview = TechniquePreview2D.new()
	_ctx_preview.size = Vector2(484.0, 200.0)
	_ctx_preview.scale = Vector2(0.62, 0.62)
	_ctx_preview.compact_mode = true
	_ctx_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ctx_preview.set_technique("seoi")
	_ctx_preview_wrap.add_child(_ctx_preview)

	# 5) Bottom-right shortcut strip
	_title_shortcut_label = Label.new()
	_title_shortcut_label.name = "TitleShortcutLabel"
	_title_shortcut_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_title_shortcut_label.offset_left = -520.0
	_title_shortcut_label.offset_right = -24.0
	_title_shortcut_label.offset_top = -36.0
	_title_shortcut_label.offset_bottom = -12.0
	_title_shortcut_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_title_shortcut_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_shortcut_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_shortcut_label.add_theme_font_override("font", bold_font)
	_title_shortcut_label.add_theme_font_size_override("font_size", 12)
	_title_shortcut_label.add_theme_color_override("font_color", Color(0.92, 0.88, 0.78, 0.85))
	title_screen.add_child(_title_shortcut_label)

	# 6) Skippable intro splash overlay
	_title_intro_overlay = Control.new()
	_title_intro_overlay.name = "TitleIntroOverlay"
	_title_intro_overlay.visible = false
	_title_intro_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title_intro_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_screen.add_child(_title_intro_overlay)

	var intro_dim := ColorRect.new()
	intro_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	intro_dim.color = Color(0.04, 0.05, 0.08, 0.56)
	intro_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_intro_overlay.add_child(intro_dim)

	var intro_center := CenterContainer.new()
	intro_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	intro_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_intro_overlay.add_child(intro_center)

	_intro_logo_wrap = VBoxContainer.new()
	_intro_logo_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	_intro_logo_wrap.add_theme_constant_override("separation", 10)
	_intro_logo_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_center.add_child(_intro_logo_wrap)

	if ResourceLoader.exists("res://assets/icon.png"):
		var emb := TextureRect.new()
		emb.texture = load("res://assets/icon.png") as Texture2D
		emb.custom_minimum_size = Vector2(96.0, 96.0)
		emb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		emb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		emb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		emb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_intro_logo_wrap.add_child(emb)

	var t_main := Label.new()
	t_main.text = "GRAPPLING FIGHT"
	t_main.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t_main.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t_main.add_theme_font_override("font", bold_font)
	t_main.add_theme_font_size_override("font_size", 62)
	t_main.add_theme_color_override("font_color", UiThemeBuilder.WASHI)
	t_main.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.06, 1.0))
	t_main.add_theme_constant_override("outline_size", 8)
	_intro_logo_wrap.add_child(t_main)

	var t_sub := Label.new()
	t_sub.text = "ZSTUDIO"
	t_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t_sub.add_theme_font_override("font", bold_font)
	t_sub.add_theme_font_size_override("font_size", 18)
	t_sub.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT)
	_intro_logo_wrap.add_child(t_sub)

	var spacer_i := Control.new()
	spacer_i.custom_minimum_size = Vector2(0.0, 26.0)
	spacer_i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro_logo_wrap.add_child(spacer_i)

	_intro_prompt_label = Label.new()
	_intro_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_intro_prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro_prompt_label.add_theme_font_override("font", bold_font)
	_intro_prompt_label.add_theme_font_size_override("font_size", 22)
	_intro_prompt_label.add_theme_color_override("font_color", UiThemeBuilder.GOLD_BRIGHT)
	_intro_prompt_label.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.06, 0.95))
	_intro_prompt_label.add_theme_constant_override("outline_size", 5)
	_intro_logo_wrap.add_child(_intro_prompt_label)

	_refresh_intro_prompt_text()
	_refresh_title_shortcut_strip()
	_refresh_wardrobe_new_badge()


func _refresh_intro_prompt_text() -> void:
	if _intro_prompt_label == null:
		return
	var k: String = "intro.press_btn" if settings.active_input_device == "gamepad" else "intro.press_key"
	_intro_prompt_label.text = I18n.t(k)


func _refresh_wardrobe_new_badge() -> void:
	if _wardrobe_new_badge == null:
		return
	_wardrobe_new_badge.text = I18n.t("title.badge_new")
	_wardrobe_new_badge.visible = progression.has_unseen_wardrobe_unlocks()


func _refresh_title_shortcut_strip() -> void:
	if _title_shortcut_label == null:
		return
	if settings.active_input_device == "gamepad":
		var is_ps: bool = settings.get_effective_glyph_style() == "ps"
		var ok_g: String = "✕" if is_ps else "A"
		var back_g: String = "○" if is_ps else "B"
		_title_shortcut_label.text = I18n.t("title.shortcuts_pad", [ok_g, back_g])
	else:
		_title_shortcut_label.text = I18n.t("title.shortcuts_kbm")


func _hide_title_context_ui() -> void:
	if _title_context_card != null:
		_title_context_card.visible = false
	if _title_shortcut_label != null:
		_title_shortcut_label.visible = false
	if _left_rail_gold_bar != null:
		_left_rail_gold_bar.visible = false


func show_title_intro() -> void:
	if _title_intro_overlay == null:
		return
	_title_intro_shown_once = true
	_title_intro_active = true
	_intro_pulse_time = 0.0
	_refresh_intro_prompt_text()
	title_screen.visible = true
	if _title_chrome_bg != null:
		_title_chrome_bg.visible = false
	left_rail.visible = false
	if records_card != null:
		records_card.visible = false
	btn_title_guide.visible = false
	_hide_title_context_ui()
	_title_intro_overlay.visible = true
	_title_intro_overlay.position = Vector2.ZERO
	if _intro_tween != null and _intro_tween.is_valid():
		_intro_tween.kill()
	if _intro_logo_wrap != null:
		_intro_logo_wrap.pivot_offset = _intro_logo_wrap.size * 0.5
		_intro_logo_wrap.scale = Vector2(1.24, 1.24)
		_intro_logo_wrap.modulate.a = 0.0
		_intro_tween = create_tween()
		_intro_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_intro_tween.set_parallel(true)
		_intro_tween.set_trans(Tween.TRANS_BACK)
		_intro_tween.set_ease(Tween.EASE_OUT)
		_intro_tween.tween_property(_intro_logo_wrap, "scale", Vector2(1.0, 1.0), 0.28)
		_intro_tween.tween_property(_intro_logo_wrap, "modulate:a", 1.0, 0.20)
	_intro_shake_remaining = 0.16 if settings.screen_shake_enabled else 0.0
	if sound_fx != null:
		sound_fx.play_intro_impact()


func dismiss_title_intro(play_sfx: bool = true) -> void:
	if not _title_intro_active:
		return
	_title_intro_active = false
	_intro_shake_remaining = 0.0
	if _intro_tween != null and _intro_tween.is_valid():
		_intro_tween.kill()
	if _intro_logo_wrap != null:
		_intro_logo_wrap.scale = Vector2(1.0, 1.0)
		_intro_logo_wrap.modulate.a = 1.0
	if _title_intro_overlay != null:
		_title_intro_overlay.visible = false
		_title_intro_overlay.position = Vector2.ZERO
	if _title_chrome_bg != null:
		_title_chrome_bg.visible = true
	left_rail.visible = true
	if records_card != null:
		records_card.visible = true
	btn_title_guide.visible = true
	if _title_context_card != null:
		_title_context_card.visible = true
	if _title_shortcut_label != null:
		_title_shortcut_label.visible = true
	_refresh_title_shortcut_strip()
	_refresh_wardrobe_new_badge()
	_update_title_context_card(_title_ctx_slot, false)
	if play_sfx and sound_fx != null:
		sound_fx.play_ui_confirm()
	_play_title_stagger()
	btn_play.grab_focus()
	_move_left_rail_indicator(btn_play, true)


func _on_title_nav_selected(btn: Button, slot_id: String) -> void:
	if match_state != "title" or _title_intro_active:
		return
	_last_focused_nav_btn = btn
	_move_left_rail_indicator(btn, false)
	_update_title_context_card(slot_id, true)


func _move_left_rail_indicator(btn: Button, instant: bool = false) -> void:
	if _left_rail_gold_bar == null or btn == null or not is_instance_valid(btn):
		return
	if _gold_bar_tween != null and _gold_bar_tween.is_valid():
		_gold_bar_tween.kill()
	var local_pos: Vector2 = btn.global_position - title_screen.global_position
	var target_pos := Vector2(maxf(8.0, local_pos.x - 10.0), local_pos.y)
	var target_h: float = maxf(28.0, btn.size.y if btn.size.y > 4.0 else btn.custom_minimum_size.y)
	_left_rail_gold_bar.visible = match_state == "title" and not _title_intro_active
	if instant:
		_left_rail_gold_bar.position = target_pos
		_left_rail_gold_bar.size = Vector2(5.0, target_h)
		return
	_gold_bar_tween = create_tween()
	_gold_bar_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_gold_bar_tween.set_parallel(true)
	_gold_bar_tween.set_trans(Tween.TRANS_CUBIC)
	_gold_bar_tween.set_ease(Tween.EASE_OUT)
	_gold_bar_tween.tween_property(_left_rail_gold_bar, "position", target_pos, 0.14)
	_gold_bar_tween.tween_property(_left_rail_gold_bar, "size", Vector2(5.0, target_h), 0.14)


func _update_title_context_card(slot_id: String, animate: bool = true) -> void:
	if _title_context_card == null:
		return
	_title_ctx_slot = slot_id
	var cos_u: int = 0
	for cinfo: Dictionary in ProgressionManager.COSMETICS:
		if progression.is_cosmetic_unlocked(str(cinfo["id"])):
			cos_u += 1
	var th_u: int = 0
	for tinfo: Dictionary in ProgressionManager.DOJO_THEMES:
		if progression.is_dojo_theme_unlocked(str(tinfo["id"])):
			th_u += 1
	_ctx_extra_label.visible = false
	_ctx_preview_wrap.visible = false
	match slot_id:
		"play":
			_ctx_title_label.text = I18n.t("title.play")
			_ctx_body_label.text = I18n.t("title.ctx.play")
			_ctx_preview.set_technique("seoi")
			_ctx_preview_wrap.visible = true
		"practice":
			_ctx_title_label.text = I18n.t("title.practice")
			_ctx_body_label.text = I18n.t("title.ctx.practice")
			_ctx_preview.set_technique("armbar")
			_ctx_preview_wrap.visible = true
		"wardrobe":
			_ctx_title_label.text = I18n.t("title.wardrobe")
			_ctx_body_label.text = I18n.t("title.ctx.wardrobe", [cos_u, ProgressionManager.COSMETICS.size(), th_u, ProgressionManager.DOJO_THEMES.size()])
			if progression.has_unseen_wardrobe_unlocks():
				_ctx_extra_label.text = I18n.t("title.ctx.wardrobe_new")
				_ctx_extra_label.visible = true
		"ach":
			_ctx_title_label.text = I18n.t("title.achievements")
			_ctx_body_label.text = I18n.t("title.ctx.ach", [progression.unlocked_achievements.size(), ProgressionManager.ACHIEVEMENTS.size()])
			var nxt_a: String = ""
			for ainfo: Dictionary in ProgressionManager.ACHIEVEMENTS:
				var aid: String = str(ainfo["id"])
				if not progression.is_achievement_unlocked(aid):
					nxt_a = ProgressionManager.get_achievement_title(aid)
					break
			_ctx_extra_label.text = I18n.t("title.ctx.ach_next", [nxt_a]) if nxt_a != "" else I18n.t("title.ctx.ach_all")
			_ctx_extra_label.visible = true
		"options":
			_ctx_title_label.text = I18n.t("title.options")
			_ctx_body_label.text = I18n.t("title.ctx.options")
		"quit":
			_ctx_title_label.text = I18n.t("title.quit")
			_ctx_body_label.text = I18n.t("title.ctx.quit")
	if animate and _title_context_card.visible:
		if _ctx_card_tween != null and _ctx_card_tween.is_valid():
			_ctx_card_tween.kill()
		_title_context_card.modulate.a = 0.65
		_ctx_card_tween = create_tween()
		_ctx_card_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_ctx_card_tween.set_trans(Tween.TRANS_CUBIC)
		_ctx_card_tween.set_ease(Tween.EASE_OUT)
		_ctx_card_tween.tween_property(_title_context_card, "modulate:a", 1.0, 0.14)


func _step_capture_pilar6_10b(_real_dt: float) -> void:
	if _capture_saving:
		return
	var names: Array[String] = [
		"01_vs_screen_clash.png",
		"02_vs_screen_tournament_en.png",
		"03_title_living_backdrop.png",
	]
	if _capture_phase >= names.size():
		_capture_pilar6_10b = false
		request_quit()
		return
	if not _capture_placed_pin:
		_capture_placed_pin = true
		_capture_frame = 0
		if _capture_phase == 0:
			settings.set_language("es")
			apply_localization()
			_clear_tournament_state()
			vs_ai = true
			ai_difficulty = 1
			ruleset_mode = "judo"
			attire_mode = "gi"
			open_vs_screen()
		elif _capture_phase == 1:
			settings.set_language("en")
			apply_localization()
			start_tournament(8, "grappling", "gi", 1, 2026)
			tournament.begin_current_p1_match()
			tournament.report_p1_result(true, "Ippon", 0.68, 22.0)
			start_next_tournament_match(false)
		elif _capture_phase == 2:
			_kill_vs_tweens()
			vs_screen.visible = false
			settings.set_language("es")
			_clear_tournament_state()
			match_state = "title"
			return_to_title()
			apply_localization()
			settings.particle_level = 3
			start_title_demo(0)
			_demo_zoom_boost = 0.06
			_demo_parallax = Vector2(4.0, -2.0)
	_capture_frame += 1
	if (_capture_phase == 0 or _capture_phase == 1) and match_state == "vs":
		_vs_remaining = 9.0
		if _capture_frame >= 9:
			_kill_vs_tweens()
			vs_screen.modulate.a = 1.0
			vs_screen.position.y = 0.0
			vs_sash.scale = Vector2(1.0, 1.0)
			var pm_cap: Dictionary = _layout_vs_pro_targets()
			_vs_p1_card.position = pm_cap["p1"]
			_vs_p2_card.position = pm_cap["p2"]
			_vs_emblem_label.position = pm_cap["vs"]
			_vs_emblem_label.scale = Vector2(1.0, 1.0)
			_vs_emblem_label.modulate.a = 1.0
			if menu_fx_overlay != null:
				menu_fx_overlay.trigger_vs_flash(UiThemeBuilder.GOLD_BRIGHT, 0.35)
				menu_fx_overlay._flash_t = 0.14
				menu_fx_overlay.queue_redraw()
	if _capture_frame >= 10:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, names[_capture_phase]])
		print("CAP_P610B %s state=%s lang=%s demo=%s music=%s ts=%.2f" % [
			names[_capture_phase], match_state, I18n.get_locale(), str(title_demo_active),
			dojo_music.get_current_mode() if dojo_music != null else "?", Engine.time_scale,
		])
		_capture_phase += 1
		_capture_placed_pin = false
		_capture_frame = 0
		_capture_saving = false


func _step_capture_pilar6_10a(_real_dt: float) -> void:
	if _capture_saving:
		return
	var names: Array[String] = [
		"01_title_intro_splash.png",
		"02_title_live_selection_es.png",
		"03_diagonal_wipe_transition.png",
	]
	if _capture_phase >= names.size():
		_capture_pilar6_10a = false
		request_quit()
		return
	if not _capture_placed_pin:
		_capture_placed_pin = true
		_capture_frame = 0
		settings.set_language("es")
		if _capture_phase == 0:
			return_to_title()
			apply_localization()
			show_title_intro()
		elif _capture_phase == 1:
			progression.unlocked_achievements = ["first_match"]
			progression.wardrobe_seen_ids.clear()
			dismiss_title_intro(false)
			_refresh_records_card()
			_refresh_wardrobe_new_badge()
			_on_title_nav_selected(btn_play, "play")
			_move_left_rail_indicator(btn_play, true)
		elif _capture_phase == 2:
			open_setup_screen()
			if menu_fx_overlay != null:
				menu_fx_overlay.play_diagonal_wipe(0.28)
	_capture_frame += 1
	if _capture_phase == 2 and _capture_frame == 9 and menu_fx_overlay != null:
		menu_fx_overlay.play_diagonal_wipe(0.28)
		menu_fx_overlay._wipe_t = 0.135
		menu_fx_overlay.queue_redraw()
	if _capture_frame >= 10:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, names[_capture_phase]])
		print("CAP_P610A %s intro=%s ctx=%s new=%s wipe=%.2f" % [
			names[_capture_phase],
			str(_title_intro_active),
			_title_ctx_slot,
			str(_wardrobe_new_badge != null and _wardrobe_new_badge.visible),
			menu_fx_overlay.get_wipe_progress() if menu_fx_overlay != null else -1.0,
		])
		_capture_phase += 1
		_capture_placed_pin = false
		_capture_frame = 0
		_capture_saving = false


func _step_capture_pilar6_9(_real_dt: float) -> void:
	if _capture_saving:
		return
	var names: Array[String] = [
		"01_title_en.png",
		"02_tournament_bracket_en.png",
		"03_combat_hud_dock_en.png",
	]
	if _capture_phase >= names.size():
		_capture_pilar6_9 = false
		request_quit()
		return
	if not _capture_placed_pin:
		_capture_placed_pin = true
		_capture_frame = 0
		settings.set_language("en")
		if _capture_phase == 0:
			return_to_title()
			apply_localization()
		elif _capture_phase == 1:
			start_tournament(8, "grappling", "gi", 1, 2026)
			tournament.begin_current_p1_match()
			tournament.report_p1_result(true, "Ippon", 0.68, 22.0)
			open_tournament_overlay()
			apply_localization()
		elif _capture_phase == 2:
			_clear_tournament_state()
			start_match(false, 1, "grappling", "gi", false)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p1.place_in_pose(Vector2(-42.0, -22.0), -PI * 0.5)
			p2.place_in_pose(Vector2(48.0, -48.0), -0.72)
			p1.facing = 1
			p2.facing = -1
			ground_judge.active = true
			ground_judge.current_pos = GroundJudge.POS_GUARD
			ground_judge.top_id = 2
			ground_judge.bottom_id = 1
			ground_judge.guard_posture = 0.55
			ground_judge._guard_posture_band = "mid"
			p1.in_ground_exchange = true
			p2.in_ground_exchange = true
			p1.ground_role = "bottom"
			p2.ground_role = "top"
			apply_localization()
	_capture_frame += 1
	if _capture_frame >= 10:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, names[_capture_phase]])
		print("CAP_P69 %s lang=%s dock=%s" % [
			names[_capture_phase], I18n.get_locale(), str(get_action_dock_labels()),
		])
		_capture_phase += 1
		_capture_placed_pin = false
		_capture_frame = 0
		_capture_saving = false


func _step_capture_pilar6_8(_real_dt: float) -> void:
	if _capture_saving:
		return
	var names: Array[String] = [
		"01_tournament_setup.png",
		"02_tournament_bracket_8.png",
		"03_tournament_champion.png",
	]
	if _capture_phase >= names.size():
		_capture_pilar6_8 = false
		request_quit()
		return
	if not _capture_placed_pin:
		_capture_placed_pin = true
		_capture_frame = 0
		if _capture_phase == 0:
			_on_select_ruleset("grappling")
			_on_select_tournament_mode()
			_on_select_tournament_size(8)
			open_setup_screen()
		elif _capture_phase == 1:
			start_tournament(8, "grappling", "gi", 1, 2026)
			tournament.begin_current_p1_match()
			tournament.report_p1_result(true, "Ippon", 0.68, 22.0)
			open_tournament_overlay()
		elif _capture_phase == 2:
			tournament.begin_current_p1_match()
			tournament.report_p1_result(true, "Sumisión", 0.56, 30.0)
			tournament.begin_current_p1_match()
			tournament.report_p1_result(true, "Puntos", 0.42, 40.0)
			progression.record_tournament_win(false)
			open_tournament_overlay()
	_capture_frame += 1
	if _capture_frame >= 10:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, names[_capture_phase]])
		print("CAP_P68 %s state=%s round=%d carry=%.2f wins=%d" % [
			names[_capture_phase], tournament.state, tournament.current_round_idx,
			tournament.p1_stamina_carry, progression.tournaments_won,
		])
		_capture_phase += 1
		_capture_placed_pin = false
		_capture_frame = 0
		_capture_saving = false


func _step_capture_pilar6_7(_real_dt: float) -> void:
	if _capture_saving:
		return
	var names: Array[String] = [
		"01_action_dock_gamepad_xbox.png",
		"02_action_dock_gamepad_ps.png",
		"03_options_controls_gamepad.png",
	]
	if _capture_phase >= names.size():
		_capture_pilar6_7 = false
		request_quit()
		return
	if not _capture_placed_pin:
		_capture_placed_pin = true
		_capture_frame = 0
		if _capture_phase == 0:
			settings.set_gamepad_glyph_mode("xbox")
			settings.set_active_input_device("gamepad")
			start_match(false, 1, "judo", "gi", false)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p1.place_in_pose(Vector2(-30.0, -96.0), 0.0)
			p2.place_in_pose(Vector2(30.0, -96.0), 0.0)
			p1.facing = 1
			p2.facing = -1
			p1.try_grab()
			p2.try_grab()
			_last_dock_sig = ""
			_update_action_dock()
		elif _capture_phase == 1:
			settings.set_gamepad_glyph_mode("ps")
			settings.set_active_input_device("gamepad")
			start_match(false, 1, "grappling", "gi", false)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p1.place_in_pose(Vector2(-10.0, -34.0), -0.34)
			p2.place_in_pose(Vector2(-36.0, -34.0), -0.44)
			p1.facing = 1
			p2.facing = 1
			ground_judge.force_start_submission(2, p1, p2, GroundJudge.POS_BACK_CONTROL, GroundJudge.SUB_RNC)
			ground_judge.sub_def_window_timer = GroundJudge.SUB_DEF_WIN_DURATION
			ground_judge.sub_def_window_dir = 1
			_last_dock_sig = ""
			_update_action_dock()
		elif _capture_phase == 2:
			return_to_title()
			settings.set_gamepad_glyph_mode("auto")
			open_options_screen("title")
			set_options_tab("controls")
	_capture_frame += 1
	if _capture_phase == 1 and ground_judge.sub_active:
		ground_judge.sub_def_window_timer = 0.28
		ground_judge.sub_def_window_dir = 1
	var wait_frames: int = 24 if _capture_phase == 1 else 10
	if _capture_frame >= wait_frames:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, names[_capture_phase]])
		print("CAP_P67 %s dev=%s glyph=%s dock=%s" % [
			names[_capture_phase], settings.active_input_device,
			settings.get_effective_glyph_style(), str(get_action_dock_labels()),
		])
		_capture_phase += 1
		_capture_placed_pin = false
		_capture_frame = 0
		_capture_saving = false


func _step_capture_pilar6_6(_real_dt: float) -> void:
	if _capture_saving:
		return
	var names: Array[String] = [
		"01_options_audio_ambient.png",
		"02_wrestling_stadium_pin_crowd.png",
	]
	if _capture_phase >= names.size():
		_capture_pilar6_6 = false
		request_quit()
		return
	if not _capture_placed_pin:
		_capture_placed_pin = true
		_capture_frame = 0
		if _capture_phase == 0:
			open_options_screen("title")
			set_options_tab("audio")
		elif _capture_phase == 1:
			sound_fx.set_crowd_ambient_enabled(true)
			start_match(false, 1, "wrestling", "nogi", false)
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p1.place_in_pose(Vector2(0.0, -22.0), -PI * 0.5)
			p2.place_in_pose(Vector2(-4.0, -52.0), -0.55)
			p1.facing = 1
			p2.facing = -1
			ground_judge.active = true
			ground_judge.current_pos = GroundJudge.POS_MOUNT
			ground_judge.top_id = 2
			ground_judge.bottom_id = 1
			ground_judge.pin_active = true
			ground_judge.pin_timer = 0.95
			sound_fx.trigger_crowd_reaction("pin_tick", 0.78)
	_capture_frame += 1
	var wait_frames: int = 8 if _capture_phase == 0 else 20
	if _capture_frame >= wait_frames:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, names[_capture_phase]])
		var jerr_c: float = maxf(p1.get_max_joint_deviation(), p2.get_max_joint_deviation()) if (p1 != null and p2 != null) else 0.0
		print("CAP_P66 %s atmos=%s energy=%.2f pin=%.2f jerr=%.3f" % [
			names[_capture_phase], sound_fx.get_atmosphere_profile(),
			sound_fx.get_crowd_energy(), ground_judge.pin_timer, jerr_c,
		])
		_capture_phase += 1
		_capture_placed_pin = false
		_capture_frame = 0
		_capture_saving = false


func _step_capture_pilar6_5(_real_dt: float) -> void:
	if _capture_saving:
		return
	var names: Array[String] = [
		"02_practice_drills_selector.png",
		"03_drill_escape_mount_live.png",
		"01_match_over_stats_card.png",
	]
	if _capture_phase >= names.size():
		_capture_pilar6_5 = false
		request_quit()
		return
	if not _capture_placed_pin:
		_capture_placed_pin = true
		_capture_frame = 0
		if _capture_phase == 0:
			open_practice_overlay()
			_on_select_free_mode("judo")
		elif _capture_phase == 1:
			start_practice_free("grappling", "gi", "defensive", "escape_mount")
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
		elif _capture_phase == 2:
			start_match(true, 1, "grappling", "gi", false)
			_match_stats[1] = {
				"takedowns_attempted": 5, "takedowns_landed": 3, "top_control_sec": 34.0,
				"ukemi_saved": 2, "grip_breaks": 3, "chains_landed": 2, "feints": 4,
				"sub_attempts": 2, "sub_active_defenses": 1, "impact_damage": 58.0,
			}
			_match_stats[2] = {
				"takedowns_attempted": 3, "takedowns_landed": 1, "top_control_sec": 12.0,
				"ukemi_saved": 1, "grip_breaks": 1, "chains_landed": 1, "feints": 2,
				"sub_attempts": 1, "sub_active_defenses": 2, "impact_damage": 24.0,
			}
			p1_points = 7
			p2_points = 2
			_finish_match(1, "SUMISIÓN — MATALEÓN")
			flush_match_over_overlay()
	_capture_frame += 1
	if _capture_phase == 2 and _capture_frame == 4:
		_refresh_match_stats_card()
	var wait_frames: int = 28 if _capture_phase == 1 else 8
	if _capture_frame >= wait_frames:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, names[_capture_phase]])
		var jerr_c: float = 0.0
		if p1 != null and p2 != null:
			jerr_c = maxf(p1.get_max_joint_deviation(), p2.get_max_joint_deviation())
		print("CAP_P65 %s state=%s drill=%s pos=%s jerr=%.3f dock=%s" % [
			names[_capture_phase], match_state, _practice_drill,
			ground_judge.current_pos, jerr_c, str(get_action_dock_labels()),
		])
		_capture_phase += 1
		_capture_placed_pin = false
		_capture_frame = 0
		_capture_saving = false


func _step_capture_pilar6_4(real_dt: float) -> void:
	if _capture_saving or p1 == null or p2 == null:
		return
	var names: Array[String] = [
		"01_guard_posture.png",
		"02_scissor_sweep_guard.png",
		"03_sub_active_defense.png",
	]
	if _capture_phase >= names.size():
		_capture_pilar6_4 = false
		request_quit()
		return
	if not _capture_placed_pin:
		_capture_placed_pin = true
		start_match(false, 0, "grappling", "gi", true)
		_banner_remaining = 0.0
		banner_label.visible = false
		sub_banner_label.visible = false
		p1.stamina = 100.0
		p2.stamina = 100.0
		if _capture_phase == 0 or _capture_phase == 1:
			p1.place_in_pose(Vector2(-42.0, -22.0), -PI * 0.5)
			p2.place_in_pose(Vector2(48.0, -48.0), -0.72)
			p1.facing = 1
			p2.facing = -1
		else:
			p1.place_in_pose(Vector2(-10.0, -34.0), -0.34)
			p2.place_in_pose(Vector2(-36.0, -34.0), -0.44)
			p1.facing = 1
			p2.facing = 1
		_capture_shot_timer = 0.0
		_capture_frame = 0
	_capture_frame += 1
	var ready_shot: bool = false
	if _capture_phase == 0:
		if ground_judge.current_pos == GroundJudge.POS_GUARD:
			if _capture_shot_timer == 0.0:
				ground_judge.guard_posture = 0.74
				ground_judge._guard_posture_band = "high"
				ground_judge.try_break_guard_posture(1, p1, p2)
			_capture_shot_timer += real_dt
			if _capture_shot_timer >= 0.14:
				ready_shot = true
	elif _capture_phase == 1:
		if ground_judge.current_pos == GroundJudge.POS_GUARD:
			if _capture_shot_timer == 0.0:
				ground_judge.try_break_guard_posture(1, p1, p2)
				ground_judge.try_guard_scissor_sweep(1, p1, p2)
			_capture_shot_timer += real_dt
			if _capture_shot_timer >= 0.54:
				ready_shot = true
	elif _capture_phase == 2:
		if not ground_judge.sub_active and _capture_frame >= 16:
			ground_judge.force_start_submission(2, p1, p2, GroundJudge.POS_BACK_CONTROL, GroundJudge.SUB_RNC)
		if ground_judge.sub_active:
			ground_judge.set_submission_input(2, 0.0, 0.0, true, false, false)
			_capture_shot_timer += real_dt
			if _capture_shot_timer >= 0.48 and ground_judge.sub_def_window_timer <= 0.0:
				ground_judge.sub_def_window_timer = GroundJudge.SUB_DEF_WIN_DURATION
				ground_judge.sub_def_window_dir = 1
			if _capture_shot_timer >= 0.56:
				ready_shot = true
	if ready_shot or _capture_frame >= 240:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, names[_capture_phase]])
		print("CAP_P64 %s pos=%s gp=%.2f top=%d sub=%s win=%.2f dir=%d jerr=%.3f dock=%s" % [
			names[_capture_phase], ground_judge.current_pos, ground_judge.guard_posture,
			ground_judge.top_id, ground_judge.sub_id, ground_judge.sub_def_window_timer,
			ground_judge.sub_def_window_dir,
			maxf(p1.get_max_joint_deviation(), p2.get_max_joint_deviation()),
			str(get_action_dock_labels()),
		])
		_capture_phase += 1
		_capture_placed_pin = false
		_capture_shot_timer = 0.0
		_capture_frame = 0
		_capture_saving = false


func _step_capture_pilar6_3(real_dt: float) -> void:
	if _capture_saving or p1 == null or p2 == null:
		return
	var names: Array[String] = [
		"01_judo_uchimata.png",
		"02_wrestling_single_leg_trip.png",
		"03_wrestling_suplex.png",
	]
	if _capture_phase >= names.size():
		_capture_pilar6_3 = false
		request_quit()
		return
	if not _capture_placed_pin:
		_capture_placed_pin = true
		var mode: String = "judo" if _capture_phase == 0 else "wrestling"
		var attire: String = "gi" if _capture_phase == 0 else "nogi"
		start_match(false, 0, mode, attire, true)
		_banner_remaining = 0.0
		banner_label.visible = false
		sub_banner_label.visible = false
		p1.stamina = 100.0
		p2.stamina = 100.0
		var gap: float = 38.0 if _capture_phase == 1 else 28.0
		p1.place_in_pose(Vector2(-gap, -96.0), 0.0)
		p2.place_in_pose(Vector2(gap, -96.0), 0.0)
		p1.facing = 1
		p2.facing = -1
		_capture_shot_timer = 0.0
		_capture_frame = 0
	_capture_shot_timer += real_dt
	_capture_frame += 1
	if _capture_frame == 4:
		if _capture_phase == 0:
			p1.try_grab()
			p1.try_dominant_grip()
			p2.kuzushi = -0.58
			p1.try_uchi_mata()
		elif _capture_phase == 1:
			p2.kuzushi = -0.50
			p1.try_leg_takedown("single_leg_trip")
		elif _capture_phase == 2:
			p1.try_grab()
			p1.try_dominant_grip()
			p2.kuzushi = 0.62
			p1.try_suplex()
	var fired: bool = p2.thrown_timer > 0.0
	if not fired:
		_capture_shot_timer = 0.0
	if (fired and _capture_shot_timer >= 0.06) or _capture_frame >= 90:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, names[_capture_phase]])
		print("CAP_P63 %s tech=%s p2_thrown=%.2f pass=%.3f/%.3f jerr=%.3f" % [
			names[_capture_phase], p1.active_technique, p2.thrown_timer,
			p1._throw_pass_elapsed, p2._throw_pass_elapsed,
			maxf(p1.get_max_joint_deviation(), p2.get_max_joint_deviation()),
		])
		_capture_phase += 1
		_capture_placed_pin = false
		_capture_shot_timer = 0.0
		_capture_frame = 0
		_capture_saving = false


func _step_capture_pilar6_2(real_dt: float) -> void:
	if _capture_saving or p1 == null or p2 == null:
		return
	var names: Array[String] = [
		"01_feint_cancel.png",
		"02_renraku_chain_judo.png",
		"03_chain_wrestling_nogi.png",
	]
	if _capture_phase >= names.size():
		_capture_pilar6_2 = false
		request_quit()
		return
	if not _capture_placed_pin:
		_capture_placed_pin = true
		var mode: String = "wrestling" if _capture_phase == 2 else "judo"
		var attire: String = "nogi" if _capture_phase == 2 else "gi"
		start_match(false, 0, mode, attire, true)
		_banner_remaining = 0.0
		banner_label.visible = false
		sub_banner_label.visible = false
		p1.stamina = 100.0
		p2.stamina = 100.0
		var gap: float = 42.0 if _capture_phase == 2 else 30.0
		p1.place_in_pose(Vector2(-gap, -96.0), 0.0)
		p2.place_in_pose(Vector2(gap, -96.0), 0.0)
		p1.facing = 1
		p2.facing = -1
		_capture_shot_timer = 0.0
		_capture_frame = 0
	_capture_shot_timer += real_dt
	_capture_frame += 1
	if _capture_phase == 0:
		if _capture_frame == 4:
			p1.try_grab()
			p1.try_seoi_nage()
		elif _capture_frame == 7:
			p2.posture_input = 0.85
			p1.try_feint_cancel()
	elif _capture_phase == 1:
		if _capture_frame == 4:
			p1.try_grab()
			p1.try_seoi_nage()
		elif _capture_frame == 7:
			p2.posture_input = 0.85
			p1.try_feint_cancel()
		elif _capture_frame > 7 and p1.feint_chain_window > 0.0 and p1.throw_cooldown <= 0.0:
			p1.try_osoto_gari()
			_capture_shot_timer = 0.0
	elif _capture_phase == 2:
		if _capture_frame == 4:
			p1.try_leg_takedown("double_leg")
		elif _capture_frame == 7:
			p2.posture_input = 0.85
			p1.try_feint_cancel()
		elif _capture_frame > 7 and p1.feint_chain_window > 0.0 and p1.throw_cooldown <= 0.0:
			p1.try_leg_takedown("single_leg")
			_capture_shot_timer = 0.0
	var ready_to_save: bool = (_capture_phase == 0 and _capture_frame >= 12) or (_capture_phase > 0 and p1.chain_active and _capture_shot_timer >= 0.03)
	if ready_to_save:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, names[_capture_phase]])
		print("CAP_P62 %s f_win=%.2f bait=%.2f chain=%s tech=%s dock=%s jerr=%.3f" % [
			names[_capture_phase], p1.feint_chain_window, p2.feint_baited_timer,
			str(p1.chain_active), p1.active_technique,
			str(get_action_dock_labels()),
			maxf(p1.get_max_joint_deviation(), p2.get_max_joint_deviation()),
		])
		_capture_phase += 1
		_capture_placed_pin = false
		_capture_shot_timer = 0.0
		_capture_frame = 0
		_capture_saving = false


func _step_capture_pilar6_1(real_dt: float) -> void:
	if _capture_saving or p1 == null or p2 == null:
		return
	var names: Array[String] = [
		"01_kumikata_neutral.png",
		"02_kumikata_dominant.png",
		"03_grip_break_snap.png",
	]
	if _capture_phase >= names.size():
		_capture_pilar6_1 = false
		request_quit()
		return
	if not _capture_placed_pin:
		_capture_placed_pin = true
		start_match(false, 0, "judo", "gi", true)
		_banner_remaining = 0.0
		banner_label.visible = false
		sub_banner_label.visible = false
		p1.stamina = 100.0
		p2.stamina = 100.0
		p1.place_in_pose(Vector2(-32.0, -96.0), 0.0)
		p2.place_in_pose(Vector2(32.0, -96.0), 0.0)
		p1.facing = 1
		p2.facing = -1
		_capture_shot_timer = 0.0
		_capture_frame = 0
	_capture_shot_timer += real_dt
	_capture_frame += 1
	if _capture_frame == 4:
		p1.try_grab()
		if _capture_phase == 0:
			p2.stamina = 100.0
		elif _capture_phase == 1:
			p1.try_dominant_grip()
		elif _capture_phase == 2:
			p1.release_grip(false)
			p2.try_grab()
			p2.try_dominant_grip()
	elif _capture_frame == 8 and _capture_phase == 2:
		p1.try_grip_break()
	var target_frame: int = 12 if _capture_phase == 0 else (10 if _capture_phase == 1 else 16)
	if _capture_frame >= target_frame:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, names[_capture_phase]])
		print("CAP_P61 %s p1_grip=%s(t%d) p2_grip=%s(t%d) p2_imm=%.2f dock=%s jerr=%.3f" % [
			names[_capture_phase], str(p1.is_gripping), p1.grip_tier,
			str(p2.is_gripping), p2.grip_tier, p2.grip_break_immunity_timer,
			str(get_action_dock_labels()),
			maxf(p1.get_max_joint_deviation(), p2.get_max_joint_deviation()),
		])
		_capture_phase += 1
		_capture_placed_pin = false
		_capture_shot_timer = 0.0
		_capture_frame = 0
		_capture_saving = false


func _step_capture_pilar6_ns(real_dt: float) -> void:
	if _capture_saving or p1 == null or p2 == null:
		return
	var names: Array[String] = [
		"01_mount_zorder_p1_top.png",
		"02_mount_zorder_p2_top.png",
		"03_north_south_real.png",
		"04_north_south_wrestling_pin.png",
	]
	if _capture_phase >= names.size():
		_capture_pilar6_ns = false
		request_quit()
		return
	if not _capture_placed_pin:
		_capture_placed_pin = true
		var mode: String = "wrestling" if _capture_phase == 3 else "grappling"
		start_match(false, 0, mode, "nogi", true)
		_banner_remaining = 0.0
		banner_label.visible = false
		sub_banner_label.visible = false
		match _capture_phase:
			0:
				p1.facing = 1
				p2.facing = -1
				p2.place_in_pose(Vector2(0.0, -20.0), PI * 0.5)
				p1.place_in_pose(Vector2(-4.0, -48.0), 0.55, -0.30)
				ground_judge.active = true
				ground_judge.current_pos = GroundJudge.POS_MOUNT
				ground_judge.top_id = 1
				ground_judge.bottom_id = 2
				p1.in_ground_exchange = true
				p2.in_ground_exchange = true
				p1.ground_role = "top"
				p2.ground_role = "bottom"
				p1.ground_pos_label = "MONTADA"
				p2.ground_pos_label = "MONTADA"
			1:
				p2.facing = 1
				p1.facing = -1
				p1.place_in_pose(Vector2(0.0, -20.0), PI * 0.5)
				p2.place_in_pose(Vector2(-4.0, -48.0), 0.55, -0.30)
				ground_judge.active = true
				ground_judge.current_pos = GroundJudge.POS_MOUNT
				ground_judge.top_id = 2
				ground_judge.bottom_id = 1
				p1.in_ground_exchange = true
				p2.in_ground_exchange = true
				p1.ground_role = "bottom"
				p2.ground_role = "top"
				p1.ground_pos_label = "MONTADA"
				p2.ground_pos_label = "MONTADA"
			2, 3:
				p2.facing = -1
				p1.facing = -1
				p2.place_in_pose(Vector2(0.0, -18.0), PI * 0.5, 0.0)
				p1.place_in_pose(Vector2(48.0, -35.0), -1.35, -0.09)
				ground_judge.active = true
				ground_judge.current_pos = GroundJudge.POS_NORTH_SOUTH
				ground_judge.top_id = 1
				ground_judge.bottom_id = 2
				p1.in_ground_exchange = true
				p2.in_ground_exchange = true
				p1.ground_role = "top"
				p2.ground_role = "bottom"
				p1.ground_pos_label = "NORTE-SUR"
				p2.ground_pos_label = "NORTE-SUR"
		p1._update_limb_z_indices()
		p2._update_limb_z_indices()
		_capture_shot_timer = 0.0
		_capture_frame = 0
	_capture_shot_timer += real_dt
	_capture_frame += 1
	var wait_t: float = 0.95 if _capture_phase == 3 else 0.55
	if _capture_shot_timer >= wait_t:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, names[_capture_phase]])
		print("CAP_P6NS %s pos=%s z=%d/%d p1=(%.1f,%.1f r=%.2f f=%d) p2=(%.1f,%.1f r=%.2f f=%d) pin=%.2f(%s) jerr=%.3f" % [
			names[_capture_phase], ground_judge.current_pos,
			p1.z_index, p2.z_index,
			p1.torso.global_position.x, p1.torso.global_position.y, p1.torso.rotation, p1.facing,
			p2.torso.global_position.x, p2.torso.global_position.y, p2.torso.rotation, p2.facing,
			ground_judge.pin_timer, str(ground_judge.pin_active),
			maxf(p1.get_max_joint_deviation(), p2.get_max_joint_deviation()),
		])
		_capture_phase += 1
		_capture_placed_pin = false
		_capture_shot_timer = 0.0
		_capture_frame = 0
		_capture_saving = false


func _step_capture_pilar6_ground(real_dt: float) -> void:
	if _capture_saving or p1 == null or p2 == null:
		return
	var names: Array[String] = [
		"01_guard_real.png",
		"02_back_control_real.png",
		"03_scramble_no_surf.png",
		"04_mount_still_clean.png",
	]
	if _capture_phase >= names.size():
		_capture_pilar6_ground = false
		request_quit()
		return
	if not _capture_placed_pin:
		_capture_placed_pin = true
		start_match(false, 0, "grappling", "nogi", true)
		_banner_remaining = 0.0
		banner_label.visible = false
		sub_banner_label.visible = false
		match _capture_phase:
			0:
				p1.facing = 1
				p2.facing = -1
				p2.place_in_pose(Vector2(24.0, -20.0), PI * 0.5, 0.48)
				p1.place_in_pose(Vector2(-34.0, -52.0), 0.96, 0.34)
				ground_judge.active = true
				ground_judge.current_pos = GroundJudge.POS_GUARD
				ground_judge.top_id = 1
				ground_judge.bottom_id = 2
				p1.in_ground_exchange = true
				p2.in_ground_exchange = true
				p1.ground_pos_label = "GUARDIA"
				p2.ground_pos_label = "GUARDIA"
			1:
				p1.facing = 1
				p2.facing = 1
				p1.place_in_pose(Vector2(-16.0, -34.0), -0.42, -1.06)
				p2.place_in_pose(Vector2(10.0, -34.0), -0.30, -1.12)
				ground_judge.active = true
				ground_judge.current_pos = GroundJudge.POS_BACK_CONTROL
				ground_judge.top_id = 1
				ground_judge.bottom_id = 2
				p1.in_ground_exchange = true
				p2.in_ground_exchange = true
				p1.ground_pos_label = "ESPALDA"
				p2.ground_pos_label = "ESPALDA"
			2:
				p1.facing = 1
				p2.facing = -1
				p2.place_in_pose(Vector2(0.0, -20.0), PI * 0.5)
				p1.place_in_pose(Vector2(-10.0, -90.0), 0.0)
				ground_judge.active = true
				ground_judge.current_pos = GroundJudge.POS_SCRAMBLE
				ground_judge.top_id = 1
				ground_judge.bottom_id = 2
				p1.in_ground_exchange = true
				p2.in_ground_exchange = true
				p1.ground_pos_label = "SCRAMBLE"
				p2.ground_pos_label = "SCRAMBLE"
			3:
				p1.facing = 1
				p2.facing = -1
				p2.place_in_pose(Vector2(0.0, -20.0), PI * 0.5)
				p1.place_in_pose(Vector2(-4.0, -48.0), 0.55, -0.30)
				ground_judge.active = true
				ground_judge.current_pos = GroundJudge.POS_MOUNT
				ground_judge.top_id = 1
				ground_judge.bottom_id = 2
				p1.in_ground_exchange = true
				p2.in_ground_exchange = true
				p1.ground_pos_label = "MONTADA"
				p2.ground_pos_label = "MONTADA"
		p1._sync_sub_collision_mask()
		p2._sync_sub_collision_mask()
		_capture_shot_timer = 0.0
		_capture_frame = 0
	if _capture_phase == 2:
		p1.set_input(0.85, 0.0, false, false, false, false, false, false)
	_capture_shot_timer += real_dt
	_capture_frame += 1
	if _capture_shot_timer >= 0.55:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, names[_capture_phase]])
		var head_d: float = p1.torso.global_position.distance_to(p2.head.global_position)
		var bext: float = maxf(wrapf(p1.front_leg.rotation - p1.torso.rotation, -PI, PI) * float(p1.facing), wrapf(p1.back_leg.rotation - p1.torso.rotation, -PI, PI) * float(p1.facing))
		print("CAP_P6G %s pos=%s p1=(%.1f,%.1f r=%.2f f=%d bext=%.2f) p2=(%.1f,%.1f r=%.2f f=%d) hd=%.1f jerr=%.3f" % [
			names[_capture_phase], ground_judge.current_pos,
			p1.torso.global_position.x, p1.torso.global_position.y, p1.torso.rotation, p1.facing, bext,
			p2.torso.global_position.x, p2.torso.global_position.y, p2.torso.rotation, p2.facing,
			head_d, maxf(p1.get_max_joint_deviation(), p2.get_max_joint_deviation()),
		])
		_capture_phase += 1
		_capture_placed_pin = false
		_capture_shot_timer = 0.0
		_capture_frame = 0
		_capture_saving = false


func _step_capture_pilar6_subs_v2(real_dt: float) -> void:
	if _capture_saving or p1 == null or p2 == null:
		return
	var names: Array[String] = [
		"01_mount_kneeling.png",
		"02_sub_rnc_low.png",
		"03_sub_ankle_label.png",
		"04_sub_collar_mat.png",
		"05_sub_finish_grounded.png",
	]
	if _capture_phase >= names.size():
		_capture_pilar6_subs_v2 = false
		request_quit()
		return
	if not _capture_placed_pin:
		_capture_placed_pin = true
		match _capture_phase:
			0:
				start_match(false, 0, "grappling", "nogi", true)
				p1.facing = 1
				p2.facing = -1
				p2.place_in_pose(Vector2(0.0, -20.0), PI * 0.5)
				p1.place_in_pose(Vector2(-4.0, -48.0), 0.55, -0.30)
				ground_judge.active = true
				ground_judge.current_pos = GroundJudge.POS_MOUNT
				ground_judge.top_id = 1
				ground_judge.bottom_id = 2
				p1.in_ground_exchange = true
				p2.in_ground_exchange = true
				p1.ground_pos_label = "MONTADA"
				p2.ground_pos_label = "MONTADA"
				p1._sync_sub_collision_mask()
				p2._sync_sub_collision_mask()
			1:
				start_match(false, 0, "sub_only", "nogi", true)
				p1.facing = 1
				p2.facing = 1
				p1.place_in_pose(Vector2(-16.0, -28.0), -0.46, -1.06)
				p2.place_in_pose(Vector2(10.0, -28.0), -0.34, -1.12)
				ground_judge.force_start_submission(1, p1, p2, GroundJudge.POS_BACK_CONTROL, GroundJudge.SUB_RNC)
			2:
				start_match(false, 0, "sub_only", "nogi", true)
				p1.facing = 1
				p2.facing = -1
				p2.place_in_pose(Vector2(44.0, -22.0), PI * 0.5)
				p1.place_in_pose(Vector2(-36.0, -34.0), -0.72)
				ground_judge.force_start_submission(1, p1, p2, GroundJudge.POS_GUARD, GroundJudge.SUB_ANKLE_LOCK)
			3:
				start_match(false, 0, "sub_only", "gi", true)
				p1.facing = 1
				p2.facing = -1
				p2.place_in_pose(Vector2(20.0, -18.0), PI * 0.5)
				p1.place_in_pose(Vector2(10.0, -46.0), 0.92)
				ground_judge.force_start_submission(1, p1, p2, GroundJudge.POS_MOUNT, GroundJudge.SUB_COLLAR)
			4:
				_on_submission_completed(1, 2, GroundJudge.SUB_COLLAR)
		if _capture_phase < 4:
			_banner_remaining = 0.0
			banner_label.visible = false
			sub_banner_label.visible = false
			p1.stamina = 100.0
			p2.stamina = 100.0
		_capture_shot_timer = 0.0
		_capture_frame = 0
	_capture_shot_timer += real_dt
	_capture_frame += 1
	if _capture_phase >= 1 and _capture_phase <= 3 and ground_judge.sub_active:
		ground_judge.set_submission_input(1, 0.0, 0.0, true, false)
	var ready_wait: float = 0.35 if _capture_phase == 4 else 0.55
	if _capture_shot_timer >= ready_wait:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, names[_capture_phase]])
		var back_ext: float = maxf(wrapf(p1.front_leg.rotation - p1.torso.rotation, -PI, PI), wrapf(p1.back_leg.rotation - p1.torso.rotation, -PI, PI))
		print("CAP_P6V2 %s pos=%s sub=%s p1=(%.1f,%.1f r=%.2f bext=%.2f) p2=(%.1f,%.1f r=%.2f) jerr=%.3f hud=%s" % [
			names[_capture_phase], ground_judge.current_pos,
			ground_judge.sub_id if ground_judge.sub_active else "none",
			p1.torso.global_position.x, p1.torso.global_position.y, p1.torso.rotation, back_ext,
			p2.torso.global_position.x, p2.torso.global_position.y, p2.torso.rotation,
			maxf(p1.get_max_joint_deviation(), p2.get_max_joint_deviation()),
			round_label.text,
		])
		_capture_phase += 1
		_capture_placed_pin = false
		_capture_shot_timer = 0.0
		_capture_frame = 0
		_capture_saving = false


func _step_capture_pilar6_subs(real_dt: float) -> void:
	if _capture_saving or p1 == null or p2 == null:
		return
	var names: Array[String] = [
		"01_sub_arm_triangle.png",
		"02_sub_guillotine.png",
		"03_sub_rnc.png",
		"04_sub_armbar.png",
		"05_sub_ankle_lock.png",
		"06_sub_collar_choke.png",
		"07_sub_finish_banner.png",
	]
	if _capture_phase >= names.size():
		_capture_pilar6_subs = false
		request_quit()
		return
	if not _capture_placed_pin:
		_capture_placed_pin = true
		_setup_pilar6_sub_case(_capture_phase)
		_capture_shot_timer = 0.0
		_capture_frame = 0
	_capture_shot_timer += real_dt
	_capture_frame += 1
	if _capture_phase < 6 and ground_judge.sub_active:
		ground_judge.set_submission_input(1, 0.0, 0.0, true, false)
	var ready_wait: float = 0.25 if _capture_phase == 6 else 0.50
	if _capture_shot_timer >= ready_wait:
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, names[_capture_phase]])
		print("CAP_P6 %s sub=%s p1=(%.1f,%.1f r=%.2f) p2=(%.1f,%.1f r=%.2f) hd=%.1f jerr=%.3f hud=%s" % [
			names[_capture_phase],
			ground_judge.sub_id if ground_judge.sub_active else "none",
			p1.torso.global_position.x, p1.torso.global_position.y, p1.torso.rotation,
			p2.torso.global_position.x, p2.torso.global_position.y, p2.torso.rotation,
			p2.head.global_position.distance_to(p1.torso.global_position),
			maxf(p1.get_max_joint_deviation(), p2.get_max_joint_deviation()),
			round_label.text,
		])
		_capture_phase += 1
		_capture_placed_pin = false
		_capture_shot_timer = 0.0
		_capture_frame = 0
		_capture_saving = false


func _step_capture_ground_2d(real_dt: float) -> void:
	if _capture_saving or p1 == null or p2 == null:
		return
	_capture_shot_timer += real_dt
	var save_name: String = ""
	if _capture_phase == 0 and (p2.get_torso_height_above_mat() < 76.0 or _capture_shot_timer > 2.6):
		save_name = "01_takedown_fall.png"
	elif _capture_phase == 1 and _capture_shot_timer >= 0.45:
		save_name = "02_ground_scramble.png"
	elif _capture_phase == 2:
		if not _capture_placed_pin:
			_capture_placed_pin = true
			_place_pair_on_mat(0.0, 1, 2)
			p1.place_in_pose(Vector2(6.0, -56.0), 0.72)
			p2.place_in_pose(Vector2(18.0, -24.0), PI * 0.5)
			p1.ground_role = "top"
			p2.ground_role = "bottom"
			ground_judge.mark_takedown_scored(1)
		elif (ground_judge.pin_timer >= 0.90) or _capture_shot_timer >= 1.9:
			save_name = "03_ground_control_pin.png"
	elif _capture_phase == 3 and _capture_shot_timer >= 0.36:
		save_name = "04_upa_standup.png"
	elif _capture_phase >= 4:
		_capture_ground_2d = false
		request_quit()
		return

	if save_name != "":
		_capture_saving = true
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s/%s" % [_capture_dir, save_name])
		var p1_frz: bool = false
		var p2_frz: bool = false
		for part: RigidBody2D in p1._get_all_parts():
			p1_frz = p1_frz or part.freeze
		for part: RigidBody2D in p2._get_all_parts():
			p2_frz = p2_frz or part.freeze
		print("CAP %s pos=%s vis=%s/%s frz=%s/%s y=%.1f/%.1f pin=%.2f pts=%d-%d" % [
			save_name, ground_judge.current_pos, str(p1.visible), str(p2.visible),
			str(p1_frz), str(p2_frz), p1.torso.global_position.y, p2.torso.global_position.y,
			ground_judge.pin_timer, p1_points, p2_points
		])
		_capture_phase += 1
		_capture_shot_timer = 0.0
		if _capture_phase == 3 and p2 != null:
			p2.stamina = 100.0
			p2.upa_cooldown = 0.0
			p2.set_input(-0.7, 0.0, false, false, false, false, true, true)
		_capture_saving = false


func _draw_vfx() -> void:
	for pt: Dictionary in _vfx_particles:
		var t: float = clampf(float(pt["life"]) / maxf(float(pt["max_life"]), 0.001), 0.0, 1.0)
		var col: Color = pt["color"]
		col.a = (1.0 - t) * 0.58
		var r: float = float(pt["r"]) * (0.7 + t * 0.9)
		grip_overlay.draw_circle(pt["pos"], r, col)
	for rg: Dictionary in _vfx_rings:
		var t_r: float = clampf(float(rg["life"]) / maxf(float(rg["max_life"]), 0.001), 0.0, 1.0)
		var col_r: Color = rg["color"]
		col_r.a = (1.0 - t_r) * 0.85
		var rad: float = lerpf(float(rg["r0"]), float(rg["r1"]), 1.0 - pow(1.0 - t_r, 2.2))
		grip_overlay.draw_arc(rg["pos"], rad, 0.0, TAU, 32, col_r, lerpf(4.5, 1.2, t_r))

	var font: Font = ThemeDB.fallback_font
	for co: Dictionary in _vfx_callouts:
		var t_c: float = clampf(float(co["life"]) / maxf(float(co["max_life"]), 0.001), 0.0, 1.0)
		var col_c: Color = co["color"]
		col_c.a = 1.0 - pow(t_c, 1.8)
		var txt: String = str(co["text"])
		var pos_c: Vector2 = co["pos"]
		var sz: Vector2 = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
		var draw_pos: Vector2 = pos_c - Vector2(sz.x * 0.5, 0.0)
		grip_overlay.draw_string_outline(font, draw_pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 3, Color(0.09, 0.07, 0.05, col_c.a * 0.92))
		grip_overlay.draw_string(font, draw_pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, col_c)


func _draw_grip_link(attacker: Judoka, defender: Judoka) -> void:
	if attacker.is_gripping:
		var is_dom: bool = not attacker.in_ground_exchange and attacker.grip_tier == 2
		var contact: Vector2 = attacker.get_dominant_contact_world_pos() if is_dom else defender.get_lapel_world_pos()
		var hand_pt: Vector2 = attacker.torso.to_global(Vector2(float(attacker.facing) * Judoka.SHOULDER_X, -20.0))
		var tension: float = clampf(attacker.grip_tension, 0.0, 1.0)
		var base_col: Color = Color("e3b84f") if attacker.judoka_id == 1 else Color("77b5f0")
		var hot_col: Color = Color("d95b3c")
		var tension_col: Color = base_col.lerp(hot_col, maxf(0.0, (tension - 0.35) / 0.65))
		if is_dom:
			var dom_col: Color = Color("f6c959") if attacker.judoka_id == 1 else Color("5fd1ff")
			var glow_a: float = 0.30 + minf(0.35, attacker.grip_dominant_flash * 0.6)
			grip_overlay.draw_line(hand_pt, contact, Color(dom_col.r, dom_col.g, dom_col.b, 0.85), 3.6)
			grip_overlay.draw_circle(contact, 11.5 + attacker.grip_dominant_flash * 6.0, Color(dom_col.r, dom_col.g, dom_col.b, glow_a))
			grip_overlay.draw_arc(contact, 9.2, 0.0, TAU, 18, dom_col, 2.2)
			grip_overlay.draw_circle(contact, 6.4, dom_col)
			grip_overlay.draw_arc(contact, 6.4, 0.0, TAU, 16, Color("29211a"), 1.6)
		else:
			var r: float = 5.6 + tension * 0.9
			if tension > 0.25:
				grip_overlay.draw_circle(contact, r + 3.2, Color(tension_col.r, tension_col.g, tension_col.b, 0.22 + tension * 0.24))
			grip_overlay.draw_circle(contact, r, tension_col)
			grip_overlay.draw_arc(contact, r, 0.0, TAU, 16, Color("29211a"), 1.5)
	if attacker.is_secondary_gripping:
		var contact2: Vector2 = defender.get_secondary_target_world_pos()
		var t2: float = clampf(attacker.secondary_grip_tension, 0.0, 1.0)
		var col2: Color = Color("5ad1eb") if attacker.is_sweaty_slip() else (Color("e8c468") if attacker.judoka_id == 1 else Color("89c4f8"))
		var r2: float = 4.6 + t2 * 0.7
		grip_overlay.draw_circle(contact2, r2 + 2.2, Color(col2.r, col2.g, col2.b, 0.18 + t2 * 0.2))
		grip_overlay.draw_circle(contact2, r2, col2)
		grip_overlay.draw_arc(contact2, r2, 0.0, TAU, 14, Color("29211a"), 1.3)


func _draw_tsukuri_ring(j: Judoka) -> void:
	if j.tsukuri_timer <= 0.0:
		return
	var ratio: float = clampf(1.0 - j.tsukuri_timer / Judoka.TSUKURI_DURATION, 0.0, 1.0)
	var col: Color = Color("f2b84b") if j.tsukuri_technique == "seoi" else Color("e06b4f")
	grip_overlay.draw_arc(j.torso.global_position, 36.0 + (1.0 - ratio) * 14.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 24, col, 3.8)
	if j.opponent != null:
		_draw_defend_badge(j.opponent.head.global_position + Vector2(0.0, -40.0))


func _draw_shoot_ring(j: Judoka) -> void:
	if j.shoot_timer <= 0.0:
		return
	var f_dir: float = float(j.facing)
	var col: Color = Color("72CBE8", 0.55) if j.shoot_technique == "double_leg" else Color("F0B44C", 0.55)
	var hip_pt: Vector2 = j.torso.global_position + Vector2(-f_dir * 26.0, 22.0)
	for i in range(3):
		var oy: float = float(i) * 11.0
		var ln: float = 18.0 + float(i % 2) * 10.0
		grip_overlay.draw_line(hip_pt + Vector2(-f_dir * ln, oy), hip_pt + Vector2(0.0, oy), col, 2.2)
	if j.opponent != null:
		_draw_defend_badge(j.opponent.head.global_position + Vector2(0.0, -40.0))


func _draw_kuzushi_hint(j: Judoka, _attacker: Judoka) -> void:
	var mag: float = absf(j.kuzushi)
	if mag < 0.28:
		return
	var base: Vector2 = Vector2(j.torso.global_position.x, j.torso.global_position.y - 84.0)
	var dir_x: float = signf(j.kuzushi) * float(j.facing)
	var col: Color = Color("e3b24c") if mag < 0.6 else Color("cc4d3b")
	var tip: Vector2 = base + Vector2(dir_x * (12.0 + mag * 18.0), 0.0)
	grip_overlay.draw_line(base, tip, col, 3.0)
	grip_overlay.draw_line(tip, tip + Vector2(-dir_x * 6.0, -5.0), col, 2.4)
	grip_overlay.draw_line(tip, tip + Vector2(-dir_x * 6.0, 5.0), col, 2.4)


func _draw_out_warning(j: Judoka, timer_val: float) -> void:
	if timer_val <= 0.05:
		return
	var ratio: float = clampf(timer_val / MATE_TIME_LIMIT, 0.0, 1.0)
	grip_overlay.draw_arc(Vector2(j.torso.global_position.x, -195.0), 14.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 20, Color("d94b3b"), 4.0)
