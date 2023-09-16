open Rooms

let view model =
  let open Tea.Html in
  match model.current_room with
  | None ->
      div [class' "flex h-full flex-col"] [text "no room selected / loading"]
  | Some room -> (
    match Js.Dict.get model.rooms room##roomId with
    | None ->
        div [class' "flex h-full flex-col"] [text "room not found / loading"]
    | Some room_model ->
        Room_view.view room_model room |> Vdom.map (roomMsg room) )
