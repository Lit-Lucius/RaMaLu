# SpikeManager.gd (añádelo en Autoload y marca como singleton)
extends Node
var trigger := false
signal activate_all()

func emit_all():
	emit_signal("activate_all")
