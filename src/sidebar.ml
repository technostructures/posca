type room = Room of Matrix.room | Space of Matrix.room * room array

type sort_order = Alphabetical | Recent

type model =
  { show_menu: bool
  ; rooms: room array
  ; sort_order: sort_order
  ; focus_space: Matrix.room option
  ; filter_name: string
  ; filter_favorites: bool
  ; filter_direct: bool
  ; filter_space: bool
  ; filter_room: bool
  ; filter_chat: bool
  ; filter_forum: bool
  ; filter_microblogging: bool
  ; filter_media: bool
  ; filter_invitations: bool }

type msg =
  | ToggleMenu
  | SetFilterName of string
  | ToggleOrder
  | FocusSpace of Matrix.room option
  | ToggleFilterFavorites
  | ToggleFilterDirect
  | ToggleFilterSpace
  | ToggleFilterRoom
  | ToggleFilterChat
  | ToggleFilterForum
  | ToggleFilterMicroblogging
  | ToggleFilterMedia
  | ToggleFilterInvitations
  | ResetFilters
  | ResetFilterName
  | GoTo of Router.route
  | AddRoom of Matrix.room
  | DeleteRoom of Matrix.room_id
  | GotEvent of
      Matrix.matrix_event
      * Matrix.room Js.Nullable.t
      * bool Js.Undefined.t
      * bool
      * Matrix_sdk.Client.room_timeline_data
[@@deriving accessors]

let msg_to_string _msg = "content msg"

let init () =
  { show_menu= false
  ; rooms= [||]
  ; sort_order= Recent
  ; focus_space= None
  ; filter_name= ""
  ; filter_favorites= false
  ; filter_direct= false
  ; filter_space= false
  ; filter_room= false
  ; filter_chat= false
  ; filter_forum= false
  ; filter_microblogging= false
  ; filter_media= false
  ; filter_invitations= false }

let get_parents room =
  let room_state = room##currentState in
  let parent_states =
    Matrix_event.SpaceParentState.get_state_events room_state "m.space.parent"
  in
  Belt.Array.map parent_states (fun state -> state##getStateKey ())

let get_children room =
  let room_state = room##currentState in
  let child_states =
    Matrix_event.SpaceChildState.get_state_events room_state "m.space.child"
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

let room_list () = Js.Dict.values Matrix.Client.client##store##rooms

let get_rooms () = room_list () |> build_tree

let filter_tree match_fun rooms =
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

let filter_name name rooms =
  let fuse_options =
    { RoomFuse.includeScore= true
    ; ignoreDiacritics= true
    ; threshold= 0.4
    ; useExtendedSearch= true
    ; keys= [|{name= "name"; getFn= (fun room -> room##name)}|] }
  in
  let fuse = RoomFuse.create (room_list ()) fuse_options in
  let fuse_results = RoomFuse.search fuse name in
  let match_fun room =
    Js.Array.some fuse_results ~f:(fun result ->
        result.RoomFuse.item##roomId = room##roomId )
  in
  filter_tree match_fun rooms

let make_space_tree rooms =
  let rec filter_room = function
    | Room _r ->
        None
    | Space (r, children) ->
        let filtered_children = Belt.Array.keepMap children filter_room in
        Some (Space (r, filtered_children))
  in
  Belt.Array.keepMap rooms filter_room

let rec remove_spaces ?(acc = [||]) rooms =
  Belt.Array.reduce rooms acc (fun acc room ->
      match room with
      | Room r ->
          if
            Belt.Array.some acc (function
              | Space _ ->
                  false
              | Room existing_room ->
                  existing_room##roomId = r##roomId )
          then acc
          else Belt.Array.concat acc [|Room r|]
      | Space (_r, children) ->
          remove_spaces ~acc children )

let is_direct room =
  match
    Matrix.Client.client##getAccountData "m.direct" |> Js.Undefined.toOption
  with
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

let remove_not_direct rooms = filter_tree is_direct rooms

let remove_direct rooms = filter_tree (fun r -> not (is_direct r)) rooms

let remove_not_favorite rooms = filter_tree is_favorite rooms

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

let maybe_filter_name model rooms =
  match model.filter_name with "" -> rooms | name -> filter_name name rooms

let focus_space space rooms =
  let rec filter_room = function
    | Room _r ->
        None
    | Space (r, children) -> (
        if r##roomId = space##roomId then Some (Space (r, children))
        else
          match Belt.Array.keepMap children filter_room with
          | [|s|] ->
              Some s
          | _ ->
              None )
  in
  match Belt.Array.keepMap rooms (fun r -> filter_room r) with
  | [|Space (_, children)|] ->
      children
  | _ ->
      [||]

let maybe_focus_space model rooms =
  match model.focus_space with
  | None ->
      rooms
  | Some room ->
      focus_space room rooms

external array_sort : ('a -> 'a -> int) -> 'a array = "toSorted"
[@@mel.send.pipe: 'a array]

external array_sort_in_place : ('a -> 'a -> int) -> unit = "sort"
[@@mel.send.pipe: 'a array]

let sort ~with_space_first_child cmp rooms =
  let rec compare room1 room2 = cmp (get_room room1) (get_room room2)
  and get_room = function
    | Room room ->
        room
    | Space (space, children) when with_space_first_child -> (
      match Belt.Array.get children 0 with
      | Some (Room first_child) ->
          first_child
      | Some (Space _ as space) ->
          get_room space
      | None ->
          space )
    | Space (space, _children) ->
        space
  and sort_tree = function
    | Room room ->
        Room room
    | Space (space, children) ->
        let sorted_children =
          Belt.Array.map children sort_tree |> array_sort compare
        in
        Space (space, sorted_children)
  in
  Belt.Array.map rooms sort_tree |> array_sort compare

external string_compare : string -> string -> int = "localeCompare" [@@mel.send]

let sort_alphabetical rooms =
  let cmp room1 room2 = string_compare room1##name room2##name in
  sort ~with_space_first_child:false cmp rooms

external max : float array -> float = "max"
[@@mel.scope "Math"] [@@mel.variadic]

(* inspired by https://github.com/element-hq/element-web/blob/9cc5564d500b3fe72752b5cf71ba0e43770e9e42/src/stores/room-list/algorithms/tag-sorting/RecentAlgorithm.ts *)

let member_event_changes_membership event =
  let content = Matrix_event.MemberEvent.get_content event in
  let prev_content = Matrix_event.MemberEvent.get_prev_content event in
  content##membership <> prev_content##membership

let event_bumps_room event =
  if event##getSender () = Matrix.Client.client##getSafeUserId () then
    event##getType () <> "m.room.member"
    || member_event_changes_membership event
  else Matrix.event_triggers_unread_count event

external max_int : float = "MAX_SAFE_INTEGER" [@@mel.scope "Number"]

let room_last_timestamp room =
  let main_timeline_ts =
    (* TODO: handle invited but not joined rooms *)
    let main_timeline = room##timeline in
    let default =
      match Belt.Array.get main_timeline 0 with
      | Some event ->
          event##getTs ()
      | None ->
          max_int
    in
    Belt.Array.reverse main_timeline
    |. Belt.Array.getBy (fun event -> event_bumps_room event)
    |. Belt.Option.map (fun event ->
           (* Js.log event ; *)
           event##getTs () )
    |. Belt.Option.getWithDefault default
  in
  let thread_timelines_tss =
    room##getThreads ()
    |. Belt.Array.map (fun thread ->
           thread##replyToEvent |> Js.Undefined.toOption
           |. Belt.Option.flatMap Js.Nullable.toOption
           |> Belt.Option.orElse (thread##rootEvent |> Js.Undefined.toOption)
           |. Belt.Option.map (fun event -> event##getTs ())
           |. Belt.Option.getWithDefault 0.0 )
  in
  max (Belt.Array.concat [|main_timeline_ts|] thread_timelines_tss)

let sort_recent rooms =
  let timestamp_cache = Js.Dict.empty () in
  let cmp room1 room2 =
    let room1_last_timestamp =
      match Js.Dict.get timestamp_cache room1##roomId with
      | Some timestamp ->
          timestamp
      | None ->
          room_last_timestamp room1
    in
    let room2_last_timestamp =
      match Js.Dict.get timestamp_cache room2##roomId with
      | Some timestamp ->
          timestamp
      | None ->
          room_last_timestamp room2
    in
    Js.Dict.set timestamp_cache room1##roomId room1_last_timestamp ;
    Js.Dict.set timestamp_cache room2##roomId room2_last_timestamp ;
    (* Js.log @@ "comparing " ^ room1##name ^ " (" *)
    (* ^ [%raw {| new Date(room1_last_timestamp) |}] *)
    (* ^ ") with " *)
    (* ^ room2##name ^ " (" *)
    (* ^ [%raw {| new Date(room2_last_timestamp) |}] *)
    (* (* ^ ")" ; *) *)
    (* ^ string_of_float (room2_last_timestamp -. room1_last_timestamp) ; *)
    Float.compare room2_last_timestamp room1_last_timestamp
  in
  sort ~with_space_first_child:true cmp rooms

let order model rooms =
  match model.sort_order with
  | Alphabetical ->
      sort_alphabetical rooms
  | Recent ->
      sort_recent rooms

let is_invited room =
  match
    room##getMember
      (Js.Nullable.return (Matrix.Client.client##getSafeUserId ()))
    |> Js.Undefined.toOption
  with
  | Some member ->
      member##membership = "invite"
  | None ->
      false

let is_invited_to_any_room rooms =
  let rec check_invites = function
    | Room room ->
        is_invited room
    | Space (room, children) ->
        is_invited room || Belt.Array.some children check_invites
  in
  Belt.Array.some rooms check_invites

let apply_filters model rooms =
  if model.filter_invitations then filter_tree is_invited rooms |> order model
  else if
    model.filter_space
    && not (model.filter_room || model.filter_direct || model.filter_favorites)
  then
    rooms |> maybe_focus_space model |> make_space_tree
    |> maybe_filter_name model |> order model
  else
    rooms |> maybe_focus_space model |> maybe_filter_space model
    |> maybe_filter_room model |> maybe_filter_direct model
    |> maybe_filter_favorite model
    |> maybe_filter_name model |> order model

let reset_filters model =
  { model with
    filter_favorites= false
  ; filter_direct= false
  ; filter_space= false
  ; filter_chat= false
  ; filter_forum= false
  ; filter_microblogging= false
  ; filter_media= false
  ; filter_room= false
  ; filter_invitations= false }

let reset_filter_name model = {model with filter_name= ""}

let update model = function
  | ToggleMenu ->
      ({model with show_menu= not model.show_menu}, Tea.Cmd.none)
  | SetFilterName filter_name ->
      let model = {model with filter_name} in
      let rooms = get_rooms () |> apply_filters model in
      ({model with rooms}, Tea.Cmd.none)
  | AddRoom _ ->
      let rooms = get_rooms () |> apply_filters model in
      let show_menu =
        match (Array.length rooms, Html.is_mobile ()) with
        | 1, false ->
            true
        | _, _ ->
            model.show_menu
      in
      ({model with rooms; show_menu}, Tea.Cmd.none)
  | DeleteRoom _ ->
      let rooms = get_rooms () |> apply_filters model in
      ({model with rooms}, Tea.Cmd.none)
  | GotEvent (event, _nullable_room, _to_start_of_timeline, _removed, _data) ->
      let rooms =
        if event_bumps_room event then get_rooms () |> apply_filters model
        else model.rooms
      in
      ({model with rooms}, Tea.Cmd.none)
  | ToggleOrder ->
      let sort_order =
        match model.sort_order with
        | Alphabetical ->
            Recent
        | Recent ->
            Alphabetical
      in
      let model = {model with sort_order} in
      let rooms = get_rooms () |> apply_filters model in
      ({model with rooms}, Tea.Cmd.none)
  | FocusSpace maybe_room ->
      let model = {model with focus_space= maybe_room} in
      let rooms = get_rooms () |> apply_filters model in
      ({model with rooms}, Tea.Cmd.none)
  | ToggleFilterFavorites ->
      let model = {model with filter_favorites= not model.filter_favorites} in
      let rooms = get_rooms () |> apply_filters model in
      ({model with rooms}, Tea.Cmd.none)
  | ToggleFilterDirect ->
      let model = {model with filter_direct= not model.filter_direct} in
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
  | ToggleFilterMicroblogging ->
      let model =
        {model with filter_microblogging= not model.filter_microblogging}
      in
      let rooms = get_rooms () |> apply_filters model in
      ({model with rooms}, Tea.Cmd.none)
  | ToggleFilterMedia ->
      let model = {model with filter_media= not model.filter_media} in
      let rooms = get_rooms () |> apply_filters model in
      ({model with rooms}, Tea.Cmd.none)
  | ToggleFilterInvitations ->
      let model =
        {model with filter_invitations= not model.filter_invitations}
      in
      let rooms = get_rooms () |> apply_filters model in
      ({model with rooms}, Tea.Cmd.none)
  | ResetFilters ->
      let updated_model = reset_filters model in
      let rooms = get_rooms () |> apply_filters updated_model in
      ({updated_model with rooms}, Tea.Cmd.none)
  | ResetFilterName ->
      let updated_model = reset_filter_name model in
      let rooms = get_rooms () |> apply_filters updated_model in
      ({updated_model with rooms}, Tea.Cmd.none)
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
    Components.ClickDropdown.element "sidebar-item__dropdown"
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
      "sidebar-item__dropdown mr-2 hidden group-hover:block" ~items:[]
      ~button_icon:"ellipsis-vertical" ~button_label:"More"
  else Tea.Html.noNode

let room_type_gradient_from room =
  match Matrix.room_type room with
  | Space ->
      "from-room-space-light dark:from-room-space-dark"
  | Chat ->
      "from-room-chat-light dark:from-room-chat-dark"
  | Microblogging ->
      "from-room-microblogging-light dark:from-room-microblogging-dark"
  | Forum ->
      "from-room-forum-light dark:from-room-forum-dark"
  | Media ->
      "from-room-media-light dark:from-room-media-dark"

let room_type_border_left room =
  match Matrix.room_type room with
  | Space ->
      "border-l-room-space-light dark:border-l-room-space-dark"
  | Chat ->
      "border-l-room-chat-light dark:border-l-room-chat-dark"
  | Microblogging ->
      "border-l-room-microblogging-light dark:border-l-room-microblogging-dark"
  | Forum ->
      "border-l-room-forum-light dark:border-l-room-forum-dark"
  | Media ->
      "border-l-room-media-light dark:border-l-room-media-dark"

let avatar_view ?(on_hover_hide = false) room =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  (* rounded-full h-8 w-8 *)
  let shape_outer, shape_between, shape_inner =
    if room##getType () |> Js.Undefined.toOption = Some "m.space" then
      let on_hover_classes =
        if on_hover_hide then "group-hover:hidden" else ""
      in
      ("h-8 w-8 rounded-xs " ^ on_hover_classes, "", "")
    else if is_direct room then
      ( "mr-3 ml-1 h-6 w-6 rotate-45 rounded-xs"
      , "relative top-1/2 left-1/2 h-8 w-8 -translate-x-1/2 -translate-y-1/2"
      , "-rotate-45" )
    else ("h-8 w-8 rounded-full", "", "")
  in
  let homeserver_url = Matrix.Client.client##getHomeserverUrl () in
  match
    room##getAvatarUrl homeserver_url 100 100 "scale" |> Js.Nullable.toOption
  with
  | Some url ->
      div
        [ class'
            ( "mr-2 inline-block overflow-hidden border \
               border-neutral-soft-dark dark:border-neutral-soft-light/50 "
            ^ shape_outer ) ]
        [ div
            [class' ("h-full object-cover" ^ shape_between)]
            [img [class' ("min-h-full object-cover" ^ shape_inner); src url] []]
        ]
  | None ->
      let avatar_letter = room##name |. Js.String.slice ~start:0 ~end_:1 in
      div
        [ class'
            ( "mr-2 flex shrink-0 items-center justify-center border \
               border-neutral-soft-dark/50 bg-dominant-soft-light uppercase \
               select-none dark:border-neutral-soft-light/50 \
               dark:bg-dominant-soft-dark " ^ shape_outer ) ]
        [div [class' shape_inner] [text avatar_letter]]

(* TODO: avatar for direct rooms *)

let rec room_view route = function
  | Room room ->
      let open Tea.Html in
      let open Tea.Html.Attributes in
      let invitation_badge =
        if is_invited room then
          div
            [class' "absolute right-5"]
            [Icons.icon ~class':"h-7 w-7" "filter-invites"]
        else noNode
      in
      li ~unique:room##roomId
        [ classList
            [ ( "-mr-[3px] h-10 border-r-[3px] border-r-contrast-light \
                 dark:-mr-1 dark:border-r-4 dark:border-r-contrast-dark"
              , not @@ equal_to_room room route )
            ; ( "relative -mr-1 flex h-10 flex-row border-y-0 bg-linear-to-r \
                 to-transparent transition duration-300 "
                ^ room_type_gradient_from room
              , equal_to_room room route ) ] ]
        [ div
            [ classList
                [ ( "flex w-full grow items-center p-1 pl-3 text-ellipsis \
                     whitespace-nowrap"
                  , true )
                ; ( "sidebar-item group relative m-0 flex max-h-10 \
                     items-center border-y-4 border-l-4 border-y-transparent \
                     bg-linear-to-r to-transparent px-0 transition \
                     duration-100 hover:from-contrast-light/15 \
                     dark:hover:bg-contrast-dark/10 "
                    ^ room_type_border_left room
                  , true ) ] ]
            [ avatar_view room
            ; Router.link
                ~props:
                  [ class'
                      "room-name shrink overflow-hidden text-ellipsis \
                       after:absolute after:inset-0 after:content-['']" ]
                goTo
                (Room (Id room##roomId, None))
                [text room##name]
            ; invitation_badge ]
          (* ; chat_dropdown room ] *)
        ; ( if equal_to_room room route then
              div
                [ class'
                    "absolute -top-1 right-0 z-50 h-12 w-0.5 border-y-4 \
                     border-r-4 border-y-contrast-light border-r-transparent \
                     bg-dominant-light dark:w-1 dark:border-y-contrast-dark \
                     dark:bg-dominant-dark" ]
                []
            else noNode ) ]
  | Space (room, children) ->
      let open Tea.Html in
      let open Tea.Html.Attributes in
      li ~unique:room##roomId
        [class' "sidebar-item m-0 border-l-2 border-transparent px-0"]
        [ div
            [ class'
                "align-stretch group relative -mr-[3px] flex justify-between \
                 border-r-[3px] border-r-contrast-light bg-dominant-soft-light \
                 px-2 py-1 font-bold text-contrast-light inset-shadow-sm \
                 md:ml-2 md:bg-dominant-light md:inset-shadow-none dark:-mr-1 \
                 dark:border-r-4 dark:border-r-contrast-dark \
                 dark:bg-dominant-soft-dark/80 dark:text-contrast-dark \
                 dark:md:bg-dominant-dark" ]
            [ div
                [class' "flex shrink flex-row overflow-hidden"]
                [ div
                    [ class'
                        "mr-2 hidden h-8 w-8 shrink-0 items-center \
                         justify-center rounded-sm border \
                         border-neutral-soft-dark/50 bg-dominant-soft-light \
                         group-hover:flex dark:border-neutral-soft-light \
                         dark:bg-dominant-soft-dark " ]
                    [Icons.icon ~class':"h-5 w-5" "arrow-right"]
                ; avatar_view ~on_hover_hide:true room
                ; a
                    [ Tea.Html.Events.onClick (focusSpace (Some room))
                    ; Icons.aria_label "Focus on space"
                    ; title "Focus on space"
                    ; class'
                        "room-name shrink cursor-pointer p-1 text-ellipsis \
                         after:absolute after:inset-0 after:content-['']" ]
                    [text room##name] ]
            ; div
                [class' "flex-row group-hover:flex md:hidden"]
                [space_dropdown room] ]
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
  (* [ ( "\ *) (* flex grow items-center overflow-hidden
     text-ellipsis                    whitespace-nowrap p-1" *)
  (*                 , true ) *)
  (*               ; ("pl-6", true) *)
  (*               ; ("bg-contrast-dark/50", equal_to_room room route) ] ] *)
  (*         goTo *)
  (*         (Room (Id room##roomId)) (* XXX *) *)
  (*         [span [class' "room-name"] [text room##name]] *)
  (*     ; chat_dropdown room ] *)
  (* in *)
  (* let padding_top = *)
  (*   match model.focus_space with None -> "pt-[108px]" | Some _ -> "pt-[162px]" *)
  (* in *)
  div
    [ class'
        "[scrollbar-gutter:stable] h-full w-64 overflow-auto overscroll-none \
         duration-300 ease-in-out" ]
    [ ul
        [ id "sidebar-list"
        ; class'
            "sidebar-list sidebar-group-list h-full border-r-[3px] \
             border-r-contrast-light dark:border-r-4 \
             dark:border-r-contrast-dark" ]
        (tree |. Belt.Array.map (room_view route) |> Belt.List.fromArray) ]

let view route model =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let header =
    let filter_name_field =
      label
        [ id "sidebar-filter-label"
        ; class' "icon-label relative m-2 block w-full" ]
        [ Icons.icon
            ~class':"absolute top-1/2 left-2 h-5 w-5 -translate-y-1/2 transform"
            "search"
        ; input'
            [ type' "text"
            ; class'
                "text-color-main-text inline h-8 w-full rounded-full \
                 bg-dominant-soft-light pl-8 text-contrast-light \
                 outline-hidden hover:border-contrast-light/50 \
                 focus:border-contrast-light/50 \
                 focus-visible:border-contrast-light/50 md:w-48 \
                 dark:bg-dominant-soft-dark dark:text-contrast-dark \
                 dark:hover:border-contrast-dark/50 \
                 dark:focus:border-contrast-dark/50 \
                 dark:focus-visible:border-contrast-dark/50"
            ; id "sidebar-filter-field"
            ; Tea.Html.Events.onInput setFilterName
            ; value model.filter_name ]
            [text "Filter"]
        ; button
            [ class'
                ( "absolute top-1/2 right-2 translate-y-1/2 scale-[0.6] \
                   transform border-contrast-light dark:border-contrast-dark "
                ^ if model.filter_name == "" then "hidden" else "visible" )
            ; title "Reset"
            ; Tea.Html.Events.onClick ResetFilterName ]
            [Icons.icon "close"] ]
    in
    let filter_checkbox label' ~icon checked' msg =
      let icon_classes =
        if checked' then
          "mx-1 inline-block h-8! w-8! cursor-pointer fill-contrast-light \
           dark:fill-contrast-dark "
        else
          "mx-1 inline-block h-8! w-8! cursor-pointer fill-none! \
           stroke-contrast-light dark:stroke-contrast-dark "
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
    let focused_space_bar () =
      div
        [class' "bg-dominant-light px-4 py-2 dark:bg-dominant-dark"]
        [ div
            [ class'
                "row group relative flex items-center overflow-hidden \
                 bg-dominant-soft-light font-bold transition-all duration-300 \
                 ease-in-out dark:bg-dominant-soft-dark" ]
            [ ( match model.focus_space with
              | None ->
                  div
                    [class' "h-0.5 transition-all duration-300 ease-in-out"]
                    []
              | Some room ->
                  div
                    [ class'
                        "grid h-14 grid-cols-6 items-center gap-2 p-3 \
                         transition-all duration-300 ease-in-out" ]
                    [ a
                        [ Tea.Html.Events.onClick (focusSpace None)
                        ; class' "mr-8 md:hidden" ]
                        [Icons.icon ~class':"h-5 w-5" "arrow-left"]
                    ; div
                        [class' "col-span-4 flex shrink-0 flex-row"]
                        [ div
                            [ class'
                                "mr-2 hidden h-8 w-8 shrink-0 items-center \
                                 justify-center rounded-sm border \
                                 border-contrast-light/50 \
                                 bg-dominant-soft-light group-hover:flex \
                                 dark:border-contrast-dark/50 \
                                 dark:bg-dominant-soft-dark " ]
                            [Icons.icon ~class':"h-5 w-5" "arrow-left"]
                        ; avatar_view ~on_hover_hide:true room
                        ; a
                            [ Tea.Html.Events.onClick (focusSpace None)
                            ; Icons.aria_label "Unfocus on space"
                            ; title "Unfocus on space"
                            ; class'
                                "mt-1 shrink cursor-pointer after:absolute \
                                 after:inset-0 after:content-[''] \
                                 hover:text-contrast-light \
                                 dark:hover:text-contrast-dark/50" ]
                            [text room##name] ] ] ) ] ]
    in
    let sort_button () =
      let tooltip, icon =
        match model.sort_order with
        | Alphabetical ->
            ("Sort by more recent", "alphabetical")
        | Recent ->
            ("Sort by alphabetical order", "recent")
      in
      div
        [class' "flex items-center"]
        [ button
            [ Tea.Html.Events.onClick toggleOrder
            ; Icons.aria_label tooltip
            ; title tooltip
            ; class'
                "fill-contrast-light stroke-contrast-light \
                 hover:text-contrast-light/50 dark:fill-contrast-dark \
                 dark:stroke-contrast-dark dark:hover:text-contrast-dark/50" ]
            [Icons.icon ~class':"inline-block h-8! w-8! cursor-pointer" icon] ]
    in
    let has_active_filters =
      Belt.List.some
        [ model.filter_space
        ; model.filter_room
        ; model.filter_direct
        ; model.filter_favorites
        ; model.filter_invitations ]
        Fun.id
    in
    let reset_button =
      button
        [ classList
            [ ( "m-2 scale-125 stroke-contrast-light dark:stroke-contrast-dark"
              , true )
            ; ("visible", has_active_filters)
            ; ("hidden", not has_active_filters) ]
        ; title "Reset"
        ; Tea.Html.Events.onClick ResetFilters ]
        [Icons.icon "reset"]
    in
    let notification_badge =
      if is_invited_to_any_room model.rooms then
        div
          [ class'
              "flex absolute translate-x-[27px] translate-y-1 \
               bg-contrast-light dark:bg-contrast-dark h-2 w-2 rounded-full \
               text-xs text-dominant-light dark:text-dominant-dark font-bold \
               text-center justify-center items-center" ]
          [text ""]
      else noNode
    in
    div
      [ classList
          [ ("z-60 w-64", model.show_menu)
          ; ("w-0 truncate", Bool.not model.show_menu)
          ; ( "[scrollbar-gutter:stable] shrink-0 overflow-y-auto \
               overscroll-none"
            , true ) ] ]
      [ div
          [ id "sidebar-header"
          ; class'
              "border-r-[3px] border-r-contrast-light bg-dominant-light \
               after:absolute after:right-2 after:h-4 after:w-full \
               after:bg-linear-to-b after:from-dominant-light \
               after:content-[''] dark:border-r-4 dark:border-r-contrast-dark \
               dark:bg-dominant-dark dark:after:from-dominant-dark \
               chrome:after:right-5" ]
          [ div
              [class' "flex h-12 items-center justify-between duration-500"]
              [filter_name_field; header_dropdown ()]
          ; div
              [class' "relative flex flex-row justify-between pr-2 pl-1"]
              [ div
                  [class' "flex h-10 items-center"]
                  [ filter_checkbox "Filter spaces" ~icon:"filter-space"
                      model.filter_space toggleFilterSpace
                  ; filter_checkbox "Filter rooms" ~icon:"filter-room"
                      model.filter_room toggleFilterRoom
                  ; filter_checkbox "Filter direct" ~icon:"filter-direct"
                      model.filter_direct toggleFilterDirect
                  ; filter_checkbox "Filter favorites" ~icon:"filter-favourite"
                      model.filter_favorites toggleFilterFavorites
                  ; div []
                      [ notification_badge
                      ; filter_checkbox "Filter invitations"
                          ~icon:"filter-invites" model.filter_invitations
                          toggleFilterInvitations ]
                    (* ; filter_checkbox "Filter chats" ~classes:"bg-room-chat" *)
                    (*     model.filter_chat *)
                    (* ; filter_checkbox "Filter forums" ~classes:"bg-room-forum" *)
                    (*     model.filter_forum *)
                    (* ; filter_checkbox "Filter microblogging" ~classes:"bg-room-microblogging" *)
                    (*     model.filter_microblogging *)
                    (* ; filter_checkbox "Filter media" ~classes:"bg-room-media" *)
                    (*     model.filter_media ] *)
                  ; reset_button ]
              ; sort_button () ]
          ; focused_space_bar () ] ]
  in
  let header_content () =
    if Auth.is_logged_in () then [header; room_list_view route model] else []
  in
  div
    [ classList
        [ ("w-full md:w-64", model.show_menu)
        ; ("z-10 w-0", Bool.not model.show_menu)
        ; ( "flex h-full shrink-0 flex-row overflow-hidden transition-[width] \
             duration-500"
          , true ) ] ]
    [ div
        [ class'
            "relative flex h-full w-11/12 shrink-0 scroll-px-1 flex-col \
             overflow-hidden p-0 whitespace-nowrap transition-[width] \
             duration-500 ease-in-out after:absolute after:top-0 \
             after:right-[10px] after:h-full after:min-h-full \
             after:overflow-auto md:w-full" ]
        (header_content ())
    ; div
        [class' "relative w-1/12 md:hidden"]
        [ div
            [ class'
                "absolute inset-0 left-[-10px] cursor-pointer \
                 bg-dominant-light dark:bg-dominant-dark"
            ; Tea.Html.Events.onClick toggleMenu ]
            [] ] ]
