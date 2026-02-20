#!/bin/bash

# Instalar nginx y openssl
echo "Instalando nginx y openssl..."
sudo apt update
sudo apt install -y nginx openssl

# Crear certificados SSL autofirmados
echo "Generando certificados SSL autofirmados..."
SSL_DIR="/etc/ssl/music"
sudo mkdir -p $SSL_DIR

sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout $SSL_DIR/music.key \
  -out $SSL_DIR/music.crt \
  -subj "/C=MX/ST=None/L=None/O=MusicPlayer/CN=localhost"

# Crear archivo de configuración de nginx para HTTPS
echo "Creando archivo de configuración de nginx..."

sudo tee /etc/nginx/sites-available/music > /dev/null <<'EOF'
server {
    listen 9443 ssl;
    server_name _;

    ssl_certificate /etc/ssl/music/music.crt;
    ssl_certificate_key /etc/ssl/music/music.key;

    root /var/www/html/music;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
EOF

# Habilitar el sitio
echo "Habilitando sitio music con SSL..."
sudo ln -sf /etc/nginx/sites-available/music /etc/nginx/sites-enabled/music

# Crear la carpeta del sitio
sudo mkdir -p /var/www/html/music

# Crear index.html
echo "Creando index.html..."
sudo tee /var/www/html/music/index.html > /dev/null <<'EOF'
<!DOCTYPE html>
<html lang="es" class="dark-theme">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reproductor de Música Local</title>
    <link rel="stylesheet" href="styles.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>
    <div class="app-container">
        <header>
            <div class="header-left">
                <h1>Reproductor de Música</h1>
            </div>
            <div class="header-right">
                <button id="helpBtn" class="help-btn" title="Mostrar instrucciones">
                    <i class="fas fa-question-circle"></i>
                </button>
                <div class="theme-toggle">
                    <input type="checkbox" id="themeToggle" class="theme-checkbox">
                    <label for="themeToggle" class="theme-label">
                        <i class="fas fa-sun"></i>
                        <i class="fas fa-moon"></i>
                        <div class="ball"></div>
                    </label>
                </div>
                <button id="selectFolderBtn" class="primary-btn">
                    <i class="fas fa-folder-open"></i> Seleccionar Carpeta
                </button>
            </div>
        </header>

        <div class="main-content">
            <div class="sidebar">
                <div class="albums-container">
                    <h2>Álbumes</h2>
                    <div id="albumsList" class="custom-scrollbar"></div>
                </div>
            </div>

            <div class="content-area">
                <div class="player-container">
                    <div class="now-playing">
                        <div class="album-art-container">
                            <div class="album-art">
                                <img id="albumArt" src="data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSIyMDAiIGhlaWdodD0iMjAwIiB2aWV3Qm94PSIwIDAgMjAwIDIwMCI+PHJlY3Qgd2lkdGg9IjIwMCIgaGVpZ2h0PSIyMDAiIGZpbGw9IiMzMzMiLz48Y2lyY2xlIGN4PSIxMDAiIGN5PSIxMDAiIHI9IjUwIiBmaWxsPSIjNTU1Ii8+PGNpcmNsZSBjeD0iMTAwIiBjeT0iMTAwIiByPSIxNSIgZmlsbD0iIzc3NyIvPjxjaXJjbGUgY3g9IjEwMCIgY3k9IjEwMCIgcj0iNSIgZmlsbD0iIzk5OSIvPjwvc3ZnPg==" alt="Album Art">
                            </div>
                            <div class="music-visualizer" id="musicVisualizer">
                                <canvas id="visualizerCanvas"></canvas>
                            </div>
                            <button id="toggleVisualizerBtn" class="toggle-visualizer-btn" title="Cambiar vista">
                                <i class="fas fa-eye"></i>
                            </button>
                        </div>
                        <div class="track-info">
                            <h3 id="currentTrackName">No hay canción seleccionada</h3>
                            <p id="currentAlbumName">Selecciona una carpeta para comenzar</p>
                            <p id="playerStatus" class="player-status"></p>
                            
                            <div class="playback-mode">
                                <span>Modo de reproducción:</span>
                                <select id="playbackModeSelect" class="playback-mode-select">
                                    <option value="no-repeat">No repetir</option>
                                    <option value="repeat-album">Repetir álbum</option>
                                    <option value="play-all">Reproducir todos los álbumes</option>
                                </select>
                            </div>
                        </div>
                    </div>

                    <div class="player-controls">
                        <div class="progress-container">
                            <span id="currentTime">0:00</span>
                            <div class="progress-bar">
                                <div id="progressFill"></div>
                                <input type="range" id="seekBar" min="0" max="100" value="0" class="custom-range">
                            </div>
                            <span id="duration">0:00</span>
                        </div>

                        <div class="control-panel">
                            <div class="control-buttons">
                                <button id="shuffleBtn" class="control-btn" title="Aleatorio">
                                    <i class="fas fa-random"></i>
                                </button>
                                <button id="prevBtn" class="control-btn" title="Anterior">
                                    <i class="fas fa-step-backward"></i>
                                </button>
                                <button id="playPauseBtn" class="control-btn control-btn-large" title="Reproducir/Pausar">
                                    <i class="fas fa-play"></i>
                                </button>
                                <button id="nextBtn" class="control-btn" title="Siguiente">
                                    <i class="fas fa-step-forward"></i>
                                </button>
                                <button id="repeatBtn" class="control-btn" title="Repetir canción">
                                    <i class="fas fa-redo"></i>
                                </button>
                            </div>

                            <div class="volume-container">
                                <button id="muteBtn" class="control-btn volume-btn" title="Silenciar">
                                    <i class="fas fa-volume-up" id="volumeIcon"></i>
                                </button>
                                <div class="volume-slider-container">
                                    <div class="volume-level"></div>
                                    <input type="range" id="volumeControl" min="0" max="100" value="100" class="custom-range volume-slider">
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="playlist-container">
                    <div class="playlist-header">
                        <h2>Lista de Reproducción</h2>
                        <div class="search-container">
                            <input type="text" id="searchInput" placeholder="Buscar canciones...">
                            <i class="fas fa-search"></i>
                        </div>
                    </div>
                    <div class="track-list-container">
                        <div id="trackList" class="track-list custom-scrollbar"></div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Modal de instrucciones -->
    <div id="instructionsModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h2>Instrucciones de Uso</h2>
                <button id="closeModalBtn" class="close-btn">&times;</button>
            </div>
            <div class="modal-body">
                <h3>Bienvenido al Reproductor de Música</h3>
                <p>Este reproductor te permite escuchar tu música local con una interfaz moderna y funcional.</p>
                
                <h4>Primeros pasos:</h4>
                <ol>
                    <li>Haz clic en <strong>"Seleccionar Carpeta"</strong> para elegir la carpeta donde tienes tu música.</li>
                    <li>El reproductor detectará automáticamente los álbumes (subcarpetas) y las pistas de audio.</li>
                    <li>Selecciona un álbum de la lista para ver sus canciones.</li>
                </ol>
                
                <h4>Controles principales:</h4>
                <ul>
                    <li><i class="fas fa-play"></i> / <i class="fas fa-pause"></i> - Reproducir/Pausar</li>
                    <li><i class="fas fa-step-backward"></i> - Pista anterior</li>
                    <li><i class="fas fa-step-forward"></i> - Pista siguiente</li>
                    <li><i class="fas fa-random"></i> - Activar/desactivar reproducción aleatoria</li>
                    <li><i class="fas fa-redo"></i> - Repetir pista actual</li>
                    <li><i class="fas fa-volume-up"></i> - Control de volumen (clic para silenciar)</li>
                </ul>
                
                <h4>Características especiales:</h4>
                <ul>
                    <li><strong>Visualizador de música:</strong> Haz clic en el botón <i class="fas fa-eye"></i> sobre la portada para activar el visualizador.</li>
                    <li><strong>Modos de reproducción:</strong> Elige entre "No repetir", "Repetir álbum" o "Reproducir todos los álbumes".</li>
                    <li><strong>Tema claro/oscuro:</strong> Cambia el aspecto del reproductor con el interruptor en la parte superior.</li>
                    <li><strong>Persistencia:</strong> El reproductor recordará tu última posición, volumen y preferencias.</li>
                </ul>
                
                <h4>Búsqueda:</h4>
                <p>Usa el campo de búsqueda para filtrar canciones por nombre o álbum.</p>
                
                <div class="modal-footer">
                    <label class="dont-show-again">
                        <input type="checkbox" id="dontShowAgainCheckbox">
                        No mostrar de nuevo
                    </label>
                    <button id="okModalBtn" class="primary-btn">Entendido</button>
                </div>
            </div>
        </div>
    </div>

    <audio id="audioPlayer"></audio>
    
    <script src="script.js"></script>
</body>
</html>
EOF

# Crear script.js
echo "Creando script.js..."
sudo tee /var/www/html/music/script.js > /dev/null <<'EOF'
// Elementos del DOM
const audioPlayer = document.getElementById("audioPlayer")
const trackListDiv = document.getElementById("trackList")
const albumsListDiv = document.getElementById("albumsList")
const selectFolderBtn = document.getElementById("selectFolderBtn")
const playPauseBtn = document.getElementById("playPauseBtn")
const prevBtn = document.getElementById("prevBtn")
const nextBtn = document.getElementById("nextBtn")
const shuffleBtn = document.getElementById("shuffleBtn")
const repeatBtn = document.getElementById("repeatBtn")
const seekBar = document.getElementById("seekBar")
const progressFill = document.getElementById("progressFill")
const currentTimeEl = document.getElementById("currentTime")
const durationEl = document.getElementById("duration")
const volumeControl = document.getElementById("volumeControl")
const volumeIcon = document.getElementById("volumeIcon")
const muteBtn = document.getElementById("muteBtn")
const searchInput = document.getElementById("searchInput")
const currentTrackName = document.getElementById("currentTrackName")
const currentAlbumName = document.getElementById("currentAlbumName")
const albumArt = document.getElementById("albumArt")
const themeToggle = document.getElementById("themeToggle")
const playbackModeSelect = document.getElementById("playbackModeSelect")
const volumeLevel = document.querySelector(".volume-level")
const helpBtn = document.getElementById("helpBtn")
const instructionsModal = document.getElementById("instructionsModal")
const closeModalBtn = document.getElementById("closeModalBtn")
const okModalBtn = document.getElementById("okModalBtn")
const dontShowAgainCheckbox = document.getElementById("dontShowAgainCheckbox")
const toggleVisualizerBtn = document.getElementById("toggleVisualizerBtn")
const visualizerCanvas = document.getElementById("visualizerCanvas")
const musicVisualizer = document.getElementById("musicVisualizer")

// Constantes
const MAX_DISPLAY_ITEMS = 10 // Límite de elementos a mostrar
const DEFAULT_COVER_PATH = "D:\music" // Ruta predeterminada para la portada
const DEFAULT_COVER_IMAGE = "data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSIyMDAiIGhlaWdodD0iMjAwIiB2aWV3Qm94PSIwIDAgMjAwIDIwMCI+PHJlY3Qgd2lkdGg9IjIwMCIgaGVpZ2h0PSIyMDAiIGZpbGw9IiMzMzMiLz48Y2lyY2xlIGN4PSIxMDAiIGN5PSIxMDAiIHI9IjUwIiBmaWxsPSIjNTU1Ii8+PGNpcmNsZSBjeD0iMTAwIiBjeT0iMTAwIiByPSIxNSIgZmlsbD0iIzc3NyIvPjxjaXJjbGUgY3g9IjEwMCIgY3k9IjEwMCIgcj0iNSIgZmlsbD0iIzk5OSIvPjwvc3ZnPg=="

// Variables globales
let musicLibrary = {
  albums: [],
  allTracks: [],
}
let currentTrack = null
let currentAlbum = null
let isPlaying = false
let isShuffleOn = false
let isRepeatOn = false
let currentPlaylist = []
let originalPlaylist = [] // Mantener el orden original de la lista de reproducción
let dirHandle = null
let lastPlaybackPosition = 0
let playbackMode = "no-repeat" // Valores: "no-repeat", "repeat-album", "play-all"
let visualizerActive = false
let audioContext = null
let analyser = null
let visualizerAnimationFrame = null

// Inicialización
window.onload = () => {
  // Configurar eventos
  setupEventListeners()

  // Cargar tema
  loadThemePreference()

  // Cargar estado previo si existe
  loadPreviousState()

  // Actualizar la barra de volumen visualmente
  updateVolumeSlider()

  // Configurar el canvas del visualizador
  setupVisualizer()

  // Mostrar el modal de instrucciones si es necesario
  checkAndShowInstructions()
}

// Configurar todos los event listeners
function setupEventListeners() {
  // Botón para seleccionar carpeta
  selectFolderBtn.addEventListener("click", selectFolder)

  // Controles de reproducción
  playPauseBtn.addEventListener("click", togglePlayPause)
  prevBtn.addEventListener("click", playPreviousTrack)
  nextBtn.addEventListener("click", playNextTrack)
  shuffleBtn.addEventListener("click", toggleShuffle)
  repeatBtn.addEventListener("click", toggleRepeat)

  // Barra de progreso
  seekBar.addEventListener("input", seekTrack)
  audioPlayer.addEventListener("timeupdate", updateProgress)
  audioPlayer.addEventListener("loadedmetadata", updateDuration)
  audioPlayer.addEventListener("ended", handleTrackEnd)

  // Control de volumen
  volumeControl.addEventListener("input", adjustVolume)
  muteBtn.addEventListener("click", toggleMute)

  // Búsqueda
  searchInput.addEventListener("input", filterTracks)

  // Tema
  themeToggle.addEventListener("change", toggleTheme)

  // Modo de reproducción
  playbackModeSelect.addEventListener("change", changePlaybackMode)

  // Visualizador
  toggleVisualizerBtn.addEventListener("click", toggleVisualizer)

  // Modal de instrucciones
  helpBtn.addEventListener("click", () => {
    console.log("Botón de ayuda clickeado")
    showInstructions()
  })
  closeModalBtn.addEventListener("click", hideInstructions)
  okModalBtn.addEventListener("click", hideInstructions)
  dontShowAgainCheckbox.addEventListener("change", updateInstructionsPreference)

  // Eventos de visibilidad y cierre
  document.addEventListener("visibilitychange", handleVisibilityChange)
  window.addEventListener("beforeunload", saveCurrentState)
}

// Mostrar instrucciones
function showInstructions() {
  console.log("Mostrando instrucciones")
  const modal = document.getElementById("instructionsModal")
  if (modal) {
    modal.classList.add("active")
  } else {
    console.error("No se encontró el elemento del modal de instrucciones")
  }
}

// Ocultar instrucciones
function hideInstructions() {
  instructionsModal.classList.remove("active")

  // Si el checkbox está marcado, guardar preferencia
  if (dontShowAgainCheckbox.checked) {
    localStorage.setItem("dontShowInstructions", "true")
  }
}

// Actualizar preferencia de instrucciones
function updateInstructionsPreference() {
  localStorage.setItem("dontShowInstructions", dontShowAgainCheckbox.checked ? "true" : "false")
}

// Verificar si se deben mostrar las instrucciones
function checkAndShowInstructions() {
  const dontShow = localStorage.getItem("dontShowInstructions")

  // Si es la primera vez o el usuario no ha elegido no mostrar
  if (dontShow !== "true") {
    showInstructions()
  }
}

// Configurar el visualizador de música
function setupVisualizer() {
  const canvas = visualizerCanvas
  const ctx = canvas.getContext("2d")

  // Ajustar el tamaño del canvas al contenedor
  function resizeCanvas() {
    canvas.width = musicVisualizer.clientWidth
    canvas.height = musicVisualizer.clientHeight

    // Dibujar un fondo inicial para que no se vea negro
    ctx.fillStyle = "var(--bg-dark)"
    ctx.fillRect(0, 0, canvas.width, canvas.height)
  }

  resizeCanvas()
  window.addEventListener("resize", resizeCanvas)

  // Inicializar el contexto de audio cuando se reproduzca música
  audioPlayer.addEventListener("play", () => {
    if (!audioContext) {
      setupAudioContext()
    } else if (visualizerActive && !visualizerAnimationFrame) {
      startVisualizerAnimation()
    }
  })

  // Función para dibujar el visualizador
  function drawVisualizer() {
    if (!analyser || !visualizerActive) return

    const bufferLength = analyser.frequencyBinCount
    const dataArray = new Uint8Array(bufferLength)
    analyser.getByteFrequencyData(dataArray)

    ctx.clearRect(0, 0, canvas.width, canvas.height)

    // Dibujar un fondo para que no se vea negro
    ctx.fillStyle = "var(--bg-dark)"
    ctx.fillRect(0, 0, canvas.width, canvas.height)

    const barWidth = (canvas.width / bufferLength) * 2.5
    let x = 0

    for (let i = 0; i < bufferLength; i++) {
      const barHeight = (dataArray[i] / 255) * canvas.height

      // Crear un gradiente para cada barra
      const gradient = ctx.createLinearGradient(0, canvas.height, 0, 0)
      gradient.addColorStop(0, "var(--visualizer-color1)")
      gradient.addColorStop(0.5, "var(--visualizer-color2)")
      gradient.addColorStop(1, "var(--visualizer-color3)")

      ctx.fillStyle = gradient
      ctx.fillRect(x, canvas.height - barHeight, barWidth, barHeight)

      x += barWidth + 1
    }

    visualizerAnimationFrame = requestAnimationFrame(drawVisualizer)
  }

  // Iniciar la animación del visualizador
  function startVisualizerAnimation() {
    if (visualizerAnimationFrame) {
      cancelAnimationFrame(visualizerAnimationFrame)
    }
    visualizerAnimationFrame = requestAnimationFrame(drawVisualizer)
  }

  // Detener la animación del visualizador
  function stopVisualizerAnimation() {
    if (visualizerAnimationFrame) {
      cancelAnimationFrame(visualizerAnimationFrame)
      visualizerAnimationFrame = null
    }
  }

  // Exponer las funciones al ámbito global
  window.startVisualizerAnimation = startVisualizerAnimation
  window.stopVisualizerAnimation = stopVisualizerAnimation
}

// Alternar visualizador
function toggleVisualizer() {
  visualizerActive = !visualizerActive

  if (visualizerActive) {
    musicVisualizer.classList.add("active")
    albumArt.style.opacity = "0"

    // Asegurarse de que el canvas esté visible y correctamente inicializado
    visualizerCanvas.width = musicVisualizer.clientWidth
    visualizerCanvas.height = musicVisualizer.clientHeight

    // Limpiar el canvas para evitar que se quede negro
    const ctx = visualizerCanvas.getContext("2d")
    ctx.clearRect(0, 0, visualizerCanvas.width, visualizerCanvas.height)

    // Dibujar un fondo inicial para que no se vea negro
    ctx.fillStyle = "var(--bg-dark)"
    ctx.fillRect(0, 0, visualizerCanvas.width, visualizerCanvas.height)

    // Iniciar la animación si hay audio reproduciéndose
    if (audioContext && analyser && isPlaying) {
      if (window.startVisualizerAnimation) {
        window.startVisualizerAnimation()
      }
    } else if (isPlaying) {
      // Si el contexto de audio no está inicializado pero hay reproducción
      // intentar inicializarlo
      setupAudioContext()
    }
  } else {
    musicVisualizer.classList.remove("active")
    albumArt.style.opacity = "1"
    if (window.stopVisualizerAnimation) {
      window.stopVisualizerAnimation()
    }
  }

  // Guardar preferencia
  localStorage.setItem("visualizerActive", visualizerActive ? "true" : "false")
}

// Cambiar modo de reproducción
function changePlaybackMode() {
  playbackMode = playbackModeSelect.value
  console.log(`Modo de reproducción cambiado a: ${playbackMode}`)

  // Guardar preferencia
  localStorage.setItem("playbackMode", playbackMode)
}

// Función para seleccionar la carpeta principal de música
async function selectFolder() {
  try {
    // Verificar que la API está disponible
    if ("showDirectoryPicker" in window) {
      // Solicitar acceso a la carpeta
      dirHandle = await window.showDirectoryPicker()
      console.log("Carpeta seleccionada:", dirHandle)

      // Guardar información de la carpeta para comparación futura
      localStorage.setItem("lastFolderName", dirHandle.name)

      // Mostrar mensaje de carga
      trackListDiv.innerHTML = '<div class="loading">Cargando biblioteca de música...</div>'
      currentAlbumName.textContent = "Cargando..."

      // Resetear la biblioteca
      musicLibrary = {
        albums: [],
        allTracks: [],
      }

      // Procesar la carpeta principal como un álbum
      await processAlbum(dirHandle, dirHandle.name)

      // Buscar subcarpetas (álbumes adicionales)
      await findAlbums(dirHandle)

      console.log("Biblioteca cargada:", musicLibrary)

      // Mostrar álbumes y pistas
      if (musicLibrary.albums.length > 0) {
        displayAlbums()
        displayAllTracks()

        // Guardar estado
        saveLibraryState()

        // Intentar restaurar el último estado si la carpeta coincide
        const lastState = localStorage.getItem("currentTrackInfo")
        if (lastState) {
          try {
            const stateInfo = JSON.parse(lastState)
            // Verificar si hay un álbum guardado y reproducirlo
            if (stateInfo.albumName) {
              const savedAlbum = musicLibrary.albums.find((album) => album.name === stateInfo.albumName)
              if (savedAlbum) {
                console.log("Restaurando último álbum reproducido:", savedAlbum.name)

                // Mostrar las pistas del álbum sin reproducir automáticamente
                currentAlbum = savedAlbum
                currentPlaylist = [...savedAlbum.tracks]
                originalPlaylist = [...savedAlbum.tracks] // Guardar orden original
                displayTracks(savedAlbum.tracks)
                currentAlbumName.textContent = savedAlbum.name

                // Marcar álbum activo
                document.querySelectorAll(".album-item").forEach((el) => {
                  if (el.querySelector(".album-name").textContent === savedAlbum.name) {
                    el.classList.add("active")
                  }
                })

                // Buscar la pista guardada
                if (stateInfo.name) {
                  const trackIndex = savedAlbum.tracks.findIndex((track) => track.name === stateInfo.name)
                  if (trackIndex >= 0) {
                    console.log("Restaurando última pista reproducida:", stateInfo.name)
                    console.log("Posición guardada:", stateInfo.position)

                    // Reproducir la pista desde la posición guardada
                    const savedPosition = stateInfo.position || 0
                    playTrack(savedAlbum.tracks[trackIndex], trackIndex, savedPosition)

                    // Si no estaba reproduciendo, pausar después de cargar
                    if (!stateInfo.isPlaying) {
                      setTimeout(() => {
                        audioPlayer.pause()
                        isPlaying = false
                        updatePlayPauseButton()
                      }, 500)
                    }
                  }
                }
              }
            }
          } catch (e) {
            console.error("Error al restaurar el estado anterior:", e)
          }
        } else {
          // Si no hay estado previo, reproducir el primer álbum automáticamente
          const firstAlbum = musicLibrary.albums[0]
          if (firstAlbum && firstAlbum.tracks.length > 0) {
            displayAlbumTracks(firstAlbum)
            document.querySelector(".album-item")?.classList.add("active")
          }
        }
      } else {
        trackListDiv.innerHTML =
          '<div class="no-tracks">No se encontraron archivos de audio en las carpetas seleccionadas</div>'
        albumsListDiv.innerHTML = '<div class="no-albums">No se encontraron álbumes</div>'
        currentAlbumName.textContent = "No se encontraron archivos de audio"
      }
    } else {
      alert(
        "File System Access API no disponible en este navegador. Intenta con Chrome, Edge o navegadores basados en Chromium.",
      )
    }
  } catch (err) {
    console.error("Error al seleccionar la carpeta:", err)
    trackListDiv.innerHTML = `<div class="error">Error al seleccionar la carpeta: ${err.message}</div>`
    currentAlbumName.textContent = "Error al cargar"
  }
}

// Modificar la función processAlbum para mejorar la detección de archivos de audio
async function processAlbum(directoryHandle, albumName) {
  const tracks = []

  try {
    // Verificar si existe un archivo cover.jpg en la carpeta
    let coverFile = null
    try {
      coverFile = await directoryHandle.getFileHandle("cover.jpg")
    } catch (e) {
      // No hay archivo cover.jpg, se usará el predeterminado
      console.log(`No se encontró cover.jpg en el álbum ${albumName}`)
    }

    // Iteramos sobre las entradas de la carpeta
    for await (const entry of directoryHandle.values()) {
      if (entry.kind === "file" && entry.name.match(/\.(mp3|m4a|wav|ogg|flac)$/i)) {
        console.log(`Archivo de audio encontrado: ${entry.name} en álbum ${albumName}`)

        // Crear objeto de pista
        const track = {
          name: entry.name,
          albumName: albumName,
          fileHandle: entry,
          url: null,
        }

        tracks.push(track)
        musicLibrary.allTracks.push(track)
      }
    }

    // Si hay pistas, añadir el álbum
    if (tracks.length > 0) {
      console.log(`Álbum añadido: ${albumName} con ${tracks.length} pistas`)
      musicLibrary.albums.push({
        name: albumName,
        tracks: tracks,
        directoryHandle: directoryHandle,
        coverFile: coverFile,
      })
    }

    return tracks
  } catch (err) {
    console.error(`Error al procesar el álbum ${albumName}:`, err)
    return []
  }
}

// Añadir función para mostrar el estado del reproductor
function updatePlayerStatus(message) {
  const playerStatus = document.getElementById("playerStatus")
  if (playerStatus) {
    playerStatus.textContent = message

    // Limpiar el mensaje después de 5 segundos
    setTimeout(() => {
      playerStatus.textContent = ""
    }, 5000)
  }
}

// Modificar la función findAlbums para mejorar la detección de subcarpetas
async function findAlbums(directoryHandle) {
  try {
    console.log("Buscando subcarpetas en:", directoryHandle.name)
    for await (const entry of directoryHandle.values()) {
      if (entry.kind === "directory") {
        console.log("Subcarpeta encontrada:", entry.name)
        await processAlbum(entry, entry.name)
      }
    }
    console.log("Búsqueda de subcarpetas completada")
  } catch (err) {
    console.error("Error al buscar subcarpetas:", err)
  }
}

// Modificar la función displayAlbums para mostrar todos los álbumes con scroll
function displayAlbums() {
  albumsListDiv.innerHTML = ""

  // Mostrar todos los álbumes con scroll
  musicLibrary.albums.forEach((album) => {
    const albumElement = document.createElement("div")
    albumElement.classList.add("album-item")

    albumElement.innerHTML = `
            <img src="data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSIyMDAiIGhlaWdodD0iMjAwIiB2aWV3Qm94PSIwIDAgMjAwIDIwMCI+PHJlY3Qgd2lkdGg9IjIwMCIgaGVpZ2h0PSIyMDAiIGZpbGw9IiMzMzMiLz48Y2lyY2xlIGN4PSIxMDAiIGN5PSIxMDAiIHI9IjUwIiBmaWxsPSIjNTU1Ii8+PGNpcmNsZSBjeD0iMTAwIiBjeT0iMTAwIiByPSIxNSIgZmlsbD0iIzc3NyIvPjxjaXJjbGUgY3g9IjEwMCIgY3k9IjEwMCIgcj0iNSIgZmlsbD0iIzk5OSIvPjwvc3ZnPg==" alt="${album.name}">
            <div>
                <div class="album-name">${album.name}</div>
                <div class="album-tracks">${album.tracks.length} canciones</div>
            </div>
        `

    albumElement.addEventListener("click", () => {
      displayAlbumTracks(album)

      // Marcar álbum activo
      document.querySelectorAll(".album-item").forEach((el) => el.classList.remove("active"))
      albumElement.classList.add("active")
    })

    albumsListDiv.appendChild(albumElement)
  })
}

// Modificar la función displayAlbumTracks para reiniciar la posición al cambiar de álbum manualmente
function displayAlbumTracks(album, autoPlay = true) {
  console.log(`Mostrando pistas del álbum: ${album.name}`, album.tracks)
  currentAlbum = album
  currentPlaylist = [...album.tracks]
  originalPlaylist = [...album.tracks] // Guardar orden original

  // Intentar cargar la portada del álbum
  loadAlbumCover(album)

  // Asegurarse de que hay pistas para mostrar
  if (album.tracks.length === 0) {
    trackListDiv.innerHTML = '<div class="no-tracks">No se encontraron pistas en este álbum</div>'
    return
  }

  displayTracks(album.tracks)
  currentAlbumName.textContent = album.name

  // Guardar el álbum actual en localStorage
  localStorage.setItem("currentAlbumName", album.name)

  // Reproducir automáticamente la primera pista del álbum si se solicita
  if (autoPlay && album.tracks.length > 0) {
    // Cuando se cambia de álbum manualmente, siempre empezar desde el principio
    playTrack(album.tracks[0], 0, 0) // Forzar posición inicial a 0
  }
}

// Función para cargar la portada del álbum
async function loadAlbumCover(album) {
  try {
    // Primero intentar cargar desde el archivo cover.jpg si existe
    if (album.coverFile) {
      const file = await album.coverFile.getFile()
      const url = URL.createObjectURL(file)
      albumArt.src = url
      return
    }

    // Si no hay archivo cover.jpg, intentar cargar desde la ruta predeterminada
    try {
      // Verificar si la imagen existe en la ruta predeterminada
      const response = await fetch(`${DEFAULT_COVER_PATH}/${album.name}/cover.jpg`)
      if (response.ok) {
        albumArt.src = `${DEFAULT_COVER_PATH}/${album.name}/cover.jpg`
        return
      }
    } catch (e) {
      console.log("No se pudo cargar la portada desde la ruta predeterminada")
    }

    // Si no se pudo cargar ninguna imagen, usar la predeterminada
    albumArt.src = DEFAULT_COVER_IMAGE
  } catch (err) {
    console.error("Error al cargar la portada del álbum:", err)
    albumArt.src = DEFAULT_COVER_IMAGE
  }
}

// Mostrar todas las pistas
function displayAllTracks() {
  currentPlaylist = [...musicLibrary.allTracks]
  originalPlaylist = [...musicLibrary.allTracks] // Guardar orden original
  displayTracks(musicLibrary.allTracks)
  currentAlbumName.textContent = "Todas las canciones"
  currentAlbum = null

  // Guardar el estado en localStorage
  localStorage.setItem("currentAlbumName", "all")
}

// Modificar la función displayTracks para mostrar todas las pistas con scroll
function displayTracks(tracks) {
  if (!tracks || tracks.length === 0) {
    trackListDiv.innerHTML = '<div class="no-tracks">No hay canciones disponibles</div>'
    return
  }

  trackListDiv.innerHTML = ""

  // Mostrar todas las pistas con scroll
  tracks.forEach((track, index) => {
    const songElement = document.createElement("div")
    songElement.classList.add("song")

    // Marcar la canción activa
    if (currentTrack === track) {
      songElement.classList.add("active")
    }

    songElement.innerHTML = `
            <div class="song-title">${track.name.replace(/\.(mp3|m4a|wav|ogg|flac)$/i, "")}</div>
            <div class="song-album">${track.albumName}</div>
        `

    songElement.addEventListener("click", () => {
      console.log(`Canción seleccionada: ${track.name}, índice: ${index}`)
      playTrack(track, tracks.indexOf(track))
    })

    trackListDiv.appendChild(songElement)
  })

  console.log(`${tracks.length} pistas mostradas en la interfaz`)

  // Hacer scroll a la pista activa si existe
  if (currentTrack) {
    const activeElement = trackListDiv.querySelector(".song.active")
    if (activeElement) {
      // Hacer scroll suave a la pista activa
      setTimeout(() => {
        activeElement.scrollIntoView({ behavior: "smooth", block: "center" })
      }, 100)
    }
  }
}

// Filtrar pistas por búsqueda
function filterTracks() {
  const searchTerm = searchInput.value.toLowerCase()

  if (searchTerm === "") {
    // Si no hay término de búsqueda, mostrar la lista actual
    if (currentAlbum) {
      displayAlbumTracks(currentAlbum, false) // No reproducir automáticamente
    } else {
      displayAllTracks()
    }
    return
  }

  // Filtrar pistas
  const filteredTracks = originalPlaylist.filter(
    (track) => track.name.toLowerCase().includes(searchTerm) || track.albumName.toLowerCase().includes(searchTerm),
  )

  displayTracks(filteredTracks)
}

// Añadir una función para inicializar el contexto de audio si no existe
function setupAudioContext() {
  if (!audioContext && isPlaying) {
    try {
      audioContext = new (window.AudioContext || window.webkitAudioContext)()
      const source = audioContext.createMediaElementSource(audioPlayer)
      analyser = audioContext.createAnalyser()

      analyser.fftSize = 256
      source.connect(analyser)
      analyser.connect(audioContext.destination)

      // Iniciar la animación si el visualizador está activo
      if (visualizerActive && window.startVisualizerAnimation) {
        window.startVisualizerAnimation()
      }
    } catch (e) {
      console.error("Error al inicializar el visualizador:", e)
      updatePlayerStatus("No se pudo inicializar el visualizador de audio")
    }
  }
}

// Modificar la función playTrack para asegurar que cada nueva pista comience desde el principio
async function playTrack(track, index, startPosition = null) {
  try {
    console.log(`Intentando reproducir: ${track.name}`)
    updatePlayerStatus(`Cargando: ${track.name}...`)

    // Si es la misma pista y está pausada, solo reanudar
    if (currentTrack === track && audioPlayer.paused && audioPlayer.src) {
      console.log("Reanudando pista actual")
      audioPlayer
        .play()
        .then(() => {
          console.log("Reproducción reanudada con éxito")
          isPlaying = true
          updatePlayPauseButton()
          updatePlayerStatus("Reproduciendo")
        })
        .catch((err) => {
          console.error("Error al reanudar la reproducción:", err)
          updatePlayerStatus(`Error: ${err.message}`)
        })
      return
    }

    // Si estamos cambiando de pista, guardar la pista anterior
    const previousTrack = currentTrack
    currentTrack = track

    // Si la URL no está en caché, obtenerla
    if (!track.url) {
      console.log("Obteniendo archivo...")
      try {
        const file = await track.fileHandle.getFile()
        console.log("Archivo obtenido:", file)
        track.url = URL.createObjectURL(file)
        console.log("URL creada:", track.url)
      } catch (fileErr) {
        console.error("Error al obtener el archivo:", fileErr)
        updatePlayerStatus(`Error al acceder al archivo: ${fileErr.message}`)
        return
      }
    }

    // Actualizar interfaz
    currentTrackName.textContent = track.name.replace(/\.(mp3|m4a|wav|ogg|flac)$/i, "")
    currentAlbumName.textContent = track.albumName

    // Actualizar la visualización de la lista sin reordenar
    document.querySelectorAll(".song").forEach((el) => el.classList.remove("active"))

    // Buscar la pista en la lista visible y marcarla como activa
    const songElements = trackListDiv.querySelectorAll(".song")
    let activeElement = null

    for (let i = 0; i < songElements.length; i++) {
      const songTitle = songElements[i].querySelector(".song-title").textContent
      const songAlbum = songElements[i].querySelector(".song-album").textContent

      if (songTitle === track.name.replace(/\.(mp3|m4a|wav|ogg|flac)$/i, "") && songAlbum === track.albumName) {
        songElements[i].classList.add("active")
        activeElement = songElements[i]
        break
      }
    }

    // Hacer scroll a la pista activa si se encontró - Asegurar que esto funcione
    if (activeElement) {
      console.log("Haciendo scroll a la pista activa")
      setTimeout(() => {
        activeElement.scrollIntoView({ behavior: "smooth", block: "center" })
      }, 300) // Aumentar el tiempo de espera para asegurar que el scroll funcione
    }

    // Reproducir
    console.log("Configurando fuente de audio:", track.url)
    audioPlayer.src = track.url

    // Añadir manejadores de eventos para detectar problemas
    const onError = (e) => {
      console.error("Error de audio:", e)
      updatePlayerStatus(`Error de reproducción: ${e.type}`)
    }

    audioPlayer.onerror = onError

    // Determinar la posición de inicio
    let positionToRestore = 0

    if (startPosition !== null) {
      positionToRestore = startPosition
      console.log(`Usando posición proporcionada: ${formatTime(positionToRestore)}`)
    } else if (track === previousTrack) {
      // Solo si es la misma pista (por ejemplo, después de una pausa), restauramos la posición
      positionToRestore = lastPlaybackPosition
      console.log(`Restaurando última posición para la misma pista: ${formatTime(positionToRestore)}`)
    } else {
      // Si es una pista diferente, siempre empezar desde el principio
      positionToRestore = 0
      console.log("Nueva pista, iniciando desde el principio")
    }

    // Esperar a que se carguen los metadatos antes de establecer la posición
    const metadataLoaded = new Promise((resolve) => {
      const onMetadataLoaded = () => {
        console.log("Metadatos cargados, duración:", audioPlayer.duration)

        // Verificar si la posición a restaurar es válida
        if (positionToRestore > 0 && positionToRestore < audioPlayer.duration) {
          console.log(`Estableciendo posición: ${formatTime(positionToRestore)}`)
          audioPlayer.currentTime = positionToRestore
          updatePlayerStatus(`Posición: ${formatTime(positionToRestore)}`)
        } else {
          console.log("Iniciando desde el principio")
          audioPlayer.currentTime = 0
        }

        audioPlayer.removeEventListener("loadedmetadata", onMetadataLoaded)
        resolve()
      }

      audioPlayer.addEventListener("loadedmetadata", onMetadataLoaded)

      // Si los metadatos ya están cargados, ejecutar inmediatamente
      if (audioPlayer.readyState >= 1) {
        onMetadataLoaded()
      }
    })

    // Esperar a que se carguen los metadatos y luego reproducir
    await metadataLoaded

    console.log("Intentando reproducir después de cargar metadatos...")
    audioPlayer
      .play()
      .then(() => {
        console.log("Reproducción iniciada con éxito")
        isPlaying = true
        updatePlayPauseButton()
        updatePlayerStatus("Reproduciendo")
      })
      .catch((err) => {
        console.error("Error al iniciar la reproducción:", err)
        updatePlayerStatus(`Error al reproducir: ${err.message}`)
      })

    // Guardar estado
    saveCurrentTrackState()
  } catch (err) {
    console.error("Error al reproducir la pista:", err)
    updatePlayerStatus(`Error general: ${err.message}`)
  }
}

// Alternar reproducción/pausa
function togglePlayPause() {
  // Si no hay pista actual pero hay álbumes, reproducir el primer álbum
  if (!currentTrack && musicLibrary.albums.length > 0) {
    const firstAlbum = musicLibrary.albums[0]
    if (firstAlbum && firstAlbum.tracks.length > 0) {
      displayAlbumTracks(firstAlbum)

      // Marcar álbum activo
      document.querySelectorAll(".album-item").forEach((el, index) => {
        el.classList.toggle("active", index === 0)
      })

      return // La función displayAlbumTracks ya iniciará la reproducción
    }
  }

  if (!currentTrack) return

  if (isPlaying) {
    audioPlayer.pause()
    lastPlaybackPosition = audioPlayer.currentTime

    // Detener visualizador
    if (visualizerActive && window.stopVisualizerAnimation) {
      window.stopVisualizerAnimation()
    }
  } else {
    audioPlayer.play()

    // Iniciar visualizador
    if (visualizerActive && window.startVisualizerAnimation) {
      window.startVisualizerAnimation()
    }
  }

  isPlaying = !isPlaying
  updatePlayPauseButton()

  // Guardar estado
  saveCurrentState()
}

// Actualizar botón de reproducción/pausa
function updatePlayPauseButton() {
  playPauseBtn.innerHTML = isPlaying ? '<i class="fas fa-pause"></i>' : '<i class="fas fa-play"></i>'
}

// Reproducir pista anterior
function playPreviousTrack() {
  if (!currentTrack || originalPlaylist.length === 0) return

  const currentIndex = originalPlaylist.findIndex((track) => track === currentTrack)
  const prevIndex = (currentIndex - 1 + originalPlaylist.length) % originalPlaylist.length

  // Forzar posición inicial a 0 para asegurar que siempre empiece desde el principio
  playTrack(originalPlaylist[prevIndex], prevIndex, 0)
}

// Reproducir siguiente pista
function playNextTrack() {
  if (!currentTrack || originalPlaylist.length === 0) return

  let nextIndex

  if (isShuffleOn) {
    // Reproducción aleatoria
    nextIndex = Math.floor(Math.random() * originalPlaylist.length)
  } else {
    // Reproducción secuencial
    const currentIndex = originalPlaylist.findIndex((track) => track === currentTrack)
    nextIndex = (currentIndex + 1) % originalPlaylist.length
  }

  // Forzar posición inicial a 0 para asegurar que siempre empiece desde el principio
  playTrack(originalPlaylist[nextIndex], nextIndex, 0)
}

// Manejar fin de pista
function handleTrackEnd() {
  if (isRepeatOn) {
    // Repetir la misma pista
    audioPlayer.currentTime = 0
    audioPlayer.play()
    return
  }

  // Verificar el modo de reproducción
  const currentIndex = originalPlaylist.findIndex((track) => track === currentTrack)
  const isLastTrackInAlbum = currentIndex === originalPlaylist.length - 1

  if (isLastTrackInAlbum) {
    switch (playbackMode) {
      case "no-repeat":
        // No hacer nada, dejar que termine
        isPlaying = false
        updatePlayPauseButton()
        updatePlayerStatus("Reproducción finalizada")
        break

      case "repeat-album":
        // Volver a la primera pista del álbum
        playTrack(originalPlaylist[0], 0, 0) // Forzar posición inicial a 0
        break

      case "play-all":
        // Pasar al siguiente álbum si existe
        if (musicLibrary.albums.length > 1) {
          playNextAlbum()
        } else {
          // Si solo hay un álbum, comportarse como "no-repeat"
          isPlaying = false
          updatePlayPauseButton()
          updatePlayerStatus("Reproducción finalizada")
        }
        break

      default:
        // Comportamiento por defecto: pasar a la siguiente pista
        playNextTrack()
    }
  } else {
    // No es la última pista, simplemente pasar a la siguiente
    playNextTrack()
  }
}

// Reproducir el siguiente álbum
function playNextAlbum() {
  if (!currentAlbum || musicLibrary.albums.length <= 1) {
    // Si no hay álbum actual o solo hay un álbum, no hacer nada
    return
  }

  // Encontrar el índice del álbum actual
  const currentAlbumIndex = musicLibrary.albums.findIndex((album) => album.name === currentAlbum.name)
  if (currentAlbumIndex === -1) {
    console.error("No se pudo encontrar el álbum actual en la biblioteca")
    return
  }

  // Calcular el índice del siguiente álbum
  const nextAlbumIndex = (currentAlbumIndex + 1) % musicLibrary.albums.length

  // Obtener el siguiente álbum
  const nextAlbum = musicLibrary.albums[nextAlbumIndex]
  console.log(`Cambiando al siguiente álbum: ${nextAlbum.name}`)

  // Mostrar y reproducir el primer track del siguiente álbum
  currentAlbum = nextAlbum
  currentPlaylist = [...nextAlbum.tracks]
  originalPlaylist = [...nextAlbum.tracks] // Guardar orden original
  displayTracks(nextAlbum.tracks)
  currentAlbumName.textContent = nextAlbum.name

  // Intentar cargar la portada del álbum
  loadAlbumCover(nextAlbum)

  // Marcar álbum activo en la lista
  document.querySelectorAll(".album-item").forEach((el, index) => {
    el.classList.toggle("active", index === nextAlbumIndex)
  })

  // Reproducir la primera pista del nuevo álbum
  if (nextAlbum.tracks.length > 0) {
    playTrack(nextAlbum.tracks[0], 0)
  }

  // Guardar el álbum actual en localStorage
  localStorage.setItem("currentAlbumName", nextAlbum.name)
}

// Alternar modo aleatorio
function toggleShuffle() {
  isShuffleOn = !isShuffleOn
  shuffleBtn.classList.toggle("active", isShuffleOn)

  if (isShuffleOn) {
    shuffleBtn.style.color = "var(--primary-color)"
  } else {
    shuffleBtn.style.color = ""
  }

  // Guardar preferencia
  localStorage.setItem("shuffleMode", isShuffleOn ? "on" : "off")
}

// Alternar modo repetición
function toggleRepeat() {
  isRepeatOn = !isRepeatOn
  repeatBtn.classList.toggle("active", isRepeatOn)

  if (isRepeatOn) {
    repeatBtn.style.color = "var(--primary-color)"
  } else {
    repeatBtn.style.color = ""
  }

  // Guardar preferencia
  localStorage.setItem("repeatMode", isRepeatOn ? "on" : "off")
}

// Buscar en la pista
function seekTrack() {
  const seekTime = (audioPlayer.duration / 100) * seekBar.value
  audioPlayer.currentTime = seekTime
  lastPlaybackPosition = seekTime

  // Guardar posición
  saveCurrentState()
}

// Actualizar barra de progreso
function updateProgress() {
  if (isNaN(audioPlayer.duration)) return

  const progress = (audioPlayer.currentTime / audioPlayer.duration) * 100
  progressFill.style.width = `${progress}%`
  seekBar.value = progress

  // Actualizar tiempo actual
  currentTimeEl.textContent = formatTime(audioPlayer.currentTime)

  // Guardar posición actual periódicamente (cada 5 segundos)
  if (Math.floor(audioPlayer.currentTime) % 5 === 0) {
    lastPlaybackPosition = audioPlayer.currentTime
    saveCurrentState()
  }
}

// Eliminar la función updateDuration ya que ahora manejamos la posición en playTrack
function updateDuration() {
  durationEl.textContent = formatTime(audioPlayer.duration)
}

// Formatear tiempo (segundos a MM:SS)
function formatTime(seconds) {
  const mins = Math.floor(seconds / 60)
  const secs = Math.floor(seconds % 60)
  return `${mins}:${secs < 10 ? "0" : ""}${secs}`
}

// Ajustar volumen
function adjustVolume() {
  audioPlayer.volume = volumeControl.value / 100
  updateVolumeIcon()
  updateVolumeSlider()

  // Guardar volumen
  localStorage.setItem("volume", volumeControl.value)
}

// Actualizar visualmente el slider de volumen
function updateVolumeSlider() {
  if (volumeLevel) {
    const volume = audioPlayer.volume
    volumeLevel.style.transform = `scaleX(${volume})`
  }
}

// Alternar silencio
function toggleMute() {
  audioPlayer.muted = !audioPlayer.muted
  updateVolumeIcon()

  // Guardar estado
  localStorage.setItem("muted", audioPlayer.muted ? "true" : "false")
}

// Actualizar icono de volumen
function updateVolumeIcon() {
  if (audioPlayer.muted || audioPlayer.volume === 0) {
    volumeIcon.className = "fas fa-volume-mute"
  } else if (audioPlayer.volume < 0.5) {
    volumeIcon.className = "fas fa-volume-down"
  } else {
    volumeIcon.className = "fas fa-volume-up"
  }
}

// Alternar tema claro/oscuro
function toggleTheme() {
  const html = document.documentElement
  if (themeToggle.checked) {
    html.classList.remove("dark-theme")
    html.classList.add("light-theme")
    localStorage.setItem("theme", "light")
  } else {
    html.classList.remove("light-theme")
    html.classList.add("dark-theme")
    localStorage.setItem("theme", "dark")
  }
}

// Cargar preferencia de tema
function loadThemePreference() {
  const savedTheme = localStorage.getItem("theme")
  if (savedTheme === "light") {
    themeToggle.checked = true
    document.documentElement.classList.remove("dark-theme")
    document.documentElement.classList.add("light-theme")
  } else {
    themeToggle.checked = false
    document.documentElement.classList.remove("light-theme")
    document.documentElement.classList.add("dark-theme")
  }
}

// Manejar cambio de visibilidad de la página
function handleVisibilityChange() {
  if (document.visibilityState === "hidden") {
    // La página se está ocultando, guardar estado
    saveCurrentState()
  } else {
    // La página se está mostrando de nuevo
    // Si hay una canción en reproducción, verificar si se debe reanudar
    if (currentTrack && isPlaying && audioPlayer.paused) {
      audioPlayer.play().catch((err) => {
        console.error("Error al reanudar después de cambio de visibilidad:", err)
      })
    }
  }
}

// Guardar estado completo actual
function saveCurrentState() {
  if (currentTrack) {
    // Guardar información de la pista actual
    localStorage.setItem(
      "currentTrackInfo",
      JSON.stringify({
        name: currentTrack.name,
        albumName: currentTrack.albumName,
        position: audioPlayer.currentTime,
        isPlaying: isPlaying,
      }),
    )

    // Guardar posición actual
    lastPlaybackPosition = audioPlayer.currentTime
    localStorage.setItem("lastPosition", lastPlaybackPosition.toString())
  }

  // Guardar volumen y preferencias
  localStorage.setItem("volume", volumeControl.value)
  localStorage.setItem("muted", audioPlayer.muted ? "true" : "false")
  localStorage.setItem("shuffleMode", isShuffleOn ? "on" : "off")
  localStorage.setItem("repeatMode", isRepeatOn ? "on" : "off")
  localStorage.setItem("playbackMode", playbackMode)
}

// Guardar estado de la biblioteca
function saveLibraryState() {
  // No podemos guardar los fileHandles en localStorage,
  // pero podemos guardar información sobre la estructura
  const albumsInfo = musicLibrary.albums.map((album) => ({
    name: album.name,
    trackCount: album.tracks.length,
    tracks: album.tracks.map((track) => track.name),
  }))

  localStorage.setItem("musicAlbums", JSON.stringify(albumsInfo))

  // Guardar el nombre de la carpeta principal para comparación futura
  if (dirHandle) {
    localStorage.setItem("lastFolderName", dirHandle.name)
  }
}

// Guardar estado de la pista actual
function saveCurrentTrackState() {
  if (!currentTrack) return

  localStorage.setItem(
    "currentTrackInfo",
    JSON.stringify({
      name: currentTrack.name,
      albumName: currentTrack.albumName,
      position: audioPlayer.currentTime,
      isPlaying: isPlaying,
      index: originalPlaylist.findIndex((track) => track === currentTrack),
    }),
  )

  // Guardar posición actual
  lastPlaybackPosition = audioPlayer.currentTime
  localStorage.setItem("lastPosition", lastPlaybackPosition.toString())
}

// Cargar estado previo
function loadPreviousState() {
  // Cargar modo de reproducción
  const savedPlaybackMode = localStorage.getItem("playbackMode")
  if (savedPlaybackMode) {
    playbackMode = savedPlaybackMode
    playbackModeSelect.value = playbackMode
  }

  // Cargar estado del visualizador
  const savedVisualizerActive = localStorage.getItem("visualizerActive")
  if (savedVisualizerActive === "true") {
    visualizerActive = true
    musicVisualizer.classList.add("active")
    albumArt.style.opacity = "0"
  }

  // Cargar volumen
  const savedVolume = localStorage.getItem("volume")
  if (savedVolume !== null) {
    volumeControl.value = savedVolume
    audioPlayer.volume = savedVolume / 100
    updateVolumeSlider()
  }

  // Cargar estado de silencio
  const savedMuted = localStorage.getItem("muted")
  if (savedMuted === "true") {
    audioPlayer.muted = true
  }

  // Cargar modos de reproducción
  const savedShuffleMode = localStorage.getItem("shuffleMode")
  if (savedShuffleMode === "on") {
    isShuffleOn = true
    shuffleBtn.classList.add("active")
    shuffleBtn.style.color = "var(--primary-color)"
  }

  const savedRepeatMode = localStorage.getItem("repeatMode")
  if (savedRepeatMode === "on") {
    isRepeatOn = true
    repeatBtn.classList.add("active")
    repeatBtn.style.color = "var(--primary-color)"
  }

  // Cargar última posición
  const savedPosition = localStorage.getItem("lastPosition")
  if (savedPosition) {
    lastPlaybackPosition = Number.parseFloat(savedPosition)
  }

  // Actualizar iconos
  updateVolumeIcon()

  // Intentar cargar información de álbumes
  try {
    const albumsInfo = JSON.parse(localStorage.getItem("musicAlbums"))
    if (albumsInfo && albumsInfo.length > 0) {
      // Mostrar mensaje para volver a seleccionar carpeta
      currentAlbumName.textContent = "Selecciona la carpeta de música nuevamente para cargar tu biblioteca"
    }
  } catch (e) {
    console.error("Error al cargar estado de álbumes:", e)
  }
}

// Función para generar un color aleatorio para cada álbum
function getRandomColor() {
  const colors = ["#1DB954", "#1ED760", "#2D46B9", "#509BF5", "#F037A5", "#FF6437", "#FFCDD2", "#E91E63"]
  return colors[Math.floor(Math.random() * colors.length)]
}
EOF

# Crear styles.css
echo "Creando styles.css..."
sudo tee /var/www/html/music/styles.css > /dev/null <<'EOF'
/* Variables y reset */
:root {
  /* Tema oscuro (por defecto) */
  --primary-color: #1db954;
  --primary-dark: #1aa34a;
  --primary-light: #1ed760;
  --primary-transparent: rgba(29, 185, 84, 0.2);
  --bg-dark: #121212;
  --bg-card: #181818;
  --bg-light: #282828;
  --bg-lighter: #333333;
  --text-primary: #ffffff;
  --text-secondary: #b3b3b3;
  --text-tertiary: #737373;
  --border-color: #333333;
  --shadow-color: rgba(0, 0, 0, 0.3);
  --transition-speed: 0.3s;
  --scrollbar-thumb: #555;
  --scrollbar-track: #222;
  --visualizer-color1: #1db954;
  --visualizer-color2: #1ed760;
  --visualizer-color3: #2d46b9;
  --modal-bg: rgba(0, 0, 0, 0.8);
  --modal-content-bg: #282828;
  --highlight-color: rgba(29, 185, 84, 0.7);
}

/* Tema claro */
html.light-theme {
  --primary-color: #1db954;
  --primary-dark: #1aa34a;
  --primary-light: #1ed760;
  --primary-transparent: rgba(29, 185, 84, 0.2);
  --bg-dark: #f5f5f5;
  --bg-card: #ffffff;
  --bg-light: #e5e5e5;
  --bg-lighter: #f0f0f0;
  --text-primary: #121212;
  --text-secondary: #555555;
  --text-tertiary: #777777;
  --border-color: #dddddd;
  --shadow-color: rgba(0, 0, 0, 0.1);
  --scrollbar-thumb: #aaa;
  --scrollbar-track: #ddd;
  --visualizer-color1: #1db954;
  --visualizer-color2: #1ed760;
  --visualizer-color3: #509bf5;
  --modal-bg: rgba(0, 0, 0, 0.7);
  --modal-content-bg: #ffffff;
  --highlight-color: rgba(29, 185, 84, 0.5);
}

* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

body {
  font-family: "Segoe UI", Tahoma, Geneva, Verdana, sans-serif;
  background-color: var(--bg-dark);
  color: var(--text-primary);
  line-height: 1.5;
  transition: background-color var(--transition-speed), color var(--transition-speed);
}

/* Layout principal */
.app-container {
  display: flex;
  flex-direction: column;
  min-height: 100vh;
  max-width: 1400px;
  margin: 0 auto;
  padding: 20px;
}

header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-bottom: 20px;
  border-bottom: 1px solid var(--border-color);
  margin-bottom: 20px;
}

.header-left,
.header-right {
  display: flex;
  align-items: center;
  gap: 20px;
}

h1,
h2,
h3 {
  font-weight: 700;
  margin-bottom: 10px;
}

.main-content {
  display: grid;
  grid-template-columns: 300px 1fr;
  gap: 20px;
  flex: 1;
  height: calc(100vh - 100px);
}

.content-area {
  display: flex;
  flex-direction: column;
  gap: 20px;
  height: 100%;
}

/* Botón de ayuda */
.help-btn {
  background: none;
  border: none;
  color: var(--text-secondary);
  font-size: 20px;
  cursor: pointer;
  transition: color var(--transition-speed);
}

.help-btn:hover {
  color: var(--primary-color);
}

/* Tema claro/oscuro toggle */
.theme-toggle {
  position: relative;
  display: inline-block;
}

.theme-checkbox {
  opacity: 0;
  position: absolute;
}

.theme-label {
  background-color: var(--bg-light);
  border-radius: 50px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 5px;
  position: relative;
  height: 26px;
  width: 50px;
  transform: scale(1.2);
}

.theme-label .fa-sun {
  color: #f1c40f;
  font-size: 12px;
}

.theme-label .fa-moon {
  color: #f1c40f;
  font-size: 12px;
}

.theme-label .ball {
  background-color: var(--text-primary);
  border-radius: 50%;
  position: absolute;
  top: 2px;
  left: 2px;
  height: 22px;
  width: 22px;
  transform: translateX(0px);
  transition: transform 0.2s linear;
}

.theme-checkbox:checked + .theme-label .ball {
  transform: translateX(24px);
}

/* Botones */
.primary-btn {
  background-color: var(--primary-color);
  color: white;
  border: none;
  padding: 12px 24px;
  border-radius: 30px;
  font-weight: 600;
  cursor: pointer;
  transition: all var(--transition-speed);
  display: flex;
  align-items: center;
  gap: 8px;
}

.primary-btn:hover {
  background-color: var(--primary-dark);
  transform: translateY(-2px);
  box-shadow: 0 4px 8px var(--shadow-color);
}

.primary-btn:active {
  transform: translateY(0);
  box-shadow: 0 2px 4px var(--shadow-color);
}

/* Sidebar y álbumes */
.sidebar {
  background-color: var(--bg-card);
  border-radius: 12px;
  padding: 20px;
  height: 100%;
  box-shadow: 0 4px 12px var(--shadow-color);
  display: flex;
  flex-direction: column;
}

.albums-container {
  display: flex;
  flex-direction: column;
  height: 100%;
}

.albums-container h2 {
  margin-bottom: 15px;
  color: var(--text-primary);
}

/* Modificar los estilos para los contenedores de álbumes y pistas */
#albumsList {
  display: flex;
  flex-direction: column;
  gap: 10px;
  overflow-y: auto;
  flex: 1;
  max-height: 400px; /* Altura máxima para mostrar aproximadamente 10 álbumes */
}

.album-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px;
  border-radius: 8px;
  cursor: pointer;
  transition: all var(--transition-speed);
}

.album-item:hover {
  background-color: var(--bg-light);
  transform: translateX(5px);
}

.album-item.active {
  background-color: var(--primary-transparent);
  border-left: 3px solid var(--primary-color);
}

.album-item img {
  width: 50px;
  height: 50px;
  border-radius: 8px;
  object-fit: cover;
  box-shadow: 0 2px 6px var(--shadow-color);
}

.album-name {
  font-weight: 600;
  margin-bottom: 4px;
}

.album-tracks {
  font-size: 12px;
  color: var(--text-secondary);
}

/* Reproductor */
.player-container {
  background-color: var(--bg-card);
  border-radius: 12px;
  padding: 25px;
  display: flex;
  flex-direction: column;
  gap: 25px;
  box-shadow: 0 4px 12px var(--shadow-color);
}

.now-playing {
  display: flex;
  align-items: center;
  gap: 25px;
}

/* Modificar el estilo del contenedor de la portada del álbum */
.album-art-container {
  position: relative;
  width: 180px;
  height: 180px;
  border-radius: 12px;
  overflow: hidden;
  box-shadow: 0 8px 16px var(--shadow-color);
  transition: transform var(--transition-speed);
}

.album-art-container:hover {
  transform: scale(1.02);
}

.album-art {
  width: 100%;
  height: 100%;
  position: absolute;
  top: 0;
  left: 0;
  z-index: 1;
}

.album-art img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  animation: pulse 3s infinite ease-in-out;
}

@keyframes pulse {
  0% {
    transform: scale(1);
  }
  50% {
    transform: scale(1.05);
  }
  100% {
    transform: scale(1);
  }
}

.toggle-visualizer-btn {
  position: absolute;
  bottom: 10px;
  right: 10px;
  background-color: rgba(0, 0, 0, 0.5);
  color: white;
  border: none;
  border-radius: 50%;
  width: 30px;
  height: 30px;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  opacity: 0;
  transition: opacity var(--transition-speed);
  z-index: 3;
}

.album-art-container:hover .toggle-visualizer-btn {
  opacity: 1;
}

.track-info {
  flex: 1;
}

.track-info h3 {
  font-size: 28px;
  margin-bottom: 8px;
  color: var(--text-primary);
}

.track-info p {
  color: var(--text-secondary);
  font-size: 16px;
}

.player-status {
  margin-top: 10px;
  font-size: 14px;
  color: var(--primary-color);
  font-style: italic;
}

/* Modo de reproducción */
.playback-mode {
  margin-top: 15px;
  display: flex;
  align-items: center;
  gap: 10px;
}

.playback-mode span {
  font-size: 14px;
  color: var(--text-secondary);
}

.playback-mode-select {
  background-color: var(--bg-light);
  color: var(--text-primary);
  border: none;
  padding: 5px 10px;
  border-radius: 5px;
  font-size: 14px;
  cursor: pointer;
  outline: none;
  transition: all var(--transition-speed);
}

.playback-mode-select:hover {
  background-color: var(--bg-lighter);
}

.playback-mode-select:focus {
  box-shadow: 0 0 0 2px var(--primary-color);
}

/* Controles del reproductor */
.player-controls {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.progress-container {
  display: flex;
  align-items: center;
  gap: 15px;
}

.progress-bar {
  flex: 1;
  height: 8px;
  background-color: var(--bg-light);
  border-radius: 8px;
  position: relative;
  cursor: pointer;
  overflow: hidden;
}

#progressFill {
  height: 100%;
  background-color: var(--primary-color);
  border-radius: 8px;
  width: 0%;
  position: absolute;
  pointer-events: none;
  transition: width 0.1s linear;
}

.custom-range {
  position: absolute;
  width: 100%;
  height: 100%;
  opacity: 0;
  cursor: pointer;
}

#currentTime,
#duration {
  font-size: 14px;
  color: var(--text-secondary);
  min-width: 45px;
  text-align: center;
}

.control-panel {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.control-buttons {
  display: flex;
  justify-content: center;
  align-items: center;
  gap: 20px;
}

.control-btn {
  background-color: var(--bg-light);
  border: none;
  color: var(--text-primary);
  font-size: 16px;
  cursor: pointer;
  transition: all var(--transition-speed);
  width: 40px;
  height: 40px;
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: 50%;
  box-shadow: 0 2px 5px var(--shadow-color);
}

.control-btn:hover {
  color: var(--primary-color);
  background-color: var(--bg-lighter);
  transform: translateY(-2px);
  box-shadow: 0 4px 8px var(--shadow-color);
}

.control-btn:active {
  transform: translateY(0);
  box-shadow: 0 2px 4px var(--shadow-color);
}

.control-btn-large {
  background-color: var(--primary-color);
  color: white;
  font-size: 22px;
  width: 55px;
  height: 55px;
}

.control-btn-large:hover {
  background-color: var(--primary-dark);
  color: white;
  transform: scale(1.05);
}

.control-btn.active {
  color: var(--primary-color);
}

.volume-container {
  display: flex;
  align-items: center;
  gap: 10px;
}

.volume-btn {
  background-color: var(--bg-light);
}

.volume-slider-container {
  position: relative;
  width: 100px;
  height: 8px;
  background-color: var(--bg-light);
  border-radius: 8px;
  overflow: hidden;
}

.volume-level {
  position: absolute;
  height: 100%;
  width: 100%;
  background-color: var(--primary-color);
  border-radius: 8px;
  transform-origin: left;
  transform: scaleX(1);
  transition: transform 0.1s ease;
  pointer-events: none;
}

.volume-slider {
  position: absolute;
  width: 100%;
  height: 100%;
  opacity: 0;
  cursor: pointer;
}

/* Lista de reproducción */
.playlist-container {
  background-color: var(--bg-card);
  border-radius: 12px;
  padding: 20px;
  flex: 1;
  display: flex;
  flex-direction: column;
  box-shadow: 0 4px 12px var(--shadow-color);
  overflow: hidden;
  max-height: calc(100% - 350px);
}

.playlist-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 15px;
}

.search-container {
  position: relative;
  width: 300px;
}

#searchInput {
  width: 100%;
  padding: 10px 40px 10px 15px;
  border-radius: 20px;
  border: none;
  background-color: var(--bg-light);
  color: var(--text-primary);
  font-size: 14px;
  transition: all var(--transition-speed);
}

#searchInput:focus {
  outline: none;
  box-shadow: 0 0 0 2px var(--primary-color);
}

.search-container i {
  position: absolute;
  right: 15px;
  top: 50%;
  transform: translateY(-50%);
  color: var(--text-secondary);
}

.track-list-container {
  flex: 1;
  overflow: hidden;
  position: relative;
}

.track-list {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
  gap: 15px;
  overflow-y: auto;
  max-height: 400px; /* Altura máxima para mostrar aproximadamente 10 pistas */
  padding-right: 5px;
}

.song {
  background-color: var(--bg-light);
  padding: 15px;
  border-radius: 10px;
  cursor: pointer;
  transition: all var(--transition-speed);
  display: flex;
  flex-direction: column;
  gap: 5px;
  position: relative;
  overflow: hidden;
  box-shadow: 0 2px 5px var(--shadow-color);
}

.song:hover {
  background-color: var(--bg-lighter);
  transform: translateY(-3px);
  box-shadow: 0 5px 10px var(--shadow-color);
}

.song.active {
  background-color: var(--primary-transparent);
  border-left: 3px solid var(--primary-color);
  animation: highlight 2s infinite alternate;
}

@keyframes highlight {
  0% {
    box-shadow: 0 0 5px var(--highlight-color);
  }
  100% {
    box-shadow: 0 0 15px var(--highlight-color);
  }
}

.song.active::before {
  content: "▶";
  position: absolute;
  right: 10px;
  top: 50%;
  transform: translateY(-50%);
  color: var(--primary-color);
  animation: blink 1s infinite;
}

@keyframes blink {
  0%,
  100% {
    opacity: 1;
  }
  50% {
    opacity: 0.5;
  }
}

.song-title {
  font-weight: 600;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.song-album {
  color: var(--text-secondary);
  font-size: 12px;
}

/* Modal de instrucciones */
.modal {
  display: none;
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background-color: var(--modal-bg);
  z-index: 1000;
  overflow-y: auto;
  padding: 20px;
}

/* Asegurar que el modal de instrucciones se muestre correctamente */
.modal.active {
  display: block !important;
  animation: fadeIn 0.3s ease;
  z-index: 9999;
}

@keyframes fadeIn {
  from {
    opacity: 0;
  }
  to {
    opacity: 1;
  }
}

.modal-content {
  background-color: var(--modal-content-bg);
  margin: 0 auto;
  max-width: 800px;
  border-radius: 12px;
  box-shadow: 0 5px 15px rgba(0, 0, 0, 0.3);
  overflow: hidden;
}

.modal-header {
  padding: 15px 20px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  border-bottom: 1px solid var(--border-color);
}

.modal-header h2 {
  margin: 0;
  color: var(--text-primary);
}

.close-btn {
  background: none;
  border: none;
  font-size: 24px;
  color: var(--text-secondary);
  cursor: pointer;
  transition: color var(--transition-speed);
}

.close-btn:hover {
  color: var(--primary-color);
}

.modal-body {
  padding: 20px;
  color: var(--text-primary);
}

.modal-body h3 {
  margin-top: 0;
  color: var(--primary-color);
}

.modal-body h4 {
  margin-top: 20px;
  margin-bottom: 10px;
  color: var(--text-primary);
}

.modal-body p,
.modal-body li {
  color: var(--text-secondary);
  margin-bottom: 10px;
}

.modal-body ul,
.modal-body ol {
  padding-left: 20px;
  margin-bottom: 15px;
}

.modal-footer {
  margin-top: 30px;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.dont-show-again {
  display: flex;
  align-items: center;
  gap: 8px;
  color: var(--text-secondary);
  cursor: pointer;
}

.dont-show-again input {
  cursor: pointer;
}

/* Personalización de scrollbar */
.custom-scrollbar::-webkit-scrollbar {
  width: 8px;
}

.custom-scrollbar::-webkit-scrollbar-track {
  background: var(--scrollbar-track);
  border-radius: 10px;
}

.custom-scrollbar::-webkit-scrollbar-thumb {
  background: var(--scrollbar-thumb);
  border-radius: 10px;
}

.custom-scrollbar::-webkit-scrollbar-thumb:hover {
  background: var(--primary-color);
}

/* Mensajes de estado */
.loading,
.error,
.no-tracks,
.no-albums {
  padding: 20px;
  text-align: center;
  color: var(--text-secondary);
  background-color: var(--bg-light);
  border-radius: 10px;
  margin: 10px 0;
}

.error {
  color: #ff5555;
  background-color: rgba(255, 85, 85, 0.1);
}

/* Eliminar los estilos para el indicador de "más elementos" ya que ahora usamos scroll */
.more-items {
  display: none;
}

/* Responsive */
@media (max-width: 1024px) {
  .main-content {
    grid-template-columns: 1fr;
    grid-template-rows: auto 1fr;
  }

  .sidebar {
    height: auto;
    max-height: 200px;
  }

  .album-item img {
    width: 40px;
    height: 40px;
  }

  .playlist-container {
    max-height: 300px;
  }

  .modal-content {
    width: 90%;
  }
}

@media (max-width: 768px) {
  .now-playing {
    flex-direction: column;
    text-align: center;
  }

  .control-panel {
    flex-direction: column;
    gap: 15px;
  }

  .control-buttons {
    gap: 10px;
  }

  .playlist-header {
    flex-direction: column;
    align-items: flex-start;
    gap: 10px;
  }

  .search-container {
    width: 100%;
  }

  .modal-footer {
    flex-direction: column;
    gap: 15px;
  }

  .dont-show-again {
    margin-bottom: 10px;
  }
}

@media (max-width: 480px) {
  .header-right {
    flex-direction: column;
    align-items: flex-end;
  }

  .album-art-container {
    width: 120px;
    height: 120px;
  }

  .track-list {
    grid-template-columns: 1fr;
  }
}
EOF

# Establecer permisos
sudo chown -R www-data:www-data /var/www/html/music
sudo chmod -R 755 /var/www/html/music

# Verificar y reiniciar nginx
echo "Verificando configuración de nginx..."
sudo nginx -t && sudo systemctl reload nginx

# Obtener IP local
IP=$(hostname -I | awk '{print $1}')

# Mensaje final
echo "============================================"
echo "Instalación completada."
echo "Ingresa a https://$IP:9443 para abrir tu reproductor de música."
echo "(Puede que el navegador te pida aceptar el certificado autofirmado)"
echo "============================================"

