extends SceneTree

const Actions=preload("res://coop_actions.gd")
const R=preload("res://rules.gd")

func _initialize():
	var problem=check()
	if problem!="":
		printerr("TEST FAILED: ",problem)
		quit(1)
	else:
		print("PASS pellet limits, duplicate hits, action expiry, melee, reload and cancellation")
		quit()

func check():
	var a=Actions.new()
	var w=R.gun(11)
	var cards=[]
	cards.resize(24)
	cards.fill(0)
	cards[17]=1
	var gear={"weapon":w,"levels":cards,"element":0}
	if not a.accept([1,w.id,1.,"shot",0,[],0],w,8.): return "shot"
	if w.pellets<2: return "shotgun fixture"
	for i in w.pellets:
		for target in range(1,2+R.pierce_count(w)):
			if not a.take_hit(1,target,false,false,i,gear,8.1): return "pellet"
			if a.take_hit(1,target,false,false,i,gear,8.1): return "duplicate"
		if a.take_hit(1,99,false,false,i,gear,8.1): return "pierce limit"
	if a.take_hit(1,1,false,false,w.pellets,gear,8.1): return "extra pellet"
	if not a.accept([2,w.id,2.,"shot",0,[],0],w,9.): return "second shot"
	if a.take_hit(1,1,false,false,0,gear,9.1): return "old shot"
	if a.take_hit(2,1,false,false,0,gear,10.): return "expired"
	if not a.accept([3,w.id,3.,"reload",0,[Vector4(0,2,.5,1)],4],w,10.): return "reload"
	a.cursor=4.
	if not is_equal_approx(a.progress(0),.75): return "resume chambering"
	if not a.accept([4,w.id,4.,"knife",-1,[],72],w,11.): return "slash"
	if a.progress(0)!=0.: return "cancel"
	if a.take_hit(4,1,true,true,0,gear,11.1): return "wrong attack"
	for id in [1,2]:
		if not a.take_hit(4,id,true,false,0,gear,11.2): return "melee target"
		if a.take_hit(4,id,true,false,0,gear,11.2): return "melee duplicate"
	if a.take_hit(4,3,true,false,0,gear,11.3): return "melee limit"
	a.clear()
	if a.take_hit(4,1,true,false,0,gear,11.4): return "down"
	var dual=R.gun(0,{"stock":4})
	gear.weapon=dual
	var cap=R.magazine_size(dual,0)
	var empty=[Vector4.ZERO,Vector4(0,2,0,1)]
	var seq=10
	for i in cap-(cap>>1):
		seq+=1
		if not a.accept([seq,0,5.,"shot",1,[],0],dual,12.): return "akimbo shot"
		a.reload_fraction(gear)
	if not a.accept([seq+1,0,6.,"reload",0,[Vector4.ZERO,Vector4(0,.5,.705,1)],4],dual,13.): return "rack"
	if a.reload_fraction(gear)!=0.: return "chamber shock"
	if not a.accept([seq+2,0,7.,"reload",0,empty,4],dual,14.): return "empty left magazine"
	if a.reload_fraction(gear)!=1.: return "left full discharge"
	if a.reload_fraction(gear)!=0.: return "same shots reused"
	if a.accept([seq+2,0,7.,"reload",0,empty,4],dual,14.): return "duplicate reload"
	return ""
