type model = {current_file: Webapi.File.t option}

type msg =
  | SetDisplayName of string
  | PreviewAvatarUpload of Webapi.File.t
  | CancelAvatarUpload
  | SaveAvatarUpload
  | AvatarUploaded of (string, string) result
  | SetAvatarUrl of string
  | TriggerAvatarFileInput
[@@deriving accessors]

let init () = {current_file= None}

external file_type : Webapi.File.t -> string = "type" [@@mel.get]

let update model = function
  | SetDisplayName name ->
      Js.Console.log ("Setting display name to: " ^ name) ;
      Dom.Storage.setItem "displayName" name Dom.Storage.localStorage ;
      Matrix_client.client##setDisplayName name
      |> Js.Promise.then_ (fun _ ->
             Js.Console.log "Display name set successfully" ;
             Js.Promise.resolve () )
      |> Js.Promise.catch (fun e -> Js.Console.error e ; Js.Promise.resolve ())
      |> ignore ;
      (model, Tea.Cmd.none)
  | PreviewAvatarUpload file ->
      ({current_file= Some file}, Tea.Cmd.none)
  | CancelAvatarUpload ->
      ({current_file= None}, Tea.Cmd.none)
  | SaveAvatarUpload ->
      let cmd =
        match model.current_file with
        | Some file ->
            Matrix.upload_file file
            |. Tea_promise.result (fun result -> AvatarUploaded result)
        | None ->
            Tea.Cmd.none
      in
      (model, cmd)
  | AvatarUploaded (Ok mxc) ->
      let () = Js.Console.log ("Avatar uploaded successfully: " ^ mxc) in
      ({current_file= None}, Tea.Cmd.msg (SetAvatarUrl mxc))
  | AvatarUploaded (Error error) ->
      let () = Js.Console.error ("Avatar upload failed: " ^ error) in
      ({current_file= None}, Tea.Cmd.none)
  | SetAvatarUrl url ->
      Js.Console.log ("Setting avatar url to: " ^ url) ;
      Matrix_client.client##setAvatarUrl url
      |> Js.Promise.then_ (fun _ ->
             Js.Console.log "Avatar URL set successfully" ;
             Js.Promise.resolve () )
      |> Js.Promise.catch (fun e -> Js.Console.error e ; Js.Promise.resolve ())
      |> ignore ;
      (model, Tea.Cmd.none)
  | TriggerAvatarFileInput ->
      let () =
        Html.get_element_by_id "avatar_upload_input"
        |. Belt.Option.flatMap Webapi.Dom.Element.asHtmlElement
        |. Belt.Option.forEach (fun input -> Webapi.Dom.HtmlElement.click input)
      in
      (model, Tea.Cmd.none)

let view model =
  let display_name_value =
    Dom.Storage.getItem "displayName" Dom.Storage.localStorage
    |. Belt.Option.getWithDefault ""
  in
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let open Tea.Html.Events in
  let display_name_section =
    div
      [class' "grid"]
      [ label [for' "displayName-field"; class' "p-2"] [text "Display Name"]
      ; input'
          [ class' "bg-dominant-light p-2 dark:bg-dominant-dark"
          ; id "displayName-field"
          ; type' "text"
          ; value display_name_value
          ; onInput setDisplayName ]
          [] ]
  in
  let avatar_upload_section =
    let avatar_preview = function
      | Some file ->
          if Js.String.startsWith ~prefix:"image/" (file_type file) then
            img
              [ src (Webapi.Url.createObjectURL file)
              ; class' "max-h-48 max-w-48 rounded-full" ]
              []
          else noNode
      | None ->
          noNode
    in
    div
      [class' "grid"]
      [ label [for' "avatar-upload-field"; class' "p-2"] [text "Avatar"]
      ; div
          [class' "flex items-center gap-4"]
          [ div
              [ class'
                  "flex aspect-square items-center justify-center rounded-full \
                   bg-dominant-dark p-2 w-24 h-24" ]
              [avatar_preview model.current_file]
          ; input'
              [ type' "file"
              ; class' "hidden"
              ; accept "image/*"
              ; id "avatar_upload_input"
              ; onCB ~key:"avatar_upload_input_change" "change" (fun event ->
                    match Html.files (Webapi.Dom.Event.target event) with
                    | [|file|] ->
                        Some (PreviewAvatarUpload file)
                    | _ ->
                        None ) ]
              []
          ; button
              [class' "btn"; onClick TriggerAvatarFileInput]
              [text "Choose File"]
          ; ( if model.current_file |> Belt.Option.isSome then
                button [class' "btn"; onClick SaveAvatarUpload] [text "Upload"]
              else noNode )
          ; ( if model.current_file |> Belt.Option.isSome then
                button [class' "btn"; onClick CancelAvatarUpload] [text "Cancel"]
              else noNode ) ] ]
  in
  div ~unique:"user-settings"
    [class' "grid h-full place-content-center"]
    [ div
        [ class'
            "cut-corners-borders mx-auto border-contrast-light \
             bg-dominant-soft-light p-10 dark:bg-dominant-soft-dark \
             dark:cut-corners-borders-dark" ]
        [ h1
            [ class'
                "mb-5 text-center text-2xl font-bold text-contrast-light \
                 dark:text-contrast-dark" ]
            [text "User Settings"]
        ; display_name_section
        ; avatar_upload_section ] ]
