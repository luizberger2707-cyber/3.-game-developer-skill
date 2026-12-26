extends Node
## Original procedural ambient score: layered pad, bass pulse and arpeggiated motif.
## This is an original synth placeholder; replace/augment with recorded master tracks before release.
var player: AudioStreamPlayer
var playback: AudioStreamGeneratorPlayback
var sample_clock := 0
var region := "ashen"
var phase := 0.0
const RATE := 22050
const BPM_BY_REGION := {"ashen":72.0,"emerald_forest":82.0,"sunken_abyss":66.0,"bone_desert":88.0,"sky_city":76.0,"frozen_mountains":60.0,"eternal_volcano":96.0,"cursed_swamp":68.0,"mushroom_kingdom":90.0,"forgotten_cathedral":64.0,"soul_garden":74.0,"mechanical_empire":104.0,"lost_ocean":70.0,"fractured_dimension":112.0,"ancient_throne":58.0}
const SCALES := {"ashen":[0,3,5,7,10,12,15,17],"emerald_forest":[0,2,4,7,9,12,14,16],"sunken_abyss":[0,3,5,6,10,12,15,17],"bone_desert":[0,2,5,7,9,12,14,17],"sky_city":[0,2,4,7,9,12,14,16],"frozen_mountains":[0,2,5,7,9,12,14,17],"eternal_volcano":[0,3,5,7,10,12,15,17],"cursed_swamp":[0,3,5,6,10,12,15,17],"mushroom_kingdom":[0,2,3,7,9,12,14,15],"forgotten_cathedral":[0,3,5,7,10,12,15,17],"soul_garden":[0,2,4,7,9,12,14,16],"mechanical_empire":[0,1,5,7,8,12,13,17],"lost_ocean":[0,2,5,7,9,12,14,17],"fractured_dimension":[0,1,4,7,8,11,12,16],"ancient_throne":[0,3,5,6,10,12,15,17]}
const ROOTS := {"ashen":45,"emerald_forest":50,"sunken_abyss":42,"bone_desert":47,"sky_city":52,"frozen_mountains":44,"eternal_volcano":40,"cursed_swamp":43,"mushroom_kingdom":48,"forgotten_cathedral":46,"soul_garden":53,"mechanical_empire":41,"lost_ocean":45,"fractured_dimension":49,"ancient_throne":38}
func _ready() -> void:
 var bus := AudioServer.get_bus_index("Music")
 if bus < 0:
  AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count-1,"Music")
 player = AudioStreamPlayer.new(); player.bus = "Music"; add_child(player)
 var stream := AudioStreamGenerator.new(); stream.mix_rate=RATE; stream.buffer_length=2.5
 player.stream=stream; player.play(); playback=player.get_stream_playback() as AudioStreamGeneratorPlayback
func play_region(id: String) -> void:
 region=id if ROOTS.has(id) else "ashen"
func _process(_delta: float) -> void:
 if playback == null: return
 var count := playback.get_frames_available()
 if count <= 0: return
 var buffer := PackedVector2Array()
 var root := int(ROOTS.get(region,45))
 var bpm := float(BPM_BY_REGION.get(region,72.0))
 var scale: Array = SCALES.get(region,SCALES["ashen"])
 var beat_samples := int(RATE*60.0/bpm/2.0)
 for i in range(count):
  var t := float(sample_clock)/RATE
  var beat := int(sample_clock/beat_samples)
  var within := float(sample_clock%beat_samples)/beat_samples
  var chord_step := int(beat/4)%4
  var chord := [0,3,5,7]
  var chord_root: int = root + int(chord[chord_step])
  var pad := 0.0
  for interval in [0,7,12]:
   var hz := _midi_hz(chord_root+interval)
   pad += sin(TAU*hz*t)*0.025
  var bass_hz := _midi_hz(root-12)
  var bass_env := 0.55+0.45*cos(TAU*within)
  var bass := sin(TAU*bass_hz*t)*0.075*bass_env
  var arp_index := (beat+int(beat/8))%scale.size()
  var arp_hz := _midi_hz(root+12+int(scale[arp_index]))
  var arp_env := exp(-within*5.0)
  var arp := (sin(TAU*arp_hz*t)+0.25*sin(TAU*arp_hz*2.0*t))*0.045*arp_env
  var shimmer := sin(TAU*_midi_hz(root+24)*t+sin(t*0.17))*0.012
  var sample := clampf(pad+bass+arp+shimmer,-0.25,0.25)
  buffer.append(Vector2(sample,sample))
  sample_clock += 1
 playback.push_buffer(buffer)
func _midi_hz(note: int) -> float: return 440.0*pow(2.0,(float(note)-69.0)/12.0)
