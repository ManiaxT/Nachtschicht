extends RefCounted

# A zero percentage keeps the platform's original automatic rendering policy.
const PERCENTAGES=[0,50,67,75,85,100]
const SIZES=[Vector2i(640,360),Vector2i(800,450),Vector2i(960,540),
	Vector2i(1280,720),Vector2i(1366,768),Vector2i(1600,900),
	Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3840,2160)]
var percent=0
var preferred=Vector2i.ZERO
var chromebook=false

func restore(cfg):
	var scale=cfg.get_value("option","render_prozent",0)
	var size=cfg.get_value("option","fenstergroesse",Vector2i.ZERO)
	percent=scale if scale is int and scale in PERCENTAGES else 0
	preferred=size if size is Vector2i and size in SIZES else Vector2i.ZERO

func write_to(cfg):
	cfg.set_value("option","render_prozent",percent)
	cfg.set_value("option","fenstergroesse",preferred)

func scale_for(size:Vector2i) -> float:
	if percent>0: return percent*.01
	if not chromebook: return 1.
	return clampf(sqrt(960.*540./maxi(1,size.x*size.y)),.25,.85)

func fit(window:Window):
	if window.size.x>0 and window.size.y>0:
		window.scaling_3d_scale=scale_for(window.size)

func available_sizes(area:Vector2i):
	var choices=[]
	for size in SIZES:
		if size.x<=area.x and size.y<=area.y: choices.append(size)
	return choices

func apply_size(window:Window,step=0):
	if preferred==Vector2i.ZERO and step==0: return
	if DisplayServer.get_name()=="headless": return
	var area=DisplayServer.screen_get_usable_rect(window.current_screen)
	var choices=available_sizes(area.size)
	if choices.is_empty(): return
	if step!=0:
		var index=choices.find(window.size)
		if index<0:
			index=0
			while index<choices.size() and choices[index].x<window.size.x: index+=1
			if step>0: index-=1
		preferred=choices[posmod(index+step,choices.size())]
	if preferred not in choices: return
	if step!=0: window.mode=Window.MODE_WINDOWED
	if window.mode!=Window.MODE_WINDOWED: return
	window.size=preferred
	if DisplayServer.get_name()!="Wayland":
		window.position=area.position+(area.size-preferred)/2

func cycle(window:Window,action,step):
	if action=="render_scale":
		percent=PERCENTAGES[posmod(PERCENTAGES.find(percent)+step,PERCENTAGES.size())]
	else:
		apply_size(window,step)
	fit(window)

func scale_label(size:Vector2i):
	var pixels=Vector2i((Vector2(size)*scale_for(size)).round())
	var mode="Auto" if percent==0 else str(percent)+" %"
	return "3D-Auflösung  %s  ·  %d × %d"%[mode,pixels.x,pixels.y]
