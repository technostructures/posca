type user_directory_result = Matrix_sdk.Client.user_directory_result list

type search_status =
  | NotSearching
  | Searching
  | Loaded of user_directory_result
  | Failed of string

type model =
  { search_result: user_directory_result
  ; search_term: string
  ; search_status: search_status
  ; invite_user_id: string }

type msg =
  | SearchUser of string
  | SelectUser of string
  | UserSearchResult of (user_directory_result, string) result
  | DebounceSearch of string
[@@deriving accessors]

let msg_to_string = function
  | SearchUser _ ->
      "SearchUser"
  | SelectUser _ ->
      "SelectUser"
  | UserSearchResult _ ->
      "UserSearchResult"
  | DebounceSearch _ ->
      "DebounceSearch"

let init =
  { search_result= []
  ; search_term= ""
  ; search_status= NotSearching
  ; invite_user_id= "" }

let debounce ~wait f =
  let timeout_id = ref None in
  fun arg ->
    Option.iter Js.Global.clearTimeout !timeout_id ;
    Tea_cmd.call (fun callbacks ->
        timeout_id :=
          Some
            (Js.Global.setTimeout
               ~f:(fun () -> !callbacks.enqueue (f arg))
               wait ) )

let debounce_search = debounce ~wait:500 debounceSearch

let search_cmd search_term =
  if String.length search_term == 1 then Tea.Cmd.none
  else
    let search_params = [%mel.obj {term= search_term}] in
    Matrix.Client.client##searchUserDirectory search_params
    |. Tea_promise.result (function
         | Ok response ->
             let users = Belt.List.fromArray response##results in
             UserSearchResult (Ok users)
         | Error err ->
             UserSearchResult (Error err) )

let validate_user_id user_id =
  String.length user_id > 3
  && user_id.[0] = '@'
  &&
  match String.split_on_char ':' user_id with
  | [localpart; domain] ->
      String.length localpart > 1
      && String.length domain > 2
      && String.contains domain '.'
  | _ ->
      false

let update model = function
  | SearchUser "" ->
      ( { model with
          search_term= ""
        ; search_status= NotSearching
        ; invite_user_id= "" }
      , Tea.Cmd.none )
  | SearchUser search_term ->
      let invite_user_id =
        if validate_user_id search_term then search_term else ""
      in
      ( {model with search_term; search_status= Searching; invite_user_id}
      , debounce_search search_term )
  | SelectUser user_id ->
      ({model with search_term= user_id; invite_user_id= user_id}, Tea.Cmd.none)
  | DebounceSearch search_term ->
      (model, search_cmd search_term)
  | UserSearchResult (Ok users) ->
      ( {model with search_result= users; search_status= Loaded users}
      , Tea.Cmd.none )
  | UserSearchResult (Error err) ->
      let () = Js.log ("Search failed: " ^ err) in
      ({model with search_status= Failed err}, Tea.Cmd.none)

let view model =
  let open Tea.Html in
  let open Tea.Html.Events in
  let open Tea.Html.Attributes in
  let user_view user =
    let user_id = user##user_id in
    let display_name =
      match Js.Undefined.toOption user##display_name with
      | Some name ->
          name
      | None ->
          ""
    in
    li ~unique:user_id
      [ class'
          "px-2 flex cursor-pointer items-center rounded border-b-2 \
           border-dominant-soft-light px-2 last:border-b-0 \
           hover:bg-dominant-soft-light dark:border-dominant-soft-dark \
           dark:hover:bg-dominant-soft-dark"
      ; onClick (selectUser user_id) ]
      [ Components.Avatar.circle ~classes:"mr-2" ~size:Medium
          (UserFromDirectory user)
      ; div
          [class' "flex flex-col p-2 "]
          [ span [class' "font-bold "] [text display_name]
          ; span [] [text user_id] ] ]
  in
  let spinner_view =
    span
      [ id "search-loading-spinner"
      ; class'
          "h-16 w-16 animate-spin self-center rounded-full border-8 \
           border-contrast-light border-b-beware-orange! \
           dark:border-contrast-dark" ]
      []
  in
  let invite_with_user_id =
    if validate_user_id model.search_term then
      p [] [text (T.invite_anyway {user= model.search_term})]
    else noNode
  in
  let search_result_view = function
    | NotSearching ->
        noNode
    | Searching ->
        spinner_view
    | Loaded [] ->
        div
          [class' "flex flex-col gap-2 self-center text-center opacity-75"]
          [p [] [text (T.no_users_found ())]; invite_with_user_id]
    | Loaded users ->
        ul [class' "w-full"] (Belt.List.map users user_view)
    | Failed err ->
        span [class' "self-center opacity-50"] [text ("Error : " ^ err)]
  in
  div
    [class' "m-4 flex w-84 flex-col gap-4"]
    [ input'
        [ type' "text"
        ; placeholder (T.enter_user_id ())
        ; value model.search_term
        ; onInput searchUser
        ; class' "w-full rounded border p-2" ]
        []
    ; div
        [ class'
            "flex h-96 w-full place-content-center overflow-y-auto rounded-md \
             bg-dominant-light p-2 dark:bg-dominant-dark" ]
        [search_result_view model.search_status] ]
