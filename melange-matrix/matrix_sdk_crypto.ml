[@@@uncurried ]
[@@@warning "-27-32-33-44"]
open Ts2ocaml
module UniffiByteArray = Uniffi_bindgen_react_native.Export.UniffiByteArray
module RustBuffer = Uniffi_bindgen_react_native.Export.RustBuffer
module LoginQrCodeDecodeError_Tags =
  struct
    type nonrec t =
      | NotEnoughData [@as "NotEnoughData"]
      | NotUtf8 [@as "NotUtf8"]
      | UrlParse [@as "UrlParse"]
      | InvalidMode [@as "InvalidMode"]
      | InvalidVersion [@as "InvalidVersion"]
      | Base64 [@as "Base64"]
      | InvalidPrefix [@as "InvalidPrefix"]
    module NotEnoughData = struct type nonrec t = t end
    module NotUtf8 = struct type nonrec t = t end
    module UrlParse = struct type nonrec t = t end
    module InvalidMode = struct type nonrec t = t end
    module InvalidVersion = struct type nonrec t = t end
    module Base64 = struct type nonrec t = t end
    module InvalidPrefix = struct type nonrec t = t end
  end
module LoginQrCodeDecodeError =
  struct
    module AnonymousInterface9 =
      struct
        type nonrec t
        external tag : t -> LoginQrCodeDecodeError_Tags.NotUtf8.t = "tag"
        [@@get ]
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          tag:((LoginQrCodeDecodeError_Tags.NotUtf8.t)[@ns.namedArgLoc ]) ->
            name:((string)[@ns.namedArgLoc ]) ->
              message:((string)[@ns.namedArgLoc ]) ->
                ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    module AnonymousInterface8 =
      struct
        type nonrec t
        external tag :
          t -> LoginQrCodeDecodeError_Tags.NotEnoughData.t = "tag"[@@get ]
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          tag:((LoginQrCodeDecodeError_Tags.NotEnoughData.t)[@ns.namedArgLoc
                                                              ])
            ->
            name:((string)[@ns.namedArgLoc ]) ->
              message:((string)[@ns.namedArgLoc ]) ->
                ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    module AnonymousInterface7 =
      struct
        type nonrec t
        external tag :
          t -> LoginQrCodeDecodeError_Tags.InvalidVersion.t = "tag"[@@get ]
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          tag:((LoginQrCodeDecodeError_Tags.InvalidVersion.t)[@ns.namedArgLoc
                                                               ])
            ->
            name:((string)[@ns.namedArgLoc ]) ->
              message:((string)[@ns.namedArgLoc ]) ->
                ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    module AnonymousInterface6 =
      struct
        type nonrec t
        external tag :
          t -> LoginQrCodeDecodeError_Tags.InvalidPrefix.t = "tag"[@@get ]
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          tag:((LoginQrCodeDecodeError_Tags.InvalidPrefix.t)[@ns.namedArgLoc
                                                              ])
            ->
            name:((string)[@ns.namedArgLoc ]) ->
              message:((string)[@ns.namedArgLoc ]) ->
                ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    module AnonymousInterface5 =
      struct
        type nonrec t
        external tag : t -> LoginQrCodeDecodeError_Tags.InvalidMode.t = "tag"
        [@@get ]
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          tag:((LoginQrCodeDecodeError_Tags.InvalidMode.t)[@ns.namedArgLoc ])
            ->
            name:((string)[@ns.namedArgLoc ]) ->
              message:((string)[@ns.namedArgLoc ]) ->
                ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    module AnonymousInterface4 =
      struct
        type nonrec t
        external tag : t -> LoginQrCodeDecodeError_Tags.Base64.t = "tag"
        [@@get ]
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          tag:((LoginQrCodeDecodeError_Tags.Base64.t)[@ns.namedArgLoc ]) ->
            name:((string)[@ns.namedArgLoc ]) ->
              message:((string)[@ns.namedArgLoc ]) ->
                ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    module AnonymousInterface38 =
      struct
        module AnonymousInterface10 =
          struct
            type nonrec t
            external tag :
              t -> LoginQrCodeDecodeError_Tags.UrlParse.t = "tag"[@@get ]
            external get_name : t -> string = "name"[@@get ]
            external set_name : t -> string -> unit = "name"[@@set ]
            external get_message : t -> string = "message"[@@get ]
            external set_message : t -> string -> unit = "message"[@@set ]
            external get_stack : t -> string option = "stack"[@@get ]
            [@@return nullable]
            external set_stack : t -> string option -> unit = "stack"
            [@@set ]
            external make :
              tag:((LoginQrCodeDecodeError_Tags.UrlParse.t)[@ns.namedArgLoc ])
                ->
                name:((string)[@ns.namedArgLoc ]) ->
                  message:((string)[@ns.namedArgLoc ]) ->
                    ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
          end
        type nonrec t
        let (make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface10.t)
          =
          fun t ->
            fun ~message:((message)[@ns.namedArgLoc ]) ->
              [%raw {js|new t(message)|js}]
        external instanceOf :
          t -> e:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((function')[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@mel.send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@mel.send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    module AnonymousInterface36 =
      struct
        module AnonymousInterface9 =
          struct
            type nonrec t
            external tag : t -> LoginQrCodeDecodeError_Tags.NotUtf8.t = "tag"
            [@@get ]
            external get_name : t -> string = "name"[@@get ]
            external set_name : t -> string -> unit = "name"[@@set ]
            external get_message : t -> string = "message"[@@get ]
            external set_message : t -> string -> unit = "message"[@@set ]
            external get_stack : t -> string option = "stack"[@@get ]
            [@@return nullable]
            external set_stack : t -> string option -> unit = "stack"
            [@@set ]
            external make :
              tag:((LoginQrCodeDecodeError_Tags.NotUtf8.t)[@ns.namedArgLoc ])
                ->
                name:((string)[@ns.namedArgLoc ]) ->
                  message:((string)[@ns.namedArgLoc ]) ->
                    ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
          end
        type nonrec t
        let (make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface9.t)
          =
          fun t ->
            fun ~message:((message)[@ns.namedArgLoc ]) ->
              [%raw {js|new t(message)|js}]
        external instanceOf :
          t -> e:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((function')[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@mel.send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@mel.send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    module AnonymousInterface34 =
      struct
        module AnonymousInterface8 =
          struct
            type nonrec t
            external tag :
              t -> LoginQrCodeDecodeError_Tags.NotEnoughData.t = "tag"
            [@@get ]
            external get_name : t -> string = "name"[@@get ]
            external set_name : t -> string -> unit = "name"[@@set ]
            external get_message : t -> string = "message"[@@get ]
            external set_message : t -> string -> unit = "message"[@@set ]
            external get_stack : t -> string option = "stack"[@@get ]
            [@@return nullable]
            external set_stack : t -> string option -> unit = "stack"
            [@@set ]
            external make :
              tag:((LoginQrCodeDecodeError_Tags.NotEnoughData.t)[@ns.namedArgLoc
                                                                  ])
                ->
                name:((string)[@ns.namedArgLoc ]) ->
                  message:((string)[@ns.namedArgLoc ]) ->
                    ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
          end
        type nonrec t
        let (make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface8.t)
          =
          fun t ->
            fun ~message:((message)[@ns.namedArgLoc ]) ->
              [%raw {js|new t(message)|js}]
        external instanceOf :
          t -> e:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((function')[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@mel.send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@mel.send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    module AnonymousInterface32 =
      struct
        module AnonymousInterface7 =
          struct
            type nonrec t
            external tag :
              t -> LoginQrCodeDecodeError_Tags.InvalidVersion.t = "tag"
            [@@get ]
            external get_name : t -> string = "name"[@@get ]
            external set_name : t -> string -> unit = "name"[@@set ]
            external get_message : t -> string = "message"[@@get ]
            external set_message : t -> string -> unit = "message"[@@set ]
            external get_stack : t -> string option = "stack"[@@get ]
            [@@return nullable]
            external set_stack : t -> string option -> unit = "stack"
            [@@set ]
            external make :
              tag:((LoginQrCodeDecodeError_Tags.InvalidVersion.t)[@ns.namedArgLoc
                                                                   ])
                ->
                name:((string)[@ns.namedArgLoc ]) ->
                  message:((string)[@ns.namedArgLoc ]) ->
                    ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
          end
        type nonrec t
        let (make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface7.t)
          =
          fun t ->
            fun ~message:((message)[@ns.namedArgLoc ]) ->
              [%raw {js|new t(message)|js}]
        external instanceOf :
          t -> e:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((function')[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@mel.send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@mel.send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    module AnonymousInterface30 =
      struct
        module AnonymousInterface6 =
          struct
            type nonrec t
            external tag :
              t -> LoginQrCodeDecodeError_Tags.InvalidPrefix.t = "tag"
            [@@get ]
            external get_name : t -> string = "name"[@@get ]
            external set_name : t -> string -> unit = "name"[@@set ]
            external get_message : t -> string = "message"[@@get ]
            external set_message : t -> string -> unit = "message"[@@set ]
            external get_stack : t -> string option = "stack"[@@get ]
            [@@return nullable]
            external set_stack : t -> string option -> unit = "stack"
            [@@set ]
            external make :
              tag:((LoginQrCodeDecodeError_Tags.InvalidPrefix.t)[@ns.namedArgLoc
                                                                  ])
                ->
                name:((string)[@ns.namedArgLoc ]) ->
                  message:((string)[@ns.namedArgLoc ]) ->
                    ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
          end
        type nonrec t
        let (make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface6.t)
          =
          fun t ->
            fun ~message:((message)[@ns.namedArgLoc ]) ->
              [%raw {js|new t(message)|js}]
        external instanceOf :
          t -> e:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((function')[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@mel.send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@mel.send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    module AnonymousInterface28 =
      struct
        module AnonymousInterface5 =
          struct
            type nonrec t
            external tag :
              t -> LoginQrCodeDecodeError_Tags.InvalidMode.t = "tag"[@@get ]
            external get_name : t -> string = "name"[@@get ]
            external set_name : t -> string -> unit = "name"[@@set ]
            external get_message : t -> string = "message"[@@get ]
            external set_message : t -> string -> unit = "message"[@@set ]
            external get_stack : t -> string option = "stack"[@@get ]
            [@@return nullable]
            external set_stack : t -> string option -> unit = "stack"
            [@@set ]
            external make :
              tag:((LoginQrCodeDecodeError_Tags.InvalidMode.t)[@ns.namedArgLoc
                                                                ])
                ->
                name:((string)[@ns.namedArgLoc ]) ->
                  message:((string)[@ns.namedArgLoc ]) ->
                    ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
          end
        type nonrec t
        let (make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface5.t)
          =
          fun t ->
            fun ~message:((message)[@ns.namedArgLoc ]) ->
              [%raw {js|new t(message)|js}]
        external instanceOf :
          t -> e:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((function')[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@mel.send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@mel.send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    module AnonymousInterface26 =
      struct
        module AnonymousInterface4 =
          struct
            type nonrec t
            external tag : t -> LoginQrCodeDecodeError_Tags.Base64.t = "tag"
            [@@get ]
            external get_name : t -> string = "name"[@@get ]
            external set_name : t -> string -> unit = "name"[@@set ]
            external get_message : t -> string = "message"[@@get ]
            external set_message : t -> string -> unit = "message"[@@set ]
            external get_stack : t -> string option = "stack"[@@get ]
            [@@return nullable]
            external set_stack : t -> string option -> unit = "stack"
            [@@set ]
            external make :
              tag:((LoginQrCodeDecodeError_Tags.Base64.t)[@ns.namedArgLoc ])
                ->
                name:((string)[@ns.namedArgLoc ]) ->
                  message:((string)[@ns.namedArgLoc ]) ->
                    ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
          end
        type nonrec t
        let (make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface4.t)
          =
          fun t ->
            fun ~message:((message)[@ns.namedArgLoc ]) ->
              [%raw {js|new t(message)|js}]
        external instanceOf :
          t -> e:((any)[@ns.namedArgLoc ]) -> bool = "instanceOf"[@@mel.send ]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((function')[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@mel.send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@mel.send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    module AnonymousInterface10 =
      struct
        type nonrec t
        external tag : t -> LoginQrCodeDecodeError_Tags.UrlParse.t = "tag"
        [@@get ]
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          tag:((LoginQrCodeDecodeError_Tags.UrlParse.t)[@ns.namedArgLoc ]) ->
            name:((string)[@ns.namedArgLoc ]) ->
              message:((string)[@ns.namedArgLoc ]) ->
                ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    type nonrec t = any InstanceType.t
    external notEnoughData : AnonymousInterface34.t = "NotEnoughData"
    [@@mel.module "matrix_sdk_crypto"][@@scope "LoginQrCodeDecodeError"][@@val ]
    external notUtf8 : AnonymousInterface36.t = "NotUtf8"[@@mel.module
                                                           "matrix_sdk_crypto"]
    [@@scope "LoginQrCodeDecodeError"][@@val ]
    external urlParse : AnonymousInterface38.t = "UrlParse"[@@mel.module
                                                             "matrix_sdk_crypto"]
    [@@scope "LoginQrCodeDecodeError"][@@val ]
    external invalidMode : AnonymousInterface28.t = "InvalidMode"[@@mel.module
                                                                   "matrix_sdk_crypto"]
    [@@scope "LoginQrCodeDecodeError"][@@val ]
    external invalidVersion : AnonymousInterface32.t = "InvalidVersion"
    [@@mel.module "matrix_sdk_crypto"][@@scope "LoginQrCodeDecodeError"][@@val ]
    external base64 : AnonymousInterface26.t = "Base64"[@@mel.module
                                                         "matrix_sdk_crypto"]
    [@@scope "LoginQrCodeDecodeError"][@@val ]
    external invalidPrefix : AnonymousInterface30.t = "InvalidPrefix"
    [@@mel.module "matrix_sdk_crypto"][@@scope "LoginQrCodeDecodeError"][@@val ]
    external instanceOf : any -> bool = "instanceOf"[@@mel.module
                                                      "matrix_sdk_crypto"]
    [@@scope "LoginQrCodeDecodeError"][@@val ]
  end
module TrustRequirement =
  struct
    type nonrec t =
      | Untrusted [@as 0]
      | CrossSignedOrLegacy [@as 1]
      | CrossSigned [@as 2]
    module Untrusted = struct type nonrec t = t end
    module CrossSignedOrLegacy = struct type nonrec t = t end
    module CrossSigned = struct type nonrec t = t end
  end
module DecryptionSettings =
  struct
    module AnonymousInterface40 =
      struct
        type nonrec t
        external get_senderDeviceTrustRequirement :
          t -> TrustRequirement.t = "senderDeviceTrustRequirement"[@@get ]
        external set_senderDeviceTrustRequirement :
          t -> TrustRequirement.t -> unit = "senderDeviceTrustRequirement"
        [@@set ]
        external make :
          senderDeviceTrustRequirement:((TrustRequirement.t)[@ns.namedArgLoc
                                                              ])
            -> t = ""[@@obj ]
      end
    type nonrec t = AnonymousInterface40.t
  end
module AnonymousInterface39 =
  struct
    type nonrec t
    external create :
      t ->
        partial:(((DecryptionSettings.t Partial.t,
                    (DecryptionSettings.t, never) Omit.t Required.t)
                    Intersection.t2)[@ns.namedArgLoc ])
          -> DecryptionSettings.t = "create"[@@mel.send ]
    external new' :
      t ->
        partial:(((DecryptionSettings.t Partial.t,
                    (DecryptionSettings.t, never) Omit.t Required.t)
                    Intersection.t2)[@ns.namedArgLoc ])
          -> DecryptionSettings.t = "new"[@@mel.send ]
    external defaults : t -> DecryptionSettings.t Partial.t = "defaults"
    [@@mel.send ]
    external make :
      create:(((DecryptionSettings.t Partial.t,
                 (DecryptionSettings.t, never) Omit.t Required.t)
                 Intersection.t2 -> DecryptionSettings.t)[@ns.namedArgLoc ])
        ->
        new':(((DecryptionSettings.t Partial.t,
                (DecryptionSettings.t, never) Omit.t Required.t)
                Intersection.t2 -> DecryptionSettings.t)[@ns.namedArgLoc ])
          ->
          defaults:((unit -> DecryptionSettings.t Partial.t)[@ns.namedArgLoc
                                                              ])
            -> t = ""[@@obj ]
  end
module UtdCause =
  struct
    type nonrec t =
      | Unknown [@as 0]
      | SentBeforeWeJoined [@as 1]
      | VerificationViolation [@as 2]
      | UnsignedDevice [@as 3]
      | UnknownDevice [@as 4]
      | HistoricalMessageAndBackupIsDisabled [@as 5]
      | WithheldForUnverifiedOrInsecureDevice [@as 6]
      | WithheldBySender [@as 7]
      | HistoricalMessageAndDeviceIsUnverified [@as 8]
    module Unknown = struct type nonrec t = t end
    module SentBeforeWeJoined = struct type nonrec t = t end
    module VerificationViolation = struct type nonrec t = t end
    module UnsignedDevice = struct type nonrec t = t end
    module UnknownDevice = struct type nonrec t = t end
    module HistoricalMessageAndBackupIsDisabled =
      struct type nonrec t = t end
    module WithheldForUnverifiedOrInsecureDevice =
      struct type nonrec t = t end
    module WithheldBySender = struct type nonrec t = t end
    module HistoricalMessageAndDeviceIsUnverified =
      struct type nonrec t = t end
  end
module AnonymousInterface24 =
  struct
    type nonrec t
    external read :
      t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> UtdCause.t = "read"
    [@@mel.send ]
    external write :
      t ->
        value:((UtdCause.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@mel.send ]
    external allocationSize :
      t -> value:((UtdCause.t)[@ns.namedArgLoc ]) -> float = "allocationSize"
    [@@mel.send ]
    external lift :
      t -> value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> UtdCause.t =
        "lift"[@@mel.send ]
    external lower :
      t -> value:((UtdCause.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t =
        "lower"[@@mel.send ]
  end
module AnonymousInterface22 =
  struct
    type nonrec t
    external read :
      t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> TrustRequirement.t =
        "read"[@@mel.send ]
    external write :
      t ->
        value:((TrustRequirement.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@mel.send ]
    external allocationSize :
      t -> value:((TrustRequirement.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@mel.send ]
    external lift :
      t ->
        value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> TrustRequirement.t =
        "lift"[@@mel.send ]
    external lower :
      t ->
        value:((TrustRequirement.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t =
        "lower"[@@mel.send ]
  end
module SignatureState =
  struct
    type nonrec t =
      | Missing [@as 0]
      | Invalid [@as 1]
      | ValidButNotTrusted [@as 2]
      | ValidAndTrusted [@as 3]
    module Missing = struct type nonrec t = t end
    module Invalid = struct type nonrec t = t end
    module ValidButNotTrusted = struct type nonrec t = t end
    module ValidAndTrusted = struct type nonrec t = t end
  end
module AnonymousInterface20 =
  struct
    type nonrec t
    external read :
      t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> SignatureState.t =
        "read"[@@mel.send ]
    external write :
      t ->
        value:((SignatureState.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@mel.send ]
    external allocationSize :
      t -> value:((SignatureState.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@mel.send ]
    external lift :
      t -> value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> SignatureState.t
        = "lift"[@@mel.send ]
    external lower :
      t -> value:((SignatureState.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
        = "lower"[@@mel.send ]
  end
module LocalTrust =
  struct
    type nonrec t =
      | Verified [@as 0]
      | BlackListed [@as 1]
      | Ignored [@as 2]
      | Unset [@as 3]
    module Verified = struct type nonrec t = t end
    module BlackListed = struct type nonrec t = t end
    module Ignored = struct type nonrec t = t end
    module Unset = struct type nonrec t = t end
  end
module AnonymousInterface18 =
  struct
    type nonrec t
    external read :
      t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> LocalTrust.t = "read"
    [@@mel.send ]
    external write :
      t ->
        value:((LocalTrust.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@mel.send ]
    external allocationSize :
      t -> value:((LocalTrust.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@mel.send ]
    external lift :
      t -> value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> LocalTrust.t =
        "lift"[@@mel.send ]
    external lower :
      t -> value:((LocalTrust.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t =
        "lower"[@@mel.send ]
  end
module IdentityState =
  struct
    type nonrec t =
      | Verified [@as 0]
      | Pinned [@as 1]
      | PinViolation [@as 2]
      | VerificationViolation [@as 3]
    module Verified = struct type nonrec t = t end
    module Pinned = struct type nonrec t = t end
    module PinViolation = struct type nonrec t = t end
    module VerificationViolation = struct type nonrec t = t end
  end
module AnonymousInterface16 =
  struct
    type nonrec t
    external read :
      t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> IdentityState.t =
        "read"[@@mel.send ]
    external write :
      t ->
        value:((IdentityState.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@mel.send ]
    external allocationSize :
      t -> value:((IdentityState.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@mel.send ]
    external lift :
      t -> value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> IdentityState.t =
        "lift"[@@mel.send ]
    external lower :
      t -> value:((IdentityState.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t =
        "lower"[@@mel.send ]
  end
module AnonymousInterface14 =
  struct
    type nonrec t
    external read :
      t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> DecryptionSettings.t =
        "read"[@@mel.send ]
    external write :
      t ->
        value:((DecryptionSettings.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@mel.send ]
    external allocationSize :
      t -> value:((DecryptionSettings.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@mel.send ]
    external lift :
      t ->
        value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> DecryptionSettings.t
        = "lift"[@@mel.send ]
    external lower :
      t ->
        value:((DecryptionSettings.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
        = "lower"[@@mel.send ]
  end
module CollectStrategy =
  struct
    type nonrec t =
      | AllDevices [@as 0]
      | ErrorOnVerifiedUserProblem [@as 1]
      | IdentityBasedStrategy [@as 2]
      | OnlyTrustedDevices [@as 3]
    module AllDevices = struct type nonrec t = t end
    module ErrorOnVerifiedUserProblem = struct type nonrec t = t end
    module IdentityBasedStrategy = struct type nonrec t = t end
    module OnlyTrustedDevices = struct type nonrec t = t end
  end
module AnonymousInterface12 =
  struct
    type nonrec t
    external read :
      t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> CollectStrategy.t =
        "read"[@@mel.send ]
    external write :
      t ->
        value:((CollectStrategy.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@mel.send ]
    external allocationSize :
      t -> value:((CollectStrategy.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@mel.send ]
    external lift :
      t -> value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> CollectStrategy.t
        = "lift"[@@mel.send ]
    external lower :
      t -> value:((CollectStrategy.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
        = "lower"[@@mel.send ]
  end
module AnonymousInterface1 =
  struct
    module AnonymousInterface24 =
      struct
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> UtdCause.t = "read"
        [@@mel.send ]
        external write :
          t ->
            value:((UtdCause.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((UtdCause.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t -> value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> UtdCause.t =
            "lift"[@@mel.send ]
        external lower :
          t -> value:((UtdCause.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t =
            "lower"[@@mel.send ]
      end
    module AnonymousInterface22 =
      struct
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> TrustRequirement.t
            = "read"[@@mel.send ]
        external write :
          t ->
            value:((TrustRequirement.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((TrustRequirement.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              TrustRequirement.t = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((TrustRequirement.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@mel.send ]
      end
    module AnonymousInterface20 =
      struct
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> SignatureState.t =
            "read"[@@mel.send ]
        external write :
          t ->
            value:((SignatureState.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((SignatureState.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> SignatureState.t
            = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((SignatureState.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
            = "lower"[@@mel.send ]
      end
    module AnonymousInterface18 =
      struct
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> LocalTrust.t =
            "read"[@@mel.send ]
        external write :
          t ->
            value:((LocalTrust.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((LocalTrust.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t -> value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> LocalTrust.t
            = "lift"[@@mel.send ]
        external lower :
          t -> value:((LocalTrust.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
            = "lower"[@@mel.send ]
      end
    module AnonymousInterface16 =
      struct
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> IdentityState.t =
            "read"[@@mel.send ]
        external write :
          t ->
            value:((IdentityState.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((IdentityState.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> IdentityState.t
            = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((IdentityState.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
            = "lower"[@@mel.send ]
      end
    module AnonymousInterface14 =
      struct
        type nonrec t
        external read :
          t ->
            from:((RustBuffer.t)[@ns.namedArgLoc ]) -> DecryptionSettings.t =
            "read"[@@mel.send ]
        external write :
          t ->
            value:((DecryptionSettings.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((DecryptionSettings.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              DecryptionSettings.t = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((DecryptionSettings.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@mel.send ]
      end
    module AnonymousInterface12 =
      struct
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> CollectStrategy.t =
            "read"[@@mel.send ]
        external write :
          t ->
            value:((CollectStrategy.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((CollectStrategy.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              CollectStrategy.t = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((CollectStrategy.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@mel.send ]
      end
    type nonrec t
    external get_FfiConverterTypeCollectStrategy :
      t -> AnonymousInterface12.t = "FfiConverterTypeCollectStrategy"
    [@@get ]
    external set_FfiConverterTypeCollectStrategy :
      t -> AnonymousInterface12.t -> unit = "FfiConverterTypeCollectStrategy"
    [@@set ]
    external get_FfiConverterTypeDecryptionSettings :
      t -> AnonymousInterface14.t = "FfiConverterTypeDecryptionSettings"
    [@@get ]
    external set_FfiConverterTypeDecryptionSettings :
      t -> AnonymousInterface14.t -> unit =
        "FfiConverterTypeDecryptionSettings"[@@set ]
    external get_FfiConverterTypeIdentityState :
      t -> AnonymousInterface16.t = "FfiConverterTypeIdentityState"[@@get ]
    external set_FfiConverterTypeIdentityState :
      t -> AnonymousInterface16.t -> unit = "FfiConverterTypeIdentityState"
    [@@set ]
    external get_FfiConverterTypeLocalTrust :
      t -> AnonymousInterface18.t = "FfiConverterTypeLocalTrust"[@@get ]
    external set_FfiConverterTypeLocalTrust :
      t -> AnonymousInterface18.t -> unit = "FfiConverterTypeLocalTrust"
    [@@set ]
    external get_FfiConverterTypeSignatureState :
      t -> AnonymousInterface20.t = "FfiConverterTypeSignatureState"[@@get ]
    external set_FfiConverterTypeSignatureState :
      t -> AnonymousInterface20.t -> unit = "FfiConverterTypeSignatureState"
    [@@set ]
    external get_FfiConverterTypeTrustRequirement :
      t -> AnonymousInterface22.t = "FfiConverterTypeTrustRequirement"
    [@@get ]
    external set_FfiConverterTypeTrustRequirement :
      t -> AnonymousInterface22.t -> unit =
        "FfiConverterTypeTrustRequirement"[@@set ]
    external get_FfiConverterTypeUtdCause :
      t -> AnonymousInterface24.t = "FfiConverterTypeUtdCause"[@@get ]
    external set_FfiConverterTypeUtdCause :
      t -> AnonymousInterface24.t -> unit = "FfiConverterTypeUtdCause"
    [@@set ]
    external make :
      ffiConverterTypeCollectStrategy:((AnonymousInterface12.t)[@ns.namedArgLoc
                                                                 ])
        ->
        ffiConverterTypeDecryptionSettings:((AnonymousInterface14.t)[@ns.namedArgLoc
                                                                    ])
          ->
          ffiConverterTypeIdentityState:((AnonymousInterface16.t)[@ns.namedArgLoc
                                                                   ])
            ->
            ffiConverterTypeLocalTrust:((AnonymousInterface18.t)[@ns.namedArgLoc
                                                                  ])
              ->
              ffiConverterTypeSignatureState:((AnonymousInterface20.t)
                [@ns.namedArgLoc ]) ->
                ffiConverterTypeTrustRequirement:((AnonymousInterface22.t)
                  [@ns.namedArgLoc ]) ->
                  ffiConverterTypeUtdCause:((AnonymousInterface24.t)[@ns.namedArgLoc
                                                                    ])
                    -> t = ""[@@obj ]
  end
module AnonymousInterface3 =
  struct
    module AnonymousInterface24 =
      struct
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> UtdCause.t = "read"
        [@@mel.send ]
        external write :
          t ->
            value:((UtdCause.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((UtdCause.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t -> value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> UtdCause.t =
            "lift"[@@mel.send ]
        external lower :
          t -> value:((UtdCause.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t =
            "lower"[@@mel.send ]
      end
    module AnonymousInterface22 =
      struct
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> TrustRequirement.t
            = "read"[@@mel.send ]
        external write :
          t ->
            value:((TrustRequirement.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((TrustRequirement.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              TrustRequirement.t = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((TrustRequirement.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@mel.send ]
      end
    module AnonymousInterface20 =
      struct
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> SignatureState.t =
            "read"[@@mel.send ]
        external write :
          t ->
            value:((SignatureState.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((SignatureState.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> SignatureState.t
            = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((SignatureState.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
            = "lower"[@@mel.send ]
      end
    module AnonymousInterface18 =
      struct
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> LocalTrust.t =
            "read"[@@mel.send ]
        external write :
          t ->
            value:((LocalTrust.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((LocalTrust.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t -> value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> LocalTrust.t
            = "lift"[@@mel.send ]
        external lower :
          t -> value:((LocalTrust.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
            = "lower"[@@mel.send ]
      end
    module AnonymousInterface16 =
      struct
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> IdentityState.t =
            "read"[@@mel.send ]
        external write :
          t ->
            value:((IdentityState.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((IdentityState.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> IdentityState.t
            = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((IdentityState.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
            = "lower"[@@mel.send ]
      end
    module AnonymousInterface14 =
      struct
        type nonrec t
        external read :
          t ->
            from:((RustBuffer.t)[@ns.namedArgLoc ]) -> DecryptionSettings.t =
            "read"[@@mel.send ]
        external write :
          t ->
            value:((DecryptionSettings.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((DecryptionSettings.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              DecryptionSettings.t = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((DecryptionSettings.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@mel.send ]
      end
    module AnonymousInterface12 =
      struct
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> CollectStrategy.t =
            "read"[@@mel.send ]
        external write :
          t ->
            value:((CollectStrategy.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((CollectStrategy.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              CollectStrategy.t = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((CollectStrategy.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@mel.send ]
      end
    module AnonymousInterface1 =
      struct
        module AnonymousInterface24 =
          struct
            type nonrec t
            external read :
              t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> UtdCause.t =
                "read"[@@mel.send ]
            external write :
              t ->
                value:((UtdCause.t)[@ns.namedArgLoc ]) ->
                  into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
            [@@mel.send ]
            external allocationSize :
              t -> value:((UtdCause.t)[@ns.namedArgLoc ]) -> float =
                "allocationSize"[@@mel.send ]
            external lift :
              t ->
                value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> UtdCause.t =
                "lift"[@@mel.send ]
            external lower :
              t ->
                value:((UtdCause.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t =
                "lower"[@@mel.send ]
          end
        module AnonymousInterface22 =
          struct
            type nonrec t
            external read :
              t ->
                from:((RustBuffer.t)[@ns.namedArgLoc ]) -> TrustRequirement.t
                = "read"[@@mel.send ]
            external write :
              t ->
                value:((TrustRequirement.t)[@ns.namedArgLoc ]) ->
                  into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
            [@@mel.send ]
            external allocationSize :
              t -> value:((TrustRequirement.t)[@ns.namedArgLoc ]) -> float =
                "allocationSize"[@@mel.send ]
            external lift :
              t ->
                value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                  TrustRequirement.t = "lift"[@@mel.send ]
            external lower :
              t ->
                value:((TrustRequirement.t)[@ns.namedArgLoc ]) ->
                  UniffiByteArray.t = "lower"[@@mel.send ]
          end
        module AnonymousInterface20 =
          struct
            type nonrec t
            external read :
              t ->
                from:((RustBuffer.t)[@ns.namedArgLoc ]) -> SignatureState.t =
                "read"[@@mel.send ]
            external write :
              t ->
                value:((SignatureState.t)[@ns.namedArgLoc ]) ->
                  into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
            [@@mel.send ]
            external allocationSize :
              t -> value:((SignatureState.t)[@ns.namedArgLoc ]) -> float =
                "allocationSize"[@@mel.send ]
            external lift :
              t ->
                value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                  SignatureState.t = "lift"[@@mel.send ]
            external lower :
              t ->
                value:((SignatureState.t)[@ns.namedArgLoc ]) ->
                  UniffiByteArray.t = "lower"[@@mel.send ]
          end
        module AnonymousInterface18 =
          struct
            type nonrec t
            external read :
              t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> LocalTrust.t =
                "read"[@@mel.send ]
            external write :
              t ->
                value:((LocalTrust.t)[@ns.namedArgLoc ]) ->
                  into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
            [@@mel.send ]
            external allocationSize :
              t -> value:((LocalTrust.t)[@ns.namedArgLoc ]) -> float =
                "allocationSize"[@@mel.send ]
            external lift :
              t ->
                value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> LocalTrust.t
                = "lift"[@@mel.send ]
            external lower :
              t ->
                value:((LocalTrust.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
                = "lower"[@@mel.send ]
          end
        module AnonymousInterface16 =
          struct
            type nonrec t
            external read :
              t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> IdentityState.t
                = "read"[@@mel.send ]
            external write :
              t ->
                value:((IdentityState.t)[@ns.namedArgLoc ]) ->
                  into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
            [@@mel.send ]
            external allocationSize :
              t -> value:((IdentityState.t)[@ns.namedArgLoc ]) -> float =
                "allocationSize"[@@mel.send ]
            external lift :
              t ->
                value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                  IdentityState.t = "lift"[@@mel.send ]
            external lower :
              t ->
                value:((IdentityState.t)[@ns.namedArgLoc ]) ->
                  UniffiByteArray.t = "lower"[@@mel.send ]
          end
        module AnonymousInterface14 =
          struct
            type nonrec t
            external read :
              t ->
                from:((RustBuffer.t)[@ns.namedArgLoc ]) ->
                  DecryptionSettings.t = "read"[@@mel.send ]
            external write :
              t ->
                value:((DecryptionSettings.t)[@ns.namedArgLoc ]) ->
                  into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
            [@@mel.send ]
            external allocationSize :
              t -> value:((DecryptionSettings.t)[@ns.namedArgLoc ]) -> float
                = "allocationSize"[@@mel.send ]
            external lift :
              t ->
                value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                  DecryptionSettings.t = "lift"[@@mel.send ]
            external lower :
              t ->
                value:((DecryptionSettings.t)[@ns.namedArgLoc ]) ->
                  UniffiByteArray.t = "lower"[@@mel.send ]
          end
        module AnonymousInterface12 =
          struct
            type nonrec t
            external read :
              t ->
                from:((RustBuffer.t)[@ns.namedArgLoc ]) -> CollectStrategy.t
                = "read"[@@mel.send ]
            external write :
              t ->
                value:((CollectStrategy.t)[@ns.namedArgLoc ]) ->
                  into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
            [@@mel.send ]
            external allocationSize :
              t -> value:((CollectStrategy.t)[@ns.namedArgLoc ]) -> float =
                "allocationSize"[@@mel.send ]
            external lift :
              t ->
                value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                  CollectStrategy.t = "lift"[@@mel.send ]
            external lower :
              t ->
                value:((CollectStrategy.t)[@ns.namedArgLoc ]) ->
                  UniffiByteArray.t = "lower"[@@mel.send ]
          end
        type nonrec t
        external get_FfiConverterTypeCollectStrategy :
          t -> AnonymousInterface12.t = "FfiConverterTypeCollectStrategy"
        [@@get ]
        external set_FfiConverterTypeCollectStrategy :
          t -> AnonymousInterface12.t -> unit =
            "FfiConverterTypeCollectStrategy"[@@set ]
        external get_FfiConverterTypeDecryptionSettings :
          t -> AnonymousInterface14.t = "FfiConverterTypeDecryptionSettings"
        [@@get ]
        external set_FfiConverterTypeDecryptionSettings :
          t -> AnonymousInterface14.t -> unit =
            "FfiConverterTypeDecryptionSettings"[@@set ]
        external get_FfiConverterTypeIdentityState :
          t -> AnonymousInterface16.t = "FfiConverterTypeIdentityState"
        [@@get ]
        external set_FfiConverterTypeIdentityState :
          t -> AnonymousInterface16.t -> unit =
            "FfiConverterTypeIdentityState"[@@set ]
        external get_FfiConverterTypeLocalTrust :
          t -> AnonymousInterface18.t = "FfiConverterTypeLocalTrust"[@@get ]
        external set_FfiConverterTypeLocalTrust :
          t -> AnonymousInterface18.t -> unit = "FfiConverterTypeLocalTrust"
        [@@set ]
        external get_FfiConverterTypeSignatureState :
          t -> AnonymousInterface20.t = "FfiConverterTypeSignatureState"
        [@@get ]
        external set_FfiConverterTypeSignatureState :
          t -> AnonymousInterface20.t -> unit =
            "FfiConverterTypeSignatureState"[@@set ]
        external get_FfiConverterTypeTrustRequirement :
          t -> AnonymousInterface22.t = "FfiConverterTypeTrustRequirement"
        [@@get ]
        external set_FfiConverterTypeTrustRequirement :
          t -> AnonymousInterface22.t -> unit =
            "FfiConverterTypeTrustRequirement"[@@set ]
        external get_FfiConverterTypeUtdCause :
          t -> AnonymousInterface24.t = "FfiConverterTypeUtdCause"[@@get ]
        external set_FfiConverterTypeUtdCause :
          t -> AnonymousInterface24.t -> unit = "FfiConverterTypeUtdCause"
        [@@set ]
        external make :
          ffiConverterTypeCollectStrategy:((AnonymousInterface12.t)[@ns.namedArgLoc
                                                                    ])
            ->
            ffiConverterTypeDecryptionSettings:((AnonymousInterface14.t)
              [@ns.namedArgLoc ]) ->
              ffiConverterTypeIdentityState:((AnonymousInterface16.t)
                [@ns.namedArgLoc ]) ->
                ffiConverterTypeLocalTrust:((AnonymousInterface18.t)[@ns.namedArgLoc
                                                                    ])
                  ->
                  ffiConverterTypeSignatureState:((AnonymousInterface20.t)
                    [@ns.namedArgLoc ]) ->
                    ffiConverterTypeTrustRequirement:((AnonymousInterface22.t)
                      [@ns.namedArgLoc ]) ->
                      ffiConverterTypeUtdCause:((AnonymousInterface24.t)
                        [@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    type nonrec t
    external initialize : t -> unit = "initialize"[@@mel.send ]
    external get_converters : t -> AnonymousInterface1.t = "converters"
    [@@get ]
    external set_converters :
      t -> AnonymousInterface1.t -> unit = "converters"[@@set ]
    external make :
      initialize:((unit -> unit)[@ns.namedArgLoc ]) ->
        converters:((AnonymousInterface1.t)[@ns.namedArgLoc ]) -> t = ""
    [@@obj ]
  end
external decryptionSettings :
  AnonymousInterface39.t Readonly.t = "DecryptionSettings"[@@mel.module
                                                            "matrix_sdk_crypto"]
[@@val ]
external uniffiEnsureInitialized : unit -> unit = "uniffiEnsureInitialized"
[@@mel.module "matrix_sdk_crypto"][@@val ]
external _default : AnonymousInterface3.t Readonly.t = "default"[@@mel.module
                                                                  "matrix_sdk_crypto"]
[@@val ]
