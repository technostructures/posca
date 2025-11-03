type get_profile_result = Matrix_sdk.Client.get_profile_result

type user_directory_results = Matrix_sdk.Client.user_directory_result array

type search_status =
  | Init
  | Waiting
  | Results of user_directory_results
  | Error of string

type model =
  { search_result: user_directory_results
  ; search_term: string
  ; search_status: search_status
  ; selected_user_id: string option }

type msg =
  | SetUserId of string
  | SearchUser of string
  | SearchedUser of (user_directory_results, string) result
  | GotProfile of (get_profile_result, string) result
  | SelectUser of string
[@@deriving accessors]

let msg_to_string = function
  | SetUserId _ ->
      "SetUserId"
  | SelectUser _ ->
      "SelectUser"
  | SearchedUser _ ->
      "SearchedUser"
  | GotProfile _ ->
      "GotProfile"
  | SearchUser _ ->
      "SearchUser"

let init =
  { search_result= [||]
  ; search_term= ""
  ; search_status= Init
  ; selected_user_id= None }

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

let debounce_search = debounce ~wait:500 searchUser

let search_cmd search_term =
  let search_params = [%mel.obj {term= search_term}] in
  Matrix.Client.client##searchUserDirectory search_params
  |> Js.Promise.then_ (fun response -> Js.Promise.resolve response##results)
  |. Tea_promise.result searchedUser

let get_profile_info_cmd search_term =
  Matrix.Client.client##getProfileInfo search_term
  |. Tea_promise.result gotProfile

let is_valid_user_id user_id =
  String.length user_id >= 7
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
  | SetUserId "" ->
      ( {model with search_term= ""; search_status= Init; selected_user_id= None}
      , Tea.Cmd.none )
  | SetUserId search_term ->
      let selected_user_id =
        if is_valid_user_id search_term then Some search_term else None
      in
      ({model with search_term; selected_user_id}, debounce_search search_term)
  | SearchUser search_term ->
      if String.length search_term > 1 then
        ({model with search_status= Waiting}, search_cmd search_term)
      else ({model with search_status= Init}, Tea.Cmd.none)
  | SearchedUser (Ok [||]) ->
      if is_valid_user_id model.search_term then
        (model, get_profile_info_cmd model.search_term)
      else
        ( {model with search_result= [||]; search_status= Results [||]}
        , Tea.Cmd.none )
  | SearchedUser (Ok users) ->
      ( {model with search_result= users; search_status= Results users}
      , Tea.Cmd.none )
  | SearchedUser (Error err) ->
      let () = Js.log ("Search failed: " ^ err) in
      ({model with search_status= Error err}, Tea.Cmd.none)
  | GotProfile (Ok profile) ->
      let result =
        [%mel.obj
          { user_id= model.search_term
          ; avatar_url= profile.avatar_url
          ; display_name= profile.displayname }]
      in
      ( {model with search_result= [|result|]; search_status= Results [|result|]}
      , Tea.Cmd.none )
  | GotProfile (Error err) ->
      let () = Js.log ("Search failed: " ^ err) in
      ( {model with search_result= [||]; search_status= Results [||]}
      , Tea.Cmd.none )
  | SelectUser user_id ->
      ( {model with search_term= user_id; selected_user_id= Some user_id}
      , Tea.Cmd.none )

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
    if is_valid_user_id model.search_term then
      p [] [text (T.invite_anyway {user= model.search_term})]
    else noNode
  in
  let search_result_container content =
    div
      [ class'
          "flex h-96 w-full place-content-center overflow-y-auto rounded-md \
           bg-dominant-light p-2 dark:bg-dominant-dark" ]
      content
  in
  let search_result_view = function
    | Init ->
        noNode
    | Waiting ->
        search_result_container [spinner_view]
    | Results [||] ->
        search_result_container
          [ div
              [class' "flex flex-col gap-2 self-center text-center opacity-75"]
              [p [] [text (T.no_users_found ())]; invite_with_user_id] ]
    | Results users ->
        search_result_container
          [ ul
              [class' "w-full"]
              (Belt.List.fromArray users |. Belt.List.map user_view) ]
    | Error err ->
        span [class' "self-center opacity-50 mx-2"] [text ("Error : " ^ err)]
  in
  div
    [class' "m-4 flex w-84 flex-col gap-4"]
    [ input'
        [ type' "text"
        ; placeholder (T.enter_user_id ())
        ; value model.search_term
        ; onInput setUserId
        ; class' "w-full rounded border p-2" ]
        []
    ; search_result_view model.search_status ]
