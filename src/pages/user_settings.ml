type model =
  { current_file: Webapi.File.t option
  ; new_display_name: string option
  ; avatar_url: string option
  ; uploading: bool }

type msg =
  | SetDisplayName of string
  | SaveDisplayName
  | DisplayNameSet of (unit, string) result
  | CancelDisplayName
  | PreviewAvatarUpload of Webapi.File.t
  | CancelAvatarUpload
  | SaveAvatarUpload
  | AvatarUploaded of (string, string) result
  | SetAvatarUrl of string
  | AvatarUrlSet of (unit, string) result
  | TriggerAvatarFileInput
[@@deriving accessors]

let init () =
  { current_file= None
  ; new_display_name= None
  ; avatar_url= None
  ; uploading= false }

external file_type : Webapi.File.t -> string = "type" [@@mel.get]

let avatar_url_from_mxc avatar_mxc =
  let homeserver_url = Matrix_client.client##getHomeserverUrl () in
  Matrix_sdk.Client.get_http_uri_for_mxc homeserver_url ~mxc:avatar_mxc
    ~width:(Js.Undefined.return 100) ~height:(Js.Undefined.return 100)
    ~resize_method:(Js.Undefined.return "scale")
    ~allow_direct_links:true ()

let update model = function
  | SetDisplayName name ->
      ({model with new_display_name= Some name}, Tea.Cmd.none)
  | SaveDisplayName ->
      let name = match model.new_display_name with Some n -> n | None -> "" in
      Js.Console.log ("Setting display name to: " ^ name) ;
      let cmd =
        Matrix_client.client##setDisplayName name
        |. Tea_promise.result displayNameSet
      in
      (model, cmd)
  | DisplayNameSet (Ok ()) ->
      Js.Console.log "Display name set successfully" ;
      (model, Tea.Cmd.none)
  | DisplayNameSet (Error error) ->
      Js.Console.error ("Failed to set display name: " ^ error) ;
      (model, Tea.Cmd.none)
  | CancelDisplayName ->
      ({model with new_display_name= None}, Tea.Cmd.none)
  | PreviewAvatarUpload file ->
      ({model with current_file= Some file}, Tea.Cmd.none)
  | CancelAvatarUpload ->
      ({model with current_file= None}, Tea.Cmd.none)
  | SaveAvatarUpload ->
      let cmd =
        match model.current_file with
        | Some file ->
            Matrix.upload_file file |. Tea_promise.result avatarUploaded
        | None ->
            Tea.Cmd.none
      in
      ({model with current_file= model.current_file; uploading= true}, cmd)
  | AvatarUploaded (Ok mxc) ->
      let () = Js.Console.log ("Avatar uploaded successfully: " ^ mxc) in
      ( {model with current_file= None; uploading= false}
      , Tea.Cmd.msg (SetAvatarUrl mxc) )
  | AvatarUploaded (Error error) ->
      let () = Js.Console.error ("Avatar upload failed: " ^ error) in
      ({model with uploading= false}, Tea.Cmd.none)
  | SetAvatarUrl mxc ->
      let url = avatar_url_from_mxc mxc in
      let cmd =
        Matrix_client.client##setAvatarUrl url
        |. Tea_promise.result avatarUrlSet
      in
      ({model with avatar_url= Some url}, cmd)
  | AvatarUrlSet (Ok _) ->
      (model, Tea_cmd.none)
  | AvatarUrlSet (Error _) ->
      (model, Tea_cmd.none)
  | TriggerAvatarFileInput ->
      let () =
        Html.get_element_by_id "avatar_upload_input"
        |. Belt.Option.flatMap Webapi.Dom.Element.asHtmlElement
        |. Belt.Option.forEach (fun input -> Webapi.Dom.HtmlElement.click input)
      in
      (model, Tea.Cmd.none)

let view model =
  let original_avatar_mxc_opt =
    Matrix.current_user ()
    |. Belt.Option.flatMap (function user ->
           user##avatarUrl |> Js.Undefined.toOption )
  in
  let original_avatar_url_opt =
    match original_avatar_mxc_opt with
    | Some mxc ->
        Some (avatar_url_from_mxc mxc)
    | None ->
        None
  in
  let original_display_name =
    match Matrix.current_user_name Matrix.Client.client with
    | Some name ->
        name
    | None ->
        ""
  in
  let display_name_value =
    match model.new_display_name with
    | None ->
        original_display_name
    | Some name ->
        name
  in
  let is_display_name_changed =
    not (String.equal display_name_value original_display_name)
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
          [ button
              [ class'
                  ( "rounded-lg border-2 px-4 py-2 font-bold shadow \
                     bg-contrast-light text-dominant-soft-light \
                     dark:bg-contrast-dark dark:text-dominant-soft-dark"
                  ^
                  if is_display_name_changed then
                    " cursor-pointer hover:shadow-md hover:bg-contrast-medium \
                     hover:text-dominant-light \
                     dark:hover:bg-contrast-soft-dark \
                     dark:hover:text-dominant-dark"
                  else "" )
              ; onClick SaveDisplayName
              ; disabled (not is_display_name_changed) ]
              [text "Save"]
          ; button
              [ class'
                  ( "rounded-lg border-2 px-4 py-2 font-bold shadow \
                     bg-dominant-light dark:bg-dominant-soft-dark"
                  ^
                  if is_display_name_changed then
                    " cursor-pointer hover:shadow-md \
                     hover:bg-dominant-soft-light dark:hover:bg-dominant-dark"
                  else " cursor-not-allowed" )
              ; disabled (not is_display_name_changed)
              ; onClick CancelDisplayName ]
              [text "Cancel"] ] ]
  in
  let avatar_upload_section =
    let effective_avatar_url = function
      | Some file ->
          if Js.String.startsWith ~prefix:"image/" (file_type file) then
            Some (Webapi.Url.createObjectURL file)
          else original_avatar_url_opt
      | None -> (
        match model.avatar_url with
        | Some url ->
            Some url
        | None ->
            original_avatar_url_opt )
    in
    let avatar_preview file =
      match effective_avatar_url file with
      | Some url ->
          img
            [src url; onClick triggerAvatarFileInput; class' "max-h-48 max-w-48"]
            []
      | None ->
          noNode
    in
    div
      [class' "grid"]
      [ label [for' "avatar-upload-field"; class' "p-2"] [text "Avatar"]
      ; div
          [class' "flex items-center gap-4"]
          [ div [class' "p-2"] [avatar_preview model.current_file]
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
              [ class'
                  "cursor-pointer rounded-lg border-2 px-4 py-2 font-bold \
                   shadow hover:shadow-md bg-contrast-light \
                   text-dominant-soft-light hover:bg-contrast-medium \
                   hover:text-dominant-light dark:bg-contrast-dark \
                   dark:text-dominant-soft-dark \
                   dark:hover:bg-contrast-soft-dark \
                   dark:hover:text-dominant-dark"
              ; onClick triggerAvatarFileInput ]
              [text "Choose File"]
          ; ( if model.current_file |> Belt.Option.isSome then
                if model.uploading then
                  button
                    [ class'
                        "rounded-lg border-2 px-4 py-2 font-bold bg-gray-300 \
                         text-gray-600 cursor-not-allowed dark:bg-gray-600 \
                         dark:text-gray-300"
                    ; disabled true ]
                    [text "Uploading..."]
                else
                  button
                    [ class'
                        "cursor-pointer rounded-lg border-2 px-4 py-2 \
                         font-bold shadow hover:shadow-md bg-contrast-light \
                         text-dominant-soft-light hover:bg-contrast-medium \
                         hover:text-dominant-light dark:bg-contrast-dark \
                         dark:text-dominant-soft-dark \
                         dark:hover:bg-contrast-soft-dark \
                         dark:hover:text-dominant-dark"
                    ; onClick SaveAvatarUpload ]
                    [text "Upload"]
              else noNode )
          ; ( if model.current_file |> Belt.Option.isSome then
                button
                  [ class'
                      "cursor-pointer rounded-lg border-2 px-4 py-2 font-bold \
                       shadow hover:shadow-md bg-dominant-light \
                       hover:bg-dominant-soft-light dark:bg-dominant-soft-dark \
                       dark:hover:bg-dominant-dark"
                  ; onClick CancelAvatarUpload ]
                  [text "Cancel"]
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
