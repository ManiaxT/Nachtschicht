extends Node
var bank={}
var sources=[]
var volume=0.5
var music_volume=0.5
var music_duck=1.0
var cur_duck=1.0
var testing_muted=false
var music_dir=""
var playlists={"menu":[],"game":[],"nuketown":[],"frostwacht":[],"hafen":[]}
var current_mode=""
var current_playlist=[]
var current_key=""
var current_track=""
var track_index=0
var active_slot=0
var fade_a=0.0
var fade_b=0.0
var music_a:AudioStreamPlayer
var music_b:AudioStreamPlayer
var index=0
var last_played={}
const RATE=44100
const EXACT_PITCH_SFX=["hit","headshot","kill","buy","bottle","forge","reward","level_up","start","power","ui_deny","box_tick"]
const DEBOUNCE_MS={"hit":42,"headshot":45,"kill":48,"step":90,"case_wood":90,"case_metal":90,"case_stone":90,"case_soft":90}

static func _sat(x:float, drive:float=1.35) -> float:
	return tanh(x*drive)/tanh(drive)

static func _dur(kind:String) -> float:
	match kind:
		"hit": return 0.065
		"headshot": return 0.19
		"kill": return 0.15
		"box_tick": return 0.08
		"ping": return .27
		"ui_deny": return 0.24
		"draw": return 0.22
		"case_wood","case_metal","case_stone","case_soft": return .19
		"step": return 0.16
		"pap_pistol_sup","pap_smg_sup": return 0.28
		"pap_smg": return 0.30
		"pap_pistol": return 0.36
		"pap_ar_sup","pap_lmg_sup": return 0.36
		"pap_ar": return 0.48
		"pap_lmg","pap_shotgun_sup","pap_needler": return 0.54
		"pap_flak": return 0.60
		"pap_shotgun": return 0.76
		"pap_sniper_sup","pap_railgun": return 0.68
		"pap_sniper": return 1.05
		"pistol_sup","smg_sup": return 0.22
		"smg": return 0.24
		"pistol": return 0.30
		"ar_sup","lmg_sup": return 0.30
		"ar": return 0.42
		"ar_ak","lmg","shotgun_sup","needler": return 0.46
		"shotgun_auto","dmr","flak": return 0.50
		"revolver","sniper_sup","railgun": return 0.62
		"shotgun": return 0.68
		"sniper": return 0.96
		"mag_out","mag_in","rack","shell_in": return 0.24
		"level_up": return 0.68
		"buy": return 0.44
		"bottle": return 0.88
		"forge": return 0.92
		"reward": return 0.95
		"start": return 1.25
		"power": return 1.15
		"dash": return 0.34
		"pulse": return 0.82
		"slide": return 0.72
		"hatch": return 0.62
		"knife": return 0.28
		"impact": return 0.22
		"pain": return 0.36
		"roar": return 0.86
		"groan": return 0.82
		_: return 0.36

func _ready():
	music_a=AudioStreamPlayer.new()
	music_b=AudioStreamPlayer.new()
	add_child(music_a)
	add_child(music_b)
	music_a.finished.connect(func(): _on_track_finished(0))
	music_b.finished.connect(func(): _on_track_finished(1))
	for i in 22:
		var s=AudioStreamPlayer.new()
		add_child(s)
		sources.append(s)
	var kinds=[
		"bang","pistol","revolver","pistol_sup",
		"smg","smg_sup",
		"shotgun","shotgun_auto","shotgun_sup",
		"ar","ar_ak","ar_sup",
		"sniper","dmr","sniper_sup",
		"lmg","lmg_sup",
		"railgun","needler","flak",
		"pap_pistol","pap_pistol_sup","pap_smg","pap_smg_sup",
		"pap_shotgun","pap_shotgun_sup","pap_ar","pap_ar_sup",
		"pap_sniper","pap_sniper_sup","pap_lmg","pap_lmg_sup",
		"pap_railgun","pap_needler","pap_flak",
		"hit","headshot","kill",
		"start","pain","buy","bottle","reward","level_up","power",
		"mag_out","mag_in","rack","shell_in","knife","roar","step","groan","impact","slide",
		"case_wood","case_metal","case_stone","case_soft",
		"draw","box_tick","ui_deny","hatch","dash","pulse","forge","ping"
	]
	for kind in kinds:
		bank[kind]=_synth(kind)
	if not bank.has("bang"): bank["bang"]=bank["ar"]

func _synth(kind:String) -> AudioStreamWAV:
	var w=AudioStreamWAV.new()
	w.format=AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate=RATE
	var dur=_dur(kind)
	var count=int(RATE*dur)
	var bytes=PackedByteArray()
	bytes.resize(count*2)
	var lp1=0.0
	var lp2=0.0
	var lp_hs=0.0
	var hp_prev=0.0
	var hp_in=0.0
	var phase1=0.0
	var phase2=0.0
	var rng=RandomNumberGenerator.new()
	rng.seed=kind.hash()
	var fade_len=maxf(120.0,RATE*0.008)
	var eff="ar" if kind=="bang" else kind
	for i in count:
		var t=float(i)/RATE
		var n=rng.randf_range(-1.0,1.0)
		lp1=lerpf(lp1,n,0.16)
		lp2=lerpf(lp2,lp1,0.09)
		hp_prev=0.88*(hp_prev+n-hp_in)
		hp_in=n
		var v=0.0
		match eff:
			# --- PISTOLS ---
			"pistol":
				phase1+=TAU*(lerpf(255.0,84.0,1.0-exp(-t*48.0)))/RATE
				phase2+=TAU*1920.0/RATE
				var crack=(hp_prev*0.85+n*0.45)*exp(-t*58.0)
				var body=sin(phase1)*0.68*exp(-t*28.0)+lp1*0.65*exp(-t*22.0)
				var slide_clk=(hp_prev*0.42+sin(phase2)*0.18)*exp(-absf(t-0.044)*240.0)
				var tail=lp1*0.26*exp(-absf(t-0.075)*28.0)
				v=_sat(crack+body+slide_clk+tail,1.55)
			"revolver":
				phase1+=TAU*(lerpf(165.0,48.0,1.0-exp(-t*26.0)))/RATE
				phase2+=TAU*1380.0/RATE
				var crack=(n*0.85+hp_prev*0.65)*exp(-t*26.0)
				var boom=(sin(phase1)*0.95+lp2*1.15)*exp(-t*12.0)
				var ring=sin(phase2)*0.16*exp(-t*22.0)
				var echo=lp1*0.38*exp(-absf(t-0.14)*13.0)+lp2*0.25*exp(-absf(t-0.27)*9.0)
				v=_sat(crack+boom+ring+echo,1.75)
			"pistol_sup":
				phase1+=TAU*(lerpf(210.0,78.0,1.0-exp(-t*55.0)))/RATE
				phase2+=TAU*2450.0/RATE
				var thwip=lp1*0.82*exp(-t*42.0)+sin(phase1)*0.48*exp(-t*44.0)
				var air=n*0.18*exp(-t*65.0)
				var clack=(hp_prev*0.52+sin(phase2)*0.22)*exp(-absf(t-0.040)*280.0)
				v=_sat(thwip+air+clack,1.25)*0.82
			# --- SMGs ---
			"smg":
				phase1+=TAU*(lerpf(320.0,118.0,1.0-exp(-t*68.0)))/RATE
				phase2+=TAU*2850.0/RATE
				var snap=(hp_prev*0.95+n*0.52)*exp(-t*70.0)
				var pop=sin(phase1)*0.56*exp(-t*38.0)+lp1*0.52*exp(-t*34.0)
				var bolt=(hp_prev*0.48+sin(phase2)*0.16)*exp(-absf(t-0.026)*260.0)
				var tail=lp1*0.18*exp(-absf(t-0.058)*40.0)
				v=_sat(snap+pop+bolt+tail,1.45)*0.92
			"smg_sup":
				phase1+=TAU*(lerpf(235.0,96.0,1.0-exp(-t*72.0)))/RATE
				phase2+=TAU*3100.0/RATE
				var phut=lp1*0.74*exp(-t*52.0)+sin(phase1)*0.34*exp(-t*58.0)
				var zip=(hp_prev*0.55+sin(phase2)*0.20)*exp(-absf(t-0.021)*320.0)
				v=_sat(phut+zip,1.2)*0.76
			# --- SHOTGUNS ---
			"shotgun":
				phase1+=TAU*(lerpf(128.0,36.0,1.0-exp(-t*18.0)))/RATE
				phase2+=TAU*1680.0/RATE
				var blast=(n*0.88+hp_prev*0.52)*exp(-t*18.0)
				var cannon=(sin(phase1)*1.08+lp2*1.45)*exp(-t*8.5)
				var echo=lp1*0.44*exp(-absf(t-0.14)*13.0)
				# Iconic pump-action chik-chak rack!
				var rack1=(hp_prev*0.72+sin(phase2)*0.28)*exp(-absf(t-0.31)*95.0)
				var rack2=(n*0.45+hp_prev*0.62+sin(phase2*0.84)*0.30)*exp(-absf(t-0.44)*110.0)
				v=_sat(blast+cannon+echo+rack1+rack2,1.9)
			"shotgun_auto":
				phase1+=TAU*(lerpf(138.0,42.0,1.0-exp(-t*22.0)))/RATE
				phase2+=TAU*1420.0/RATE
				var blast=(n*0.86+hp_prev*0.58)*exp(-t*20.0)
				var cannon=(sin(phase1)*0.96+lp2*1.25)*exp(-t*10.5)
				var bolt=(hp_prev*0.46+sin(phase2)*0.18)*exp(-absf(t-0.068)*150.0)
				var echo=lp1*0.36*exp(-absf(t-0.12)*16.0)
				v=_sat(blast+cannon+bolt+echo,1.8)
			"shotgun_sup":
				phase1+=TAU*(lerpf(110.0,36.0,1.0-exp(-t*20.0)))/RATE
				var thump=(sin(phase1)*0.98+lp2*1.38)*exp(-t*14.0)
				var hiss=lp1*0.46*exp(-t*20.0)+n*0.14*exp(-t*32.0)
				var clack=hp_prev*0.34*exp(-absf(t-0.10)*180.0)
				v=_sat(thump+hiss+clack,1.55)*0.88
			# --- ASSAULT RIFLES (STURMGEWEHRE) ---
			"ar":
				# Punchy 5.56 CoD rifle: distinctly fuller & meatier than SMGs!
				phase1+=TAU*(lerpf(192.0,62.0,1.0-exp(-t*34.0)))/RATE
				phase2+=TAU*2280.0/RATE
				var whip=(n*0.92+hp_prev*0.76)*exp(-t*44.0)
				var punch=(sin(phase1)*0.86+lp1*0.88+lp2*0.62)*exp(-t*19.0)
				var bcg=(hp_prev*0.44+sin(phase2)*0.15)*exp(-absf(t-0.046)*195.0)
				var room=lp1*0.36*exp(-absf(t-0.095)*20.0)+lp2*0.20*exp(-absf(t-0.18)*13.0)
				v=_sat(whip+punch+bcg+room,1.65)
			"ar_ak":
				# Throaty heavy 7.62 bark (AK-47 / SCAR-H)
				phase1+=TAU*(lerpf(154.0,50.0,1.0-exp(-t*26.0)))/RATE
				phase2+=TAU*1750.0/RATE
				var bark=(n*0.88+hp_prev*0.64)*exp(-t*32.0)
				var chest=(sin(phase1)*0.96+lp1*1.05+lp2*0.88)*exp(-t*15.0)
				var carrier=(hp_prev*0.58+sin(phase2)*0.24)*exp(-absf(t-0.052)*175.0)
				var room=lp1*0.42*exp(-absf(t-0.115)*17.0)
				v=_sat(bark+chest+carrier+room,1.8)
			"ar_sup":
				# Iconic tactical CoD suppressed rifle: low thwup + bolt clack + hush tail
				phase1+=TAU*(lerpf(168.0,62.0,1.0-exp(-t*40.0)))/RATE
				phase2+=TAU*2560.0/RATE
				var thwup=(lp1*0.92+lp2*0.55+sin(phase1)*0.62)*exp(-t*30.0)
				var hiss=n*0.16*exp(-t*48.0)
				var clack=(hp_prev*0.54+sin(phase2)*0.24)*exp(-absf(t-0.046)*220.0)
				v=_sat(thwup+hiss+clack,1.35)*0.84
			# --- SNIPERS & DMR ---
			"sniper":
				# Punchy, clean heavy bolt-action crack + full sub-cannon boom & smooth desert tail (full volume, zero harsh clipping)
				phase1+=TAU*(lerpf(136.0,38.0,1.0-exp(-t*18.0)))/RATE
				phase2+=TAU*960.0/RATE
				var crack=(lp1*0.92+hp_prev*0.48)*exp(-t*34.0)+n*0.22*exp(-t*65.0)
				var boom=(sin(phase1)*1.08+lp1*0.85+lp2*1.28)*exp(-t*9.5)
				var tail=(lp2*0.52+lp1*0.22)*exp(-t*3.8)*smoothstep(0.02,0.14,t)
				var ring=sin(phase2)*0.11*exp(-t*26.0)
				v=_sat(crack+boom+tail+ring,1.50)*0.98
			"dmr":
				phase1+=TAU*(lerpf(164.0,50.0,1.0-exp(-t*28.0)))/RATE
				phase2+=TAU*1720.0/RATE
				var crack=(lp1*0.90+hp_prev*0.52)*exp(-t*40.0)+n*0.20*exp(-t*70.0)
				var body=(sin(phase1)*0.96+lp1*0.78+lp2*0.95)*exp(-t*14.5)
				var tail=(lp2*0.36+lp1*0.14)*exp(-t*6.5)*smoothstep(0.015,0.09,t)
				v=_sat(crack+body+tail,1.48)*0.96
			"sniper_sup":
				phase1+=TAU*(lerpf(120.0,38.0,1.0-exp(-t*22.0)))/RATE
				phase2+=TAU*1680.0/RATE
				var thump=(sin(phase1)*0.92+lp2*1.25)*exp(-t*15.5)
				var whisper=lp1*0.46*exp(-t*13.0)*smoothstep(0.0,0.025,t)
				var bolt=(hp_prev*0.42+sin(phase2)*0.18)*exp(-absf(t-0.068)*210.0)
				v=_sat(thump+whisper+bolt,1.38)*0.86
			# --- LMGs ---
			"lmg":
				phase1+=TAU*(lerpf(142.0,46.0,1.0-exp(-t*28.0)))/RATE
				phase2+=TAU*3450.0/RATE
				var thud=(sin(phase1)*0.92+lp1*1.12+lp2*0.92)*exp(-t*18.0)
				var crack=(n*0.78+hp_prev*0.60)*exp(-t*36.0)
				var bolt=(hp_prev*0.56+sin(phase2*0.6)*0.22)*exp(-absf(t-0.032)*210.0)
				var chain=sin(phase2)*0.18*exp(-absf(t-0.062)*190.0)+hp_prev*0.28*exp(-absf(t-0.072)*240.0)
				v=_sat(thud+crack+bolt+chain,1.75)
			"lmg_sup":
				phase1+=TAU*(lerpf(132.0,48.0,1.0-exp(-t*34.0)))/RATE
				phase2+=TAU*3350.0/RATE
				var chug=(sin(phase1)*0.76+lp2*1.15)*exp(-t*26.0)
				var bolt=hp_prev*0.46*exp(-absf(t-0.030)*230.0)
				var chain=sin(phase2)*0.14*exp(-absf(t-0.056)*230.0)
				v=_sat(chug+bolt+chain,1.35)*0.84
			# --- SPECIALS ---
			"railgun":
				phase1+=TAU*(lerpf(2100.0,68.0,1.0-exp(-t*16.0)))/RATE
				phase2+=TAU*(lerpf(880.0,220.0,t/dur))/RATE
				var arc=(sin(phase1)*0.85+n*0.72*exp(-t*32.0))*exp(-t*10.5)
				var whine=sin(phase2)*0.38*exp(-t*6.5)
				var boom=lp2*1.15*exp(-t*9.0)
				v=_sat(arc+whine+boom,1.85)
			"needler":
				phase1+=TAU*(lerpf(1520.0,460.0,1.0-exp(-t*38.0)))/RATE
				phase2+=TAU*(lerpf(2420.0,980.0,t/dur))/RATE
				var ping=sin(phase1)*0.55*exp(-t*22.0)+sin(phase2)*0.34*exp(-t*18.0)
				var zip=(hp_prev*0.58+lp1*0.35)*exp(-t*34.0)
				v=_sat(ping+zip,1.4)*0.86
			"flak":
				phase1+=TAU*(lerpf(98.0,32.0,1.0-exp(-t*14.0)))/RATE
				phase2+=TAU*640.0/RATE
				var thoomp=(sin(phase1)*1.12+lp2*1.5)*exp(-t*10.5)
				var canister=sin(phase2)*0.34*exp(-t*26.0)+n*0.64*exp(-t*22.0)
				var burst=hp_prev*0.42*exp(-absf(t-0.16)*28.0)
				v=_sat(thoomp+canister+burst,1.85)
			# --- PACK-A-PUNCH WEAPON SOUNDS (classic booming Treyarch plasma-cannon character) ---
			"pap_pistol":
				phase1+=TAU*(lerpf(210.0,62.0,1.0-exp(-t*32.0)))/RATE
				phase2+=TAU*(lerpf(740.0,185.0,1.0-exp(-t*18.0)))/RATE
				var body=(sin(phase1)*0.95+lp1*0.82+lp2*0.65)*exp(-t*20.0)
				var plasma=(sin(phase2)*0.48+sin(phase2*1.498)*0.22)*exp(-t*16.0)
				var slide_clk=lp1*0.32*exp(-absf(t-0.048)*175.0)+hp_prev*0.18*exp(-absf(t-0.048)*260.0)
				v=_sat(body+plasma+slide_clk,1.7)*0.94
			"pap_pistol_sup":
				phase1+=TAU*(lerpf(185.0,60.0,1.0-exp(-t*40.0)))/RATE
				phase2+=TAU*(lerpf(560.0,155.0,1.0-exp(-t*22.0)))/RATE
				var thwip=(lp2*0.98+sin(phase1)*0.68)*exp(-t*30.0)
				var pulse=(sin(phase2)*0.30+sin(phase2*0.5)*0.20)*exp(-t*22.0)
				var clk=lp1*0.24*exp(-absf(t-0.042)*210.0)
				v=_sat(thwip+pulse+clk,1.35)*0.84
			"pap_smg":
				phase1+=TAU*(lerpf(255.0,84.0,1.0-exp(-t*44.0)))/RATE
				phase2+=TAU*(lerpf(860.0,235.0,1.0-exp(-t*28.0)))/RATE
				var punch=(sin(phase1)*0.82+lp1*0.68)*exp(-t*26.0)
				var zap=(sin(phase2)*0.46+sin(phase2*1.5)*0.18)*exp(-t*24.0)
				var snap=lp1*0.44*exp(-t*58.0)+hp_prev*0.16*exp(-absf(t-0.025)*260.0)
				v=_sat(punch+zap+snap,1.6)*0.92
			"pap_smg_sup":
				phase1+=TAU*(lerpf(205.0,72.0,1.0-exp(-t*52.0)))/RATE
				phase2+=TAU*(lerpf(620.0,185.0,1.0-exp(-t*34.0)))/RATE
				var phut=(lp2*0.88+sin(phase1)*0.56)*exp(-t*38.0)
				var pulse=(sin(phase2)*0.28)*exp(-t*30.0)
				var bolt=lp1*0.22*exp(-absf(t-0.022)*280.0)
				v=_sat(phut+pulse+bolt,1.3)*0.80
			"pap_shotgun":
				phase1+=TAU*(lerpf(118.0,32.0,1.0-exp(-t*15.0)))/RATE
				phase2+=TAU*(lerpf(540.0,110.0,1.0-exp(-t*11.0)))/RATE
				var cannon=(sin(phase1)*1.24+lp2*1.55)*exp(-t*7.8)
				var wave=(sin(phase2)*0.52+sin(phase2*1.498)*0.24)*exp(-t*9.5)
				var blast=(lp1*0.92+n*0.32)*exp(-t*16.0)
				var rack1=(lp1*0.48+sin(TAU*680.0*t)*0.22)*exp(-absf(t-0.34)*95.0)
				var rack2=(lp1*0.56+sin(TAU*520.0*t)*0.24)*exp(-absf(t-0.47)*105.0)
				v=_sat(cannon+wave+blast+rack1+rack2,1.95)
			"pap_shotgun_sup":
				phase1+=TAU*(lerpf(104.0,32.0,1.0-exp(-t*16.0)))/RATE
				phase2+=TAU*(lerpf(420.0,98.0,1.0-exp(-t*14.0)))/RATE
				var thoomp=(sin(phase1)*1.12+lp2*1.48)*exp(-t*11.5)
				var hum=(sin(phase2)*0.34+sin(phase2*0.5)*0.24)*exp(-t*12.5)
				var air=lp1*0.38*exp(-t*22.0)
				v=_sat(thoomp+hum+air,1.6)*0.90
			"pap_ar":
				# Deep iconic CoD PaP rifle: booming low-mid cannon + warm resonant energy roar!
				phase1+=TAU*(lerpf(162.0,48.0,1.0-exp(-t*24.0)))/RATE
				phase2+=TAU*(lerpf(680.0,155.0,1.0-exp(-t*14.0)))/RATE
				var chest=(sin(phase1)*1.08+lp1*0.95+lp2*0.92)*exp(-t*14.5)
				var energy=(sin(phase2)*0.48+sin(phase2*1.498)*0.24+sin(phase2*0.5)*0.20)*exp(-t*13.0)
				var whip=(lp1*0.56+hp_prev*0.24)*exp(-t*38.0)
				var echo=lp2*0.42*exp(-absf(t-0.12)*14.0)
				v=_sat(chest+energy+whip+echo,1.8)
			"pap_ar_sup":
				phase1+=TAU*(lerpf(145.0,48.0,1.0-exp(-t*30.0)))/RATE
				phase2+=TAU*(lerpf(520.0,140.0,1.0-exp(-t*18.0)))/RATE
				var thwup=(sin(phase1)*0.84+lp2*1.12)*exp(-t*22.0)
				var energy=(sin(phase2)*0.30+sin(phase2*0.5)*0.18)*exp(-t*19.0)
				var clack=lp1*0.28*exp(-absf(t-0.048)*195.0)
				v=_sat(thwup+energy+clack,1.45)*0.86
			"pap_sniper":
				phase1+=TAU*(lerpf(126.0,32.0,1.0-exp(-t*15.0)))/RATE
				phase2+=TAU*(lerpf(540.0,108.0,1.0-exp(-t*10.5)))/RATE
				var boom=(sin(phase1)*1.16+lp2*1.42)*exp(-t*8.2)
				var coil=(sin(phase2)*0.48+sin(phase2*1.498)*0.22+sin(phase2*0.5)*0.18)*exp(-t*8.5)
				var crack=(lp1*0.82+hp_prev*0.34)*exp(-t*30.0)
				var tail=(lp2*0.48+lp1*0.18)*exp(-t*3.5)*smoothstep(0.02,0.16,t)
				v=_sat(boom+coil+crack+tail,1.55)*0.98
			"pap_sniper_sup":
				phase1+=TAU*(lerpf(116.0,34.0,1.0-exp(-t*20.0)))/RATE
				phase2+=TAU*(lerpf(430.0,102.0,1.0-exp(-t*14.0)))/RATE
				var thump=(sin(phase1)*0.98+lp2*1.28)*exp(-t*13.5)
				var coil=(sin(phase2)*0.34+sin(phase2*0.5)*0.22)*exp(-t*12.0)
				var hush=lp1*0.38*exp(-t*12.5)*smoothstep(0.0,0.025,t)
				v=_sat(thump+coil+hush,1.42)*0.88
			"pap_lmg":
				phase1+=TAU*(lerpf(132.0,42.0,1.0-exp(-t*22.0)))/RATE
				phase2+=TAU*(lerpf(560.0,138.0,1.0-exp(-t*16.0)))/RATE
				var thud=(sin(phase1)*1.08+lp1*1.04+lp2*1.12)*exp(-t*13.5)
				var plasma=(sin(phase2)*0.44+sin(phase2*1.498)*0.20)*exp(-t*13.5)
				var bolt=lp1*0.34*exp(-absf(t-0.034)*180.0)+sin(TAU*1680.0*t)*0.10*exp(-absf(t-0.064)*200.0)
				v=_sat(thud+plasma+bolt,1.8)
			"pap_lmg_sup":
				phase1+=TAU*(lerpf(124.0,42.0,1.0-exp(-t*26.0)))/RATE
				phase2+=TAU*(lerpf(440.0,122.0,1.0-exp(-t*20.0)))/RATE
				var chug=(sin(phase1)*0.90+lp2*1.28)*exp(-t*20.0)
				var plasma=(sin(phase2)*0.26)*exp(-t*18.0)
				var bolt=lp1*0.24*exp(-absf(t-0.032)*210.0)
				v=_sat(chug+plasma+bolt,1.4)*0.86
			"pap_railgun":
				phase1+=TAU*(lerpf(980.0,54.0,1.0-exp(-t*13.0)))/RATE
				phase2+=TAU*(lerpf(520.0,145.0,t/dur))/RATE
				var arc=(sin(phase1)*0.92+lp1*0.82)*exp(-t*8.5)
				var roar=(sin(phase2)*0.48+sin(phase2*1.5)*0.20)*exp(-t*6.0)
				var boom=lp2*1.45*exp(-t*7.5)
				v=_sat(arc+roar+boom,1.95)
			"pap_needler":
				phase1+=TAU*(lerpf(920.0,260.0,1.0-exp(-t*26.0)))/RATE
				phase2+=TAU*(lerpf(1360.0,390.0,t/dur))/RATE
				var pulse=(sin(phase1)*0.56+sin(phase2)*0.26)*exp(-t*16.0)
				var punch=(lp1*0.62+sin(TAU*140.0*t)*0.34)*exp(-t*22.0)
				v=_sat(pulse+punch,1.5)*0.88
			"pap_flak":
				phase1+=TAU*(lerpf(92.0,28.0,1.0-exp(-t*12.0)))/RATE
				phase2+=TAU*(lerpf(460.0,96.0,1.0-exp(-t*12.0)))/RATE
				var thoomp=(sin(phase1)*1.25+lp2*1.68)*exp(-t*8.8)
				var energy=(sin(phase2)*0.48+sin(phase2*1.498)*0.22)*exp(-t*10.5)
				var burst=lp1*0.58*exp(-absf(t-0.16)*22.0)
				v=_sat(thoomp+energy+burst,1.95)
			# --- CoD HITMARKER / HEADSHOT / KILL ---
			"hit":
				phase1+=TAU*2650.0/RATE
				v=(hp_prev*0.78*exp(-t*155.0)+sin(phase1)*0.42*exp(-t*120.0))
				v=_sat(v,1.4)*0.92
			"headshot":
				# Warm, dull, satisfying crunch-thump (no harsh high-frequency ringing!).
				phase1+=TAU*(lerpf(210.0,62.0,1.0-exp(-t*36.0)))/RATE
				phase2+=TAU*620.0/RATE
				var thump=(sin(phase1)*0.92+lp2*1.15)*exp(-t*28.0)
				var crunch=lp1*0.72*exp(-t*62.0)
				var knock=(sin(phase2)*0.22+sin(phase2*1.5)*0.08)*exp(-t*32.0)
				lp_hs=lerpf(lp_hs,_sat(thump+crunch+knock,1.45)*0.90,0.24)
				v=lp_hs
			"kill":
				phase1+=TAU*(lerpf(185.0,68.0,1.0-exp(-t*32.0)))/RATE
				phase2+=TAU*990.0/RATE
				v=_sat(sin(phase1)*0.68*exp(-t*30.0)+sin(phase2)*0.24*exp(-t*24.0)+hp_prev*0.24*exp(-t*65.0),1.3)*0.88
			# --- GAMEPLAY & UI ---
			"start":
				# Dramatic CoD round-start low brass/bell swell
				var swell=smoothstep(0.0,0.16,t)*exp(-t*2.1)
				var f1=73.42
				v=(sin(TAU*f1*t)*0.52+sin(TAU*f1*1.5*t)*0.30+sin(TAU*f1*2.003*t)*0.26+sin(TAU*293.66*t)*0.12*exp(-t*3.2))*swell
				v=_sat(v,1.4)*0.86
			"power":
				# Breaker slam + turbine spin-up
				var slam=(lp1*0.95+sin(TAU*92.0*t)*0.68)*exp(-t*22.0)
				var freq=lerpf(65.0,520.0,pow(clampf(t/dur,0.0,1.0),1.4))
				phase1+=TAU*freq/RATE
				var hum=(sin(phase1)*0.42+sin(phase1*2.0)*0.18)*smoothstep(0.05,0.18,t)*exp(-maxf(0.0,t-0.75)*7.0)
				v=_sat(slam+hum,1.5)*0.88
			"reward":
				var notes=[330.0,440.0,554.37,659.25]
				var idx=mini(3,int(t*7.2))
				var local=t-idx/7.2
				v=(sin(TAU*notes[idx]*t)*0.46+sin(TAU*notes[idx]*2.0*t)*0.16)*exp(-local*5.5)*exp(-t*1.2)
				v=_sat(v,1.25)*0.86
			"level_up":
				var notes=[523.25,659.25,783.99,1046.5]
				var idx=mini(3,int(t*11.5))
				var local=t-idx/11.5
				v=(sin(TAU*notes[idx]*t)*0.44+sin(TAU*notes[idx]*1.5*t)*0.16)*exp(-local*6.0)
				if t>0.34: v+=(sin(TAU*523.25*t)*0.20+sin(TAU*1046.5*t)*0.22)*exp(-(t-0.34)*4.2)
				v=_sat(v,1.2)*0.85
			"bottle":
				var pop=hp_prev*0.82*exp(-t*70.0)+sin(TAU*1380.0*t)*0.42*exp(-t*18.0)
				var fizz=0.0
				var chime=0.0
				if t>0.12:
					var u=t-0.12
					fizz=(hp_prev*0.32+lp1*0.42)*exp(-u*4.8)
					var notes=[587.33,783.99,1046.5]
					var idx=mini(2,int(u*6.5))
					chime=sin(TAU*notes[idx]*u)*0.34*exp(-(u-idx/6.5)*5.0)
				v=_sat(pop+fizz+chime,1.3)*0.9
			"forge":
				var anvil=(lp1*0.85+sin(TAU*72.0*t)*0.65)*exp(-t*16.0)
				var ring=0.0
				if t>0.09:
					var u=t-0.09
					ring=(sin(TAU*440.0*u)*0.34+sin(TAU*660.0*u)*0.26+sin(TAU*1320.0*u)*0.16+sin(TAU*1760.0*u)*0.10)*exp(-u*3.6)
				v=_sat(anvil+ring,1.45)*0.92
			"buy":
				var u=maxf(0.0,t-0.075)
				v=sin(TAU*880.0*t)*0.34*exp(-t*14.0)
				if t>0.075: v+=sin(TAU*1318.5*u)*0.38*exp(-u*9.0)+sin(TAU*2637.0*u)*0.16*exp(-u*16.0)
				v=_sat(v,1.2)*0.82
			"ping":
				var u=maxf(0.,t-.058)
				v=.29*sin(TAU*932.*t)*exp(-t*28.)+.32*sin(TAU*1397.*u)*exp(-u*17.)
			"ui_deny":
				var b1=sin(TAU*155.0*t)*0.45*exp(-t*28.0)
				var b2=sin(TAU*122.0*maxf(0.0,t-0.095))*0.48*exp(-absf(t-0.095)*28.0)
				v=_sat(b1+b2,1.5)*0.72
			"box_tick":
				v=_sat((hp_prev*0.58+sin(TAU*1120.0*t)*0.36)*exp(-t*85.0),1.3)*0.68
			"mag_out":
				v=_sat((hp_prev*.65+sin(TAU*1750.*t)*.24)*exp(-t*65.)+n*.20*exp(-absf(t-.06)*41.),1.4)
			"mag_in","shell_in":
				var hz=460. if kind=="shell_in" else 220.
				v=_sat((lp1*.85+sin(TAU*hz*t)*.42+hp_prev*.38)*exp(-t*52.)+hp_prev*.34*exp(-absf(t-.042)*94.),1.45)
			"rack":
				v=_sat((hp_prev*.65+n*.28)*exp(-t*48.)+(hp_prev*.72+sin(TAU*2100.*t)*.32)*exp(-absf(t-.09)*92.),1.45)
			"draw":
				v=_sat((hp_prev*0.52+sin(TAU*1680.0*t)*0.18+sin(TAU*2340.0*t)*0.14)*exp(-t*32.0),1.25)*0.72
			"knife":
				v=_sat((lp1*1.15+hp_prev*0.42)*exp(-absf(t-0.12)*26.0),1.35)*0.9
			"impact":
				phase1+=TAU*(lerpf(185.0,55.0,1.0-exp(-t*40.0)))/RATE
				v=_sat((sin(phase1)*0.82+lp1*0.75+n*0.36)*exp(-t*28.0),1.65)
			"dash":
				phase1+=TAU*(lerpf(175.0,62.0,t/dur))/RATE
				v=_sat((lp1*1.05+hp_prev*0.28+sin(phase1)*0.24)*sin(PI*clampf(t/dur,0.0,1.0))*exp(-t*4.5),1.35)
			"pulse":
				phase1+=TAU*(lerpf(160.0,36.0,1.0-exp(-t*18.0)))/RATE
				v=_sat((sin(phase1)*0.88+lp2*1.18)*exp(-t*5.6)+sin(TAU*520.0*t)*0.12*exp(-t*9.5),1.7)
			"slide":
				v=_sat((lp1*0.82+hp_prev*0.22+sin(TAU*64.0*t)*0.16)*exp(-t*2.6)*(0.84+0.16*sin(110.0*t)),1.3)*0.8
			"hatch":
				v=_sat((lp1*0.80+sin(TAU*310.0*t)*0.40+sin(TAU*840.0*t)*0.22)*(exp(-t*16.0)+exp(-absf(t-0.25)*18.0)),1.45)
			"case_wood","case_metal","case_stone","case_soft":
				var ring=sin(TAU*3360.*t)+.54*sin(TAU*5010.*t)
				var click=hp_prev*.65*exp(-t*195.)
				match kind:
					"case_soft": v=(lp1+.15*ring)*exp(-t*87.)*.46
					"case_wood": v=click*.65+(.55*sin(TAU*395.*t)+.32*sin(TAU*721.*t)+.36*lp1)*exp(-t*59.)+.11*ring*exp(-t*62.)
					"case_metal": v=click+.28*ring*exp(-t*24.)+.18*sin(TAU*1790.*t)*exp(-t*30.)
					_: v=click+.33*ring*exp(-t*34.)
			"step":
				v=_sat((lp1*0.58+sin(TAU*74.0*t)*0.28+hp_prev*0.18)*exp(-t*32.0),1.25)*0.72
			"pain":
				phase1+=TAU*(lerpf(152.0,58.0,1.0-exp(-t*24.0)))/RATE
				v=_sat((lp1*0.95+sin(phase1)*0.55)*exp(-t*11.0),1.55)
			"roar":
				var mod=sin(TAU*(76.0+8.0*sin(26.0*t))*t)
				v=_sat((lp1*1.1+mod*0.48)*sin(PI*clampf(t/dur,0.0,1.0))*(0.7+0.3*sin(22.0*t)),1.55)*0.84
			"groan":
				var mod=sin(TAU*(108.0-22.0*t+sin(72.0*t)*0.45)*t)
				v=_sat((lp2*0.72+mod*0.26)*sin(PI*clampf(t/dur,0.0,1.0)),1.2)*0.68
			_:
				v=lp1*exp(-t*18.0)
		var env=minf(1.0,float(count-i)/fade_len)*minf(1.0,float(i)/60.0)
		bytes.encode_s16(i*2,int(clampf(v*env,-1.0,1.0)*27500.0))
	w.data=bytes
	return w

func hatch(at):
	if volume<=0 or not bank.has("hatch"): return
	var s=AudioStreamPlayer3D.new()
	add_child(s)
	s.global_position=at+Vector3.UP*0.5
	s.stream=bank["hatch"]
	s.unit_size=8.0
	s.max_distance=28.0
	s.volume_db=linear_to_db(0.76*volume)
	s.finished.connect(s.queue_free)
	s.play()

func play_sfx(kind,pitch=1.0,vol_scale=1.0):
	if volume<=0 or not bank.has(kind): return
	if DEBOUNCE_MS.has(kind):
		var now=Time.get_ticks_msec()
		if now-int(last_played.get(kind,-9999))<DEBOUNCE_MS[kind]: return
		last_played[kind]=now
	var v=sources[index]
	index=(index+1)%sources.size()
	v.stream=bank[kind]
	v.volume_db=linear_to_db(clampf(0.68*volume*vol_scale,0.001,1.0))
	var jitter=randf_range(0.985,1.015) if kind in EXACT_PITCH_SFX else randf_range(0.96,1.04)
	v.pitch_scale=clampf(pitch*jitter,0.4,2.4)
	v.play()

func ensure_music_folders():
	if music_dir=="": return
	for sub in ["","menu","game","nuketown","frostwacht","hafen"]:
		var target=music_dir if sub=="" else music_dir.path_join(sub)
		DirAccess.make_dir_recursive_absolute(target)
	var readme=music_dir.path_join("LIESMICH.txt")
	if not FileAccess.file_exists(readme):
		var f=FileAccess.open(readme,FileAccess.WRITE)
		if f:
			f.store_line("NACHTSCHICHT — EIGENE MUSIK (MP3)")
			f.store_line("==================================")
			f.store_line("")
			f.store_line("Lege einfach eigene .mp3-Dateien in die passenden Unterordner:")
			f.store_line("  music\\menu\\        -> Musik im Hauptmenü, Editor & Endbildschirm")
			f.store_line("  music\\game\\        -> Standard-Musik im Spiel (alle Karten)")
			f.store_line("  music\\nuketown\\    -> Optional: eigene Musik nur für Nuketown")
			f.store_line("  music\\frostwacht\\  -> Optional: eigene Musik nur für Frostwacht")
			f.store_line("  music\\hafen\\       -> Optional: eigene Musik nur für Hafen")
			f.store_line("")
			f.store_line("Alternativ funktionieren auch einzelne Dateien direkt in music\\:")
			f.store_line("  menu.mp3, game.mp3 (oder ingame.mp3), nuketown.mp3, frostwacht.mp3, hafen.mp3")
			f.store_line("")
			f.store_line("Mehrere MP3s in einem Ordner werden zufällig gemischt und automatisch weiter abgespielt.")
			f.store_line("Nach dem Einfügen einfach im Spiel auf 'Neu laden' klicken (oder neu starten).")
			f.close()

func init_music(is_testing=false):
	testing_muted=is_testing
	if not OS.has_feature("editor"):
		music_dir=OS.get_executable_path().get_base_dir().path_join("music")
	else:
		var export_dir=ProjectSettings.globalize_path("res://../output/Windows")
		music_dir=export_dir.path_join("music") if DirAccess.dir_exists_absolute(export_dir) else ProjectSettings.globalize_path("res://music")
	if not is_testing: ensure_music_folders()
	reload_music()

func reload_music():
	var next={"menu":[],"game":[],"nuketown":[],"frostwacht":[],"hafen":[]}
	var roots=[]
	for cand in [music_dir,ProjectSettings.globalize_path("res://music"),ProjectSettings.globalize_path("user://music")]:
		if cand=="": continue
		var norm=cand.simplify_path().to_lower()
		var seen=false
		for r in roots:
			if r.simplify_path().to_lower()==norm: seen=true; break
		if not seen: roots.append(cand)
	for root in roots:
		if not DirAccess.dir_exists_absolute(root): continue
		for key in next.keys():
			var sub=root.path_join(key)
			if DirAccess.dir_exists_absolute(sub):
				var da=DirAccess.open(sub)
				if da:
					da.list_dir_begin()
					var fn=da.get_next()
					while fn!="":
						if not da.current_is_dir() and fn.to_lower().ends_with(".mp3"):
							var fp=sub.path_join(fn)
							if not next[key].has(fp): next[key].append(fp)
						fn=da.get_next()
					da.list_dir_end()
			var single=root.path_join(key+".mp3")
			if FileAccess.file_exists(single) and not next[key].has(single):
				next[key].append(single)
		var ingame=root.path_join("ingame.mp3")
		if FileAccess.file_exists(ingame) and not next["game"].has(ingame):
			next["game"].append(ingame)
	playlists=next
	if current_mode!="":
		set_music_mode(current_mode,music_duck,true)

func set_music_mode(mode,duck=1.0,force=false):
	current_mode=mode
	music_duck=duck
	var key="menu" if mode=="menu" else (mode if playlists.has(mode) and not playlists[mode].is_empty() else "game")
	var list=playlists.get(key,[])
	if not force and key==current_key and list.size()==current_playlist.size() and not list.is_empty():
		return
	current_key=key
	if list.is_empty():
		current_playlist=[]
		current_track=""
		track_index=0
		active_slot=-1
		return
	current_playlist=list.duplicate()
	if current_playlist.size()>1: current_playlist.shuffle()
	track_index=0
	_play_path(current_playlist[0],current_playlist.size()==1)

func _play_path(path,single_loop):
	if testing_muted:
		current_track=path.get_file().get_basename()
		return
	var f=FileAccess.open(path,FileAccess.READ)
	if not f: return
	var bytes=f.get_buffer(f.get_length())
	f.close()
	if bytes.is_empty(): return
	var stream=AudioStreamMP3.new()
	stream.data=bytes
	stream.loop=single_loop
	active_slot=0 if active_slot!=0 else 1
	var pl=music_a if active_slot==0 else music_b
	pl.stream=stream
	pl.volume_db=-80.0
	if active_slot==0: fade_a=0.01
	else: fade_b=0.01
	current_track=path.get_file().get_basename()
	pl.play()

func _on_track_finished(slot):
	if slot!=active_slot or current_playlist.size()<=1: return
	track_index+=1
	if track_index>=current_playlist.size():
		current_playlist.shuffle()
		track_index=0
	_play_path(current_playlist[track_index],false)

func next_track():
	if current_playlist.is_empty(): return
	if current_playlist.size()==1:
		_play_path(current_playlist[0],true)
		return
	track_index=(track_index+1)%current_playlist.size()
	_play_path(current_playlist[track_index],false)

func open_music_folder():
	if testing_muted or music_dir=="": return
	ensure_music_folders()
	OS.shell_open(music_dir)

func _process(dt):
	if music_a==null or music_b==null: return
	cur_duck=move_toward(cur_duck,music_duck,dt*3.2)
	var ta=1.0 if active_slot==0 and not current_playlist.is_empty() else 0.0
	var tb=1.0 if active_slot==1 and not current_playlist.is_empty() else 0.0
	fade_a=move_toward(fade_a,ta,dt*1.35)
	fade_b=move_toward(fade_b,tb,dt*1.35)
	var eff=0.0 if testing_muted else clampf(music_volume*cur_duck*0.72,0.0,1.0)
	var va=eff*fade_a
	var vb=eff*fade_b
	music_a.volume_db=-80.0 if va<=0.001 else linear_to_db(va)
	music_b.volume_db=-80.0 if vb<=0.001 else linear_to_db(vb)
	if fade_a<=0.001 and ta==0.0 and music_a.playing: music_a.stop()
	if fade_b<=0.001 and tb==0.0 and music_b.playing: music_b.stop()
