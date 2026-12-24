shader_type canvas_item;
// Pasa a brasas las hojas azules del Campo: cambia el canal azul por el rojo.

void fragment() {
	COLOR.rgb = COLOR.bgr;
}
