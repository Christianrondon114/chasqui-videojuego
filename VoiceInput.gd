extends Node
signal voice_command(cmd: String)

var server := TCPServer.new()
var client: StreamPeerTCP
var listener_thread: Thread
var voice_process_id: int = -1
var running := true  # ← bandera para detener el hilo de forma segura

func _ready():
	print("🛰️ Servidor TCP escuchando en el puerto 8080...")
	var err = server.listen(8080)
	if err != OK:
		push_error("❌ Error al iniciar el servidor TCP: %s" % str(err))
		return

	# --- Ejecutar el reconocedor de voz automáticamente ---
	var exe_path = ProjectSettings.globalize_path("res://voice_client_vosk.exe")
	if FileAccess.file_exists(exe_path):
		print("🎙️ Iniciando reconocimiento de voz...")
		voice_process_id = OS.create_process(exe_path, [])
	else:
		push_warning("⚠️ No se encontró el archivo: %s" % exe_path)
	# ------------------------------------------------------

	# Crear hilo de escucha TCP
	listener_thread = Thread.new()
	listener_thread.start(Callable(self, "_listen_for_commands"))

func _listen_for_commands():
	while running:
		if server.is_connection_available():
			client = server.take_connection()
			print("✅ Cliente conectado (Python).")

		if client and client.get_status() == StreamPeerTCP.STATUS_CONNECTED:
			if client.get_available_bytes() > 0:
				var cmd = client.get_utf8_string(client.get_available_bytes()).strip_edges()
				if cmd != "":
					call_deferred("emit_signal", "voice_command", cmd)
		
		OS.delay_msec(5)  # evitar uso excesivo de CPU

	print("🛑 Hilo de escucha detenido correctamente.")

func stop_voice_client():
	print("🛑 Deteniendo cliente de voz...")
	running = false  # ← hace que el hilo se cierre de forma segura

	# Esperar que el hilo termine
	if listener_thread and listener_thread.is_alive():
		listener_thread.wait_to_finish()
		listener_thread = null

	# Cerrar conexión TCP y servidor
	if client and client.get_status() == StreamPeerTCP.STATUS_CONNECTED:
		client.disconnect_from_host()
		client = null
	if server.is_listening():
		server.stop()

	# Cerrar proceso externo si sigue activo
	if voice_process_id != -1:
		print("Cerrando proceso de reconocimiento de voz...")
		OS.kill(voice_process_id)
		voice_process_id = -1

func _exit_tree():
	stop_voice_client()
