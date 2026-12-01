# Cómo diseña Vercel (Geist) y qué aplica a Hábitos

**Fuentes leídas en esta sesión** (1 dic 2026): vercel.com/geist/{introduction, colors, typography, materials, button}, vercel.com/design/guidelines ("Web Interface Guidelines"), vercel.com/font y la portada vercel.com (captura y estilos calculados en un navegador real).
No pude leer `geist/icons`, `geist/spacing` ni la página de rejilla de forma útil (devuelven la introducción), así que **no hay datos de iconos ni de escala de espaciado**.
Los valores de color salen de las variables CSS en tiempo de ejecución; `gray-400` salió idéntico a `gray-200`, un valor dudoso que no uso aquí.

## 1. Cómo piensa Vercel el diseño

1. **Neutral primero; el color significa algo.** La interfaz es casi monocroma (blanco/gris/negro). Azul, rojo, ámbar y verde aparecen solo como estado o acento. Diez escalas de color en total, y "Gray para texto, iconos, rellenos, bordes y divisores por defecto".
2. **Cada paso de color tiene un rol fijo**, no se elige "a ojo":

   | Pasos | Rol |
   |---|---|
   | Background 1 / 2 | Fondo de página (1 por defecto; 2 "con moderación") |
   | 1 · 2 · 3 | Fondo de componente: normal · hover · pulsado |
   | 4 · 5 · 6 | Borde: normal · hover · pulsado |
   | 7 · 8 | Fondo de alto contraste: normal · hover |
   | 9 · 10 | Texto e iconos: secundario · primario |

   Valores medidos (HSL, claro / oscuro): gris 100 = 95 % / 10 %, gris 900 = 30 % / 63 %, gris 1000 (texto) = 9 % / 93 %. El texto principal no es negro puro.
3. **Los bordes mandan sobre las sombras.** "Dibuja cada borde una vez" (bordes alfa superpuestos marcan las intersecciones) y "las sombras de material deben ser translúcidas" (las opacas dejan un halo gris).
4. **Materiales con nombre, no valores sueltos.** El tipo codifica la elevación:

   | Material | Radio | Uso |
   |---|---|---|
   | base, small, tooltip | 6 px | Reposo y flotante ligero |
   | medium, large, menu, modal | 12 px | Contenido elevado y diálogos |
   | fullscreen | 16 px | Pantalla completa |

   Reglas: no apilar dos materiales en un elemento; "el menor nivel de elevación que aún se lea elevado"; no depender solo de la sombra; probar contraste de sombra en oscuro. Sombra medida del borde: `0 0 0 1px #00000014`; la de menú combina 4 capas translúcidas (`1px 1px`, `4px 8px -4px`, `16px 24px -8px`).
5. **Tipografía por roles, no por tamaños sueltos.** Cuatro familias de estilo: *Heading* (72→14), *Label* (20→12, una sola línea), *Copy* (24→13, varias líneas, más interlineado) y *Button* (16/14/12). Los más comunes: Label 14 (menús) y Copy 14. Modificadores *Strong* y *Subtle* sobre el mismo estilo. **Etiqueta 13 con cifras tabulares** para números; variantes **Mono** (Geist Mono) para código y datos.
6. **Titulares ligeros y apretados.** En la portada el `h1` mide 64 px, peso 400, interlineado 64 px y tracking −3,84 px (−6 %). No usa negrita para jerarquizar: usa tamaño y contraste.
7. **Portada: una idea por pantalla.** Fondo gris casi blanco, un solo símbolo, tres líneas de texto, un botón primario negro y uno secundario blanco con borde fino, mucho espacio vacío. Los botones son cápsulas (`rounded-full`) en marketing; en producto, 6 px.
8. **Tipografía propia con filosofía declarada:** "simplicidad, minimalismo y velocidad", inspirada en el movimiento suizo (Geist Sans, Mono, Serif, Pixel).
9. **Biblioteca pequeña y completa de estados:** Empty State, Skeleton, Loading Dots, Toast, Sheet, Drawer, Status Dot, Pill, Destructive Action Modal, Note, Gauge. Botón: tamaños, prefijo/sufijo, *loading* (conserva la etiqueta), *disabled*, y el solo-icono exige nombre accesible.

## 2. Guías de interacción de Vercel frente a esta app

| Guía de Vercel | Estado en Hábitos |
|---|---|
| Zona táctil móvil ≥ 44 px | ✅ 48 dp (`Pressable`) |
| Deshacer o confirmar acciones destructivas | ✅ confirmación al borrar hábito; ✅ deshacer al borrar registro (solo en el detalle) |
| Actualización optimista con deshacer | ✅ todo es local e inmediato |
| Honrar *reduced motion*; animar solo si aclara causa-efecto; interrumpible | ✅ `motion()` |
| Estados vacío/error/denso diseñados; sin callejones sin salida | ✅ vacío, error de arranque con reintento |
| Iconos con texto equivalente; botones solo-icono con nombre | ✅ etiquetas semánticas |
| Gestos con alternativa táctil | ✅ no hay gestos obligatorios |
| Tono de bordes/texto hacia el mismo matiz del fondo | ✅ `tint()` y `habitInk()` |
| Cifras tabulares para comparar | ◐ en cronómetro y contador; faltan en tabla y estadísticas |
| No apoyarse solo en el color | ❌ "te pasaste" es solo rojo |
| **No deshabilitar "Guardar" de antemano; permitir enviar incompleto y mostrar errores, enfocando el primero** | ❌ hoy "Guardar" está desactivado hasta que el formulario es válido |
| **Rara vez autofoco en móvil** (el teclado desplaza el layout) | ❌ el formulario enfoca el nombre y oculta los tipos de medición |
| Espacio duro entre número y unidad (`10 MB`) | ❌ "15 min" puede partirse en dos líneas |
| Retraso y tiempo mínimo en spinners (150–300 ms / 300–500 ms) | ❌ el cargador inicial puede parpadear |
| Radios anidados concéntricos; radios de una escala | ❌ usamos 8, 9, 10, 12, 14, 16 sin sistema |
| Sombras en capas, bordes translúcidos | ➖ la app es plana a propósito; las hojas inferiores no tienen borde |
| Equilibrar trazo del icono con el peso del texto | ◐ Lucide a trazo 2 junto a texto 500–600; revisar |

## 3. Qué recomiendo adoptar (y qué no)

**Sí, bajo riesgo y con respaldo directo en los documentos:**
1. **Escala de radios de 3 valores (6 / 12 / 16)** como tokens en `theme.dart`, y borrar los demás.
2. **Roles tipográficos** (Heading / Label / Copy / Button) como estilos con nombre en lugar de `fontSize` sueltos.
3. **Tokens de estado de color**: añadir *hover/pulsado* y *borde fuerte* al conjunto neutro (hoy solo hay fondo, sutil, línea, tinta, apagado).
4. **Espacio duro** entre número y unidad, y **cifras tabulares** en todos los valores numéricos.
5. **"Guardar" siempre activo**: al pulsarlo con errores, mostrar el mensaje y enfocar el primer campo inválido.
6. **Señal redundante en "te pasaste"**: icono o símbolo, además del rojo.
7. **Retraso y duración mínima** del indicador de carga inicial.

**Decisiones que dependen de ti (dos enfoques):**
- *Tipografía.* **A)** Conservar Inter y adoptar solo los roles y la escala de Vercel. **B)** Cambiar a Geist Sans (y Geist Mono para cifras). B da el aspecto Vercel completo, pero es un cambio visible en toda la app y hay que comprobar que la tipografía esté disponible en formato `.ttf` y con licencia compatible. Recomiendo **A** primero y B si quieres la estética completa.
- *Titulares.* Vercel usa peso 400 con tracking apretado; hoy usamos 700. Cambiarlo acerca el estilo a Vercel pero baja la jerarquía en pantallas pequeñas; conviene probarlo en el teléfono antes de fijarlo.
- *Iconos de hábito.* Siguen siendo emojis (contenido del usuario, no iconos de interfaz). Vercel no usa emojis; sustituirlos por iconos Lucide elegibles daría coherencia visual pero quita personalidad y es más trabajo.

**No lo aplicaría:** sombras en capas y modo "materiales" en todas las superficies (la app es plana y funciona), cápsulas `rounded-full` de marketing, ni la estética de portada con una sola idea por pantalla (es una página de marketing, no una app de uso diario).
