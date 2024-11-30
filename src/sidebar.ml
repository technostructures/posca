type room = Room of Matrix.room | Space of Matrix.room * room array

type model =
  { show_menu: bool
  ; rooms: room array
  ; filter_name: string
  ; filter_favorites: bool
  ; filter_direct: bool
  ; filter_space: bool
  ; filter_room: bool
  ; filter_chat: bool
  ; filter_forum: bool
  ; filter_statuses: bool
  ; filter_media: bool }

type msg =
  | SetFilterName of string
  | ToggleFilterFavorites
  | ToggleFilterDirect
  | ToggleFilterSpace
  | ToggleFilterRoom
  | ToggleFilterChat
  | ToggleFilterForum
  | ToggleFilterStatuses
  | ToggleFilterMedia
  | ResetFilters
  | GoTo of Router.route
  | AddRoom of Matrix.room
[@@deriving accessors]

let msg_to_string _msg = "content msg"

let init () =
  let show_menu = if Html.is_mobile () then false else true in
  { show_menu
  ; filter_name= ""
  ; rooms= [||]
  ; filter_favorites= false
  ; filter_direct= false
  ; filter_space= false
  ; filter_room= false
  ; filter_chat= false
  ; filter_forum= false
  ; filter_statuses= false
  ; filter_media= false }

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

let room_list () = Js.Dict.values Matrix.client##store##rooms

let get_rooms () = room_list () |> build_tree

let filter_by_name match_fun rooms =
  let rec filter_room = function
    | Room r ->
        if match_fun r then Some (Room r) else None
    | Space (r, children) -> (
        if match_fun r then Some (Space (r, children))
        else
          let children =
            Belt.Array.keepMap children (fun child -> filter_room child)
          in
          match children with
          | [||] ->
              None
          | filtered_children ->
              Some (Space (r, filtered_children)) )
  in
  Belt.Array.keepMap rooms (fun r -> filter_room r)

module RoomFuse = Fuse.MakeFuse (struct
  type t = Matrix.room
end)

let should_be_displayed model room =
  match room##getType () |> Js.Undefined.toOption with
  | Some "m.space" ->
      model.filter_space
  | _ ->
      model.filter_room

let filter_space_or_room model rooms =
  let rec filter_room = function
    | Room r ->
        if model.filter_room then Some (Room r) else None
    | Space (r, children) -> (
        if model.filter_space then Some (Space (r, children))
        else
          let children =
            Belt.Array.keepMap children (fun child -> filter_room child)
          in
          match children with
          | [||] ->
              None
          | filtered_children ->
              Some (Space (r, filtered_children)) )
  in
  Belt.Array.keepMap rooms (fun r -> filter_room r)

let make_space_tree rooms =
  let rec filter_room = function
    | Room r ->
        None
    | Space (r, children) ->
        let filtered_children = Belt.Array.keepMap children filter_room in
        Some (Space (r, filtered_children))
  in
  Belt.Array.keepMap rooms filter_room

let rec remove_spaces rooms =
  Belt.Array.reduce rooms [||] (fun acc room ->
      match room with
      | Room r ->
          Belt.Array.concat acc [|Room r|]
      | Space (r, children) ->
          Belt.Array.concat acc (remove_spaces children) )

let filter_space_or_room model rooms =
  match (model.filter_space, model.filter_room) with
  | true, true ->
      rooms
  | false, false ->
      rooms
  | true, false ->
      make_space_tree rooms
  | false, true ->
      remove_spaces rooms

let is_direct room =
  match Matrix.client##getAccountData "m.direct" |> Js.Undefined.toOption with
  | None ->
      false
  | Some direct_data_event ->
      let direct_data_content = direct_data_event##getContent () in
      (* dirty hack because we have event_content = string Js.Dict.t but here it is a string array Js.Dict.t *)
      direct_data_content |> Obj.magic |> Js.Dict.values
      |> Belt.Array.concatMany
      |. Belt.Array.some (fun room_id -> room_id = room##roomId)

type tag = {order: float Js.Undefined.t}

type tag_data_content = {tags: tag Js.Dict.t}

let is_favorite room =
  match room##getAccountData "m.tag" |> Js.Undefined.toOption with
  | None ->
      false
  | Some tag_data_event ->
      (* dirty hack because we have event_content = string Js.Dict.t but here it is a {tags: {order: order}} Js.Dict.t *)
      let tag_data_content : tag_data_content =
        tag_data_event##getContent () |> Obj.magic
      in
      if
        Js.Dict.keys tag_data_content.tags
        |. Belt.Array.some (fun tag_name -> tag_name = "m.favourite")
      then true
      else false

let remove_not_direct rooms =
  let rec filter_room = function
    | Room r ->
        if is_direct r then Some (Room r) else None
    | Space (r, children) -> (
        let children =
          Belt.Array.keepMap children (fun child -> filter_room child)
        in
        match children with
        | [||] ->
            None
        | filtered_children ->
            Some (Space (r, filtered_children)) )
  in
  Belt.Array.keepMap rooms (fun r -> filter_room r)

let remove_direct rooms =
  let rec filter_room = function
    | Room r ->
        if not (is_direct r) then Some (Room r) else None
    | Space (r, children) -> (
        let children =
          Belt.Array.keepMap children (fun child -> filter_room child)
        in
        match children with
        | [||] ->
            None
        | filtered_children ->
            Some (Space (r, filtered_children)) )
  in
  Belt.Array.keepMap rooms (fun r -> filter_room r)

let remove_not_favorite rooms =
  let rec filter_room = function
    | Room r ->
        if is_favorite r then Some (Room r) else None
    | Space (r, children) -> (
        let children =
          Belt.Array.keepMap children (fun child -> filter_room child)
        in
        match children with
        | [||] ->
            None
        | filtered_children ->
            Some (Space (r, filtered_children)) )
  in
  Belt.Array.keepMap rooms (fun r -> filter_room r)

(* let maybe_filter_space model rooms = *)
(*   if (not model.filter_space) && not (model.filter_room && model.filter_direct) *)
(*   then remove_spaces rooms *)
(*   else rooms *)
(**)
(* let maybe_filter_room model rooms = *)
(*   if (not model.filter_room) && not (model.filter_space && model.filter_direct) *)
(*   then remove_not_direct rooms *)
(*   else rooms *)
(**)
(* let maybe_filter_direct model rooms = *)
(*   if (not model.filter_direct) && not (model.filter_space && model.filter_room) *)
(*   then remove_direct rooms *)
(*   else rooms *)

let maybe_filter_space model rooms =
  if
    model.filter_space
    || not (model.filter_room || model.filter_direct || model.filter_favorites)
  then rooms
  else remove_spaces rooms

let maybe_filter_room model rooms =
  if
    model.filter_room
    || (not (model.filter_space || model.filter_direct))
    || (model.filter_favorites && not model.filter_direct)
  then rooms
  else remove_not_direct rooms

let maybe_filter_direct model rooms =
  if
    model.filter_direct
    || (not (model.filter_space || model.filter_room))
    || (model.filter_favorites && not model.filter_room)
  then rooms
  else remove_direct rooms

let maybe_filter_favorite model rooms =
  if model.filter_favorites then remove_not_favorite rooms else rooms

(* let apply_filters model rooms = filter_by_name (should_be_displayed model) rooms *)
let apply_filters model rooms =
  (* filter_space_or_room model rooms *)
  if
    model.filter_space
    && not (model.filter_room || model.filter_direct || model.filter_favorites)
  then make_space_tree rooms
  else
    rooms |> maybe_filter_space model |> maybe_filter_room model
    |> maybe_filter_direct model
    |> maybe_filter_favorite model

let update model = function
  | SetFilterName "" ->
      let rooms = get_rooms () in
      ({model with filter_name= ""; rooms}, Tea.Cmd.none)
  | SetFilterName filter_name ->
      let fuse_options =
        { RoomFuse.includeScore= true
        ; threshold= 0.4
        ; useExtendedSearch= true
        ; keys= [|{name= "name"; getFn= (fun room -> room##name)}|] }
      in
      let fuse = RoomFuse.create (room_list ()) fuse_options in
      let fuse_results = RoomFuse.search fuse filter_name in
      let match_fun room =
        Js.Array.some fuse_results ~f:(fun result ->
            result.RoomFuse.item##roomId = room##roomId )
      in
      let rooms = get_rooms () |> filter_by_name match_fun in
      ({model with filter_name; rooms}, Tea.Cmd.none)
  | AddRoom _ ->
      let rooms = get_rooms () in
      ({model with rooms}, Tea.Cmd.none)
  | ToggleFilterFavorites ->
      let model = {model with filter_favorites= not model.filter_favorites} in
      let rooms = get_rooms () |> apply_filters model in
      ({model with rooms}, Tea.Cmd.none)
  | ToggleFilterDirect ->
      let filter_direct = not model.filter_direct in
      (* let filter_space = not filter_direct in *)
      (* let filter_room = true in *)
      (* let model = {model with filter_direct; filter_space; filter_room} in *)
      let model = {model with filter_direct} in
      let rooms = get_rooms () |> apply_filters model in
      ({model with rooms}, Tea.Cmd.none)
  | ToggleFilterSpace ->
      let model = {model with filter_space= not model.filter_space} in
      let rooms = get_rooms () |> apply_filters model in
      ({model with rooms}, Tea.Cmd.none)
  | ToggleFilterRoom ->
      let model = {model with filter_room= not model.filter_room} in
      let rooms = get_rooms () |> apply_filters model in
      ({model with rooms}, Tea.Cmd.none)
  | ToggleFilterChat ->
      let model = {model with filter_chat= not model.filter_chat} in
      let rooms = get_rooms () |> apply_filters model in
      ({model with rooms}, Tea.Cmd.none)
  | ToggleFilterForum ->
      let model = {model with filter_forum= not model.filter_forum} in
      let rooms = get_rooms () |> apply_filters model in
      ({model with rooms}, Tea.Cmd.none)
  | ToggleFilterStatuses ->
      let model = {model with filter_statuses= not model.filter_statuses} in
      let rooms = get_rooms () |> apply_filters model in
      ({model with rooms}, Tea.Cmd.none)
  | ToggleFilterMedia ->
      let model = {model with filter_media= not model.filter_media} in
      let rooms = get_rooms () |> apply_filters model in
      ({model with rooms}, Tea.Cmd.none)
  | ResetFilters ->
      ( { model with
          filter_name= ""
        ; filter_favorites= false
        ; filter_direct= false
        ; filter_space= false
        ; filter_chat= false
        ; filter_forum= false
        ; filter_statuses= false
        ; filter_media= false }
      , Tea.Cmd.none )
  | GoTo _ ->
      (model, Tea.Cmd.none)

let equal_to_option value = function None -> false | Some v -> v = value

let room_aliases room =
  match room##getCanonicalAlias () |> Js.Nullable.toOption with
  | None ->
      room##getAltAliases ()
  | Some alias ->
      Js.Array.concat (room##getAltAliases ()) ~other:[|alias|]

let equal_to_room room (route : Router.route) =
  match route with
  | Room (Id room_id, _) ->
      room_id = room##roomId
  | Room (Alias room_alias, _) ->
      Js.Array.some (room_aliases room) ~f:(fun a -> a = room_alias)
  | _ ->
      false

let header_dropdown () =
  if Auth.is_logged_in () && not (Auth.is_guest ()) then
    Components.ClickDropdown.element "sidebar-header__dropdown mr-2 font-light"
      ~items:
        [ Components.button_link
            ~route:(goTo, Router.CreateRoom (Chat, None))
            ~icon:"plus" "New room"
        ; Components.button_link
            ~route:(goTo, Router.CreateRoom (Space, None))
            ~icon:"plus" "New space" ]
      ~button_icon:"ellipsis-vertical" ~button_label:"More"
  else Tea.Html.noNode

let space_dropdown space =
  if Auth.is_logged_in () && not (Auth.is_guest ()) then
    Components.ClickDropdown.element
      "sidebar-item__dropdown mr-2 hidden pl-3 group-hover:block"
      ~items:
        [ Components.button_link
            ~route:(goTo, Router.CreateRoom (Chat, Some space##roomId))
            ~icon:"plus" "New room"
        ; Components.button_link
            ~route:(goTo, Router.CreateRoom (Space, Some space##roomId))
            ~icon:"plus" "New subspace" ]
      ~button_icon:"ellipsis-vertical" ~button_label:"More"
  else Tea.Html.noNode

let chat_dropdown _chat =
  if Auth.is_logged_in () && not (Auth.is_guest ()) then
    Components.ClickDropdown.element
      "sidebar-item__dropdown mr-2 hidden pl-3 group-hover:block" ~items:[]
      ~button_icon:"ellipsis-vertical" ~button_label:"More"
  else Tea.Html.noNode

let room_type_gradient_from room =
  match Matrix.room_type room with
  | Space ->
      "from-room-space"
  | Chat ->
      "from-room-chat"
  | Statuses ->
      "from-room-statuses"
  | Forum ->
      "from-room-forum"
  | Media ->
      "from-room-media"

let room_type_border_left room =
  match Matrix.room_type room with
  | Space ->
      "border-l-room-space"
  | Chat ->
      "border-l-room-chat"
  | Statuses ->
      "border-l-room-statuses"
  | Forum ->
      "border-l-room-forum"
  | Media ->
      "border-l-room-media"

let avatar_view room =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  (* rounded-full h-8 w-8 *)
  let shape_outer, shape_between, shape_inner =
    if room##getType () |> Js.Undefined.toOption = Some "m.space" then
      ("rounded-sm h-8 w-8", "", "")
    else if is_direct room then
      ( "rotate-45 h-6 w-6 rounded-sm"
      , "top-1/2 -translate-y-1/2 left-1/2 -translate-x-1/2 relative h-8 w-8"
      , "-rotate-45" )
    else ("rounded-full h-8 w-8", "", "")
  in
  let homeserver_url = Matrix.client##getHomeserverUrl () in
  match
    room##getAvatarUrl homeserver_url 100 100 "scale" |> Js.Nullable.toOption
  with
  | Some url ->
      div
        [ class'
            ( "mr-2 inline-block border-[1px] overflow-hidden \
               border-cardboard-gray/50 " ^ shape_outer ) ]
        [ div
            [class' shape_between]
            [img [class' ("" ^ shape_inner); src url] []] ]
  | None ->
      let avatar_letter = room##name |. Js.String.slice ~start:0 ~end_:1 in
      div
        [ class'
            ( "mr-2 inline-block border-[1px] border-cardboard-gray/50 flex \
               shrink-0 justify-center items-center bg-dominant-soft-dark "
            ^ shape_outer ) ]
        [div [class' shape_inner] [text avatar_letter]]

(* TODO: avatar for direct rooms *)

let rec room_view route = function
  | Room room ->
      let open Tea.Html in
      let open Tea.Html.Attributes in
      li ~unique:room##roomId
        [ classList
            [ ( "sidebar-item group relative m-0 flex max-h-10 items-center \
                 justify-between border-l-4 overflow-hidden \
                 border-y-[transparent] px-0 transition duration-100 \
                 hover:bg-contrast-dark/10 " ^ room_type_border_left room
              , true )
            ; ("border-y-4", not @@ equal_to_room room route)
            ; ( "to-transparentbg-gradient-to-r to-transparent border-y-0 \
                 bg-gradient-to-r transition duration-300 after:absolute \
                 after:right-0 after:z-50 after:h-12 after:w-1 \
                 after:border-y-[4px] after:border-r-[4px] \
                 after:border-y-contrast-dark after:border-r-[transparent] \
                 after:bg-dominant-dark "
                ^ room_type_gradient_from room
              , equal_to_room room route ) ] ]
        [ Router.link
            ~props:
              [ class'
                  "my-1 flex flex-grow items-center overflow-ellipsis \
                   whitespace-nowrap p-1 pl-6" ]
            goTo
            (Room (Id room##roomId, None)) (* XXX *)
            [ avatar_view room
            ; div [class' "room-name overflow-hidden"] [text room##name] ]
          (* ; chat_dropdown room ] *) ]
  | Space (room, children) ->
      let open Tea.Html in
      let open Tea.Html.Attributes in
      li ~unique:room##roomId
        [class' "sidebar-item m-0 border-l-2 border-[transparent] px-0"]
        [ div
            [ class'
                "align-stretch group m-1 ml-1  flex justify-between rounded \
                 p-1 font-bold text-contrast-dark" ]
            [ div
                [class' "flex flex-row overflow-hidden"]
                [ avatar_view room
                ; span [class' "room-name shrink p-1"] [text room##name] ]
            ; space_dropdown room ]
          (* Old design *)
          (* [class' "bg-bleu-metal sidebar-item align-stretch m-0 justify-between rounded-lg px-0"] *)
          (* [ span [class' "room-name bg-bleu-gris block rounded-t-lg"] [text room##name] *)
        ; ul
            [class' "ml-1"]
            (children |. Belt.Array.map (room_view route) |> Belt.List.fromArray)
        ]

let room_list_view route model =
  let tree = model.rooms in
  let open Tea.Html in
  let open Tea.Html.Attributes in
  (* let chat_view room = *)
  (*   li ~unique:room##roomId *)
  (*     [ class' *)
  (* "sidebar-item align-stretch \ *) (* m-0 flex justify-between px-0
     py-1          transition duration-500 hover:bg-contrast-dark/10" ] *)
  (*     [ Router.link *)
  (*         ~props: *)
  (*           [ classList *)
  (* [ ( "\ *) (* flex flex-grow items-center overflow-hidden
     overflow-ellipsis                    whitespace-nowrap p-1" *)
  (*                 , true ) *)
  (*               ; ("pl-6", true) *)
  (*               ; ("bg-contrast-dark/50", equal_to_room room route) ] ] *)
  (*         goTo *)
  (*         (Room (Id room##roomId)) (* XXX *) *)
  (*         [span [class' "room-name"] [text room##name]] *)
  (*     ; chat_dropdown room ] *)
  (* in *)
  ul
    [ id "sidebar-list"
    ; class' "sidebar-list sidebar-group-list min-h-full overflow-auto pt-24" ]
    (tree |. Belt.Array.map (room_view route) |> Belt.List.fromArray)

let view route model =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let header =
    let filter_name_field =
      label
        [ id "sidebar-filter-label"
        ; class' "icon-label relative m-2 block w-full" ]
        [ Icons.icon
            ~class':"absolute left-2 top-1/2 h-5 w-5 -translate-y-1/2 transform"
            "search"
        ; input'
            [ type' "text"
            ; class'
                "text-color-main-text inline h-8 w-full rounded-full pl-8 \
                 shadow-none outline-none hover:border-contrast-dark/50 \
                 focus:border-contrast-dark/50 \
                 focus-visible:border-contrast-dark/50 \
                 dark:bg-dominant-soft-dark dark:text-cardboard-gray md:w-48"
            ; id "sidebar-filter-field"
            ; Tea.Html.Events.onInput setFilterName ]
            [text "Filter"] ]
    in
    let filter_checkbox label' ~icon ?(classes = "") checked' msg =
      let icon_classes =
        if checked' then
          "inline-block cursor-pointer !w-8 !h-8 mx-1 fill-cardboard-gray"
        else "inline-block cursor-pointer !w-8 !h-8 mx-1 fill-none"
      in
      label
        [title label']
        (* ; class' ("w-5 " ^ classes)] *)
        [ input'
            [ type' "checkbox"
            ; name label'
            ; title label'
            ; value label'
            ; class' "sr-only"
            ; checked checked'
            ; Tea.Html.Events.onChange (fun _ -> msg) ]
            []
        ; Icons.icon ~class':icon_classes icon ]
    in
    div
      [ id "sidebar-header"
      ; classList
          [ ("z-10 w-full bg-dominant-dark md:w-[15rem]", model.show_menu)
          ; ("w-0 truncate", Bool.not model.show_menu)
          ; ("absolute", true) ] ]
      [ div
          [class' "flex h-12 items-center justify-between duration-500"]
          [filter_name_field; header_dropdown ()]
      ; div
          [class' "flex"]
          [ filter_checkbox "Filter spaces" ~icon:"filter-space"
              model.filter_space toggleFilterSpace
          ; filter_checkbox "Filter rooms" ~icon:"filter-room" model.filter_room
              toggleFilterRoom
          ; filter_checkbox "Filter direct" ~icon:"filter-direct"
              model.filter_direct toggleFilterDirect
          ; filter_checkbox "Filter favorites" ~icon:"filter-favourite"
              model.filter_favorites toggleFilterFavorites
            (* ; filter_checkbox "Filter chats" ~classes:"bg-room-chat" *)
            (*     model.filter_chat *)
            (* ; filter_checkbox "Filter forums" ~classes:"bg-room-forum" *)
            (*     model.filter_forum *)
            (* ; filter_checkbox "Filter statuses" ~classes:"bg-room-statuses" *)
            (*     model.filter_statuses *)
            (* ; filter_checkbox "Filter media" ~classes:"bg-room-media" *)
            (*     model.filter_media ] *) ] ]
  in
  div
    [ id "sidebar"
    ; classList
        [ ("w-full md:w-64", model.show_menu)
        ; ("z-10 w-0", Bool.not model.show_menu)
        ; ( "relative flex shrink-0 scroll-px-1 flex-col overflow-hidden \
             whitespace-nowrap p-0 duration-500 ease-in-out after:absolute \
             after:right-[10px] after:top-0 after:h-full after:min-h-full \
             after:overflow-auto after:border-l-[4px] \
             after:border-contrast-dark"
          , true ) ] ]
    (if Auth.is_logged_in () then [header; room_list_view route model] else [])
