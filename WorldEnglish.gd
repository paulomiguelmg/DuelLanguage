extends RefCounted

const WORLDS := {
	1: {
		"story": "Ontem, uma barqueira cruzou a névoa e suas lembranças podem revelar onde a embarcação atracou.",
		"rule": "No passado simples, use o verbo no passado para contar um fato encerrado.",
		"guided": {
			"prompt": "Você estava a bordo. Conte à barqueira o que viu ontem.",
			"slots": [["I", "We"], ["saw"], ["the boat", "the sailor"], ["yesterday"]],
			"model": "I saw the boat yesterday.",
			"slot_guides": ["Diga quem viveu a cena.", "Use o verbo no passado.", "Diga o que viu, encontrou, ouviu ou alcançou.", "Marque o lugar ou o momento."]
		},
		"application": [
			{"prompt": "Ontem, a névoa baixou. Conte o que você ou seu grupo encontrou no cais.", "slots": [["I", "We"], ["found"], ["a map", "a key"], ["on the dock"]]},
			{"prompt": "A barqueira ouviu um som. Diga o que você ou seu grupo ouviu ontem à noite.", "slots": [["I", "We"], ["heard"], ["a bell", "a whistle"], ["last night"]]},
			{"prompt": "O diário está incompleto. Diga aonde você ou seu grupo chegou hoje cedo.", "slots": [["I", "We"], ["reached"], ["the port", "the island"], ["this morning"]]}
		]
	},
	2: {
		"story": "A página do cais tem um símbolo antigo. A arquivista procura alguém que já tenha visto algo parecido.",
		"rule": "Use have/has + particípio para relatar experiências sem dizer quando ocorreram.",
		"guided": {
			"prompt": "Diga qual sinal você ou seu grupo já viu.",
			"slots": [["I", "We"], ["have"], ["seen"], ["the symbol", "the mark"]],
			"model": "I have seen the symbol.",
			"slot_guides": ["Comece por quem teve a experiência.", "Use have com I ou We.", "Escolha o particípio da experiência.", "Indique o objeto dessa experiência."]
		},
		"application": [
			{"prompt": "O eco responde. Conte uma coisa que você já ouviu.", "slots": [["I", "We"], ["have"], ["heard"], ["the bell", "the echo"]]},
			{"prompt": "A arquivista pede uma experiência sem data. Diga o que você já viu.", "slots": [["I", "We"], ["have"], ["seen"], ["the crest", "the seal"]]},
			{"prompt": "Uma lembrança ecoa nas estantes. Conte o que você já encontrou.", "slots": [["I", "We"], ["have"], ["found"], ["the key", "the map"]]}
		]
	},
	3: {
		"story": "No portão, dois relatos divergem e a ordem dos fatos revela qual testemunha diz a verdade.",
		"rule": "Use had + particípio para a ação anterior à outra ação passada.",
		"guided": {
			"prompt": "Conte qual aviso você ou seu grupo já tinha recebido antes de chegarmos.",
			"slots": [["I","We"], ["had"], ["read the message", "heard the warning"], ["before we arrived"]],
			"model": "I had read the message before we arrived.",
			"slot_guides": ["Comece por quem viveu a situação.", "Use o auxiliar had.", "Use o particípio para contar o que já tinha acontecido.", "Mostre qual fato veio depois."]
		},
		"application": [
			{"prompt": "A chave sumiu. Conte onde você já tinha procurado antes de voltar para casa.", "slots": [["I"], ["had"], ["checked the gate", "searched the port"], ["before I got home"]]},
			{"prompt": "O sino deu o alarme. Diga o que os guardas já tinham feito antes do toque.", "slots": [["The guards"], ["had"], ["left the tower", "shut the gate"], ["before it rang"]]},
			{"prompt": "O mago escapou. Conte o que ele já tinha levado antes de vocês chegarem.", "slots": [["The mage"], ["had"], ["taken the key", "stolen the map"], ["before we arrived"]]}
		]
	}
}

static func exercise(world: int, guided: bool, index: int) -> Dictionary:
	if not WORLDS.has(world):
		return {}
	var data: Dictionary = WORLDS[world]
	var item: Dictionary
	if guided:
		item = data.guided.duplicate(true)
	else:
		var applications: Array = data.application
		item = applications[posmod(index, applications.size())].duplicate(true)
	if not item.has("slot_guides"):
		item["slot_guides"] = data.guided.slot_guides.duplicate()
	# A wrong form belongs in the bank, never in the accepted paths.
	if not guided:
		match world:
			1:
				item["distractor"] = {"found":"find","heard":"hear","reached":"reach"}[item.slots[1][0]]
			2:
				item["distractor"] = "has"
			3:
				item["distractor"] = "has" if item.slots[0][0] == "The mage" else "have"
	item["story"] = data.story
	item["rule"] = data.rule
	item["punctuation"] = "."
	return item
