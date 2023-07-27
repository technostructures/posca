type model =
  { matrix_client: Matrix.client ref
  ; name: string
  ; topic: string
  ; group: Matrix.room_id option }

let init matrix_client = {matrix_client; name= ""; topic= ""; group= None}

type msg =
  | GoTo of Router.route
  | SaveName of string
  | SaveTopic of string
  | CreateRoom of Matrix.room_id option
  | CreatedRoom of
      Matrix.room_id option * (Matrix.create_room_response, string) Tea.Result.t
  | SentRoomEvents of (string array, string) Tea.Result.t
[@@bs.deriving {accessors}]

let create_group_cmd model maybe_group =
  (* let group = Group.create_group model.statements in *)
  (* Tea.Cmd.msg (GoTo group) *)
  (* Tea.Cmd.msg (GoTo Index) *)
  Js.log (Belt.Option.getWithDefault maybe_group "no parent group") ;
  Matrix.Client.create_room !(model.matrix_client) model.name ~topic:model.topic
  |. Tea_promise.result (createdRoom maybe_group)

let send_group_events_cmd model room_id maybe_group =
  let maybe_have_group =
    match maybe_group with
    | Some group ->
        [| Matrix.IdState.send !(model.matrix_client) room_id "pm.imago.group"
             [%bs.obj {id= group}] "" |]
    | None ->
        [||]
  in
  maybe_have_group
  |. Belt.Array.concat
       [| Matrix.TypeState.send !(model.matrix_client) room_id "pm.imago.type"
            [%bs.obj {_type= "chat"}] "" |]
  |> Js.Promise.all
  |. Tea_promise.result sentRoomEvents

(* TODO: add related group *)

let update model = function
  | GoTo _ ->
      (model, Tea.Cmd.none)
  | SaveName name ->
      ({model with name}, Tea.Cmd.none)
  | SaveTopic topic ->
      ({model with topic}, Tea.Cmd.none)
  | CreateRoom maybe_group ->
      (* {model with group = maybe_group}, *)
      (model, create_group_cmd model maybe_group)
      (* TODO: add room_id in state to use for edit chat *)
  | CreatedRoom (maybe_group, Tea.Result.Ok res) ->
      ( model
      , Tea.Cmd.batch
          [ send_group_events_cmd model res##room_id maybe_group
          ; Tea.Cmd.msg (goTo (Room (Id res##room_id))) ] )
  | CreatedRoom (_maybe_group, Tea.Result.Error err) ->
      Js.Exn.raiseError "erreur" |> ignore ;
      let () = Js.log ("create group failed: " ^ err) in
      (model, Tea.Cmd.none)
  | SentRoomEvents (Tea.Result.Ok res) ->
      Js.log res ; (model, Tea.Cmd.none)
  | SentRoomEvents (Tea.Result.Error err) ->
      Js.log err ; (model, Tea.Cmd.none)

let form_view model maybe_group =
  let group = Belt.Option.getWithDefault maybe_group "" in
  let () = Js.log group in
  let open Tea.Html in
  let onSubmit ?(key = "") msg =
    Tea.Html2.Events.preventDefaultOn ~key "submit"
      (Tea_json.Decoder.succeed msg)
  in
  form
    ~unique:(Belt.Option.getWithDefault maybe_group "")
    [onSubmit (createRoom maybe_group); class' "m-4"]
    [ fieldset
        [class' "grid w-24"]
        [ label [for' "name-field"] [text (T.create_chat_name_label ())]
        ; input'
            [type' "text"; id "name-field"; onInput saveName]
            [text model.name]
        ; label [for' "topic-field"] [text (T.create_chat_topic_label ())]
        ; input'
            [type' "text"; id "topic-field"; onInput saveTopic]
            [text model.topic]
        ; button
            [class' "border mt-4 mb-4"; type' "submit"]
            [text (T.create_chat_submit ())] ] ]

let view model maybe_group =
  let open Tea.Html in
  div ~unique:"create_chat"
    [id "create-chat"; class' "grid place-items-center h-full"]
    [form_view model maybe_group]
