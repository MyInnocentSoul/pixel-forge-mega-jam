extends ColorRect

@onready var continue_button: Button = %ContinueButton

@onready var volume_music_slider: HSlider = %VolumeMusicSlider
@onready var volume_speech_slider: HSlider = %VolumeSpeechSlider
@onready var volume_sfx_slider: HSlider = %VolumeSFXSlider
@onready var volume_master_slider: HSlider = %VolumeMasterSlider
@onready var sensitivity_slider: HSlider = %SensitivitySlider
@onready var click_sound_2: AudioStreamPlayer = %ClickSound2
@onready var click_sound: AudioStreamPlayer = %ClickSound

func _ready() -> void:
	sensitivity_slider.value = Global.mouse_sens*10
	sensitivity_slider.value_changed.connect(sens_change)
	sensitivity_slider.drag_started.connect(slider_pick)
	sensitivity_slider.drag_ended.connect(slider_pick)

	volume_master_slider.value = Global.volume_master
	volume_master_slider.value_changed.connect(volume_change_master)
	volume_master_slider.drag_started.connect(slider_pick)
	volume_master_slider.drag_ended.connect(slider_pick)

	volume_sfx_slider.value = Global.volume_sound
	volume_sfx_slider.value_changed.connect(volume_change_sound)
	volume_sfx_slider.drag_started.connect(slider_pick)
	volume_sfx_slider.drag_ended.connect(slider_pick)

	volume_speech_slider.value = Global.volume_speech
	volume_speech_slider.value_changed.connect(volume_change_speech)
	volume_speech_slider.drag_started.connect(slider_pick)
	volume_speech_slider.drag_ended.connect(slider_pick)

	volume_music_slider.value = Global.volume_music
	volume_music_slider.value_changed.connect(volume_change_music)
	volume_music_slider.drag_started.connect(slider_pick)
	volume_music_slider.drag_ended.connect(slider_pick)

	continue_button.pressed.connect(button_continue)
	Global.gamemode_changed.connect(sync_visibility)
	sync_visibility()

func sync_visibility() -> void:
	visible = (Global.gamemode == Global.GAMEMODE.PAUSE)

func button_continue() -> void:
	click_sound.play()
	Global.gamemode = Global.GAMEMODE.WALK

func _input(event: InputEvent) -> void:
	if continue_button.disabled:
		return
	if event.is_action_pressed("Pause"):
		if Global.gamemode == Global.GAMEMODE.PAUSE:
			Global.gamemode = Global.GAMEMODE.WALK

func sens_change(value) -> void:
	Global.mouse_sens = value/10
func volume_change_master(value) -> void:
	Global.volume_master = value
func volume_change_sound(value) -> void:
	Global.volume_sound = value
func volume_change_speech(value) -> void:
	Global.volume_speech = value
func volume_change_music(value) -> void:
	Global.volume_music = value
func slider_pick(_fake_var=null) -> void:
	click_sound_2.play()
