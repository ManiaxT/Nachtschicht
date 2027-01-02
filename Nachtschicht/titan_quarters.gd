extends "res://titan_fittings.gd"

const TOMATO="c43426"
const TANGERINE="df7236"
const OAK="b1713c"
const SAGE="7eb7a2"
const OLIVE="657853"

func build(bunker):
	var root=bunker.root
	kitchen(bunker)
	mount(root,"Kuechenzeile")
	dining(bunker)
	mount(root,"Kantine")
	beds(bunker)
	mount(root,"Quartier")
	for x in [33.3,38.7,44.,49.4,54.8]:
		beam(Vector3(x,3.98,25.5),16.7)
	for z in [19.117,32.817]:
		for i in 2:
			var p=Vector3(44.75,3.687,z+i*.273)
			cyl(p,.124,27.09,COPPER if i==0 else IRON,STEEL,SIDE,14)
			for j in 5: cyl(p+X*(j-2)*5.342,.153,.104,MILK,PAINT,SIDE,12)
	# Lockers fit to the right of the sealed emergency exit.
	var storage=Vector3(51.03,0,33.149)
	bunker.solid(storage+UP*1.186,Vector3(6.377,2.38,1.103))
	for i in 6:
		var pos=storage+X*(i-2.5)*1.063
		cabinet(pos,1.058,2.375,1.01,OLIVE if i%2 else "596551",REAR)
		vents(pos+UP*1.968-Z*.563,.735,4,REAR)
		vents(pos+UP*.319-Z*.563,.735,3,REAR)
		box(pos+UP*1.642-Z*.556,Vector3(.32,.147,.024),MILK,PAINT,0.,REAR)
		legend(root,pos+UP*1.642-Z*.575,"%02d"%(i+1),.116,REAR,GRAPHITE).visibility_range_end=12.
	for x in [39.76,45.85,50.967]:
		cage_lamp(Vector3(x,2.34,33.645),REAR)
	mount(root,"Quartiersspinde")

func mug(p,col,b=FRONT):
	turned(p,VERTICAL,[[.181,.097],[.029,.089],[.004,.081]],col,C.CERAMIC,16)
	cyl(p+UP*.182,.082,.005,"46291a",PAINT,VERTICAL,16)
	ring(p+UP*.186,.097,.083,.012,MILK,ENAMEL,VERTICAL,16)
	ring(p+b.x*.101+UP*.096,.067,.044,.035,col,C.CERAMIC,b,12)

func plate(p):
	turned(p,VERTICAL,[[.041,.231],[.025,.226],[.003,.149]],MILK,C.CERAMIC,24)
	ring(p+UP*.043,.209,.198,.006,SEA,PAINT,VERTICAL,24)

func chair(p,s):
	var back=p+Z*.248*s
	box(p+UP*.505,Vector3(.628,.136,.559),SAGE,ENAMEL,.059,FRONT,.027)
	for k in [-1,1]:
		var foot=p+X*k*.23
		for j in [-1,1]:
			var end=foot+X*.04*k+Z*j*.278
			rod(end,foot+UP*.496+Z*.179*j,.029,NICKEL,CHROME,8)
			cyl(end+UP*.028,.041,.049,DARK,RUBBER,VERTICAL,8)
		rod(back+X*k*.237+UP*.479,back+X*k*.237+UP*1.121+Z*.067*s,.023,NICKEL,CHROME,10)
	box(back+UP*.994+Z*.057*s,Vector3(.647,.313,.087),MINT,ENAMEL,.077,Basis(X,.094*s),.026)

func dining(bunker):
	for x in [44.8,48.]:
		var p=Vector3(x,0,24.8)
		bunker.solid(p+UP*.476,Vector3(3.14,.953,1.548))
		box(p+UP*.855,Vector3(3.138,.118,1.549),OAK,WOOD,.044,FRONT,.018)
		box(p+UP*.848,Vector3(3.152,.046,1.557),MILK,ENAMEL,.018)
		box(p+UP*.924,Vector3(3.118,.048,1.513),"d29259",C.LAMINATE,.02)
		for k in [-1,1]:
			for s in [-1,1]:
				var foot=p+Vector3(k*1.323,0,s*.556)
				cyl(foot+UP*.4,.057,.816,NICKEL,CHROME,VERTICAL,12)
				cyl(foot+UP*.055,.074,.108,DARK,RUBBER,VERTICAL,10)
				var seat=p+Vector3(k*.823,0,s*1.173)
				bunker.solid(seat+UP*.571,Vector3(.639,1.14,.639))
				chair(seat,s)
				var place=p+Vector3(k*.823,.949,s*.418)
				plate(place)
				mug(place+Vector3(.357,0,-.116*s),CREAM if k*s>0 else TOMATO,Basis(UP,k*.5))
				box(place-X*.315+UP*.007,Vector3(.154,.014,.32),MILK,CLOTH)
				rod(place-X*.314+UP*.032-Z*.139,place-X*.314+UP*.032+Z*.139,.017,NICKEL,CHROME,8)
				if k>0:
					smooth_ellipsoid(place+UP*.094,Vector3(.163,.066,.094),"d48e49",C.FRUIT,FRONT,12,6)
		var center=p+UP*.951
		if x<46.:
			for k in [-1,1]:
				var salt=center+X*k*.081
				cyl(salt+UP*.068,.058,.135,MILK if k>0 else GRAPHITE,C.CERAMIC,VERTICAL,10)
				cyl(salt+UP*.153,.056,.046,NICKEL,CHROME,VERTICAL,12,.011)
		else:
			pot(center,.219,SEA)
		pendant(bunker.root,p+UP*2.78,JADE,"ffdf99",1.05,4.478)

func pot(p,r,col):
	cyl(p+UP*r*.559,r,r*1.089,col,ENAMEL,VERTICAL,22,.031)
	cyl(p+UP*r*1.117,r*1.041,.038,NICKEL,STEEL,VERTICAL,22,.011)
	cyl(p+UP*r*1.268,.065,.07,DARK,RUBBER,VERTICAL,12)
	for k in [-1,1]:
		box(p+UP*r*.755+X*k*r*1.155,Vector3(r*.548,.061,r*.57),DARK,RUBBER,.028)

func beds(bunker):
	for j in 4:
		var p=Vector3(32.65+j*1.4,0,32.242)
		bunker.solid(p+UP*.445,Vector3(1.142,.89,2.62))
		box(p+UP*.376,Vector3(1.1,.135,2.458),IRON,STEEL,.045)
		box(p+UP*.537,Vector3(1.063,.24,2.405),CREAM,CLOTH,.086,FRONT,.041)
		box(p+UP*.652-Z*.352,Vector3(1.092,.133,1.735),OLIVE if j%2 else "647258",CLOTH,.055,FRONT,.021)
		box(p+UP*.731+Z*.401,Vector3(1.083,.057,.239),MILK,CLOTH,.027)
		box(p+UP*.753+Z*.864,Vector3(.854,.215,.49),"efdfb9",CLOTH,.1,FRONT,.065)
		cyl(p+UP*.821-Z*.831,.118,.993,"a38656",CLOTH,SIDE,14,.031)
		for k in [-1,1]:
			for s in [-1,1]:
				var post=p+X*k*.542+Z*s*1.247
				cyl(post+UP*.477,.035,.954,IRON,STEEL,VERTICAL,10)
				cyl(post+UP*.968,.045,.045,MILK,ENAMEL,VERTICAL,10)
			ring(p+UP*.819-Z*.831+X*k*.316,.123,.114,.063,DARK,RUBBER,SIDE,14)
			rod(p+Z*k*1.247-X*.547+UP*.946,p+Z*k*1.247+X*.547+UP*.946,.036,IRON,STEEL)
		var panel=p+UP*1.625+Z*1.414
		box(panel,Vector3(1.324,2.014,.131),"8a6743",WOOD,.036,REAR)
		box(panel-Z*.128+UP*.506,Vector3(1.238,.146,.455),IRON,STEEL,.042,REAR)
		box(panel-Z*.239+UP*.415,Vector3(.73,.037,.122),BULB,LIGHT,.016)
		legend(bunker.root,panel-Z*.073+UP*.139,"0%d"%(j+1),.184,REAR)
		if j%2==0:
			local_light(bunker.root,panel-Z*.569+UP*.245,"ffbc6c",1.267,2.79)
	for j in 2:
		var p=Vector3(31.407,2.009,19.617+j*1.479)
		box(p,Vector3(1.243,1.822,.095),IRON,STEEL,.042,SIDE)
		vents(p+X*.066,1.014,15,SIDE)

func kitchen(bunker):
	var root=bunker.root
	# All wall fixtures stay on the south face of the solid kitchen partition.
	bunker.solid(Vector3(43.25,.515,17.92),Vector3(12.,1.03,1.205))
	bunker.solid(Vector3(43.25,1.86,17.722),Vector3(12.,1.66,.787))
	bunker.solid(Vector3(51.25,1.32,17.93),Vector3(3.96,2.64,1.298))
	box(Vector3(43.25,1.806,17.331),Vector3(12.,1.772,.107),"e4d7b8",C.TILE)
	box(Vector3(43.25,1.01,17.94),Vector3(12.,.112,1.21),"c68a51",C.LAMINATE,.024)
	box(Vector3(43.25,1.007,18.547),Vector3(12.,.054,.031),NICKEL,CHROME)
	for j in 6:
		var p=Vector3(38.25+2.*j,0,17.88)
		for k in [-1,1]:
			cabinet(p+X*k*.499,.995,.972,1.089,SAGE)
			if j in [0,2,4,5]:
				cabinet(p+X*k*.499+UP*1.98-Z*.167,.995,.822,.695,MINT)
		if j in [0,2,4,5]:
			box(p+UP*1.953+Z*.074,Vector3(1.811,.046,.183),BULB,LIGHT)
		if j in [0,3,5]:
			local_light(root,p+UP*1.804+Z*.921,"ffd898",.52,3.8).light_specular=.12
	for h in [1.71,2.287]:
		var shelf=Vector3(40.25,h,17.722)
		box(shelf,Vector3(1.993,.069,.743),OAK,WOOD)
		for j in 3:
			var dish=shelf+X*(j-1)*.574+UP*.039+Z*.063
			if j==2:
				mug(dish,TOMATO)
			else:
				for i in 4: plate(dish+UP*.041*i)
	for j in 3:
		pot(Vector3(37.832+j*.47,1.066,17.889),.179,CREAM if j==0 else SEA)
	# Enamel oven, burners, controls and exhaust hood.
	var stove=Vector3(44.25,0,18.471)
	box(stove+UP*.521,Vector3(1.861,.974,.264),MILK,ENAMEL,.076,FRONT,.027)
	box(stove+UP*.443+Z*.141,Vector3(1.516,.542,.076),GRAPHITE,C.BAKELITE,.085)
	box(stove+UP*.449+Z*.188,Vector3(1.356,.419,.03),"292b28",GLASS,.055)
	rod(stove+Vector3(-.72,.707,.232),stove+Vector3(.72,.707,.232),.046,NICKEL,CHROME,12)
	for i in 6:
		cyl(stove+Vector3((i-2.5)*.258,.885,.177),.074,.12,DARK,C.BAKELITE,FRONT,14,.019)
	for k in [-1,1]:
		var burner=stove+Vector3(k*.44,1.091,-.514)
		cyl(burner,.329,.046,DARK,STEEL,VERTICAL,20)
		pot(burner+UP*.023,.278,TOMATO if k==1 else JADE)
	var hood=Vector3(44.25,2.276,17.947)
	box(hood,Vector3(1.942,.322,1.12),IRON,STEEL,.067)
	box(hood-UP*.16,Vector3(1.856,.046,.982),NICKEL,STEEL)
	vents(hood+Z*.571,1.528,3)
	box(hood+UP*.832-Z*.178,Vector3(.969,1.557,.614),IRON,STEEL)
	# Serving trays and coffee urn.
	for i in 3:
		var tray=Vector3(45.799+i*.78,1.126,17.972)
		box(tray,Vector3(.668,.146,.771),NICKEL,STEEL,.049)
		box(tray+UP*.077,Vector3(.561,.026,.625),GRAPHITE,ENAMEL,.012)
		for j in 3:
			smooth_ellipsoid(tray+Vector3(.062*(j%2),.141,(j-1)*.173),Vector3(.192,.078,.084),"de943d",C.FRUIT,FRONT,12,6)
	var urn=Vector3(48.314,1.074,17.901)
	cyl(urn+UP*.078,.318,.156,DARK,RUBBER,VERTICAL,20)
	cyl(urn+UP*.472,.291,.636,NICKEL,STEEL,VERTICAL,24,.035)
	cyl(urn+UP*.816,.312,.067,JADE,ENAMEL,VERTICAL,20,.022)
	cyl(urn+Vector3(0,.263,.335),.053,.218,DARK,STEEL)
	mug(urn+X*.527,TOMATO)
	fridge(Vector3(50.268,0,17.921))
	drinks(Vector3(52.22,0,17.93))
	for x in [36.,54.236]:
		cage_lamp(Vector3(x,2.137,17.352),FRONT)
	for x in [40.25,48.25]:
		pendant(root,Vector3(x,3.128,19.347),SAGE,"ffe2a3",1.66,4.93)

func fridge(p):
	box(p+UP*1.343,Vector3(1.927,2.639,1.106),TANGERINE,ENAMEL,.19,FRONT,.062)
	var front=p+Z*.583
	box(front+UP*1.364,Vector3(1.871,2.497,.074),GRAPHITE,RUBBER,.157)
	for pair in [[1.007,1.733],[2.248,.709]]:
		box(front+UP*pair[0]+Z*.083,Vector3(1.859,pair[1],.263),TANGERINE,ENAMEL,.128,FRONT,.053)
		rod(front+Vector3(-.639,pair[0]-.194,.293),front+Vector3(-.639,pair[0]+.184,.293),.045,NICKEL,CHROME)
		for k in [-1,1]:
			cyl(front+Vector3(-.639,pair[0]+.173*k,.232),.057,.136,NICKEL,CHROME,FRONT,12)
	vents(front+Vector3(.043,.444,.222),1.27,4)
	for i in 3:
		box(front+Vector3(.456,2.342-.072*i,.228),Vector3(.534-i*.094,.039,.037),MILK,ENAMEL,.012)

func drinks(p):
	box(p+UP*1.279,Vector3(1.839,2.526,1.206),TOMATO,ENAMEL,.214,FRONT,.069)
	var front=p+Z*.61
	box(front+UP*1.613,Vector3(1.544,1.453,.098),MILK,ENAMEL,.118,FRONT,.026)
	box(front+Vector3(-.251,1.543,.064),Vector3(.908,1.165,.068),GRAPHITE,PAINT,.069)
	for i in 2:
		var shelf=front+Vector3(-.251,1.041+i*.537,.137)
		box(shelf,Vector3(.903,.061,.16),NICKEL,STEEL)
		for j in 5:
			var bottle=shelf+X*(j-2)*.159+UP*.026
			turned(bottle,VERTICAL,[[.419,.036],[.319,.031],[.275,.067],[.021,.067],[.006,.058]],JADE,GLASS,12)
			cyl(bottle+UP*.18,.069,.114,CREAM if i>0 else TOMATO,ENAMEL,VERTICAL,12)
			cyl(bottle+UP*.425,.042,.024,MILK,PAINT,VERTICAL,10)
	for h in [1.347,1.699]:
		cyl(front+Vector3(.473,h,.115),.106,.102,IRON,STEEL)
		cyl(front+Vector3(.473,h,.183),.073,.054,TOMATO,ENAMEL)
	box(front+Vector3(0,.655,.044),Vector3(1.287,.278,.091),GRAPHITE,RUBBER,.066)
	vents(front+UP*.287,1.128,4)
