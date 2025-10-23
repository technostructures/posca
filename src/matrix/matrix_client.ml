type client = Matrix_sdk.Client.client

type room_id = Matrix_sdk.Common.room_id

type room_alias = Matrix_sdk.Common.room_alias

(* let matrixcs = Matrix_sdk.matrixcs *)

(* let matrixcs =  *)

(* external client : client ref = "matrixcs" [@@mel.module "document"] *)

(* let client = Client.matrixcs *)

external client : client = "matrixc" [@@mel.scope "window"]

external updated_client : bool = "updatedClient" [@@mel.scope "window"]

external window_indexed_db : Matrix_sdk.Client.indexed_db = "indexedDB"
[@@mel.scope "window"]

external window_local_storage : Matrix_sdk.Client.local_storage = "localStorage"
[@@mel.scope "window"]

let default_server = Config.matrix_url

external new_indexed_db_worker : unit -> Matrix_sdk.Client.indexed_db_worker
  = "default"
[@@mel.new] [@@mel.module "../store_worker.js?worker"]

let new_store db_name =
  Matrix_sdk.Client.new_indexed_db_store
    { indexedDB= window_indexed_db
    ; localStorage= window_local_storage
    ; dbName= db_name
    ; workerFactory= (fun () -> new_indexed_db_worker ()) }

let create_client is_guest =
  let _ = Js.log default_server in
  let store_name = if is_guest then "posca:guest" else "posca:logged-in" in
  let store = new_store store_name in
  Matrix_sdk.Client.create_client
    [%mel.obj {baseUrl= default_server; store; timelineSupport= true}]

let create_client_to_server server =
  let _ = Js.log server in
  let store = new_store "posca:logged-in" in
  let s =
    Matrix_sdk.Client.create_client
      [%mel.obj {baseUrl= server; store; timelineSupport= true}]
  in
  Js.log s ; s

external crypto_callbacks : Matrix_sdk.Client.crypto_callbacks
  = "cryptoCallbacks"
[@@mel.module "./crypto.ts"]

let create_client_with_token ?(base_url = default_server) ?user_id ?device_id
    ?refresh_token ?token_refresh_function access_token is_guest =
  let store_name = if is_guest then "posca:guest" else "posca:logged-in" in
  let store = new_store store_name in
  let login_map =
    [%mel.obj
      { baseUrl= base_url
      ; accessToken= access_token
      ; userId= Js.Undefined.fromOption user_id
      ; deviceId= Js.Undefined.fromOption device_id
      ; refreshToken= Js.Undefined.fromOption refresh_token
      ; cryptoCallbacks= crypto_callbacks
      ; tokenRefreshFunction= Js.Undefined.fromOption token_refresh_function
      ; timelineSupport= true
      ; store }]
  in
  Matrix_sdk.Client.create_client_params login_map

(* external start_client : client -> unit = "startClient" [@@mel.send] *)

external init_crypto : unit -> unit Js.Promise.t = "initCrypto"
[@@mel.module "./crypto.ts"]

let start_client () =
  client##setMaxListeners 500 ;
  let threadSupport = not @@ client##isGuest () in
  client##store##startup ()
  |> Js.Promise.then_ (fun _ ->
         (* @TODO: provide a pickle key to encrypt crypto store *)
         (* if not @@ client##isGuest () then client##initRustCrypto () *)
         if not @@ client##isGuest () then init_crypto ()
         else Js.Promise.resolve () )
  |> Js.Promise.then_ (fun _ ->
         Js.log "START CLIENT" ;
         client##startClient {threadSupport} )

(* external stop_client : client -> unit = "stopClient" [@@mel.send] *)

let stop_client () = client##stopClient ()

let remove_all_listeners () = client##removeAllListeners ()

let clear_stores () = client##clearStores ()

let clear_store () = client##store##backend##clearDatabase ()

let destroy_store () = client##store##destroy ()

(* CAUTION: don't change the variable name otherwise it is going to break :-) *)
let set_client (_new_client : _ Js.t) =
  [%mel.raw {|window.matrixc = _new_client|}] |> ignore

let trigger_client_start () =
  [%mel.raw {|window.updatedClient = true|}] |> ignore

let reset_updated_client () =
  [%mel.raw {|window.updatedClient = false|}] |> ignore

(* let new_client_params matrix_id access_token = *)
(*   let login_map = Js.Dict.empty () in *)
(*   let () = Js.Dict.set login_map "baseUrl" "http://matrix.imago.local:8008" in *)
(*   let () = Js.Dict.set login_map "accessToken" access_token in *)
(*   let () = Js.Dict.set login_map "userId" matrix_id in *)
(*   create_client_params login_map *)

(* let login client username password = *)
(* let login_map = Js.Dict.empty () in *)
(* let () = Js.Dict.set login_map "user" username in *)
(* let () = Js.Dict.set login_map "password" password in *)
(* client##login "m.login.password" login_map *)

let login_with_password username password =
  client##loginWithPassword username password

(* let login_with_token client token = *)
(*   client##loginWithToken token *)

(* let register client username password = *)
(*   client##register username password *)

let logout () = client##logout true
