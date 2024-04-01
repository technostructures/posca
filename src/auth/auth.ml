type msg =
  | GoTo of Router.route
  | Info of (string, string) Tea.Result.t
  | RestoredSession of
      (string * string * string * string * bool, string) Tea.Result.t
  | GotGuestParams of (Matrix_sdk.Client.guest_params, string) Tea.Result.t
  | Sync of string
  | LoggedOut of (unit, string) Tea.Result.t
  | ListInfo of (unit list, string) Tea.Result.t
[@@bs.deriving {accessors}]

let msg_to_string (msg : msg) =
  match msg with
  | GoTo _ ->
      "go to"
  | Info _ ->
      "info"
  | RestoredSession _ ->
      "restored session"
  | GotGuestParams _ ->
      "got guest params"
  | Sync _ ->
      "sync"
  | LoggedOut _ ->
      "logged out"
  | ListInfo _ ->
      "list info"

let promiseToTask promise =
  let open Tea_task in
  nativeBinding (fun cb ->
      let _ =
        promise
        |> Js.Promise.then_ (function res ->
               let resolve = cb (Tea_result.Ok res) in
               Js.Promise.resolve resolve )
        |> Js.Promise.catch (function err ->
               let err_to_string err = {j|$err|j} in
               let reject = cb (Tea_result.Error (err_to_string err)) in
               Js.Promise.resolve reject )
      in
      () )

let restore_cmd () =
  [ Tea.Ex.LocalStorage.getItem "access_token"
  ; Tea.Ex.LocalStorage.getItem "matrix_id"
  ; Tea.Ex.LocalStorage.getItem "home_server"
  ; Tea.Ex.LocalStorage.getItem "device_id"
  ; Tea.Ex.LocalStorage.getItem "is_guest" ]
  |> Tea_task.sequence
  |> Tea_task.andThen (function
       | [access_token; matrix_id; home_server; device_id; is_guest] -> (
           let access_token =
             access_token |> Js.Nullable.return |> Js.Nullable.toOption
           in
           let matrix_id =
             matrix_id |> Js.Nullable.return |> Js.Nullable.toOption
           in
           let home_server =
             home_server |> Js.Nullable.return |> Js.Nullable.toOption
           in
           let device_id =
             device_id |> Js.Nullable.return |> Js.Nullable.toOption
           in
           let is_guest =
             is_guest |> Js.Nullable.return |> Js.Nullable.toOption
           in
           match
             (access_token, matrix_id, home_server, device_id, is_guest)
           with
           | Some a, Some b, Some c, Some d, Some e ->
               Tea_task.succeed (a, b, c, d, e = "true")
           | _, _, _, _, _ ->
               Tea_task.fail "Not in LocalStorage" )
       | _ ->
           Tea_task.fail "Not in LocalStorage" )
  |> Tea_task.andThen
       (fun (access_token, matrix_id, home_server, device_id, is_guest) ->
         (* let client = Matrix.new_client_params matrix_id access_token in *)
         Tea_task.succeed
           (access_token, matrix_id, home_server, device_id, is_guest) )
  (* |> Tea_task.onError (fun _ -> *)
  (*        let tmp_client = Matrix.create_client () in *)
  (*        tmp_client##registerGuest () *)
  (*        |> Js.Promise.then_ (function guest_params -> *)
  (*               Js.Promise.resolve *)
  (*                 ( guest_params.Matrix_sdk.Client.access_token *)
  (*                 , guest_params.user_id *)
  (*                 , guest_params.home_server ) ) *)
  (*        |> promiseToTask ) *)
  |> Tea_task.attempt restoredSession

let remove_storage_cmd : msg Tea.Cmd.t =
  Tea.Cmd.batch
    [ Tea.Ex.LocalStorage.removeItemCmd "access_token"
    ; Tea.Ex.LocalStorage.removeItemCmd "matrix_id" ]

let subscriptions () =
  (* let () = Js.log "chat subs" in *)
  match Matrix.client##clientRunning with
  | true ->
      Matrix.subscribe_once_logged_out (fun error ->
          loggedOut (Tea.Result.Error error) )
  | false ->
      Tea.Sub.none

let login_with_password username password =
  Matrix.login_with_password username password |> ignore

(* let login_with_token (matrix_client : Matrix.client ref) token = *)
(*   Matrix.Client.login_with_password !matrix_client token |> ignore *)

let logout () =
  Matrix.logout ()
  (* |> Js.Promise.then_ (fun () -> *)
  (*   Matrix.set_client @@ Matrix.create_client true ; *)
  (*   Matrix.trigger_client_start () ; *)
  (*   Js.Promise.resolve () ) *)
  |. Tea_promise.result loggedOut

let is_logged_in () = Matrix.client##isLoggedIn ()

let is_guest () = Matrix.client##isGuest ()

let user_id () = Matrix.client##credentials##userId

(* let init_cmd = restore_cmd *)

let init () = restore_cmd ()

(* let update_route model = function *)
(*   | Router.Room room_id as route -> *)
(*       match (model.client##store##rooms |. Js.Dict.get room_id) with *)
(*       | Some room -> *)
(*           let model = {model with current_room = Some room } in *)
(*           model, Router.ChatRoute route *)
(*       | None -> *)
(*           { model with current_room = None }, Router.Index *)

let register_guest_cmd () =
  let tmp_client = Matrix.create_client true in
  tmp_client##registerGuest () |. Tea_promise.result gotGuestParams

let save_cmd guest_params =
  [ Tea.Ex.LocalStorage.setItem "access_token"
      guest_params.Matrix_sdk.Client.access_token
  ; Tea.Ex.LocalStorage.setItem "matrix_id" guest_params.user_id
  ; Tea.Ex.LocalStorage.setItem "home_server" Matrix.default_server
  ; Tea.Ex.LocalStorage.setItem "is_guest" "true"
    (* login_response##home_server *)
    (* can't do that because synapse strips the port from the homeserver url *)
  ]
  |> Tea_task.sequence |> Tea_task.attempt listInfo

let update = function
  | RestoredSession
      (Tea.Result.Ok (access_token, matrix_id, home_server, device_id, is_guest))
    ->
      let () = Js.log "restored access token" in
      Matrix.set_client
      @@ Matrix.create_client_with_token ~base_url:home_server matrix_id
           access_token device_id is_guest ;
      Matrix.client##setGuest is_guest ;
      Matrix.trigger_client_start () ;
      Tea.Cmd.none
  | RestoredSession (Tea.Result.Error err) ->
      let () = Js.log ("restore failed: " ^ err) in
      register_guest_cmd ()
  | GotGuestParams (Tea.Result.Ok guest_params) ->
      let () = Js.log guest_params in
      Matrix.set_client
      @@ Matrix.create_client_with_token ~base_url:Matrix.default_server
           guest_params.user_id guest_params.access_token guest_params.device_id
           true ;
      Matrix.client##setGuest true ;
      Matrix.trigger_client_start () ;
      save_cmd guest_params
  | GotGuestParams (Tea.Result.Error err) ->
      let () = Js.log err in
      Tea.Cmd.none
  | ListInfo (Tea.Result.Ok res) ->
      let () = Js.log res in
      Tea.Cmd.none
  | ListInfo (Tea.Result.Error err) ->
      let () = Js.log err in
      Tea.Cmd.none
  | GoTo _ ->
      Tea.Cmd.none
  | Info (Tea.Result.Ok res) ->
      let () = Js.log res in
      Tea.Cmd.none
  | Info (Tea.Result.Error err) ->
      let () = Js.log err in
      Tea.Cmd.none
  | Sync _state ->
      (* let () = Js.log state in *)
      Tea.Cmd.none
  | LoggedOut (Tea.Result.Ok res) ->
      let () = Js.log res in
      Tea.Cmd.batch [remove_storage_cmd; register_guest_cmd ()]
  | LoggedOut (Tea.Result.Error err) ->
      let () = Js.log err in
      Tea.Cmd.none
