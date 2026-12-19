extends RefCounted

const UP=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const OXIDE="ae5128"
const STEEL="334651"
const BLACK="17212a"
const PAINT="c68b3d"
const BULB="!ffbd6d"
const RED="!ff4423"

# Keep the distant infrastructure and the small fittings independent of the
# random stream used for gates, weapons and the mission.
static func horizon(y):
	crane(y,Vector3(-8,0,-107),X,29.,1.4)
	crane(y,Vector3(39,0,-24),-X,24.,1.12)
	crane(y,Vector3(14,0,67),-X,21.,1.34)
	crane(y,Vector3(-14,0,15),Z,23.,1.14)
	crane(y,Vector3(133,0,12),Z,27.,1.21)
	for i in 5:
		var root=Vector3(21,0,21)+X.rotated(UP,TAU*i/5.0+.11)*157.
		for j in 2:
			var base=root+Vector3(j*4.5,0,j*1.1)
			var top=base+UP*(26+4*j-2*(i%3))
			y.pipe(base,top,1.31,STEEL)
			for k in 3:
				var collar=top-UP*(.72+k*2.88)
				y.pipe(collar-UP*1.28,collar,1.35,OXIDE)
			y.pipe(top-UP*.46,top,1.61,BLACK)
			y.pipe(top,top+UP*.34,1.42,RED)
			if j==1: y.steam(top+UP*.23,18.,28.)

static func crane(y,foot,axis,height,scale):
	var side=axis.cross(UP)
	var head=foot+UP*height
	var crown=head+UP*8.46*scale
	var front=head+axis*20*scale+UP*2.05*scale
	var tail=head-axis*7.5*scale
	var carriage=head+axis*13.8*scale+UP*1.41*scale
	# Cross-braced portal legs, paired top chords and a suspended spreader.
	for s in [-1,1]:
		var base=foot+side*s*1.46
		for k in [-1,1]:
			var rail=base+axis*k*1.41
			y.pipe(rail,rail+UP*height,.255,OXIDE)
		for level in 7:
			var p=base+UP*(height*level/7.)
			var next=base+UP*(height*(level+1)/7.)
			var cross=axis*1.41*(1 if level%2 else -1)
			y.pipe(p+cross,next-cross,.109,OXIDE)
			y.pipe(p+cross,p-cross,.122,STEEL)
		var upper=crown+side*s*.58
		y.pipe(head+side*s*1.4-axis*2.1,upper,.195,OXIDE)
		y.pipe(head+side*s*1.4+axis*2.1,upper,.195,OXIDE)
		y.pipe(upper,front+side*s*.66,.057,BLACK)
		y.pipe(upper,carriage+side*s*.66,.042,BLACK)
		y.pipe(upper,tail+side*s*.86,.067,BLACK)
		y.pipe(tail+side*s*.95,head+side*s*.95,.22,STEEL)
		var root=head+side*s*.81
		var end=front+side*s*.81
		y.pipe(root,end,.155,OXIDE)
		y.pipe(root+UP*1.21,end+UP*1.21,.113,PAINT)
		for k in 18:
			var a=root.lerp(end,k/18.)+UP*(k%2)*1.21
			var b=root.lerp(end,(k+1)/18.)+UP*((k+1)%2)*1.21
			y.pipe(a,b,.083,OXIDE)
		var cable=carriage+axis*s*.61
		y.pipe(cable,cable-UP*6.66,.044,BLACK)
	y.box(y,head-UP*.45,Vector3(5.62,.76,5.62),STEEL)
	y.box(y,crown,Vector3(1.46,.38,1.46),STEEL)
	y.box(y,crown+UP*.37,Vector3(.32,.43,.32),RED)
	y.box(y,tail,Vector3(3,2.52,3),STEEL)
	y.box(y,head+axis*2.2+UP*1.26,Vector3(2.42,2.34,2.42),PAINT)
	y.box(y,head+axis*2.2+UP*1.6,Vector3(2.47,.73,2.47),"!ffb65c")
	y.box(y,head+axis*2.2+UP*2.57,Vector3(2.81,.24,2.81),BLACK)
	y.box(y,front+UP*1.29,Vector3(.37,.35,.37),RED)
	y.box(y,carriage,Vector3(1.66,.74,1.66),PAINT)
	var hook=carriage-UP*6.65
	y.box(y,hook,Vector3(1.5,.57,1.5),OXIDE)
	y.box(y,hook-UP*.28,Vector3(1.56,.16,1.56),PAINT)
	var prev=hook
	for i in 9:
		var a=i*.633
		var next=hook-UP*(.84-.38*cos(a))+axis*.38*sin(a)
		y.pipe(prev,next,.097,BLACK)
		prev=next

static func cargo(y,q,h):
	# Container corrugations, corner castings and a small freight placard.
	for s in [-1,1]:
		for normal in [s*X,s*Z]:
			var across=normal.cross(UP)
			var w=across.abs()
			var d=normal.abs()
			var face=q+normal*1.068
			for i in range(-4,5):
				y.box(y,face+across*i*.183+UP*h*.48,w*.054+UP*(h-.36)+d*.069,STEEL)
			y.box(y,face+UP*.104,w*2.13+UP*.18+d*.173,BLACK)
			for k in [-1,1]:
				var end=face+across*k*.935
				y.box(y,end+UP*h*.5,w*.124+UP*h+d*.112,BLACK)
				y.box(y,end+UP*(h-.21),w*.235+UP*.21+d*.13,OXIDE)
				y.box(y,end+normal*.072+UP*(h-.21),w*.116+UP*.069+d*.018,"0c1416")
			var tag=face+normal*.069+UP*(h-.60)+across*.42
			y.box(y,tag,w*.59+UP*.379+d*.033,"b9bdaf")
			for i in 3:
				y.box(y,tag+normal*.023+UP*(.081-.063*i),w*(.445-.074*i)+UP*.034+d*.022,BLACK)
			for i in 5:
				y.box(y,face+normal*.066+UP*.293-across*.492+across*i*.112,w*.056+UP*.121+d*.031,PAINT)

static func power_box(y,face,normal,across):
	var frame=Basis(across,UP,normal)
	var width=X
	var depth=Z
	y.angled(face,width*.84+depth*.203+UP*1.18,BLACK,frame)
	y.angled(face+normal*.112,width*.74+depth*.065+UP*1.07,STEEL,frame)
	for s in [-1,1]:
		var lead=face+across*s*.286+UP*.587
		y.pipe(lead,lead+UP*.347,.043,"697675")
		y.pipe(lead+UP*.347,lead+UP*.347+across*.64,.043,"697675")
		y.pipe(lead+UP*.347+across*.64,lead+UP*.347+across*.64-normal*.19,.043,"697675")
	for i in 4:
		y.angled(face+normal*.159-UP*(.192+i*.067),width*.46+depth*.042+UP*.037,BLACK,frame)
	var plate=face+normal*.157+UP*.206
	y.angled(plate,width*.39+depth*.043+UP*.321,PAINT,frame)
	for s in [-1,1]:
		var a=plate+normal*.03
		y.pipe(a,a+(UP*.128-across*.063)*s,.022,BLACK)
		y.pipe(a,a+across*s*.07,.021,BLACK)
	y.angled(face+normal*.172+UP*.444+across*.24,width*.102+depth*.04+UP*.047,RED,frame)
