type model =
  { name: string
  ; topic: string
  ; display: Matrix.room_type
  ; space: Matrix.room_id option
  ; user_directory: User_directory.model
  ; is_direct: bool }

let init () =
  { name= ""
  ; topic= ""
  ; display= Chat
  ; space= None
  ; user_directory= User_directory.init
  ; is_direct= false }

type msg =
  | GoTo of Router.route
  | SetParams of Matrix.room_type * Matrix.room_id option * bool
  | SaveName of string
  | SaveTopic of string
  | ChangeDisplay of string
  | CreateRoom of Matrix.room_id option
  | UserDirectoryMsg of User_directory.msg
  | CreatedRoom of
      Matrix.room_id option * (Matrix.create_room_response, string) result
  | SentSpaceEvents of (string array, string) result
[@@deriving accessors]

let create_room_cmd model maybe_space_id =
  (* let space = Space.create_space model.statements in *)
  (* Tea.Cmd.msg (GoTo space) *)
  (* Tea.Cmd.msg (GoTo Index) *)
  match model.display with
  | DM -> (
    match model.user_directory.selected_user_id with
    | Some user_id ->
        Matrix.create_dm [|user_id|] |. Tea_promise.result (createdRoom None)
    | None ->
        Tea.Cmd.none )
  | _ ->
      Js.log (Belt.Option.getWithDefault maybe_space_id "no parent space") ;
      Matrix.create_room model.name ~topic:model.topic ~display:model.display
      |. Tea_promise.result (createdRoom maybe_space_id)

let send_space_events_cmd room_id = function
  | None ->
      Tea.Cmd.none
  | Some space_id -> (
    match Matrix.Client.client##getRoom space_id |> Js.Nullable.toOption with
    | None ->
        Tea.Cmd.none
    | Some _space ->
        let domain = Matrix.Client.client##getDomain () in
        [| Matrix_event.SpaceRelationState.send_state_event Matrix.Client.client
             space_id "m.space.child" [%mel.obj {via= [|domain|]}] room_id
         ; Matrix_event.SpaceRelationState.send_state_event Matrix.Client.client
             room_id "m.space.parent" [%mel.obj {via= [|domain|]}] space_id |]
        |> Js.Promise.all
        |. Tea_promise.result sentSpaceEvents )

let display_to_string = function
  | Matrix.Chat ->
      T.chat ()
  | Forum ->
      T.forum ()
  | Microblogging ->
      T.microblogging ()
  | Media ->
      T.media ()
  | Space ->
      T.space ()
  | DM ->
      T.dm ()

let display_to_identifier_string = function
  | Matrix.Chat ->
      "org.technostructures.posca.chat"
  | Forum ->
      "org.technostructures.posca.forum"
  | Microblogging ->
      "org.technostructures.posca.microblogging"
  | Media ->
      "org.technostructures.posca.media"
  | Space ->
      "m.space"
  | DM ->
      "m.direct"

let string_to_display = function
  | "org.technostructures.posca.forum" ->
      Matrix.Forum
  | "org.technostructures.posca.microblogging" ->
      Microblogging
  | "org.technostructures.posca.media" ->
      Media
  | "m.space" ->
      Space
  | "m.direct" ->
      DM
  | _ ->
      Chat

let update model = function
  | GoTo _ ->
      (model, Tea.Cmd.none)
  | SetParams (display, space, is_direct) ->
      ({model with display; space; is_direct}, Tea.Cmd.none)
  | SaveName name ->
      ({model with name}, Tea.Cmd.none)
  | SaveTopic topic ->
      ({model with topic}, Tea.Cmd.none)
  | ChangeDisplay display ->
      ({model with display= string_to_display display}, Tea.Cmd.none)
  | CreateRoom maybe_space_id ->
      (* {model with space = maybe_space}, *)
      (model, create_room_cmd model maybe_space_id)
      (* TODO: add room_id in state to use for edit chat *)
  | CreatedRoom (maybe_space_id, Ok res) ->
      ( model
      , Tea.Cmd.batch
          [ send_space_events_cmd res##room_id maybe_space_id
          ; Tea.Cmd.msg (goTo (Room (Id res##room_id, None))) ] )
  | UserDirectoryMsg msg ->
      let user_directory, cmd =
        User_directory.update model.user_directory msg
      in
      ({model with user_directory}, Tea.Cmd.map userDirectoryMsg cmd)
  | CreatedRoom (_maybe_space, Error err) ->
      let () = Js.log ("create space failed: " ^ err) in
      Js.Exn.raiseError "erreur" |> ignore ;
      (model, Tea.Cmd.none)
  | SentSpaceEvents (Ok res) ->
      Js.log res ; (model, Tea.Cmd.none)
  | SentSpaceEvents (Error err) ->
      Js.log err ; (model, Tea.Cmd.none)

let display_border = function
  | Matrix.Space ->
      "border-room-space-light hover:bg-room-space-light \
       dark:border-room-space-dark dark:hover:border-room-space-dark"
  | Chat | DM ->
      "border-room-chat-light hover:bg-room-chat-light/20 \
       dark:border-room-chat-dark dark:hover:bg-room-chat-dark/20"
  | Microblogging ->
      "border-room-microblogging-light hover:bg-room-microblogging-light/20 \
       dark:border-room-microblogging-dark \
       dark:hover:bg-room-microblogging-dark/20"
  | Forum ->
      "border-room-forum-light hover:bg-room-forum-light/20 \
       dark:border-room-forum-dark dark:hover:bg-room-forum-dark/20"
  | Media ->
      "border-room-media-light hover:bg-room-media-light/20 \
       dark:border-room-media-dark dark:hover:bg-room-media-dark/20 "

let display_bg = function
  | Matrix.Space ->
      "has-checked:bg-room-space-light dark:has-checked:bg-room-space-dark"
  | Chat | DM ->
      "has-checked:bg-room-chat-light/40 dark:has-checked:bg-room-chat-dark/40"
  | Microblogging ->
      "has-checked:bg-room-microblogging-light/40 \
       dark:has-checked:bg-room-microblogging-dark/40"
  | Forum ->
      "has-checked:bg-room-forum-light/40 \
       dark:has-checked:bg-room-forum-dark/40"
  | Media ->
      "has-checked:bg-room-media-light/40 \
       dark:has-checked:bg-room-media-dark/40"

let display_selector model =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let current_display = model.display in
  Js.log current_display ;
  let is_current_display display = current_display = display in
  let radio_input_and_label display =
    let radio_input display =
      input'
        [ type' "radio"
        ; class' "hidden"
        ; name "display"
        ; value (display_to_identifier_string display)
        ; Tea.Html.Events.onChange ~key:"create_room" changeDisplay
        ; checked (is_current_display display) ]
        []
    in
    label
      [ class'
        @@ "block flex cursor-pointer items-center justify-center rounded-lg \
            border-2 p-1 " ^ display_border display ^ " " ^ display_bg display
      ]
      [radio_input display; text (display_to_string display)]
  in
  div []
    [ label [class' "block p-2"] [text (T.room_type ())]
    ; div
        [class' "grid grid-cols-2 grid-rows-2 gap-x-8 gap-y-4"]
        [ radio_input_and_label Matrix.Chat
        ; radio_input_and_label Matrix.Microblogging
        ; radio_input_and_label Matrix.Media
        ; radio_input_and_label Matrix.Forum ] ]

let form_view model maybe_space_id =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let open Tea.Html.Events in
  let space = Belt.Option.getWithDefault maybe_space_id "" in
  let () = Js.log space in
  let onSubmit ?(key = "") msg =
    Tea.Html.Events.preventDefaultOn ~key "submit"
      (Tea_json.Decoder.succeed msg)
  in
  let title' = function
    | Matrix.Space ->
        T.create_space ()
    | DM ->
        T.new_dm ()
    | _ ->
        T.create_room ()
  in
  Tea.Html.form
    ~unique:(Belt.Option.getWithDefault maybe_space_id "")
    [ onSubmit (createRoom maybe_space_id)
    ; class'
        "cut-corners-borders mx-auto bg-dominant-soft-light p-10 \
         dark:bg-dominant-soft-dark dark:cut-corners-borders-dark" ]
    [ h1
        [ class'
            "mb-5 text-center text-2xl font-bold text-contrast-light \
             dark:text-contrast-dark" ]
        [text @@ title' model.display]
    ; fieldset
        [class' "grid"]
        [ ( if model.display <> Space && not model.is_direct then
              display_selector model
            else noNode )
        ; ( if model.is_direct then
              User_directory.view model.user_directory
              |> Vdom.map userDirectoryMsg
            else
              div []
                [ label [for' "name-field"; class' "p-2"] [text (T.name ())]
                ; input'
                    [ type' "text"
                    ; class'
                        "rounded-lg bg-dominant-light p-1 outline-hidden \
                         dark:bg-dominant-dark"
                    ; id "name-field"
                    ; onInput saveName ]
                    [text model.name]
                ; label [for' "topic-field"; class' "p-2"] [text (T.topic ())]
                ; input'
                    [ type' "text"
                    ; class'
                        "rounded-lg bg-dominant-light p-1 outline-hidden \
                         dark:bg-dominant-dark"
                    ; id "topic-field"
                    ; onInput saveTopic ]
                    [text model.topic] ] )
        ; div
            [class' "text-center"]
            [ button
                [ class'
                    "mt-8 mb-4 rounded-lg border-2 border-contrast-light \
                     bg-dominant-soft-light px-8 py-2 hover:bg-dominant-light \
                     dark:border-contrast-dark dark:bg-dominant-soft-dark \
                     dark:hover:bg-dominant-dark"
                ; type' "submit" ]
                [text (T.create ())] ] ] ]

let view model maybe_space_id =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  div ~unique:"create_chat"
    [id "create-chat"; class' "grid h-full place-content-center"]
    [form_view model maybe_space_id]
