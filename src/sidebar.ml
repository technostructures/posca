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
  | Room (Id room_id) ->
      room_id = room##roomId
  | Room (Alias room_alias) ->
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
  let parent_states = Matrix.SpaceParentState.get room_state "m.space.parent" in
  (* Js.log parent_states; *)
  Belt.Array.map parent_states (fun state -> state##getStateKey ())

type rooms = Room of Matrix.room | Space of Matrix.room * rooms array

let rec make_tree room other_rooms =
  match room##getType () |> Js.Undefined.toOption with
  | Some "m.space" ->
      let children =
        Belt.Array.keep other_rooms (fun other ->
            Belt.Array.some (get_parents other) (fun other_parent ->
                other_parent = room##roomId ) )
      in
      Space
        ( room
        , Belt.Array.map children (fun child -> make_tree child other_rooms) )
  | _ ->
      Room room

let build_tree rooms =
  Js.log "build" ;
  let rest, first_level =
    Belt.Array.partition rooms (fun room ->
        let parents = get_parents room in
        (* Js.log parents; *)
        Belt.Array.some parents (fun parent ->
            Belt.Array.some rooms (fun room2 -> room2##roomId = parent) ) )
  in
  Js.log first_level ;
  Js.log rest ;
  Belt.Array.map first_level (fun room -> make_tree room rest)

let header_dropdown =
  Components.ClickDropdown.element
    "sidebar-header__dropdown text-lg font-light mr-2" goTo
    ~items:[(Router.CreateRoom None, "plus", T.sidebar_new_chat ())]
    ~button_icon:"ellipsis-vertical" ~button_label:"More"

let chat_dropdown _chat =
  Components.ClickDropdown.element "sidebar-item__dropdown mr-2" goTo ~items:[]
    ~button_icon:"ellipsis-vertical" ~button_label:"More"

let outside_groups_dropdown =
  Components.ClickDropdown.element "sidebar-item__dropdown mr-2" goTo ~items:[]
    ~button_icon:"ellipsis-vertical" ~button_label:"More"

let rec room_view route = function
  | Room room ->
      let open Tea.Html in
      li ~unique:room##roomId
        [ class'
            "sidebar-item m-0 px-0 py-1 flex align-stretch justify-between \
             hover:bg-abyss-blue transition duration-500" ]
        [ Router.link
            ~props:
              [ classList
                  [ ( "flex-grow flex items-center p-1 whitespace-nowrap \
                       overflow-hidden overflow-ellipsis"
                    , true )
                  ; ("pl-6", true)
                  ; ("active", equal_to_room room route) ] ]
            goTo
            (Room (Id room##roomId)) (* XXX *)
            [span [class' "room-name"] [text room##name]]
        ; chat_dropdown room ]
  | Space (room, children) ->
      let open Tea.Html in
      li ~unique:room##roomId
        [class' "sidebar-item m-0 px-0 py-1 align-stretch justify-between"]
        [ span [class' "room-name"] [text room##name]
        ; ul []
            (children |. Belt.Array.map (room_view route) |> Belt.List.fromArray)
        ]

let room_list_view route model =
  (* let () = Js.log !(model.matrix_client) in *)
  let rooms = Js.Dict.values Matrix.client##store##rooms in
  (* Js.log rooms ; *)
  let tree = build_tree rooms in
  (* Js.log tree ; *)
  let open Tea.Html in
  let chat_view room =
    (* let () = Js.log room in *)
    (* let () = Js.log !(model.matrix_client) in *)
    li ~unique:room##roomId
      [ class'
          "sidebar-item m-0 px-0 py-1 flex align-stretch justify-between \
           hover:bg-abyss-blue transition duration-500" ]
      [ Router.link
          ~props:
            [ classList
                [ ( "flex-grow flex items-center p-1 whitespace-nowrap \
                     overflow-hidden overflow-ellipsis"
                  , true )
                ; ("pl-6", true)
                ; ("active", equal_to_room room route) ] ]
          goTo
          (Room (Id room##roomId)) (* XXX *)
          [span [class' "room-name"] [text room##name]]
      ; chat_dropdown room ]
  in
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
             whitespace-nowrap flex flex-col  duration-500 ease-in-out"
          , true ) ] ]
    (if Auth.is_logged_in () then [header; room_list_view route model] else [])
