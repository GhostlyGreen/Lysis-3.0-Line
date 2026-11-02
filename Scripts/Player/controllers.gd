extends Node2D

#region -------------- Miotic Control Variables --------------#
enum ControlMode { PLAYER, FOLLOW }
var control_mode: ControlMode = ControlMode.PLAYER
var follow_target: CharacterBody2D
