class_name StatsManager
extends Control

@export var health_bar: ProgressBar
@export var sanity_bar: ProgressBar

func change_health(value: int):
	print("damaged")
	health_bar.value = clamp(health_bar.value + value, health_bar.min_value, health_bar.max_value)

func change_sanity(value: int):
	sanity_bar.value = clamp(sanity_bar.value + value, sanity_bar.min_value, sanity_bar.max_value)
