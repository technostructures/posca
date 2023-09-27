open Rooms

let view model =
  let open Tea.Html in
  match (model.current_room, model.current_error_message) with
  | None, Some error_message ->
      div
        [class' "flex h-full place-content-center items-center"]
        [text error_message]
  | Some room, _ -> (
    match Js.Dict.get model.rooms room##roomId with
    | None ->
        div
          [class' "flex h-full place-content-center items-center"]
          [ ( match model.current_error_message with
            | None ->
                text
                  "Unknown error... room not in cache and should have been \
                   loaded"
            | Some error_message ->
                text error_message ) ]
    | Some room_model ->
        Room_view.view room_model room |> Vdom.map (roomMsg room) )
  | None, None ->
      div
        [class' "flex h-full place-content-center items-center"]
        [ span
            [ id "room-loading-spinner"
            ; class'
                "h-32 w-32 animate-spin rounded-full border-8 \
                 border-paper-white border-b-beware-orange" ]
            [] ]
