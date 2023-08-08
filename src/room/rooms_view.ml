open Rooms

let view model =
  let open Tea.Html in
  match model.current_room with
  | Some room ->
      let room_model =
        match Js.Dict.get model.rooms room##roomId with
        | Some room_model ->
            room_model
        | None ->
            let room_model = Room.init room in
            Js.Dict.set model.rooms room##roomId room_model ;
            room_model
      in
      Room_view.view room_model room |> Vdom.map (roomMsg room)
  | None ->
      div [class' "h-full flex flex-col"] [text (T.chat_room_not_found ())]
