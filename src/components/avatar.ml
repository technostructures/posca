type size = Small | Medium | Large | ExtraLarge

type avatar_type = Room of Matrix.room | Sender of Matrix.user

type with_avatar =
  | User of Matrix.user
  | Room of Matrix.room
  | RoomMember of Matrix.room_member

let name = function
  | User user ->
      user##displayName |> Js.Undefined.toOption
      |. Belt.Option.getWithDefault "#"
  | Room room ->
      room##name
  | RoomMember member ->
      member##name

let is_direct (room : Matrix.room) =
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

let avatar_url_mxc = function
  | User user ->
      user##avatarUrl |> Js.Undefined.toOption
  | Room room ->
      let avatar = room##getMxcAvatarUrl () |> Js.Nullable.toOption in
      if avatar = None && is_direct room then
        match room##getAvatarFallbackMember () |> Js.Nullable.toOption with
        | Some member ->
            member##getMxcAvatarUrl () |> Js.Undefined.toOption
        | _ ->
            avatar
      else avatar
  | RoomMember member ->
      member##getMxcAvatarUrl () |> Js.Undefined.toOption

let avatar_url ?url with_avatar =
  match url with
  | Some "" ->
      None
  | Some u ->
      Some u
  | None ->
      avatar_url_mxc with_avatar
      |. Belt.Option.keep (fun url -> url <> "")
      |. Belt.Option.map (fun mxc ->
             let homeserver_url = Matrix.Client.client##getHomeserverUrl () in
             Matrix_sdk.Client.get_http_uri_for_mxc homeserver_url ~mxc
               ~width:(Js.Undefined.return 100)
               ~height:(Js.Undefined.return 100)
               ~resize_method:(Js.Undefined.return "scale")
               ~allow_direct_links:true () )

let placeholder_letter with_avatar =
  let name = name with_avatar in
  match Js.String.codePointAt ~index:0 name with
  | Some n ->
      Js.String.fromCodePoint n
  | None ->
      "#"

let inner_part ?url with_avatar =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  match avatar_url ?url with_avatar with
  | Some url ->
      img [class' "min-h-full min-w-full object-cover"; src url] []
  | None ->
      div
        [class' "uppercase select-none"]
        [text @@ placeholder_letter with_avatar]

let structure ~classes_first_level ?(classes_second_level = "") inner_part =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  div
    [ class'
        ( "flex shrink-0 items-center justify-center overflow-hidden \
           bg-dominant-soft-light dark:bg-dominant-soft-dark "
        ^ classes_first_level ) ]
    [ div
        [ class'
            ( "flex h-full w-full items-center justify-center object-cover "
            ^ classes_second_level ) ]
        [inner_part] ]

let size_classes ?(rotated = false) size =
  match (size, rotated) with
  | Small, false ->
      "h-6 w-6 text-sm"
  | Small, true ->
      "h-4 w-4 text-sm"
  | Medium, false ->
      "h-8 w-8 text-lg"
  | Medium, true ->
      "h-6 w-6 text-base"
  | Large, false ->
      "h-10 w-10 text-2xl"
  | Large, true ->
      "h-8 w-8 text-xl"
  | ExtraLarge, false ->
      "h-16 w-16 text-5xl"
  | ExtraLarge, true ->
      "h-14 w-14 text-4xl"

let circle ?(classes = "") ~size ?url with_avatar =
  structure
    ~classes_first_level:("rounded-full " ^ classes ^ " " ^ size_classes size)
    (inner_part ?url with_avatar)

let square ?(classes = "") ~size ?url with_avatar =
  structure
    ~classes_first_level:(classes ^ " " ^ size_classes size)
    (inner_part ?url with_avatar)

let diamond ?(classes = "") ~size ?url with_avatar =
  structure
    ~classes_first_level:
      ( "relative mr-3 ml-1 rotate-45 rounded-xs " ^ classes ^ " "
      ^ size_classes ~rotated:true size )
    ~classes_second_level:"absolute !h-[150%] !w-[150%] -rotate-45"
    (inner_part ?url with_avatar)

let testing_view sender =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let classes =
    "border border-neutral-soft-dark dark:border-neutral-soft-light/50"
  in
  div []
    [ div
        [class' "flex flex-row"]
        [ circle ~classes ~size:Small sender
        ; circle ~classes ~size:Medium sender
        ; circle ~classes ~size:Large sender
        ; circle ~classes ~size:ExtraLarge sender ]
    ; div
        [class' "flex flex-row"]
        [ square ~classes ~size:Small sender
        ; square ~classes ~size:Medium sender
        ; square ~classes ~size:Large sender
        ; square ~classes ~size:ExtraLarge sender ]
    ; div
        [class' "flex flex-row"]
        [ diamond ~classes ~size:Small sender
        ; diamond ~classes ~size:Medium sender
        ; diamond ~classes ~size:Large sender
        ; diamond ~classes ~size:ExtraLarge sender ] ]
