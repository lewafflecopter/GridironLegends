## Bends the right arm toward a direction (used for the stiff arm), on top of the animation.
## (Used by main.gd as StiffArm.)
extends SkeletonModifier3D

var weight := 0.0
var target := 0.0
var dir := Vector3(1, 0, 0)   # world space

func _process_modification_with_delta(delta: float) -> void:
	weight = move_toward(weight, target, delta * 9.0)
	if weight <= 0.01:
		return
	var sk := get_skeleton()
	if sk == null:
		return
	var ia := sk.find_bone("RightArm")
	for alt in ["mixamorig_RightArm", "mixamorig:RightArm"]:
		if ia < 0:
			ia = sk.find_bone(alt)
	if ia < 0:
		ia = sk.find_bone("UpperArm_R")
	var ifa := sk.find_bone("RightForeArm")
	for alt in ["mixamorig_RightForeArm", "mixamorig:RightForeArm"]:
		if ifa < 0:
			ifa = sk.find_bone(alt)
	if ifa < 0:
		ifa = sk.find_bone("Forearm_R")
	if ia < 0 or ifa < 0:
		return
	var want := (sk.global_transform.affine_inverse().basis * dir).normalized()
	var ga := sk.get_bone_global_pose(ia)
	var gf := sk.get_bone_global_pose(ifa)
	var cur_dir := (gf.origin - ga.origin).normalized()
	if cur_dir.length() < 0.5 or want.length() < 0.5:
		return
	var q := Quaternion(cur_dir, want)
	q = Quaternion.IDENTITY.slerp(q, weight)
	var new_basis := Basis(q) * ga.basis
	var par := sk.get_bone_parent(ia)
	var pb := sk.get_bone_global_pose(par).basis if par >= 0 else Basis.IDENTITY
	sk.set_bone_pose_rotation(ia, (pb.inverse() * new_basis).get_rotation_quaternion())
	var rest_q := sk.get_bone_rest(ifa).basis.get_rotation_quaternion()
	sk.set_bone_pose_rotation(ifa, sk.get_bone_pose_rotation(ifa).slerp(rest_q, weight))
