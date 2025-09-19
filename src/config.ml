external env : string = "import.meta.env.MODE"

external base_url : string = "import.meta.env.BASE_URL"

external is_prod : bool = "import.meta.env.PROD"

external is_dev : bool = "import.meta.env.DEV"

external version : string = "import.meta.env.VITE_VERSION"

external matrix_url : string = "import.meta.env.VITE_MATRIX_URL"

external matrix_domain : string = "import.meta.env.VITE_MATRIX_DOMAIN"

external enable_oidc : bool = "import.meta.env.VITE_ENABLE_OIDC"

external tauri_platform : string option = "import.meta.env.TAURI_ENV_PLATFORM"
[@@mel.return nullable]

type platform = Linux | Darwin | Windows | Android | IOS | Web

let platform =
  match tauri_platform with
  | Some "linux" ->
      Linux
  | Some "darwin" ->
      Darwin
  | Some "windows" ->
      Windows
  | Some "android" ->
      Android
  | Some "ios" ->
      IOS
  | Some _ | None ->
      Web

let is_web = platform = Web

(* let native_homepage = "https://imago.technostructures.org" *)
let native_homepage = "https://technostructures.org/projects/posca"
let native_logo = "https://technostructures.org/app/uploads/2025/09/pwa-192x192-1.png"

let native_identifier = "org.technostructures.imago"
