extends RefCounted

const PRACTICE := {
	0: {
		"prompt": "Diga o que você ou seu grupo faz depois da aula.",
		"slots": [["I", "We"], ["play", "study"], ["after school"]],
		"model": "I play after school.",
		"hint": "Comece com quem faz a ação. Depois, coloque o verbo e o momento.",
		"punctuation": "."
	},
	5: {
		"prompt": "Pergunte se a pessoa pode abrir ou fechar a janela.",
		"slots": [["Can"], ["you"], ["open", "close"], ["the window"]],
		"model": "Can you open the window?",
		"hint": "Comece com Can, depois coloque you, o verbo e o objeto.",
		"punctuation": "?"
	}
}

const REMATCH := {
	0: [
		{"prompt": "Diga o que você ou seu grupo faz em casa.",
		"slots": [["I", "We"], ["cook", "read"], ["at home"]]},
		{"prompt": "Diga o que você ou seu grupo faz aos sábados.",
		"slots": [["I", "We"], ["walk", "dance"], ["on Saturdays"]]}
	],
	5: [
		{"prompt": "Pergunte se a pessoa pode levar ou segurar a bolsa.",
		"slots": [["Can"], ["you"], ["carry", "hold"], ["the bag"]]},
		{"prompt": "Pergunte se a pessoa pode limpar ou mover a mesa.",
		"slots": [["Can"], ["you"], ["clean", "move"], ["the table"]]}
	]
}

static func exercise(card: int, practice: bool, round_index: int) -> Dictionary:
	var item: Dictionary = PRACTICE[card].duplicate()
	if not practice:
		var variants: Array = REMATCH[card]
		item.merge(variants[round_index % variants.size()], true)
	return item

static func accepts(blocks: Array[String], slots: Array) -> bool:
	if blocks.size() != slots.size():
		return false
	for index in range(slots.size()):
		if blocks[index] not in slots[index]:
			return false
	return true
