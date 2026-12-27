class_name PackedImages
extends Resource
## Lista de imagens que viram camadas de uma textura só. Guardadas em WebP para o download ficar menor.
@export var imagens: Array[Image] = []
@export var dados: Array[PackedByteArray] = []
@export var mip := false
@export var formato := Image.FORMAT_RGBA8
func todas() -> Array[Image]:
	if not imagens.is_empty(): return imagens
	var l: Array[Image] = []
	for d in dados:
		var i := Image.new(); i.load_webp_from_buffer(d); i.convert(formato)
		if mip: i.generate_mipmaps()
		l.append(i)
	return l
func camadas() -> Texture2DArray: var t := Texture2DArray.new(); t.create_from_images(todas()); return t
