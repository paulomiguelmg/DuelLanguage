extends SceneTree

const WorldEnglish = preload("res://WorldEnglish.gd")
const PhraseChallenge = preload("res://PhraseChallenge.gd")

func _initialize() -> void:
	for world in range(1, 4):
		_check_variant(world, true, 0)
		var seen: Array[String] = []
		for index in range(-1,3):
			var item := WorldEnglish.exercise(world,index < 0,index)
			if index >= 0:
				_check_variant(world,false,index)
			for subject in item.slots[0]:
				for verb in item.slots[1]:
					for object in item.slots[2]:
						for ending in item.slots[3]:
							var blocks: Array[String] = [subject,verb,object,ending]
							var sentence := " ".join(blocks)
							assert(not seen.has(sentence),"Resposta repetida em outra ficha • "+sentence)
							assert(PhraseChallenge.accepts_exercise(blocks,item))
							seen.append(sentence)
		print("PASS mundo %d com %d respostas distintas" % [world,seen.size()])
		var first: Dictionary = WorldEnglish.exercise(world, false, 0)
		var wrapped: Dictionary = WorldEnglish.exercise(world, false, 3)
		assert(first == wrapped, "índice rotativo deve repetir")
	assert(WorldEnglish.exercise(0, true, 0).is_empty())
	quit(0)

func _check_variant(world: int, guided: bool, index: int) -> void:
	var item: Dictionary = WorldEnglish.exercise(world, guided, index)
	assert(item.size() > 0)
	assert(item.slots.size() == 4)
	assert(item.slot_guides.size() == 4)
	var count := 0
	var chosen: Array[String] = []
	for options in item.slots:
		assert(options.size() > 0)
		for block in options:
			assert(block.length() <= 19, "bloco excede 19 caracteres: " + block)
			count += 1
		chosen.append(options[0])
	assert(count == 5 or count == 6, "quantidade de blocos inválida")
	assert(PhraseChallenge.accepts_exercise(chosen, item))
	assert(item.story.length() <= 120)
	assert(item.prompt.length() <= 76)
	assert(item.rule.length() <= 82)
	if guided:
		assert(item.model.length() > 0)
		assert(_model_matches(item.model.trim_suffix(item.punctuation), item.slots), "modelo fora dos blocos")
	else:
		assert(not item.has("model"))
		chosen[1] = item.distractor
		assert(not PhraseChallenge.accepts_exercise(chosen,item))
		assert(PhraseChallenge.feedback(chosen,item,1) == item.slot_guides[1])

func _model_matches(sentence: String, slots: Array, position := 0) -> bool:
	if position == slots.size():
		return sentence.is_empty()
	for option in slots[position]:
		var prefix: String = option + (" " if position < slots.size() - 1 else "")
		if sentence.begins_with(prefix) and _model_matches(sentence.substr(prefix.length()), slots, position + 1):
			return true
	return false
