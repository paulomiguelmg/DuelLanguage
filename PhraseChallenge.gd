extends RefCounted

const PRACTICE := {
	0: {
		"prompt": "Conte o que você ou seu grupo costuma fazer depois da aula.",
		"slots": [["I", "We"], ["do homework", "play soccer"], ["after school"]],
		"model": "I do homework after school.",
		"hint": "Comece com quem faz a ação. Depois, coloque o verbo e o momento.",
		"punctuation": "."
	},
	5: {
		"prompt": "A sala está abafada. Peça que alguém abra a porta ou a janela.",
		"slots": [["Can"], ["you"], ["open"], ["the door", "the window"]],
		"model": "Can you open the window?",
		"hint": "Para pedir ajuda, comece com Can you e diga o que a pessoa pode fazer.",
		"punctuation": "?"
	}
}

const REMATCH := {
	0: [
		{"prompt": "Conte a um colega o que você ou seu grupo costuma fazer em casa.",
		"slots": [["I", "We"], ["cook dinner", "read books"], ["at home"]]},
		{"prompt": "Um amigo quer saber o que você ou seu grupo faz aos sábados.",
		"slots": [["I", "We"], ["go for a walk", "play basketball"], ["on Saturdays"]]},
		{"prompt": "Conte o que você ou seu grupo costuma fazer antes do jantar.",
		"slots": [["I", "We"], ["feed the dog", "set the table"], ["before dinner"]]}
	],
	5: [
		{"prompt": "Você está com as mãos ocupadas. Peça ajuda com sua bolsa.",
		"slots": [["Can"], ["you"], ["carry", "hold"], ["my bag"]]},
		{"prompt": "Vocês estão arrumando a sala. Peça ajuda com as cadeiras.",
		"slots": [["Can"], ["you"], ["move", "stack"], ["the chairs"]]},
		{"prompt": "Você tem sede. Peça a alguém que passe a água ou o suco.",
		"slots": [["Can"], ["you"], ["pass"], ["the water", "the juice"]]}
	]
}

const SLOT_GUIDES := {
	0: [
		"Comece por quem tem o hábito.",
		"Depois de quem faz, vem o que a pessoa faz.",
		"Termine dizendo quando ou onde isso acontece."
	],
	5: [
		"Comece com a palavra que abre o pedido.",
		"Depois, diga a quem você pede ajuda.",
		"Agora indique a ação que você quer pedir.",
		"Termine dizendo com o que você precisa de ajuda."
	]
}

static func exercise(card: int, practice: bool, round_index: int) -> Dictionary:
	var item: Dictionary = PRACTICE[card].duplicate()
	item["slot_guides"] = SLOT_GUIDES[card]
	if not practice:
		var variants: Array = REMATCH[card]
		item.merge(variants[round_index % variants.size()], true)
		item.erase("model")
	return item

static func accepts(blocks: Array[String], slots: Array) -> bool:
	if blocks.size() != slots.size():
		return false
	for index in range(slots.size()):
		if blocks[index] not in slots[index]:
			return false
	return true

static func feedback(blocks: Array[String], item: Dictionary, failed_attempts: int) -> String:
	var slots: Array = item.slots
	var guides: Array = item.slot_guides
	for index in range(slots.size()):
		if index < blocks.size() and blocks[index] in slots[index]:
			continue
		if failed_attempts <= 1:
			return guides[index]
		if failed_attempts == 2:
			return "Revise o bloco %d. %s" % [index+1,guides[index]]
		return "No bloco %d, use %s." % [index+1," ou ".join(slots[index])]
	return "" if blocks.size() == slots.size() else "Confira o número de blocos da frase."
