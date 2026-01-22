extends CanvasLayer

@onready var moedas_label: Label = %MoedasLabel
@onready var cristais_label: Label = %CristaisLabel

func _ready() -> void:
	Global.pontuacao_atualizada.connect(atualizar_labels)
	atualizar_labels()

func atualizar_labels():
	if moedas_label:
		moedas_label.text = str(Global.moedas)
	if cristais_label:
		cristais_label.text = str(Global.cristais)
