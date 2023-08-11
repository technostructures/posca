open Room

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
  | Matrix.Chat ->
      Chat_view.view model room
  | Statuses ->
      Statuses_view.view model room
  | _ ->
      Chat_view.view model room

let view model room =
  let open Tea.Html in
  div ~unique:"chat"
    [class' "h-full flex flex-col"]
    ( [ div
          [class' "flex p-4 font-bold justify-between items-center"]
          [ h3 [class' "text-xl mr-4"] [text room##name]
          ; Icons.icon "ellipsis-vertical" ]
      ; display_selector model room ]
    @ dispatch_display model room model.display )
