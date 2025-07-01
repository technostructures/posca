type init_rust_crypto_response

external olm_wasm_path : string = "default"
[@@mel.module "@matrix-org/olm/olm.wasm?url"]

external init : < locateFile: unit -> string > Js.t -> unit Js.Promise.t
  = "init"
[@@mel.module "@matrix-org/olm"]
