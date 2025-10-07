type user_directory_result = Matrix_sdk.Client.user_directory_result list

type model = {search_result: user_directory_result}

type msg =
  | SearchUser of string
  | UserSearchResult of (user_directory_result, string) result

let msg_to_string = function
  | SearchUser _ ->
      "SearchUser"
  | UserSearchResult _ ->
      "UserDirectorySearchResult"

let init = {search_result= []}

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
      (model, search_cmd search_term)
  | UserSearchResult (Ok users) ->
      (* let () = Js.log users in *)
      ({search_result= users}, Tea.Cmd.none)
  | UserSearchResult (Error err) ->
      let () = Js.log ("Search failed: " ^ err) in
      (model, Tea.Cmd.none)

let view users =
  let open Tea.Html in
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
      [class' "flex gap items-center"]
      [ Components.Avatar.circle ~classes:"mr-2" ~size:Medium
          (UserFromDirectory user)
      ; div
          [ class'
              "flex flex-col gap p-2 border-b-2 border-dominant-soft-light \
               dark:border-dominant-soft-dark" ]
          [ span [class' "font-bold "] [text display_name]
          ; span [] [text user_id] ] ]
  in
  div
    [class' "bg-dominant-light dark:bg-dominant-dark rounded-md p-4 m-4 h-1/2 "]
    [ div
        [class' "h-64 w-64 overflow-y-auto"]
        [ul [class' ""] (Belt.List.map users user_view)] ]
