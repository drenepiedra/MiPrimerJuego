extends RefCounted

# Lo que cuentan los vecinos de la aldea y los recuerdos que se recuperan.

const Relics := preload("res://mundo/datos/relics.gd")
const HANA := "HANA, LA FAROLERA"
const TOBEI := "TOBEI, SOLDADO VIEJO"

const INTRO := [
	["", "Seis banderas juraron cerrar las puertas del mundo. Una noche, alguien las abrió."],
	["", "Despiertas junto a un farol encendido. No recuerdas tu nombre. En el agua del pozo no se refleja tu cara."],
	["", "Solo tienes una espada, un sombrero verde y la sensación de haber estado aquí antes."],
]
const HANA_FIRST := [
	[HANA, "Ya despertaste. Llegaste por el camino del oeste, andando dormido. Te puse un farol, por si querías volver."],
	[HANA, "Aquí encendemos uno por cada persona que se pierde. Hay más faroles que vecinos."],
	[HANA, "Descansa junto al santuario cuando lo necesites. Si caes ahí fuera, su luz te traerá de vuelta."],
	[HANA, "La torre del norte se come a los que suben sin saber quiénes son. Empieza por el Campo, al oeste. Allí empezó todo."],
]
const HANA_AGAIN := [
	[HANA, "El camino del oeste lleva al Campo de las Banderas Rotas. Si caes, tus monedas se quedan donde estabas. Vuelve por ellas."],
]
const HANA_AFTER := [
	[HANA, "Anoche se encendió solo un farol que llevaba años apagado. No tiene nombre escrito."],
	[HANA, "Tobei dice que las banderas ya no se mueven. ¿Has recordado algo? ...No me lo digas todavía. Recuérdalo entero primero."],
	[HANA, "Con ese garfio ya puedes salir por el este de la aldea: el camino baja a las Forjas. Y pasado el barranco empieza el Bosque de Seda. Allí no sigas las voces."],
]
const TOBEI_FIRST := [
	[TOBEI, "Ese sombrero... No. Perdona. Conocí a uno que lo llevaba igual, y no era alguien a quien quisieras parecerte."],
	[TOBEI, "Yo sostuve la segunda bandera. La primera la llevaba el Portaestandarte. Cuando nos ordenaron rendirnos, él la clavó en el suelo y no se movió."],
	[TOBEI, "Nadie llega hasta él sin esa bandera, y la rasgaron en tres. Un trozo quedó en las trincheras, otro en la colina de los cuervos y el último lo guarda un capitán entre los carros quemados."],
	[TOBEI, "Júntalos en el Santuario del Juramento, donde está el mástil vacío. Y no intentes pasar de largo ahí fuera: hasta que no cae el último, no te dejan seguir."],
	[TOBEI, "Él sigue allí, pasado el pozo de las lanzas. De cerca, corta dos veces. Si guarda la espada, apártate de la línea: ya te ha elegido."],
]
const TOBEI_AGAIN := [
	[TOBEI, "Cuando clave estandartes, cuéntalos. Él puede hacerlos estallar todos a la vez. Una buena caja te cubre de sus tajos de lejos."],
]
const TOBEI_AFTER := [
	[TOBEI, "Así que por fin soltó la bandera. Gracias. Yo no tuve valor para pedírselo."],
	[TOBEI, "Ese garfio era de los enganchadores. Servía para cruzar el barranco, al este de los carros quemados. Busca los postes con argolla."],
]
const MEMORY := [
	["RECUERDO", "Una mano pequeña te ata el sombrero. Da dos vueltas a la cuerda. «Así no se te cae, hermano.»"],
	["RECUERDO", "Detrás de ella hay seis banderas enteras. Tú juras delante de todas. Dices tu nombre en voz alta."],
	["RECUERDO", "El nombre no se oye. Solo se mueven los labios."],
	["GARFIO DE LOS ENGANCHADORES", "Entre los pliegues de la bandera hay un garfio con cadena. ESPACIO o RB cerca de un poste con argolla: te lleva hasta él, incluso sobre un barranco."],
]
const BOSS_INTRO := [
	["EL PORTAESTANDARTE", "...Tú diste la orden. Tú. Y ahora vienes sin cara a pedirme que la suelte."],
]


static func hana(flags: Dictionary) -> Array:
	if flags.has("portaestandarte"):
		return HANA_AFTER
	if not flags.has("hana"):
		return HANA_FIRST
	return HANA_AGAIN + [[HANA, Relics.hint(flags)]]


static func tobei(flags: Dictionary) -> Array:
	if flags.has("portaestandarte"):
		return TOBEI_AFTER
	if not flags.has("tobei"):
		# Con la bandera ya cosida sobra donde buscar los trozos.
		return TOBEI_FIRST.slice(0, 2) + TOBEI_FIRST.slice(-1) if flags.has("bandera") else TOBEI_FIRST
	return [[TOBEI, Relics.hint(flags)]] + TOBEI_AGAIN
