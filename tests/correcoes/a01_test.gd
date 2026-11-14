extends SceneTree
const Save=preload("res://scripts/jogo/progresso.gd")
var failures:Array[String]=[]
var checks:=0
func _initialize():call_deferred("run")
func check(ok:bool,message:String):
	checks+=1
	print(("PASS " if ok else "FAIL ")+message)
	if not ok:failures.append(message)
func run():
	var save=Save.new();save.path="user://a01.cfg";save.backup="user://a01.bak"
	var config:=ConfigFile.new();config.set_value("meta","version",1);config.set_value("progress","normal",{});config.set_value("progress","tranquilo",{})
	check(save.valid(config),"empty modes valid")
	for record in [{},{"passed":true},{"best":4},{"passed":1,"best":4},{"passed":true,"best":-1},{"passed":false,"best":"5"}]:
		config.set_value("progress","normal",{"0":record})
		check(not save.valid(config),"reject incomplete/invalid record "+str(record))
	config.set_value("progress","normal",{"0":{"passed":true,"best":750}});config.save(save.backup)
	config.set_value("progress","normal",{"0":{}});config.save(save.path)
	save.load_save()
	check(save.is_passed("normal",0) and save.progress.normal["0"].best==750 and not save.notice.is_empty(),"recover valid backup")
	check(save.complete("normal",0,500,true)==OK,"complete after recovery")
	check(save.progress.normal["0"].best==750 and 1 in save.unlocked("normal"),"preserve record and unlock")
	var restored=Save.new();restored.path=save.path;restored.backup=save.backup;restored.load_save()
	check(restored.is_passed("normal",0) and restored.progress.normal["0"].best==750,"reopen persisted pin")
	save.progress.normal["0"]={}
	check(save.complete("normal",0,500,true)==OK and save.is_passed("normal",0),"invalid in-memory record never throws")
	save.path="user://missing-a01-directory/save.cfg";save.backup="user://missing-a01-directory/backup.cfg"
	check(save.complete("tranquilo",0,500,true)!=OK and save.pending and save.is_passed("tranquilo",0),"failed write keeps session progress and reports error")
	print(JSON.stringify({"checks":checks,"failures":failures}));quit(0 if failures.is_empty() else 1)
