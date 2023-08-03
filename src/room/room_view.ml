open Rooms

let display_selector model room =
  let room_id = room##roomId in
  let open Tea.Html in
  let current_display = model.display in
  Js.log current_display ;
  let is_current_display display =
    current_display = string_to_display display
  in
  let radio_input display =
    input'
      [ type' "radio"
      ; name "display"
      ; value display
      ; onChange ~key:room_id changeDisplay
      ; checked (is_current_display display) ]
      []
  in
  div []
    [ radio_input "chat"
    ; label [] [text "Chat"]
    ; radio_input "forum"
    ; label [] [text "Forum"]
    ; radio_input "statuses"
    ; label [] [text "Statuses"]
    ; radio_input "media"
    ; label [] [text "Media"] ]

let dispatch_display model room = function
  | Chat ->
      Chat_view.view model room
  | Statuses ->
      Statuses_view.view model room
  | _ ->
      Chat_view.view model room

let view_room model room =
  let open Tea.Html in
  div ~unique:"chat"
    [id "chat-view"; class' "h-full flex flex-col"]
    [ div
        [id "chat-header"; class' "flex p-4 font-bold items-center"]
        [h3 [class' "mr-4"] [text room##name]; Icons.icon "ellipsis-vertical"]
    ; display_selector model room
    ; dispatch_display model room model.display ]

let view model =
  let open Tea.Html in
  match model.current_room with
  | Some room ->
      let room_model =
        match Js.Dict.get model.rooms room##roomId with
        | Some room_model ->
            room_model
        | None ->
            let room_model = init_room room in
            Js.Dict.set model.rooms room##roomId room_model ;
            room_model
      in
      view_room room_model room |> Vdom.map (roomMsg room)
  | None ->
      div [id "room-view"] [text (T.chat_room_not_found ())]
