type model =
  { file: Webapi.File.t option
  ; display_name: string option
  ; uploading: bool
  ; removing: bool }

type msg =
  | SetDisplayName of string
  | ResetDisplayName
  | SaveDisplayName
  | SavedDisplayName of (unit, string) result
  | TriggerAvatarFileInput
  | LoadAvatar of Webapi.File.t
  | RemoveAvatar
  | ResetAvatar
  | SaveAvatar
  | SavedAvatar of (unit, string) result
[@@deriving accessors]

let init () = {file= None; display_name= None; uploading= false; removing= false}

external file_type : Webapi.File.t -> string = "type" [@@mel.get]

let current_display_name () =
  Matrix.current_user_name () |. Belt.Option.getWithDefault ""

let avatar_url user =
  match user##avatarUrl |> Js.Undefined.toOption with
  | None | Some "" ->
      None
  | Some url ->
      Some url

let update model = function
  | SetDisplayName display_name ->
      let display_name =
        if display_name <> current_display_name () then Some display_name
        else None
      in
      ({model with display_name}, Tea.Cmd.none)
  | ResetDisplayName ->
      ({model with display_name= None}, Tea.Cmd.none)
  | SaveDisplayName ->
      let cmd =
        match model.display_name with
        | Some display_name ->
            Matrix_client.client##setDisplayName display_name
            |. Tea_promise.result savedDisplayName
        | None ->
            Tea.Cmd.none
      in
      (model, cmd)
  | SavedDisplayName (Ok ()) ->
      (model, Tea.Cmd.none)
  | SavedDisplayName (Error error) ->
      Js.Console.error2 "Failed to set display name: " error ;
      (* TODO: show error *)
      (model, Tea.Cmd.none)
  | TriggerAvatarFileInput ->
      let () =
        Html.get_element_by_id "avatar_upload_input"
        |. Belt.Option.flatMap Webapi.Dom.Element.asHtmlElement
        |. Belt.Option.forEach (fun input -> Webapi.Dom.HtmlElement.click input)
      in
      (model, Tea.Cmd.none)
  | LoadAvatar file ->
      ({model with file= Some file}, Tea.Cmd.none)
  | RemoveAvatar ->
      let cmd =
        Matrix_client.client##setAvatarUrl "" |. Tea_promise.result savedAvatar
      in
      ({model with removing= true}, cmd)
  | ResetAvatar ->
      ({model with file= None}, Tea.Cmd.none)
  | SaveAvatar ->
      let cmd =
        match model.file with
        | Some file ->
            Matrix.upload_file file
            |> Js.Promise.then_ (fun mxc_url ->
                   Matrix_client.client##setAvatarUrl mxc_url )
            |. Tea_promise.result savedAvatar
        | None ->
            Tea.Cmd.none
      in
      ({model with uploading= true}, cmd)
  | SavedAvatar (Ok ()) ->
      ({model with file= None; uploading= false; removing= false}, Tea.Cmd.none)
  | SavedAvatar (Error error) ->
      Js.Console.error2 "Failed to set avatar: " error ;
      (* TODO: show error *)
      ({model with file= None; uploading= false; removing= false}, Tea.Cmd.none)

let avatar_upload_form model current_user =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let open Tea.Html.Events in
  let avatar_preview =
    let url = Belt.Option.map model.file Webapi.Url.createObjectURL in
    Components.Avatar.circle
      ~classes:"!h-48 !w-48 !bg-dominant-light !text-9xl dark:!bg-dominant-dark"
      ~size:ExtraLarge ?url (User current_user)
  in
  let file_input =
    input'
      [ type' "file"
      ; class' "hidden"
      ; accept "image/*"
      ; id "avatar_upload_input"
      ; onCB ~key:"avatar_upload_input_change" "change" (fun event ->
            match Html.files (Webapi.Dom.Event.target event) with
            | [|file|] ->
                Some (LoadAvatar file)
            | _ ->
                None ) ]
      []
  in
  let browse_button =
    Components.Button.primary ~on_click:triggerAvatarFileInput
      (text "Choose File")
  in
  let save_button =
    if Belt.Option.isSome model.file then
      Components.Button.secondary ~on_click:SaveAvatar
        ~is_disabled:model.uploading
        (text (if model.uploading then "Uploading..." else "Upload"))
    else noNode
  in
  let cancel_button =
    if Belt.Option.isSome model.file then
      Components.Button.secondary ~on_click:ResetAvatar (text "Cancel")
    else noNode
  in
  let remove_button =
    if
      Belt.Option.isNone model.file
      && Belt.Option.isSome (avatar_url current_user)
    then
      Components.Button.destructive ~on_click:RemoveAvatar
        (text (if model.removing then "Removing..." else "Remove"))
    else noNode
  in
  div
    [class' "grid gap-4"]
    [ div [class' "place-self-center p-2"] [avatar_preview]
    ; file_input
    ; div
        [class' "flex flex-row gap-2"]
        [browse_button; remove_button; save_button; cancel_button] ]

let display_name_form model =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let open Tea.Html.Events in
  let text_input =
    input'
      [ class' "bg-dominant-light p-2 text-xl dark:bg-dominant-dark"
      ; id "display-name"
      ; type' "text"
      ; value
        @@ Belt.Option.getWithDefault model.display_name
        @@ current_display_name ()
      ; onInput setDisplayName ]
      []
  in
  let save_button =
    Components.Button.primary ~on_click:SaveDisplayName
      ~is_disabled:(Belt.Option.isNone model.display_name)
      (text "Save")
  in
  let cancel_button =
    Components.Button.secondary ~on_click:ResetDisplayName
      ~is_disabled:(Belt.Option.isNone model.display_name)
      (text "Cancel")
  in
  div
    [class' "grid gap-4"]
    [ label [for' "display-name"; class' ""] [text "Display Name"]
    ; text_input
    ; div [class' "flex gap-4"] [save_button; cancel_button] ]

let view model =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  match Matrix.current_user () with
  | None ->
      noNode
  | Some current_user ->
      div ~unique:"profile"
        [class' "grid h-full place-content-center"]
        [ div
            [ class'
                "mx-auto rounded-xl border-2 border-contrast-light \
                 bg-dominant-soft-light p-8 text-contrast-light \
                 dark:border-contrast-dark dark:bg-dominant-soft-dark \
                 dark:text-contrast-dark" ]
            [ h1
                [ class'
                    "mb-5 text-center text-2xl font-bold text-contrast-light \
                     dark:text-contrast-dark" ]
                [text "Profile"]
            ; div
                [class' "grid gap-8 "]
                [avatar_upload_form model current_user; display_name_form model]
            ] ]
