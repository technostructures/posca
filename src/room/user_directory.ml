type user_directory_result = Matrix_sdk.Client.user_directory_result list

type model = {search_result: user_directory_result; search_term: string}

type msg =
  | SearchUser of string
  | UserSearchResult of (user_directory_result, string) result
  | DebounceSearch of string
[@@deriving accessors]

let msg_to_string = function
  | SearchUser _ ->
      "SearchUser"
  | UserSearchResult _ ->
      "UserSearchResult"
  | DebounceSearch _ ->
      "DebounceSearch"

let init = {search_result= []; search_term= ""}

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

let update model = function
  | SearchUser search_term ->
      ({model with search_term}, debounce_search search_term)
  | DebounceSearch search_term ->
      (model, search_cmd search_term)
  | UserSearchResult (Ok users) ->
      ({model with search_result= users}, Tea.Cmd.none)
  | UserSearchResult (Error err) ->
      let () = Js.log ("Search failed: " ^ err) in
      (model, Tea.Cmd.none)

let view users search_term =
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
          "gap p-x-2 flex items-center rounded border-b-2 \
           border-dominant-soft-light px-2 last:border-b-0 \
           hover:bg-dominant-soft-light dark:border-dominant-soft-dark \
           dark:hover:bg-dominant-soft-dark" ]
      [ Components.Avatar.circle ~classes:"mr-2" ~size:Medium
          (UserFromDirectory user)
      ; div
          [class' "gap flex flex-col p-2 "]
          [ span [class' "font-bold "] [text display_name]
          ; span [] [text user_id] ] ]
  in
  div
    [class' "m-4 flex w-84 flex-col gap-4"]
    [ input'
        [ type' "text"
        ; placeholder (T.enter_user_id ())
        ; value search_term
        ; onInput searchUser
        ; class' "w-full rounded border p-2" ]
        []
    ; ul
        [ class'
            "h-96 w-full overflow-y-auto rounded-md bg-dominant-light p-2 \
             dark:bg-dominant-dark" ]
        (Belt.List.map users user_view) ]
