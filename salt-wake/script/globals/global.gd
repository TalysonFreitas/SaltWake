extends Node

signal pontuacao_atualizada

var moedas = 0
var cristais = 0

func adicionar_moeda(qtd):
	moedas += qtd
	emit_signal("pontuacao_atualizada") 

func adicionar_cristal(qtd):
	cristais += qtd
	emit_signal("pontuacao_atualizada")
	
func converter_cristais_em_moedas(valor_por_cristal: int):
	var moedas_ganhas = cristais * valor_por_cristal
	moedas += moedas_ganhas
	cristais = 0
	emit_signal("pontuacao_atualizada")
	return moedas_ganhas
