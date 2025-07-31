let structure ~classes ?on_click ~submit ?is_disabled inside =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let open Tea.Html.Events in
  let on_click = match on_click with Some o -> onClick o | None -> noProp in
  let submit_type = if submit then type' "submit" else noProp in
  let disabled =
    match is_disabled with Some d -> disabled d | None -> noProp
  in
  button
    [ class'
        ( "cursor-pointer rounded-lg border-2 px-4 py-2 font-bold \
           disabled:opacity-50 disabled:cursor-default " ^ classes )
    ; on_click
    ; disabled
    ; submit_type ]
    [inside]

let primary ?(classes = "") ?on_click ?(submit = false) ?is_disabled inside =
  let classes =
    "hover:bg-contrast-medium dark:hover:bg-contrast-soft-dark \
     bg-contrast-light hover:text-dominant-light text-dominant-soft-light \
     dark:bg-contrast-dark dark:text-dominant-soft-dark \
     dark:hover:text-dominant-dark " ^ classes
  in
  structure ~classes ?on_click ~submit ?is_disabled inside

let secondary ?(classes = "") ?on_click ?(submit = false) ?is_disabled inside =
  let classes =
    "bg-dominant-light hover:bg-dominant-soft-light dark:bg-dominant-soft-dark \
     dark:hover:bg-dominant-dark " ^ classes
  in
  structure ~classes ?on_click ~submit ?is_disabled inside

let destructive ?(classes = "") ?on_click ?(submit = false) ?is_disabled inside
    =
  let classes = "" ^ classes in
  structure ~classes ?on_click ~submit ?is_disabled inside
