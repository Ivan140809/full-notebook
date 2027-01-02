///|
// Error with a message.
pub(all) suberror BridgeError {
  BridgeError(String)
}

///|
/// Invokes a Rust command with the given request.
extern "js" fn invoke_raw(
  command : String,
  args : String,
) -> @js.Promise[String] =
  #| async (command, args) => {
  #|   try {
  #|     const ok = await window.__TAURI__.core.invoke(command, JSON.parse(args));
  #|     return JSON.stringify({ ok: ok ?? null });
  #|   } catch (error) {
  #|     return JSON.stringify({ error: String(error?.message ?? error) });
  #|   }
  #| }

///|
/// sends a request to the Rust backend and returns the response, or raises a BridgeError if there was an error.
pub async fn[Request : ToJson, T : @json.FromJson] invoke(
  command : String,
  request : Request,
) -> T raise BridgeError {
  let args : Json = { "request": ToJson::to_json(request) }
  let response = @json.parse(invoke_raw(command, args.stringify()).wait()) catch {
    _ => raise BridgeError("Respuesta inesperada de la app")
  }
  match response {
    { "error": String(message), .. } => raise BridgeError(message)
    { "ok": value, .. } =>
      @json.from_json(value) catch {
        _ => raise BridgeError("Respuesta inesperada de la app")
      }
    _ => raise BridgeError("Respuesta inesperada de la app")
  }
}
