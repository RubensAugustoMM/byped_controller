extends Node3D

@onready var skeleton3d : Skeleton3D = $Armature/Skeleton3D
@onready var physicalBoneSimulator : PhysicalBoneSimulator3D = $Armature/Skeleton3D/PhysicalBoneSimulator3D
@onready var animationTree : AnimationTree = $AnimationTree

const linear_spring_stiffness := 2000.0
const linear_spring_dampness := 40.0

const angular_spring_stiffness := 4000.0
const angular_spring_dampness := 80.0

var character : CharacterBody3D

var physics_bones 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	physicalBoneSimulator.physical_bones_start_simulation()
	physics_bones = physicalBoneSimulator.get_children()


func _physics_process(delta: float) -> void:
	for bone in physics_bones:
		var target_transform : Transform3D = skeleton3d.global_transform * skeleton3d.get_bone_global_pose(bone.get_bone_id())
		var current_transform : Transform3D = bone.global_transform

		var positional_difference : Vector3 = target_transform.origin - current_transform.origin 
		var force : Vector3 = hooks_law(positional_difference, bone.linear_velocity, linear_spring_stiffness, linear_spring_dampness)
		bone.linear_velocity += (force * delta)
		
		var rotational_difference : Basis = target_transform.basis * current_transform.basis.inverse()
		var torque : Vector3 = hooks_law(rotational_difference.get_euler(), bone.angular_velocity, angular_spring_stiffness, angular_spring_dampness)
		bone.angular_velocity += (torque * delta)


func hooks_law(displacement : Vector3, current_velocity : Vector3, stiffness : float, damping : float) -> Vector3:
	return (displacement * stiffness) - (current_velocity * damping)
