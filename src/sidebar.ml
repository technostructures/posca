type model = {matrix_client: Matrix.client ref; show_menu: bool}

type msg = GoTo of Router.route [@@bs.deriving {accessors}]

let msg_to_string _msg = "content msg"

let init matrix_client = {show_menu= true; matrix_client}

let equal_to_option value = function None -> false | Some v -> v = value

let room_aliases room =
  match room##getCanonicalAlias () |> Js.Nullable.toOption with
  | None ->
      room##getAltAliases ()
  | Some alias ->
      Tablecloth.Array.append (room##getAltAliases ()) [|alias|]

let equal_to_room room (route : Router.route) =
  match route with
  | Chat (Id room_id) ->
      room_id = room##roomId
  | Chat (Alias room_alias) ->
      Tablecloth.Array.any (room_aliases room) ~f:(fun a -> a = room_alias)
  | Group (Id room_id) ->
      room_id = room##roomId
  | Group (Alias room_alias) ->
      Tablecloth.Array.any (room_aliases room) ~f:(fun a -> a = room_alias)
  | _ ->
      false

module RoomCmp = Belt.Id.MakeComparable (struct
  type t = Matrix.room option

  let cmp ao bo =
    match (ao, bo) with
    | Some a, Some b ->
        String.compare a##roomId b##roomId
    | Some _, None ->
        -1
    | None, Some _ ->
        1
    | None, None ->
        0
end)

type room_tree = (RoomCmp.t, Matrix.room list, RoomCmp.identity) Belt.Map.t

type room_type = Group | SubChat of Matrix.room | Chat

let get_room_type room matrix_client =
  let room_type =
    let room_state = room##currentState in
    let state_type = Matrix.TypeState.get room_state "pm.imago.type" in
    match state_type with
    | [|state_event|] -> (
      match (state_event##getContent ())##_type with
      | "group" ->
          Group
      | _ ->
          Chat )
    | _ ->
        Chat
  in
  let room_group =
    let room_state = room##currentState in
    let state_type = Matrix.IdState.get room_state "pm.imago.group" in
    match state_type with
    | [|state_event|] ->
        Some (state_event##getContent ())##id
    | _ ->
        None
  in
  match (room_type, room_group) with
  | Group, _ ->
      Group
  | _, Some group -> (
    match matrix_client##getRoom group |> Js.Nullable.toOption with
    | Some g ->
        SubChat g
    | None ->
        Chat )
  | _, None ->
      Chat

let header_dropdown =
  Components.ClickDropdown.element "sidebar-header__dropdown text-lg font-light mr-2" goTo
    ~items:
      [ (Router.CreateChat None, "plus", T.sidebar_new_chat ())
      ; (Router.CreateGroup, "plus", "Create group") ]
    ~button_icon:"ellipsis-vertical" ~button_label:"More"

let group_dropdown group =
  Components.ClickDropdown.element "sidebar-item__dropdown mr-2" goTo
    ~items:
      [(Router.CreateChat (Some group##roomId), "plus", T.sidebar_new_chat ())]
    ~button_icon:"ellipsis-vertical" ~button_label:"More"

let chat_dropdown _chat =
  Components.ClickDropdown.element "sidebar-item__dropdown mr-2" goTo ~items:[]
    ~button_icon:"ellipsis-vertical" ~button_label:"More"

let outside_groups_dropdown =
  Components.ClickDropdown.element "sidebar-item__dropdown mr-2" goTo ~items:[]
    ~button_icon:"ellipsis-vertical" ~button_label:"More"

let room_list_view route model =
  (* let () = Js.log !(model.matrix_client) in *)
  let rooms = Js.Dict.values !(model.matrix_client)##store##rooms in
  let rooms_t_empty =
    Belt.Map.make ~id:(module RoomCmp) |. Belt.Map.set None []
  in
  let rooms_t : room_tree =
    Belt.Array.reduce rooms rooms_t_empty (fun acc room ->
        match get_room_type room !(model.matrix_client) with
        | Group ->
            Belt.Map.set acc (Some room) []
        | SubChat group ->
            Belt.Map.update acc (Some group) (function
              | None ->
                  Some (Belt.List.make 1 room)
              | Some chats ->
                  Some (Belt.List.concat chats [room]) )
        | Chat ->
            Belt.Map.update acc None (function
              | None ->
                  Some (Belt.List.make 1 room)
              | Some chats ->
                  Some (Belt.List.concat chats [room]) ) )
  in
  let open Tea.Html in
  let chat_view room =
    (* let () = Js.log room in *)
    (* let () = Js.log !(model.matrix_client) in *)
    li ~unique:room##roomId
      [class' "sidebar-item m-0 px-0 py-1 flex align-stretch justify-between hover:bg-abyss-blue transition duration-500"]
      [ Router.link
          ~props:
            [ classList
                [ ("flex-grow flex items-center p-1 whitespace-nowrap overflow-hidden overflow-ellipsis", true)
                ; ("pl-6", true)
                ; ("active", equal_to_room room route) ] ]
          goTo
          (Chat (Id room##roomId)) (* XXX *)
          [span [class' "room-name"] [text room##name]]
      ; chat_dropdown room ]
  in
  let group_view (group, chats) =
    match group with
    | Some g ->
        li ~unique:g##roomId
          [class' "sidebar-group-item"]
          [ div
              [class' "m-0 px-0 py-1 flex align-stretch justify-between hover:bg-abyss-blue transition duration-500"]
              [ Router.link
                  ~props:
                    [ classList
                        [ ("flex-grow flex items-center p-1 whitespace-nowrap overflow-hidden overflow-ellipsis", true)
                        ; ("group-link", true)
                        ; ("active", equal_to_room g route) ] ]
                  goTo
                  (Group (Id g##roomId))
                  (* XXX *)
                  [text g##name]
              ; group_dropdown g ]
          ; ul
              [class' "sidebar-list sidebar-chat-list"]
              (Belt.List.map chats chat_view) ]
    | None ->
        li ~unique:"no group" []
          [ div
              [class' "m-0 p-0 flex align-stretch justify-between sidebar-group-item"]
              [ span
                  [class' "flex-grow flex items-center p-1 whitespace-nowrap overflow-hidden overflow-ellipsis group-link"]
                  [text (T.sidebar_outside_groups ())]
              ; outside_groups_dropdown ]
          ; ul
              [class' "sidebar-list sidebar-chat-list"]
              (Belt.List.map chats chat_view) ]
  in
  ul
    [class' "sidebar-list sidebar-group-list"]
    (* (rooms *)
    (* |. Belt.Array.map room_view *)
    (* |> Belt.List.fromArray) *)
    (Belt.Map.toList rooms_t |. Belt.List.map group_view)

let view route model =
  let open Tea.Html in
  let header =
    div
      [id "sidebar-header"; class' "flex items-center justify-between"]
      [ label
          [ id "sidebar-filter-label"
          ; class' "icon-label relative m-2 block" ]
          [ Icons.icon
              ~class':"absolute top-1/2 left-2 transform -translate-y-1/2"
              "search"
          ; input'
              [ type' "text"
              ; class'
                  "inline w-48  bg-cardboard-gray dark:bg-shade-black \
                   dark:text-cardboard-gray text-color-main-text border \
                   rounded-md shadow-none h-14 pl-8 w-full"
              ; id "sidebar-filter-field" (* ; onInput saveObjSearch *) ]
              [text "Filter"] ]
      ; header_dropdown ]
  in
  div
    [ id "sidebar"
    ; classList
        [ ("w-64", model.show_menu)
        ; ("w-0", Bool.not model.show_menu)
        ; ( "p-0 border-r shrink-0 overflow-x-hidden overflow-y-auto \
             whitespace-nowrap flex flex-col  duration-500 \
             ease-in-out"
          , true ) ] ]
    ( if Auth.is_logged_in model.matrix_client then
      [header; room_list_view route model]
    else [] )
