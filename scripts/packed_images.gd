class_name PackedImages
extends Resource
## Lista de imagens que viram camadas de uma textura só.
@export var imagens: Array[Image] = []
func camadas() -> Texture2DArray: var t := Texture2DArray.new(); t.create_from_images(imagens); return t
