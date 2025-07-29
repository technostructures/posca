type size = Small | Medium | Large | ExtraLarge

let avatar_url room_or_user =
  let homeserver_url = Matrix.Client.client##getHomeserverUrl () in
  room_or_user##getAvatarUrl homeserver_url 100 100 "scale"
  |> Js.Nullable.toOption

let placeholder_letter room_or_user =
  match Js.String.codePointAt ~index:0 room_or_user##name with
  | Some n ->
      Js.String.fromCodePoint n
  | None ->
      "#"

let inner_part room_or_user =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  match avatar_url room_or_user with
  | Some url ->
      img [class' "min-h-full object-cover"; src url] []
  | None ->
      div [class' "uppercase"] [text @@ placeholder_letter room_or_user]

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

let circle ?(classes = "") ~size room_or_user =
  structure
    ~classes_first_level:("rounded-full " ^ classes ^ " " ^ size_classes size)
    (inner_part room_or_user)

let square ?(classes = "") ~size room_or_user =
  structure
    ~classes_first_level:(classes ^ " " ^ size_classes size)
    (inner_part room_or_user)

let diamond ?(classes = "") ~size room_or_user =
  structure
    ~classes_first_level:
      ( "relative mr-3 ml-1 rotate-45 rounded-xs " ^ classes ^ " "
      ^ size_classes ~rotated:true size )
    ~classes_second_level:
      "absolute top-1/2 left-1/2 !h-[150%] !w-[150%] translate-x-1/2 \
       -translate-y-1/2 -rotate-45"
    (inner_part room_or_user)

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
