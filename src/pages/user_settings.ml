open Matrix

type model =
  { current_file: Webapi.File.t option
  ; display_name: string
  ; avatar_url: string option }

type msg =
  | SetDisplayName of string
  | SaveDisplayName
  | CancelDisplayName
  | PreviewAvatarUpload of Webapi.File.t
  | CancelAvatarUpload
  | SaveAvatarUpload
  | AvatarUploaded of (string, string) result
  | SetAvatarUrl of string
  | TriggerAvatarFileInput
[@@deriving accessors]

let init () =
  let avatar_url =
    let homeserver_url = Matrix_client.client##getHomeserverUrl () in
    Matrix.current_user ()
    |. Belt.Option.flatMap (function user ->
           user##avatarUrl |> Js.Undefined.toOption )
    |. Belt.Option.flatMap (function avatar_url ->
           Some
             (Matrix_sdk.Client.get_http_uri_for_mxc homeserver_url
                ~mxc:avatar_url ~width:(Js.Undefined.return 100)
                ~height:(Js.Undefined.return 100)
                ~resize_method:(Js.Undefined.return "scale")
                ~allow_direct_links:true () ) )
  in
  {current_file= None; display_name= ""; avatar_url}

external file_type : Webapi.File.t -> string = "type" [@@mel.get]

let update model = function
  | SetDisplayName name ->
      ({model with display_name= name}, Tea.Cmd.none)
  | SaveDisplayName ->
      let name = model.display_name in
      Js.Console.log ("Setting display name to: " ^ name) ;
      Matrix_client.client##setDisplayName name
      |> Js.Promise.then_ (fun _ ->
             Js.Console.log "Display name set successfully" ;
             Js.Promise.resolve () )
      |> Js.Promise.catch (fun e -> Js.Console.error e ; Js.Promise.resolve ())
      |> ignore ;
      (model, Tea.Cmd.none)
  | CancelDisplayName ->
      ( { model with
          display_name=
            current_user_name Matrix_client.client
            |. Belt.Option.getWithDefault "" }
      , Tea.Cmd.none )
  | PreviewAvatarUpload file ->
      ({model with current_file= Some file}, Tea.Cmd.none)
  | CancelAvatarUpload ->
      ({model with current_file= None}, Tea.Cmd.none)
  | SaveAvatarUpload ->
      let cmd =
        match model.current_file with
        | Some file ->
            Matrix.upload_file file
            |. Tea_promise.result (fun result -> AvatarUploaded result)
        | None ->
            Tea.Cmd.none
      in
      ({model with current_file= model.current_file}, cmd)
  | AvatarUploaded (Ok mxc) ->
      let () = Js.Console.log ("Avatar uploaded successfully: " ^ mxc) in
      ({model with current_file= None}, Tea.Cmd.msg (SetAvatarUrl mxc))
  | AvatarUploaded (Error error) ->
      let () = Js.Console.error ("Avatar upload failed: " ^ error) in
      (model, Tea.Cmd.none)
  | SetAvatarUrl url ->
      Js.Console.log ("Setting avatar url to: " ^ url) ;
      Matrix_client.client##setAvatarUrl url
      |> Js.Promise.then_ (fun _ ->
             Js.Console.log "Avatar URL set successfully" ;
             Js.Promise.resolve () )
      |> Js.Promise.catch (fun e -> Js.Console.error e ; Js.Promise.resolve ())
      |> ignore ;
      ({model with avatar_url= Some url}, Tea.Cmd.none)
  | TriggerAvatarFileInput ->
      let () =
        Html.get_element_by_id "avatar_upload_input"
        |. Belt.Option.flatMap Webapi.Dom.Element.asHtmlElement
        |. Belt.Option.forEach (fun input -> Webapi.Dom.HtmlElement.click input)
      in
      (model, Tea.Cmd.none)

let view model =
  let current_display_name =
    match Matrix.current_user_name Matrix.Client.client with
    | Some name ->
        name
    | None ->
        ""
  in
  let display_name_value =
    match model.display_name with
    | "" ->
        current_display_name
    | _ ->
        model.display_name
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
          []
      ; div
          [class' "flex gap-2 justify-end"]
          [ button [class' "btn"; onClick SaveDisplayName] [text "Save"]
          ; button [class' "btn"; onClick CancelDisplayName] [text "Cancel"] ]
      ]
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
      | None -> (
        match model.avatar_url with
        | Some url ->
            img [src url; class' "max-h-48 max-w-48 rounded-full"] []
        | None ->
            noNode )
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
