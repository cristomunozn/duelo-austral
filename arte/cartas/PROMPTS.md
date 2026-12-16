# Prompts para las ilustraciones de las cartas

Cada prompt está **completo**: ya incluye el estilo común. Así sirve igual si cambias de cuenta de Gemini y empiezas una conversación nueva.

## Cómo usarlo

1. Copia el bloque de la carta y pégalo en Gemini.
2. Cuando tengas **la primera imagen que te guste**, guárdala como referencia de estilo. Por ejemplo, `trauco.png`.
3. Desde ahí, **adjunta esa imagen** junto con cada prompt nuevo y agrega al inicio:
   `Usa exactamente el mismo estilo de ilustración que la imagen adjunta.`
   Esto es lo que más ayuda a que todas las cartas se vean del mismo juego, sobre todo al cambiar de cuenta.
4. Guarda el resultado en `arte/cartas/` con el nombre indicado en cada carta. **Ojo:** Gemini descarga en formato JPEG, así que usa la extensión `.jpg` (`trauco.jpg`), no `.png`; si no, Godot no la carga. Ideal: 800×800 px (las de 2048 px pesan ~3 MB y engordan el APK).
5. Si sale algo raro, pide en la misma conversación: *"igual, pero sin texto"*, *"la cara más centrada"*, *"fondo más simple"*.
6. Al terminar, abre el proyecto en Godot para que importe las imágenes.

> La versión gratis de Gemini puede poner una pequeña marca de agua en una esquina. El juego recorta un poco los bordes, pero si se nota, recórtala antes de guardar.

## Paletas por categoría (ya incluidas en cada prompt)

- **Mito**: noche chilota, azules profundos, verdes musgo, niebla y luz de luna.
- **Histórico**: tonos cálidos tipo óleo antiguo, ocres, dorados y rojos apagados.
- **Popular**: colores alegres y saturados, luz de día, ambiente urbano o campestre chileno.
- **Androide**: Chile futurista, azules acero, cromo plateado y luces de neón cian y magenta.

## Checklist

**Mitos:** [ ] tue_tue · [ ] chonchon · [ ] caballo_marino · [ ] camahueto · [ ] trauco · [ ] pincoya · [ ] fiura · [ ] basilisco · [ ] invunche · [ ] calchona · [ ] millalobo · [ ] caleuche

**Históricos:** [ ] janequeo · [ ] galvarino · [ ] manuel_rodriguez · [ ] paula_jaraquemada · [ ] javiera_carrera · [ ] jose_miguel_carrera · [ ] arturo_prat · [ ] gabriela_mistral · [ ] violeta_parra · [ ] caupolican · [ ] lautaro · [ ] bernardo_ohiggins

**Populares:** [ ] el_lolo · [ ] organillero · [ ] tia_del_completo · [ ] micrero · [ ] payador · [ ] maestro_chasquilla · [ ] cuequera · [ ] bombero · [ ] abuelo_de_la_once · [ ] minero · [ ] huaso · [ ] hinchada

**Androides:** [ ] neko_pirate · [ ] wason_king · [ ] vendedor_de_lena · [ ] carlitos_run · [ ] carlitos_vera · [ ] papi_micky · [ ] gotita_magistral · [ ] jb_the_voice · [ ] corxea · [ ] flaitiano · [ ] rene_puente · [ ] lad_cobra

---

# Mitos

### Tue Tue → `tue_tue.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, ocupando la mitad superior y el centro de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta nocturna: azules profundos, verdes musgo, niebla y luz de luna. Tema: el Tue Tue, ave nocturna misteriosa del folclore chileno, de plumaje oscuro y ojos brillantes, posada en una rama retorcida, con el pico abierto como si cantara. Bosque de Chiloé de noche con luna llena tras la neblina. Ambiente inquietante pero apto para todo público.
```

### Chonchón → `chonchon.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, ocupando la mitad superior y el centro de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta nocturna: azules profundos, verdes musgo, niebla y luz de luna. Tema: el Chonchón, criatura del folclore mapuche y chileno: una cabeza humana de brujo, de rasgos ancianos y mirada traviesa, que vuela usando sus enormes orejas como alas de murciélago. Vuela sobre los techos de tejuelas de una casa del sur de Chile, en una noche de luna. Ambiente misterioso, apto para todo público.
```

### Caballo Marino → `caballo_marino.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, ocupando la mitad superior y el centro de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta nocturna: azules profundos, verdes musgo, niebla y luz de luna. Tema: el Caballo Marino de la mitología de Chiloé, un caballo flaco de crin larga y cola de pez, galopando sobre las olas del mar. Lleva en el lomo a un brujo chilote con manta de lana, completamente seco. Mar oscuro con espuma brillante bajo la luna.
```

### Camahueto → `camahueto.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, ocupando la mitad superior y el centro de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta nocturna: azules profundos, verdes musgo, niebla y luz de luna. Tema: el Camahueto, criatura de la mitología de Chiloé: un ternero joven y musculoso con un solo cuerno dorado y brillante en la frente, saliendo con fuerza de un río del bosque y salpicando agua, corriendo hacia el mar. Rocas con musgo y helechos alrededor.
```

### Trauco → `trauco.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, ocupando la mitad superior y el centro de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta nocturna: azules profundos, verdes musgo, niebla y luz de luna. Tema: el Trauco, ser pequeño de la mitología de Chiloé: hombrecito de aspecto rústico y rostro arrugado con barba corta, sombrero cónico de paja, ropa tejida de fibra vegetal (quilineja) y un hacha de piedra en la mano. Mirada astuta, asomándose entre los troncos y helechos del bosque nativo chilote. Retrato de busto, apto para todo público.
```

### Pincoya → `pincoya.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, ocupando la mitad superior y el centro de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta nocturna: azules profundos, verdes musgo, niebla y luz de luna, con reflejos plateados del mar. Tema: la Pincoya, espíritu del mar de la mitología de Chiloé: joven de cabello largo y dorado, vestida con un vestido largo hecho de algas (cochayuyo), bailando alegre en la orilla de una playa, con los brazos abiertos y mirando al mar. Conchas y mariscos brillando en la arena. Apto para todo público.
```

### Fiura → `fiura.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, ocupando la mitad superior y el centro de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta nocturna: azules profundos, verdes musgo, niebla y luz de luna. Tema: la Fiura, criatura de la mitología de Chiloé: mujer pequeña de aspecto salvaje y rostro grotesco, cabello negro, largo y desordenado, ropa roja gastada, sentada en un tronco del bosque. Exhala un aliento verdoso y mágico que retuerce las ramas a su alrededor. Ambiente inquietante pero apto para todo público.
```

### Basilisco Chilote → `basilisco.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, ocupando la mitad superior y el centro de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta nocturna: azules profundos, verdes musgo, niebla y luz de luna. Tema: el Basilisco de Chiloé, una serpiente con cabeza y cresta de gallo, ojos amarillos penetrantes, saliendo de un huevo pequeño y quebrado bajo el piso de madera de una casa chilota. Luz tenue de vela, ambiente siniestro pero apto para todo público.
```

### Invunche → `invunche.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, ocupando la mitad superior y el centro de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta nocturna: azules profundos, verdes musgo, con luz de antorchas anaranjada. Tema: el Invunche, guardián de la cueva de los brujos de Chiloé: figura humanoide encorvada y robusta, de cabello largo y enmarañado, cubierta de pelo oscuro, que camina apoyada en una pierna y las manos, con mirada feroz. Está en la entrada de una cueva iluminada por antorchas. Estilo de criatura de fantasía, inquietante pero sin sangre ni violencia, apto para todo público.
```

### Calchona → `calchona.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, ocupando la mitad superior y el centro de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta nocturna: azules profundos, verdes musgo, niebla y luz de luna. Tema: la Calchona, leyenda del campo chileno: una gran oveja negra de lana espesa y ojos humanos tristes y brillantes, de pie en un camino rural de tierra de noche. A su lado, en el suelo, un pequeño frasco de ungüento mágico volcado que brilla. Ambiente melancólico y misterioso.
```

### Millalobo → `millalobo.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, ocupando la mitad superior y el centro de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta nocturna: azules profundos, verdes musgo, con destellos dorados majestuosos. Tema: el Millalobo, rey del mar en la mitología de Chiloé: ser imponente, mitad hombre y mitad lobo marino, de torso humano fuerte, piel con pelaje corto de lobo marino y cola de lobo marino. Lleva una corona hecha de conchas y algas doradas. Emerge de las olas sobre una roca, con mirada sabia y poderosa. Retrato de busto.
```

### Caleuche → `caleuche.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, ocupando la mitad superior y el centro de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta nocturna: azules profundos, verdes musgo, niebla densa, con luces cálidas y fantasmales. Tema: el Caleuche, barco fantasma de la mitología de Chiloé: un velero antiguo de tres mástiles, completamente iluminado como si hubiera una gran fiesta a bordo, navegando entre la neblina sobre un mar oscuro y calmo. Las luces se reflejan en el agua. Ambiente mágico y misterioso.
```

---

# Históricos

### Janequeo → `janequeo.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta cálida tipo óleo antiguo: ocres, dorados y rojos apagados. Tema: Janequeo, lonko pehuenche del siglo XVI que lideró la resistencia de su pueblo. Mujer indígena adulta de mirada decidida, cabello negro largo, trarilonko (cintillo) de plata en la frente, joyería mapuche de plata en el pecho, manta tejida de lana oscura y una lanza. Fondo de cordillera con araucarias. Representación respetuosa y digna.
```

### Galvarino → `galvarino.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta cálida tipo óleo antiguo: ocres, dorados y rojos apagados. Tema: Galvarino, guerrero mapuche del siglo XVI, símbolo de valentía. Hombre de rostro firme y mirada desafiante, cabello negro largo con trarilonko, manta de lana, con los antebrazos vendados en alto. Fondo de campo de batalla difuso con polvo y luz de atardecer. Sin sangre ni heridas explícitas. Representación respetuosa y heroica.
```

### Manuel Rodríguez → `manuel_rodriguez.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta cálida tipo óleo antiguo: ocres, dorados y rojos apagados. Tema: Manuel Rodríguez, guerrillero de la independencia de Chile (hacia 1815). Hombre joven de cabello negro ondulado y patillas, sonrisa pícara, vestido con levita oscura de la época pero cubierto a medias con un poncho de huaso, quitándose una chupalla como revelando su disfraz. Fondo de campo chileno al anochecer con un caballo.
```

### Paula Jaraquemada → `paula_jaraquemada.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta cálida tipo óleo antiguo: ocres, dorados y rojos apagados. Tema: Paula Jaraquemada, patriota chilena de la independencia (hacia 1818). Mujer madura y digna, de expresión firme e inquebrantable, vestido oscuro de la época colonial con mantilla, sosteniendo contra el pecho un gran manojo de llaves antiguas de hierro. Fondo: patio de una hacienda colonial chilena con arcos de adobe.
```

### Javiera Carrera → `javiera_carrera.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta cálida tipo óleo antiguo: ocres, dorados y rojos apagados. Tema: Javiera Carrera, patriota chilena de la independencia (hacia 1812). Mujer joven y elegante, cabello oscuro recogido con peinetón, vestido de estilo imperio de la época, cosiendo con aguja e hilo una bandera de tres franjas horizontales azul, blanca y amarilla. Fondo de salón colonial con luz de vela.
```

### José Miguel Carrera → `jose_miguel_carrera.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta cálida tipo óleo antiguo: ocres, dorados y rojos apagados. Tema: José Miguel Carrera, prócer de la independencia de Chile (hacia 1812). Hombre joven y apuesto de cabello oscuro rizado y patillas, uniforme militar de húsar de la época con alamares dorados, mirada segura. Detrás, una imprenta antigua de madera y hojas de periódico recién impresas, sin texto legible.
```

### Arturo Prat → `arturo_prat.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta cálida tipo óleo antiguo: ocres, dorados y rojos apagados, con azul marino. Tema: Arturo Prat, marino chileno de 1879. Hombre de unos 30 años, barba y bigote oscuros bien recortados, uniforme de oficial de la Armada de Chile de la época, azul marino con botones dorados y gorra (quepí), sosteniendo una espada con valentía. Fondo: cubierta de una corbeta de madera a vela, humo de batalla y mar agitado.
```

### Gabriela Mistral → `gabriela_mistral.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta cálida tipo óleo antiguo: ocres, dorados y rojos apagados. Tema: Gabriela Mistral, poeta y profesora chilena, Premio Nobel de Literatura 1945. Mujer adulta de cabello corto y canoso peinado hacia atrás, rostro sereno y profundo, ropa sencilla y oscura de la época, sosteniendo un libro abierto. Fondo: cerros áridos del Valle de Elqui al atardecer.
```

### Violeta Parra → `violeta_parra.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta cálida tipo óleo antiguo: ocres, dorados y rojos apagados. Tema: Violeta Parra, cantautora y folclorista chilena (década de 1960). Mujer de cabello negro largo y liso con partidura al medio, mirada intensa, ropa sencilla de lana, tocando una guitarra de palo. Detrás, coloridas arpilleras bordadas con figuras de campesinos y flores, sin texto.
```

### Caupolicán → `caupolican.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, rostro en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta cálida tipo óleo antiguo: ocres, dorados y rojos apagados. Tema: Caupolicán, toqui mapuche del siglo XVI. Guerrero fuerte y sereno, cabello negro largo con trarilonko, manta de lana, cargando sobre los hombros un enorme tronco de árbol con gran esfuerzo pero con mirada firme. Fondo de bosque de robles al amanecer, con su pueblo observando a lo lejos. Representación respetuosa y épica.
```

### Lautaro → `lautaro.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta cálida tipo óleo antiguo: ocres, dorados y rojos apagados, con resplandor dorado épico. Tema: Lautaro, joven estratega mapuche del siglo XVI. Hombre joven de mirada inteligente y determinada, cabello negro largo con trarilonko, manta de lana, sosteniendo una lanza larga de colihue. Detrás, un caballo y guerreros mapuche organizados en formación, sobre colinas verdes al atardecer. Representación respetuosa y heroica.
```

### Bernardo O'Higgins → `bernardo_ohiggins.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta cálida tipo óleo antiguo: ocres, dorados y rojos apagados, con resplandor dorado épico. Tema: Bernardo O'Higgins, libertador de Chile (hacia 1818). Hombre de rostro redondeado, cabello castaño claro y patillas largas, uniforme de general de la época de cuello alto con charreteras doradas y banda tricolor azul, blanca y roja cruzada al pecho, mirada noble y decidida. Fondo: la cordillera de los Andes nevada con una bandera chilena ondeando.
```

---

# Populares

### El Lolo → `el_lolo.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación agradable, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos de marcas. Paleta alegre y saturada, luz de día. Tema: "El Lolo", adolescente chileno relajado: audífonos grandes puestos, polerón con gorro, mochila al hombro, expresión tranquila y despreocupada con media sonrisa. Fondo: una calle de barrio de Santiago con un muro con graffiti colorido sin letras y cerros a lo lejos.
```

### El Organillero → `organillero.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación agradable, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta alegre y saturada, luz de día. Tema: el Organillero chileno, hombre mayor sonriente con gorra y chaleco, girando la manivela de un organillo de madera decorado, con un loro verde posado en el organillo que saca papelitos de la suerte. Fondo: plaza de armas de una ciudad chilena con palomas y gente difusa.
```

### La Tía del Completo → `tia_del_completo.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación agradable, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos de marcas. Paleta alegre y saturada, luz cálida. Tema: "La Tía del Completo", señora chilena cariñosa y sonriente con delantal y pañuelo en el pelo, ofreciendo un completo italiano enorme (hot dog con tomate picado, mucha palta y mayonesa). Fondo: un carrito de comida al paso en una esquina de Santiago.
```

### El Micrero → `micrero.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación agradable, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta alegre y saturada, luz de día. Tema: "El Micrero", chofer de micro chileno de los años 90, hombre de bigote con camisa arremangada, una mano en el volante grande y la otra haciendo un gesto hacia atrás como diciendo "pasen pa' atrás". Interior de una micro amarilla antigua con pasajeros apretados y detalles decorativos colgando del espejo.
```

### El Payador → `payador.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación agradable, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta alegre y saturada, luz cálida. Tema: "El Payador", cantor popular chileno improvisando versos: hombre de sombrero de ala y manta, cantando con pasión mientras toca un guitarrón chileno de muchas cuerdas. Fondo: una fonda campesina con banderines, luz cálida de faroles y público difuso.
```

### El Maestro Chasquilla → `maestro_chasquilla.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación agradable, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos de marcas. Paleta alegre y saturada, luz de día. Tema: "El Maestro Chasquilla", hombre chileno ingenioso de overol manchado y jockey, guiñando un ojo con orgullo mientras sostiene un rollo de alambre y cinta aislante negra. Detrás, un aparato arreglado de forma improvisada pero funcionando, y una caja de herramientas desordenada.
```

### La Cuequera → `cuequera.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación agradable, colores ricos. Formato cuadrado 1:1. Sujeto centrado, rostro en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta alegre y saturada, luz de día. Tema: "La Cuequera", joven chilena bailando cueca para Fiestas Patrias: vestido de china con flores y delantal blanco, trenzas, pañuelo blanco en alto en una mano, sonrisa alegre y movimiento de zapateo. Fondo: ramada dieciochera con banderas chilenas y guirnaldas de colores.
```

### El Bombero Voluntario → `bombero.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin escudos ni logos. Paleta alegre y saturada, con luz anaranjada de fuego. Tema: "El Bombero Voluntario" chileno: hombre valiente con casco de bombero clásico y chaqueta de protección con franjas reflectantes, rostro con algo de hollín y mirada decidida, sosteniendo una manguera. Fondo: humo y resplandor de un incendio, carro bomba rojo difuso.
```

### El Abuelo de la Once → `abuelo_de_la_once.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación agradable, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos de marcas. Paleta alegre y saturada, luz cálida de tarde. Tema: "El Abuelo de la Once", abuelo chileno bonachón de chaleco de lana y lentes, sonriendo y levantando una taza de té. Frente a él, una mesa llena para la once: pan amasado, marraquetas, palta molida, mantequilla, mermelada y queso. Fondo: comedor hogareño con mantel de hule floreado y luz de ventana al atardecer.
```

### El Minero del Cobre → `minero.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos. Paleta saturada con tonos cobrizos y la luz de la lámpara. Tema: "El Minero del Cobre" chileno: hombre fuerte con casco y lámpara encendida, rostro con polvo y mirada orgullosa, ropa de trabajo con franjas reflectantes. Fondo: túnel de mina subterránea con vetas de mineral de cobre verde y anaranjado brillando en la roca.
```

### El Huaso → `huaso.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Retrato de busto, rostro centrado en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes. Paleta alegre y saturada, con resplandor dorado épico de atardecer. Tema: "El Huaso", jinete tradicional del campo chileno: hombre de mirada orgullosa con chupalla o sombrero de ala ancha, manta corta de colores vivos con franjas, faja y espuelas grandes, junto a su caballo. Fondo: medialuna de rodeo y campo de la zona central con cordillera.
```

### La Hinchada de la Roja → `hinchada.png`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado en la mitad superior de la imagen. Sin texto, sin letras, sin marco ni bordes, sin escudos ni logos de marcas. Paleta alegre y saturada, predominio de rojo, con resplandor dorado épico. Tema: "La Hinchada de la Roja", multitud de hinchas chilenos de fútbol celebrando eufóricos en un estadio: camisetas rojas lisas, banderas de Chile ondeando, bufandas, papel picado en el aire y bengalas de humo rojo. En primer plano, un hincha gritando con los brazos en alto. Luces del estadio de noche.
```

---

# Androides

### Neko Pirate → `neko_pirate.jpg`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, rostro en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos de marcas. Paleta futurista: azules acero, cromo plateado y luces de neón cian y magenta. El personaje es un androide (robot humanoide) original, de diseño propio, sin parecido con ninguna persona real. Tema: "Neko Pirate", un pequeño androide con forma de gato, de orejas puntiagudas metálicas y cola articulada, con sombrero de pirata, parche en un ojo y el otro ojo brillando en cian. Sostiene un mapa del tesoro holográfico. Fondo: muelle de Valparaíso futurista de noche, con grúas y luces de neón reflejadas en el mar. Tono simpático y travieso.
```

### Wason King → `wason_king.jpg`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, rostro en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos de marcas. Paleta futurista: azules acero, cromo plateado y luces de neón cian y magenta. El personaje es un androide (robot humanoide) original, de diseño propio, sin parecido con ninguna persona real. Tema: "Wason King", androide bromista con corona metálica algo torcida, sonrisa pícara pintada en su máscara de cromo y una capa corta de bufón con cascabeles. Hace malabares con tres esferas de luz. Fondo: escenario de un circo futurista con luces de colores. Tono divertido, apto para todo público. Que no se parezca a ningún personaje de cómic conocido: nada de pelo verde ni traje morado.
```

### Vendedor de Leña → `vendedor_de_lena.jpg`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, rostro en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos de marcas. Paleta futurista: azules acero, cromo plateado y luces de neón cian y magenta. El personaje es un androide (robot humanoide) original, de diseño propio, sin parecido con ninguna persona real. Tema: "El Vendedor de Leña", androide rústico y robusto del sur de Chile, de placas metálicas algo oxidadas, con gorro de lana y manta encima, cargando al hombro un gran atado de leña. A su lado, una carretilla de madera llena de troncos. Fondo: camino rural lluvioso del sur, con bosque nativo y casas con humo saliendo de las chimeneas. Ambiente cálido y humilde.
```

### Carlitos Run → `carlitos_run.jpg`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, rostro en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos de marcas. Paleta futurista: azules acero, cromo plateado y luces de neón cian y magenta. El personaje es un androide (robot humanoide) original, de diseño propio, sin parecido con ninguna persona real. Tema: "Carlitos Run", androide atlético y delgado, diseñado para correr, en plena carrera con estelas de luz cian saliendo de sus piernas y zapatillas mecánicas. Expresión entusiasta. Fondo: avenida de Santiago futurista con la cordillera al fondo, difuminada por la velocidad.
```

### Carlitos Vera → `carlitos_vera.jpg`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, rostro en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos de marcas. Paleta futurista: azules acero, cromo plateado y luces de neón cian y magenta. El personaje es un androide (robot humanoide) original, de diseño propio, sin parecido con ninguna persona real. Tema: "Carlitos Vera", androide luchador de armadura abollada y con rayones de batalla, poniéndose de pie con mirada decidida y los puños cerrados, con chispas saliendo de una hombrera dañada. Un núcleo de energía brilla fuerte en su pecho. Fondo: arena de combate futurista con humo y luces. Transmite que nunca se rinde.
```

### Papi Micky → `papi_micky.jpg`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, rostro en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos de marcas. Paleta futurista: azules acero, cromo plateado y luces de neón cian y magenta. El personaje es un androide (robot humanoide) original, de diseño propio, sin parecido con ninguna persona real. Tema: "Papi Micky", androide carismático y bonachón con lentes de sol de neón, chaqueta brillante y una gran sonrisa, abrazando por los hombros a otros androides pequeños y difusos que lo rodean. Ambiente de fiesta: luces de colores y confeti. Tono alegre.
```

### Gotita Magistral → `gotita_magistral.jpg`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, rostro en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos de marcas. Paleta futurista: azules acero, cromo plateado y luces de neón cian y magenta. El personaje es un androide (robot humanoide) original, de diseño propio, sin parecido con ninguna persona real. Tema: "Gotita Magistral", androide pequeño y elegante con forma de gota, hecho de metal líquido plateado que refleja las luces, con una batuta de director de orquesta en la mano y pequeñas gotas flotando a su alrededor. Expresión serena y segura. Fondo: auditorio futurista iluminado en azul.
```

### JB The Voice → `jb_the_voice.jpg`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, rostro en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos de marcas. Paleta futurista: azules acero, cromo plateado y luces de neón cian y magenta. El personaje es un androide (robot humanoide) original, de diseño propio, sin parecido con ninguna persona real. Tema: "JB The Voice", androide cantante en pleno concierto, con un micrófono antiguo plateado, cantando con potencia. Ondas de sonido visibles en forma de anillos de luz cian salen de su boca. Fondo: escenario grande con focos y público difuso agitando luces. Ambiente épico.
```

### Corxea → `corxea.jpg`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, rostro en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos de marcas. Paleta futurista: azules acero, cromo plateado y luces de neón cian y magenta. El personaje es un androide (robot humanoide) original, de diseño propio, sin parecido con ninguna persona real. Tema: "Corxea", androide músico y DJ, con audífonos integrados en la cabeza y paneles en el pecho que se iluminan al ritmo. Notas musicales holográficas (corcheas) flotan a su alrededor mientras manipula una consola de luces. Fondo: club futurista con láseres magenta y cian.
```

### Flaitiano → `flaitiano.jpg`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, rostro en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos de marcas. Paleta futurista: azules acero, cromo plateado y luces de neón cian y magenta. El personaje es un androide (robot humanoide) original, de diseño propio, sin parecido con ninguna persona real. Tema: "Flaitiano", androide con estilo urbano callejero chileno: jockey puesto de lado, buzo deportivo brillante, cadena dorada y postura segura y desafiante con media sonrisa. Fondo: pasaje de una población de Santiago futurista, con murales de colores sin letras y luces de neón. Tono simpático y respetuoso, sin caricatura ofensiva ni armas.
```

### René Puente → `rene_puente.jpg`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, rostro en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos de marcas. Paleta futurista: azules acero, cromo plateado y luces de neón cian y magenta. El personaje es un androide (robot humanoide) original, de diseño propio, sin parecido con ninguna persona real. Tema: "René Puente", androide líder legendario, alto e imponente, de cromo pulido con detalles dorados y una capa larga, de pie con los brazos cruzados sobre un gran puente futurista iluminado. Sus ojos brillan en cian. Fondo: skyline de Santiago futurista de noche con la cordillera nevada. Ambiente épico, con resplandor dorado.
```

### Lad Cobra → `lad_cobra.jpg`
```
Ilustración para carta coleccionable, pintura digital semi-realista con trazos visibles, iluminación dramática, colores ricos. Formato cuadrado 1:1. Sujeto centrado, rostro en la mitad superior de la imagen. Fondo simple y algo difuso. Sin texto, sin letras, sin marco ni bordes, sin logos de marcas. Paleta futurista: azules acero, cromo plateado y luces de neón cian y magenta. El personaje es un androide (robot humanoide) original, de diseño propio, sin parecido con ninguna persona real. Tema: "Lad Cobra", androide guerrero legendario con armadura inspirada en una cobra: placas que se abren detrás de su cabeza como la capucha de una cobra, escamas metálicas verdes y doradas, ojos de serpiente brillantes y una postura lista para atacar. Fondo: templo futurista en ruinas con humo y luces verdes. Ambiente intimidante pero apto para todo público, sin sangre.
```
