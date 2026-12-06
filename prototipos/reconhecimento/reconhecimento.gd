extends Control

enum Etapa { LICAO, ONDA, RESULTADO }

const TEMPO_ONDA := 22.0
const BLOCOS_INICIAIS := ["the foxes", "cross the bridge?", "Can"]
const BLOCOS_REVANCHE := ["reach the crystal?", "Can", "the guardian"]
const ORDEM_INICIAL := [2, 0, 1]
const ORDEM_REVANCHE := [1, 2, 0]
const AZUL := Color("#89c9ff")
const AZUL_MEDIO := Color("#234f82")
const SUPERFICIE := Color("#14233b")

var etapa := Etapa.LICAO
var revanche := false
var pela_ponte := false
var reconhecimento_usado := false
var montando := false
var camera_lenta := true
var tempo_restante := TEMPO_ONDA
var selecao: Array[int] = []
var painel: VBoxContainer
var corpo: VBoxContainer
var progresso: ProgressBar
var aviso_onda: Label
var audio: AudioStreamPlayer


func _ready() -> void:
	theme = Theme.new()
	theme.default_font_size = 19
	for estado in ["normal", "hover", "pressed", "disabled"]:
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = SUPERFICIE if estado in ["normal", "disabled"] else AZUL_MEDIO
		estilo.set_corner_radius_all(9)
		estilo.content_margin_left = 12
		estilo.content_margin_right = 12
		theme.set_stylebox(estado, "Button", estilo)

	audio = AudioStreamPlayer.new()
	add_child(audio)

	var margem := MarginContainer.new()
	add_child(margem)
	margem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado in ["left", "top", "right", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 22)

	var rolagem := ScrollContainer.new()
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margem.add_child(rolagem)
	painel = VBoxContainer.new()
	painel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	painel.add_theme_constant_override("separation", 12)
	rolagem.add_child(painel)
	_texto(painel, "DUELLANGUAGE / TESTE DE MECÂNICA", 14, AZUL)
	_texto(painel, "A Ponte de Tinta", 32)
	_texto(painel, "Proteja o cristal. Descubra por onde chegam as raposas e posicione o guardião.", 17)
	corpo = VBoxContainer.new()
	corpo.add_theme_constant_override("separation", 12)
	painel.add_child(corpo)
	_mostrar_licao()


func _process(delta: float) -> void:
	if etapa != Etapa.ONDA:
		return
	var fator := 0.25 if montando and camera_lenta else 1.0
	tempo_restante = maxf(0.0, tempo_restante - delta * fator)
	progresso.value = tempo_restante
	if tempo_restante == 0.0:
		_resolver(-1)


func _mostrar_licao() -> void:
	_limpar_corpo()
	_texto(corpo, "Lição • Can e can't", 24, AZUL)
	_exemplo("Afirmação", "The foxes can cross the bridge.", "As raposas conseguem atravessar a ponte.", preload("res://audio/afirmacao.wav"))
	_exemplo("Negação", "The foxes can't cross the bridge.", "As raposas não conseguem atravessar a ponte.", preload("res://audio/negacao.wav"))
	_exemplo("Pergunta", "Can the foxes cross the bridge?", "As raposas conseguem atravessar a ponte?", preload("res://audio/pergunta.wav"))
	_botao(corpo, "Invocar guardião e iniciar a onda", _iniciar_onda.bind(false, randf() < 0.5))


func _exemplo(tipo: String, ingles: String, portugues: String, voz: AudioStream) -> void:
	_texto(corpo, tipo, 15, AZUL)
	_botao(corpo, "▶  " + ingles, _ouvir.bind(voz))
	_texto(corpo, portugues, 16)


func _ouvir(voz: AudioStream) -> void:
	audio.stream = voz
	audio.play()


func _iniciar_onda(eh_revanche: bool, rota_ponte: bool) -> void:
	audio.stop()
	etapa = Etapa.ONDA
	revanche = eh_revanche
	pela_ponte = rota_ponte
	reconhecimento_usado = false
	montando = false
	camera_lenta = true
	selecao.clear()
	tempo_restante = TEMPO_ONDA
	_mostrar_onda()


func _mostrar_onda(dica := "") -> void:
	_limpar_corpo()
	_texto(corpo, "Revanche" if revanche else "Onda de treino", 24, AZUL)
	_texto(corpo, "Guardião invocado • Cristal  3/3", 17)
	progresso = ProgressBar.new()
	progresso.max_value = TEMPO_ONDA
	progresso.value = tempo_restante
	progresso.show_percentage = false
	progresso.custom_minimum_size.y = 12
	corpo.add_child(progresso)
	aviso_onda = _texto(corpo, "As raposas estão chegando…", 16)
	if montando:
		_mostrar_montagem(dica)
		return
	if reconhecimento_usado:
		_texto(corpo, _relatorio(), 19, AZUL)
	else:
		var carta := _botao(corpo, "Reconhecimento · Pergunta", _abrir_carta)
		carta.add_theme_stylebox_override("normal", _estilo_carta())
		_texto(corpo, "Revele a rota antes de posicionar o guardião.", 16)

	_texto(corpo, "Onde o guardião deve defender?", 18)
	_botao(corpo, "Defender a ponte", _resolver.bind(1))
	_botao(corpo, "Defender a margem", _resolver.bind(0))


func _abrir_carta() -> void:
	montando = true
	_mostrar_onda()


func _mostrar_montagem(dica: String) -> void:
	aviso_onda.text = "Montando em câmera lenta" if camera_lenta else "Montando em tempo real"
	var alternar := "Usar tempo real" if camera_lenta else "Usar câmera lenta"
	_botao(corpo, alternar, _alternar_velocidade)
	_texto(corpo, "Pergunte se o guardião alcança o cristal." if revanche
		else "Pergunte se as raposas conseguem atravessar a ponte.", 18)
	var blocos: Array = BLOCOS_REVANCHE if revanche else BLOCOS_INICIAIS
	var resposta := HFlowContainer.new()
	corpo.add_child(resposta)
	if selecao.is_empty():
		_texto(resposta, "Toque nos blocos para montar a frase.", 16)
	for indice in selecao:
		_botao(resposta, blocos[indice] + "  ×", _retirar_bloco.bind(indice))
	var opcoes := HFlowContainer.new()
	corpo.add_child(opcoes)
	for indice in blocos.size():
		var botao := _botao(opcoes, blocos[indice], _inserir_bloco.bind(indice))
		botao.disabled = selecao.has(indice)
	if not dica.is_empty():
		_texto(corpo, dica, 17, AZUL)
	var confirmar := _botao(corpo, "Fazer pergunta", _validar)
	confirmar.disabled = selecao.size() != blocos.size()
	_botao(corpo, "Voltar à defesa", _fechar_carta)


func _alternar_velocidade() -> void:
	camera_lenta = not camera_lenta
	_mostrar_onda()


func _fechar_carta() -> void:
	montando = false
	_mostrar_onda()


func _inserir_bloco(indice: int) -> void:
	selecao.append(indice)
	_mostrar_onda()


func _retirar_bloco(indice: int) -> void:
	selecao.erase(indice)
	_mostrar_onda()


func _validar() -> void:
	var esperada: Array = ORDEM_REVANCHE if revanche else ORDEM_INICIAL
	if selecao == esperada:
		reconhecimento_usado = true
		_fechar_carta()
		return
	var sujeito := "the guardian" if revanche else "the foxes"
	var dica := "Para fazer esta pergunta, coloque Can antes de %s." % sujeito
	if selecao[0] == esperada[0]:
		dica = "Depois de Can, coloque %s e então a ação." % sujeito
	_mostrar_onda(dica)


func _relatorio() -> String:
	if revanche:
		if pela_ponte:
			return "Yes, it can. O guardião alcança o cristal pela ponte. Defenda esse acesso."
		return "No, it can't. A ponte está bloqueada. As raposas vêm pela margem."
	if pela_ponte:
		return "Yes, they can. As raposas vêm pela ponte."
	return "No, they can't. As raposas vêm pela margem."


func _resolver(posicao: int) -> void:
	etapa = Etapa.RESULTADO
	montando = false
	_limpar_corpo()
	var protegeu := posicao == int(pela_ponte)
	_texto(corpo, "Cristal protegido" if protegeu else "O cristal sofreu dano", 25, AZUL)
	var caminho := "pela ponte" if pela_ponte else "pela margem"
	_texto(corpo, "As raposas chegaram %s." % caminho, 19)
	if protegeu:
		_texto(corpo, "O guardião interceptou a onda. Cristal  3/3.", 18)
	elif posicao == -1:
		_texto(corpo, "O tempo acabou antes de você posicionar o guardião. Cristal  1/3.", 18)
	else:
		_texto(corpo, "O guardião ficou no outro acesso. Cristal  1/3.", 18)

	if protegeu and not revanche:
		_botao(corpo, "Jogar revanche", _iniciar_onda.bind(true, not pela_ponte))
	elif not protegeu:
		_botao(corpo, "Tentar a onda novamente", _iniciar_onda.bind(revanche, pela_ponte))
	else:
		_botao(corpo, "Repetir a revanche", _iniciar_onda.bind(true, not pela_ponte))
	_botao(corpo, "Revisar a lição", _voltar_licao)


func _voltar_licao() -> void:
	etapa = Etapa.LICAO
	_mostrar_licao()


func _limpar_corpo() -> void:
	for filho in corpo.get_children():
		corpo.remove_child(filho)
		filho.queue_free()


func _texto(pai: Container, conteudo: String, tamanho: int, cor := Color("#e8f1ff")) -> Label:
	var rotulo := Label.new()
	rotulo.text = conteudo
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rotulo.add_theme_color_override("font_color", cor)
	rotulo.add_theme_font_size_override("font_size", tamanho)
	pai.add_child(rotulo)
	return rotulo


func _botao(pai: Container, titulo: String, acao: Callable) -> Button:
	var botao := Button.new()
	botao.text = titulo
	botao.custom_minimum_size.y = 48
	botao.pressed.connect(acao)
	pai.add_child(botao)
	return botao


func _estilo_carta() -> StyleBoxFlat:
	var estilo := theme.get_stylebox("normal", "Button").duplicate() as StyleBoxFlat
	estilo.bg_color = AZUL_MEDIO
	return estilo
