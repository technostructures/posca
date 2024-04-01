type model = {username: string; password: string}

let init () = {username= ""; password= ""}

type msg =
  | GoTo of Router.route
  | SaveUserName of string
  | SavePassword of string
  | Register
  | Registered of (Matrix.login_response, string) Tea.Result.t
  | ListInfo of (unit list, string) Tea.Result.t
[@@bs.deriving {accessors}]

let msg_to_string = function
  | SaveUserName _msg ->
      "save username"
  | SavePassword _msg ->
      "save password"
  | Register ->
      "register"
  | Registered _msg ->
      "registered" (*CreateGroup.msg_to_string msg*)
  | GoTo _msg ->
      "goto"
  | ListInfo _msg ->
      "list info"

(* let result promise msg = *)
(*   let open Vdom in *)
(*   Tea_cmd.call (function callbacks -> *)
(*       let enq result = *)
(*         !callbacks.enqueue (msg result) *)
(*       in *)
(*       let _ = promise *)
(*               |> Js.Promise.then_ (function res -> *)
(*                   let resolve = enq (Tea_result.Ok res) in *)
(*                   Js.Promise.resolve resolve *)
(*                 ) *)
(*               |> Js.Promise.catch (function err -> *)
(*                   let err_to_string err = *)
(*                     {j|$err|j} in *)
(*                   let reject = enq (Tea_result.Error (err_to_string err)) in *)
(*                   Js.Promise.resolve reject *)
(*                 ) *)
(*       in *)
(*       () *)
(*     ) *)

exception RegisterError

let register_cmd model =
  Matrix.register model.username model.password None None
  |> Js.Promise.catch (function _err ->
         ( Js.log [%raw {|_err|}] ;
           match [%raw {|_err.httpStatus|}] with
           | 401 ->
               let auth =
                 [%bs.obj
                   { session= [%raw {|_err.data.session|}]
                   ; _type= "m.login.dummy" }]
               in
               Matrix.register model.username model.password None (Some auth)
           | _ ->
               Js.Promise.reject RegisterError
           (* |> *)
           (* Js.Promise.resolve *) ) )
  |. Tea_promise.result registered

let save_cmd client =
  [ Tea.Ex.LocalStorage.setItem "access_token" (client##getAccessToken ())
  ; Tea.Ex.LocalStorage.setItem "matrix_id" client##credentials##userId ]
  |> Tea_task.sequence |> Tea_task.attempt listInfo

let update model = function
  | SaveUserName username ->
      ({model with username}, Tea.Cmd.none)
  | SavePassword password ->
      ({model with password}, Tea.Cmd.none)
  | Register ->
      (model, register_cmd model)
  | Registered (Tea.Result.Ok res) ->
      let () = Js.log res in
      Matrix.set_client
      @@ Matrix.create_client_with_token res##user_id res##access_token
           res##device_id false ;
      Matrix.trigger_client_start () ;
      (model, Tea.Cmd.msg (GoTo Index))
      (*save_cmd !(model.matrix_client)*)
  | Registered (Tea.Result.Error err) ->
      let () = Js.log ("register failed: " ^ err) in
      (model, Tea.Cmd.none)
  | ListInfo (Tea.Result.Ok res) ->
      let () = Js.log res in
      (model, Tea.Cmd.none)
  | ListInfo (Tea.Result.Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | GoTo _ ->
      (* this should never match *)
      (model, Tea.Cmd.none)

let view model =
  let open Tea.Html in
  div
    [class' "grid h-full place-content-center"]
    [ form ~unique:"signup"
        [ Tea.Html2.Events.onSubmit register
        ; class' "cut-corners mx-auto bg-dominant-soft-dark p-10" ]
        [ h1 [class' "mb-5 text-center text-2xl font-bold"] [text "Register"]
        ; fieldset
            [class' "grid"]
            [ label
                [for' "username-field"; class' "p-2"]
                [text (T.signup_username_label ())]
            ; input'
                [ type' "text"
                ; class' "rounded-lg bg-dominant-dark p-1 outline-none"
                ; id "username-field"
                ; onInput saveUserName ]
                [text model.username]
            ; label
                [for' "password-field"; class' "p-2"]
                [text (T.signup_password_label ())]
            ; input'
                [ type' "password"
                ; class' "rounded-lg bg-dominant-dark p-1 outline-none"
                ; id "password-field"
                ; onInput savePassword ]
                [text model.password]
            ; div
                [class' "text-center"]
                [ button
                    [ type' "submit"
                    ; class'
                        "mb-4 mt-8 rounded-lg border px-8 py-2 \
                         hover:bg-dominant-dark" ]
                    [text (T.signup_submit ())] ] ] ] ]
