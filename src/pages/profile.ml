type avatar_action = Nothing | Upload of Webapi.File.t | Remove

type model = {avatar: avatar_action; display_name: string option; saving: bool}

type msg =
  | SetDisplayName of string
  | TriggerAvatarFileInput
  | LoadAvatar of Webapi.File.t
  | RemoveAvatar
  | Reset
  | Save
  | Saved of (unit * unit, string) result
[@@deriving accessors]

let init () = {avatar= Nothing; display_name= None; saving= false}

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
  | TriggerAvatarFileInput ->
      let () =
        Html.get_element_by_id "avatar_upload_input"
        |. Belt.Option.flatMap Webapi.Dom.Element.asHtmlElement
        |. Belt.Option.forEach (fun input -> Webapi.Dom.HtmlElement.click input)
      in
      (model, Tea.Cmd.none)
  | LoadAvatar file ->
      ({model with avatar= Upload file}, Tea.Cmd.none)
  | RemoveAvatar ->
      ({model with avatar= Remove}, Tea.Cmd.none)
  | Reset ->
      ({model with avatar= Nothing; display_name= None}, Tea.Cmd.none)
  | Save ->
      let display_name_promise =
        match model.display_name with
        | Some display_name ->
            Matrix_client.client##setDisplayName display_name
        | None ->
            Js.Promise.resolve ()
      in
      let avatar_promise =
        match model.avatar with
        | Upload file ->
            Matrix.upload_file file
            |> Js.Promise.then_ (fun mxc_url ->
                   Matrix_client.client##setAvatarUrl mxc_url )
        | Remove ->
            Matrix_client.client##setAvatarUrl ""
        | Nothing ->
            Js.Promise.resolve ()
      in
      let cmd =
        Js.Promise.all2 (display_name_promise, avatar_promise)
        |. Tea_promise.result saved
      in
      ({model with saving= true}, cmd)
  | Saved (Ok ((), ())) ->
      ({display_name= None; avatar= Nothing; saving= false}, Tea.Cmd.none)
  | Saved (Error error) ->
      Js.Console.error2 "Failed to save: " error ;
      (* TODO: show error *)
      ({display_name= None; avatar= Nothing; saving= false}, Tea.Cmd.none)

let avatar_upload_section model current_user =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let open Tea.Html.Events in
  let avatar_preview =
    let url =
      match model.avatar with
      | Upload file ->
          Some (Webapi.Url.createObjectURL file)
      | Remove ->
          Some ""
      | Nothing ->
          None
    in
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
      (text @@ T.browse ())
  in
  let remove_button =
    if
      (match model.avatar with Nothing -> true | _ -> false)
      && Belt.Option.isSome (avatar_url current_user)
    then
      Components.Button.destructive ~on_click:RemoveAvatar (text @@ T.remove ())
    else noNode
  in
  div
    [class' "grid gap-4"]
    [ div [class' "place-self-center p-2"] [avatar_preview]
    ; file_input
    ; div [class' "flex flex-row justify-around"] [browse_button; remove_button]
    ]

let display_name_section model =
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
  div
    [class' "grid gap-4"]
    [ label [for' "display-name"; class' ""] [text @@ T.display_name ()]
    ; text_input ]

let view model =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let open Tea.Html.Events in
  match Matrix.current_user () with
  | None ->
      noNode
  | Some current_user ->
      let disable_buttons =
        model.saving = true
        || (Belt.Option.isNone model.display_name && model.avatar = Nothing)
      in
      let save_button =
        Components.Button.primary ~submit:true ~is_disabled:disable_buttons
          (if model.saving then text @@ T.saving () else text @@ T.save ())
      in
      let reset_button =
        Components.Button.secondary ~on_click:Reset ~is_disabled:disable_buttons
          (text @@ T.cancel ())
      in
      div ~unique:"profile"
        [class' "grid h-full place-content-center"]
        [ Tea.Html.form
            [ onSubmit Save
            ; class'
                "mx-auto rounded-xl border-2 border-contrast-light \
                 bg-dominant-soft-light p-8 text-contrast-light \
                 dark:border-contrast-dark dark:bg-dominant-soft-dark \
                 dark:text-contrast-dark" ]
            [ h1
                [ class'
                    "mb-5 text-center text-2xl font-bold text-contrast-light \
                     dark:text-contrast-dark" ]
                [text @@ T.profile ()]
            ; div
                [class' "grid gap-8 "]
                [ avatar_upload_section model current_user
                ; display_name_section model ]
            ; div
                [class' "mt-8 flex flex-row justify-around"]
                [save_button; reset_button] ] ]
