# CRÉDITOS Y LICENCIAS DE AUDIO

Este documento certifica el origen, derechos y licencias de los recursos sonoros incorporados al videojuego cooperativo de los dos gatos.

---

## 1. MÚSICA DE FONDO (BGM)

### Pista Incorporada y Configurada por Defecto:
* **Título:** *Cozy Cat Adventure - Forest Chiptune (Loop)*
* **Archivo:** `res://recursos/audio/musica/musica_aventura_cozy.wav`
* **Formato:** PCM WAV 16-bit, 44.100 Hz, estéreo equilibrado, 124 BPM en Do Mayor / Sol Mayor.
* **Estilo:** Cozy chiptune / aventura pixel art / bosque mágico. Instrumentación suave (ondas cuadradas al 25% filtradas, arpegios triangulares cálidos, campanitas/glockenspiel brillantes y bajo suave de paseo).
* **Licencia:** **Creative Commons Zero 1.0 Universal (CC0)** / Dominio Público.
* **Uso permitido:** Totalmente libre para entregas académicas, proyectos educativos, comerciales y no comerciales. No requiere regalías ni restricciones de copyright.

### Pistas Recomendadas Alternativas de OpenGameArt (Verificadas):
Si deseas sustituir la música por otra pista externa de la comunidad:
1. **"4 Chiptunes (Adventure) - Track 1: Stage 1"**
   * **Autor:** Juhani Junkala (alias *SubspaceAudio*)
   * **Licencia:** CC0 1.0 Universal (Public Domain)
   * **Enlace verificado:** https://opengameart.org/content/4-chiptunes-adventure
   * **Instrucciones:** Descargar el archivo `.wav` u `.ogg` y reemplazarlo en `res://recursos/audio/musica/` o actualizar la ruta en `res://script/audio_manager.gd`.

2. **"Calm BGM" / "Forest"**
   * **Autor:** Syncopika
   * **Licencia:** CC-BY 3.0 (Atribución requerida)
   * **Enlace verificado:** https://opengameart.org/content/calm-bgm
   * **Atribución requerida:** "Música de fondo por Syncopika (OpenGameArt.org, CC-BY 3.0)".

---

## 2. EFECTOS DE SONIDO (SFX)

Ubicación: `res://recursos/audio/sfx/`  
Licencia: **CC0 1.0 Universal (Dominio Público)**

1. **`sfx_salto.wav`**
   * Evento: Saltar con cualquier gato (W o Flecha Arriba).
   * Diseño: Glissando ascendente suave (260 Hz a 620 Hz) con envolvente de caída rápida.
2. **`sfx_leche.wav`**
   * Evento: Recoger una botella de leche.
   * Diseño: Campanita brillante de dos tonos (Si5 y Mi6) con sobretonos armónicos.
3. **`sfx_checkpoint.wav`**
   * Evento: Activar un punto de control (nido con huevo).
   * Diseño: Arpegio ascendente de 4 notas (Do5, Mi5, Sol5, Do6) estilo arpa mágica.
4. **`sfx_dano.wav`**
   * Evento: Recibir daño o caer temporalmente.
   * Diseño: Impacto retro amortiguado con caída rápida de tono y ruido suave.
5. **`sfx_vida_perdida.wav`**
   * Evento: Agotar las 3 vidas de un jugador.
   * Diseño: Secuencia retro descendente melancólica en escala menor.
6. **`sfx_victoria.wav`**
   * Evento: Completar un nivel cuando ambos gatos llegan a la casita.
   * Diseño: Fanfarria triunfal alegre y ascendente en Sol Mayor.
7. **`sfx_game_over.wav`**
   * Evento: Pantalla de Game Over (hora de la siesta de los gatitos).
   * Diseño: Canción de cuna suave con timbre de cajita de música / campanas.

---

## 3. CÓMO CAMBIAR O AÑADIR NUEVAS PISTAS

Para cambiar la música o cualquier efecto:
1. Coloca tu nuevo archivo (`.wav`, `.ogg` o `.mp3`) en la carpeta correspondiente dentro de `recursos/audio/`.
2. En `res://script/audio_manager.gd`, actualiza la constante correspondiente:
   ```gdscript
   const MUSIC_PATH: String = "res://recursos/audio/musica/tu_nueva_pista.ogg"
   ```
3. El sistema gestionará automáticamente el volumen, el bucle continuo, la persistencia entre niveles y los controles de audio del menú.
