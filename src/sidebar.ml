type model = {show_menu: bool}

type msg = GoTo of Router.route [@@bs.deriving {accessors}]

let msg_to_string _msg = "content msg"

let init () = {show_menu= true}

let equal_to_option value = function None -> false | Some v -> v = value

let room_aliases room =
  match room##getCanonicalAlias () |> Js.Nullable.toOption with
  | None ->
      room##getAltAliases ()
  | Some alias ->
      Tablecloth.Array.append (room##getAltAliases ()) [|alias|]

let equal_to_room room (route : Router.route) =
  match route with
  | Room (Id room_id, _) ->
      room_id = room##roomId
  | Room (Alias room_alias, _) ->
      Tablecloth.Array.any (room_aliases room) ~f:(fun a -> a = room_alias)
  | _ ->
      false

(* module RoomCmp = Belt.Id.MakeComparable (struct *)
(*   type t = Matrix.room option *)
(**)
(*   let cmp ao bo = *)
(*     match (ao, bo) with *)
(*     | Some a, Some b -> *)
(*         String.compare a##roomId b##roomId *)
(*     | Some _, None -> *)
(*         -1 *)
(*     | None, Some _ -> *)
(*         1 *)
(*     | None, None -> *)
(*         0 *)
(* end) *)
(**)
(* type room_tree = (RoomCmp.t, Matrix.room list, RoomCmp.identity) Belt.Map.t *)

let get_parents room =
  let room_state = room##currentState in
  let parent_states =
    Matrix.SpaceParentState.get_state_events room_state "m.space.parent"
  in
  Belt.Array.map parent_states (fun state -> state##getStateKey ())

let get_children room =
  let room_state = room##currentState in
  let child_states =
    Matrix.SpaceChildState.get_state_events room_state "m.space.child"
  in
  Belt.Array.map child_states (fun state -> state##getStateKey ())

type rooms = Room of Matrix.room | Space of Matrix.room * rooms array

let rec make_tree room other_rooms =
  match room##getType () |> Js.Undefined.toOption with
  | Some "m.space" ->
      let children =
        Belt.Array.keepMap (get_children room) (fun child ->
            Belt.Array.getBy other_rooms (fun other_room ->
                child = other_room##roomId ) )
      in
      Space
        ( room
        , Belt.Array.map children (fun child -> make_tree child other_rooms) )
  | _ ->
      Room room

let build_tree rooms =
  let rest, first_level =
    Belt.Array.partition rooms (fun room ->
        Belt.Array.some rooms (fun other_room ->
            Belt.Array.some (get_children other_room) (fun other_room_child ->
                room##roomId = other_room_child ) ) )
  in
  Belt.Array.map first_level (fun room -> make_tree room rest)

let header_dropdown =
  Components.ClickDropdown.element
    "sidebar-header__dropdown text-lg font-light mr-2" goTo
    ~items:[(Router.CreateRoom None, "plus", T.sidebar_new_chat ())]
    ~button_icon:"ellipsis-vertical" ~button_label:"More"

let space_dropdown space =
  Components.ClickDropdown.element
    "sidebar-item__dropdown mr-2 hidden group-hover:block" goTo
    ~items:
      [(Router.CreateRoom (Some space##roomId), "plus", T.sidebar_new_chat ())]
    ~button_icon:"ellipsis-vertical" ~button_label:"More"

let chat_dropdown _chat =
  Components.ClickDropdown.element
    "sidebar-item__dropdown mr-2 hidden group-hover:block" goTo ~items:[]
    ~button_icon:"ellipsis-vertical" ~button_label:"More"

let room_type room =
  match room##getType () |> Js.Undefined.toOption with
  | Some "m.space" ->
      Matrix.Space
  | Some "org.technostructures.posca.statuses" ->
      Statuses
  | Some "org.technostructures.posca.forum" ->
      Forum
  | Some "org.technostructures.posca.media" ->
      Media
  | _ ->
      Chat

let room_type_info room =
  let open Tea.Html in
  match room_type room with
  | Space ->
      span [] [text "(S) "]
  | Chat ->
      span [] [text "(C) "]
  | Statuses ->
      span [] [text "(S) "]
  | Forum ->
      span [] [text "(F) "]
  | Media ->
      span [] [text "(M) "]

let rec room_view route = function
  | Room room ->
      let open Tea.Html in
      Js.log @@ room_type room ;
      li ~unique:room##roomId
        [ classList
            [ ( "sidebar-item m-0 px-0 py-1 flex align-stretch justify-between \
                 hover:bg-abyss-blue transition duration-500 group"
              , true )
            ; ("bg-plasma-blue/25", equal_to_room room route) ] ]
        [ Router.link
            ~props:
              [ class'
                  "flex-grow flex items-center p-1 whitespace-nowrap \
                   overflow-hidden overflow-ellipsis pl-6" ]
            goTo
            (Room (Id room##roomId, None)) (* XXX *)
            [span [class' "room-name"] [room_type_info room; text room##name]]
        ; chat_dropdown room ]
  | Space (room, children) ->
      let open Tea.Html in
      Js.log @@ room_type room ;
      li ~unique:room##roomId
        [class' "sidebar-item m-0 px-0 py-1"]
        [ div
            [class' "group flex align-stretch justify-between"]
            [ span [class' "room-name p-1"] [text room##name]
            ; space_dropdown room ]
        ; ul
            [class' "ml-4"]
            (children |. Belt.Array.map (room_view route) |> Belt.List.fromArray)
        ]

let room_list_view route model =
  let rooms = Js.Dict.values Matrix.client##store##rooms in
  let tree = build_tree rooms in
  let open Tea.Html in
  (* let chat_view room = *)
  (*   li ~unique:room##roomId *)
  (*     [ class' *)
  (* "sidebar-item m-0 px-0 py-1 flex align-stretch justify-between \ *)
     (*          hover:bg-abyss-blue transition duration-500" ] *)
  (*     [ Router.link *)
  (*         ~props: *)
  (*           [ classList *)
  (* [ ( "flex-grow flex items-center p-1 whitespace-nowrap \ *)
     (*                    overflow-hidden overflow-ellipsis" *)
  (*                 , true ) *)
  (*               ; ("pl-6", true) *)
  (*               ; ("bg-plasma-blue", equal_to_room room route) ] ] *)
  (*         goTo *)
  (*         (Room (Id room##roomId)) (* XXX *) *)
  (*         [span [class' "room-name"] [text room##name]] *)
  (*     ; chat_dropdown room ] *)
  (* in *)
  ul
    [class' "sidebar-list sidebar-group-list"]
    (tree |. Belt.Array.map (room_view route) |> Belt.List.fromArray)

let view route model =
  let open Tea.Html in
  let header =
    div
      [id "sidebar-header"; class' "flex items-center justify-between"]
      [ label
          [id "sidebar-filter-label"; class' "icon-label relative m-2 block"]
          [ Icons.icon
              ~class':"absolute top-1/2 left-2 transform -translate-y-1/2"
              "search"
          ; input'
              [ type' "text"
              ; class'
                  "inline w-48 border-coastal-fog/50 dark:bg-shade-black \
                   dark:text-cardboard-gray text-color-main-text border \
                   rounded-md shadow-none h-12 pl-8 w-full \
                   focus:border-plasma-blue focus-visible:border-plasma-blue \
                   hover:border-plasma-blue outline-none"
              ; id "sidebar-filter-field" (* ; onInput saveObjSearch *) ]
              [text "Filter"] ]
      ; header_dropdown ]
  in
  div
    [ id "sidebar"
    ; classList
        [ ("w-64", model.show_menu)
        ; ("w-0", Bool.not model.show_menu)
        ; ( "p-0 border-r border-coastal-fog/50 shrink-0 overflow-x-hidden \
             overflow-y-auto whitespace-nowrap flex flex-col  duration-500 \
             ease-in-out"
          , true ) ] ]
    (if Auth.is_logged_in () then [header; room_list_view route model] else [])
