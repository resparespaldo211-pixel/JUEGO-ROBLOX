# Kit independiente de estilos de vehiculos para CIUDAD

Este directorio es material de referencia para que Claude lo revise y lo integre en Roblox Studio. No contiene una copia del juego ni cambia la fisica. `VehicleProfiles.lua` define perfiles visuales normalizados y descripciones de formas; no crea por si solo modelos ni reemplaza vehiculos del juego. Claude debe inspeccionar los modelos/chasis actuales, completar o mejorar un constructor visual y probarlo antes de sustituirlos.

## Vehiculos de la ciudad

### Patrullas francesas (diseño separado del coche de exhibicion del lobby)

Inspiracion de silueta: SUV policial europeo, especialmente las proporciones de un Peugeot 5008 de servicio. El Ministerio del Interior frances selecciono el 5008 como vehiculo de referencia para policia y gendarmeria; la comunicacion de Peugeot describe la serigrafia con las denominaciones POLICE y GENDARMERIE NATIONALE. Para el juego, crear una interpretacion ficticia sin copiar escudos ni logotipos oficiales.

- SUV mediano de cinco puertas, mas alto y practico que el deportivo exhibido en lobby.
- Capot moderadamente inclinado, parabrisas amplio inclinado, cabina alta, techo casi plano y porton trasero vertical con esquinas suavizadas.
- Carroceria gris perla/blanca; puertas con paneles azul oscuro y una franja reflectante azul-roja discreta.
- Texto POLICE ficticio grande y legible en puertas, capot y parte trasera.
- Faros LED delgados, pilotos traseros verticales, espejos, manijas, molduras, guardabarros semicirculares integrados y ruedas dentro de los pasos de rueda.
- Barra LED compacta azul-roja en el techo, antena corta y defensa urbana sobria.
- Mantener la geometria de SUV realista y diferenciada del coche deportivo del lobby. No aplicar este perfil a los modelos de lobby.

### Vehiculos NPC

Seleccionar una silueta por vehiculo con variedad visual. No convertir todos los NPC en el mismo coche ni hacer que todos sean angulares:

- Sedan electrico premium: morro liso y bajo, parrilla minima, parabrisas amplio, techo en arco continuo, cola corta; superficies suaves y pintura limpia.
- Pickup futurista inspirada en Cybertruck: acero gris satinado, parabrisas inclinado, cabina triangular, caja abierta y paneles planos. Aqui las facetas y esquinas marcadas son intencionales; conservar ruedas y pasos de rueda robustos.
- Todoterreno 4x4: carroceria alta y utilitaria, techo casi plano, porton vertical, aletines redondeados, ruedas grandes, parachoques protectores y ventanas amplias.
- Superdeportivo exotico inspirado en el lenguaje de Lamborghini: muy bajo y ancho, morro en cuña, cabina compacta, hombros traseros anchos, tomas de aire profundas, difusor y luces geometricas. Las aristas tensas son intencionales, pero las superficies no deben parecer cajas apiladas.
- Hatchback urbano compacto inspirado en Renault Clio: cinco puertas, capot corto esculpido, techo arqueado, cola inclinada, faros finos y guardabarros integrados.
- Compacto electrico retrofuturista inspirado en Renault 5 E-Tech: cuerpo corto y ancho de dos volumenes, faros geometricos con esquinas redondeadas, molduras de rueda oscuras y techo contrastante; no hacerlo cuadrado.
- Furgoneta urbana inspirada en Renault Kangoo: morro corto, cabina y techo altos, gran volumen trasero, porton vertical y puerta corrediza lateral indicada; mantener esquinas suaves y proporciones compactas.
- Coupe deportivo inspirado en Porsche 911: capot largo y bajo, faros redondos u ovalados, cabina en arco, fastback trasero, aletas traseras curvas y ruedas traseras algo mas anchas.

La seleccion NPC debe conservar el aspecto actual solo en el 5% de las apariciones. El 95% restante se distribuye al azar y de forma uniforme entre los ocho modelos civiles descritos: sedan electrico, pickup angular, 4x4, superdeportivo, hatchback urbano, compacto electrico retrofuturista, furgoneta y coupe deportivo. VehicleProfiles.SelectNpcProfile() implementa esa seleccion ponderada; LegacyCurrent significa mantener el vehiculo actual para esa aparicion. La patrulla policial no forma parte del sorteo NPC.

Usar los rasgos de inspiracion, no insignias, nombres comerciales, ni copias exactas de modelos con licencia. Las referencias consultadas son fuentes oficiales de Peugeot/Stellantis, Renault, Porsche y Lamborghini (enlaces abajo).

## Integracion del garaje policial

Unir el garaje a la comisaria como una extension arquitectonica contigua, no como una caja aislada:

- El muro exterior del garaje debe tocar y continuar fisicamente la comisaria, sin hueco visible.
- Alinear zocalo, alturas de techo, cornisas, ventanas, columnas, paleta de ladrillo/concreto y luminarias.
- Mantener una puerta interna funcional entre comisaria y garaje.
- Dar a la fachada del garaje una entrada vehicular amplia con marco y senalizacion coherentes con la comisaria.
- Conservar accesos, pasillos y circulacion de vehiculos; evitar intersecciones, paredes duplicadas y objetos flotantes.

## Requisitos para el constructor visual

1. Revisar primero los modelos y scripts reales de CIUDAD. El README del repositorio indica que la exportacion existente se centra en VESTIBULO y que la fuente de verdad esta en Roblox Studio; no asumir que estos archivos contienen CIUDAD.
2. Mantener el chasis existente, sus controles, red, ruedas motrices, puntos de asiento, colisiones y comportamiento de spawn. Sustituir solo la capa visual antigua cuando la nueva este montada y revisada.
3. Construir carrocerias con MeshParts o mallas suaves equivalentes, no cubos apilados. Usar WedgeParts solo para transiciones o facetas deliberadas; CyberPickup es la excepcion angular.
4. Si se generan MeshParts, separar visuales del chasis: soldarlos de forma segura, `CanCollide=false`, `Massless=true` y sin anclar cuando el chasis se mueve. No deformar la geometria de colision ni bloquear ruedas.
5. Conservar pivote y escala del modelo actual; convertir las proporciones normalizadas de `VehicleProfiles.lua` a la escala real del chasis.
6. Implementar los detalles con geometria legible: cristales, ruedas, guardabarros, faros, pilotos, espejos, tiradores y decals de policia. Evitar objetos con texto invertido/ilegible.
7. No cambiar el coche de exhibicion ni ningun otro elemento del lobby.
8. Probar en Roblox Studio desde frente, laterales, atras y tres cuartos. Probar cada modelo conduciendo y revisar que las ruedas, colisiones, asientos y aparicion siguen funcionando. Revisar tambien la comisaria-garaje a pie y con un vehiculo.
9. Dejar los cambios listos en una rama de GitHub para revision; informar archivos cambiados, pruebas hechas y limitaciones. No publicar la experiencia.

## Prompt para Claude

Continua en el proyecto abierto de Roblox Studio y revisa la rama `codex/vehicle-style-kit` del repositorio `resparespaldo211-pixel/JUEGO-ROBLOX`. Lee `vehiculos-ciudad-kit/VehicleProfiles.lua` y `vehiculos-ciudad-kit/README.md`. El codigo es una base independiente de perfiles visuales, no un modelo terminado: inspecciona CIUDAD en Studio, mejora o completa el constructor visual y usa los perfiles como especificacion.

Sustituye los vehiculos antiguos de CIUDAD por patrullas SUV policiales francesas y por una flota NPC de ocho siluetas civiles: sedan electrico, pickup angular tipo Cybertruck, 4x4, superdeportivo exotico, hatchback urbano tipo Clio, compacto electrico retrofuturista tipo Renault 5 E-Tech, furgoneta urbana tipo Kangoo y coupe deportivo tipo 911. Solo el 5% de las apariciones NPC debe conservar el modelo actual; el 95% restante se reparte al azar de forma uniforme entre los ocho diseños nuevos. Usa `VehicleProfiles.SelectNpcProfile()`; cuando retorne `LegacyCurrent`, conserva el vehiculo actual. La patrulla policial queda fuera de esta seleccion. No copies marcas ni insignias reales. Cada vehiculo debe respetar su perfil: solo la pickup conserva facetas deliberadamente angulares; los demas deben tener carroceria formada, curvas y esquinas redondeadas segun su silueta.

La patrulla de CIUDAD debe tener diseño SUV policial frances y ser claramente distinta del coche de exhibicion del lobby. Fusiona fisicamente el garaje con la comisaria y aplica el mismo lenguaje de materiales, colores, alturas y detalles arquitectonicos.

Conserva chasis, controles, fisica, colisiones, ruedas, asientos y aparicion. Verifica cada vehiculo en Studio desde varios angulos y conduciendolo; comprueba el garaje unido a la comisaria. Deja los cambios en GitHub para revision e informa claramente que implementaste y probaste. No publiques el juego.

## Referencias visuales consultadas

- Peugeot/Stellantis: seleccion del Peugeot 5008 como vehiculo de referencia para policia y gendarmeria francesas y serigrafia oficial. https://www.media.stellantis.com/fr-fr/peugeot/press/les-forces-de-l-ordre-francaises-rouleront-bientot-en-peugeot-5008
- Gendarmerie Nationale: Alpine A110 como vehiculo rapido de intervencion; referencia secundaria para siluetas de coches de respuesta, no para el SUV patrulla. https://www.gendarmerie.interieur.gouv.fr/gendinfo/actualites/2021/la-gendarmerie-nationale-remet-les-gaz-a-bord-de-l-alpine-a110-pure
- Lamborghini: lenguaje de diseño y aerodinamica del Revuelto, usado solo como inspiracion general para el superdeportivo ficticio. https://www.lamborghini.com/en-en/models/revuelto-models/revuelto
- Tesla: arquitectura y paneleria de acero inoxidable del Cybertruck, usadas para justificar que este modelo NPC conserve superficies deliberadamente planas y angulares. https://ir.tesla.com/_flysystem/s3/sec/000162828025002993/tsla-20250129-gen.pdf
- Renault: perfiles oficiales del Renault Clio y Renault 5 E-Tech, usados para definir el hatchback urbano esculpido y el compacto electrico retrofuturista. https://www.renault.co.uk/hybrid-cars/new-clio/design.html y https://media.renault.com/renault-5-e-tech-electric-the-electric-renaulutionary-pop-icon?lang=eng
- Renault Group: Kangoo como furgoneta compacta con puerta lateral corrediza y distintas longitudes. https://www.youtube.com/watch?v=5z1URZ33cYk
- Porsche Newsroom: silueta y diseño exterior del 911. https://newsroom.porsche.com/en/press-kits/911/Exterior--design-and-body.html
