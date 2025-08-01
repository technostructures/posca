[@@@uncurried ]
[@@@warning "-27-32-33-44"]
open Ts2ocaml
module UniffiByteArray = Uniffi_bindgen_react_native.Export.UniffiByteArray
module RustBuffer = Uniffi_bindgen_react_native.Export.RustBuffer
module rec AnonymousInterface1:
  sig
    module AnonymousInterface4 :
    sig
      type nonrec t
      external read :
        t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> ShieldStateCode.t =
          "read"[@@mel.send ]
      external write :
        t ->
          value:((ShieldStateCode.t)[@ns.namedArgLoc ]) ->
            into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
      [@@mel.send ]
      external allocationSize :
        t -> value:((ShieldStateCode.t)[@ns.namedArgLoc ]) -> float =
          "allocationSize"[@@mel.send ]
      external lift :
        t ->
          value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> ShieldStateCode.t
          = "lift"[@@mel.send ]
      external lower :
        t ->
          value:((ShieldStateCode.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
          = "lower"[@@mel.send ]
    end
    type nonrec t
    external get_FfiConverterTypeShieldStateCode :
      t -> AnonymousInterface4.t = "FfiConverterTypeShieldStateCode"[@@get ]
    external set_FfiConverterTypeShieldStateCode :
      t -> AnonymousInterface4.t -> unit = "FfiConverterTypeShieldStateCode"
    [@@set ]
    external make :
      ffiConverterTypeShieldStateCode:((AnonymousInterface4.t)[@ns.namedArgLoc
                                                                ])
        -> t = ""[@@obj ]
  end
and AnonymousInterface2:
  sig
    module rec AnonymousInterface1:
      sig
        module AnonymousInterface4 :
        sig
          type nonrec t
          external read :
            t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> ShieldStateCode.t
              = "read"[@@mel.send ]
          external write :
            t ->
              value:((ShieldStateCode.t)[@ns.namedArgLoc ]) ->
                into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
          [@@mel.send ]
          external allocationSize :
            t -> value:((ShieldStateCode.t)[@ns.namedArgLoc ]) -> float =
              "allocationSize"[@@mel.send ]
          external lift :
            t ->
              value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                ShieldStateCode.t = "lift"[@@mel.send ]
          external lower :
            t ->
              value:((ShieldStateCode.t)[@ns.namedArgLoc ]) ->
                UniffiByteArray.t = "lower"[@@mel.send ]
        end
        type nonrec t
        external get_FfiConverterTypeShieldStateCode :
          t -> AnonymousInterface4.t = "FfiConverterTypeShieldStateCode"
        [@@get ]
        external set_FfiConverterTypeShieldStateCode :
          t -> AnonymousInterface4.t -> unit =
            "FfiConverterTypeShieldStateCode"[@@set ]
        external make :
          ffiConverterTypeShieldStateCode:((AnonymousInterface4.t)[@ns.namedArgLoc
                                                                    ])
            -> t = ""[@@obj ]
      end
    and AnonymousInterface4:
      sig
        type nonrec t
        external read :
          t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> ShieldStateCode.t =
            "read"[@@mel.send ]
        external write :
          t ->
            value:((ShieldStateCode.t)[@ns.namedArgLoc ]) ->
              into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"
        [@@mel.send ]
        external allocationSize :
          t -> value:((ShieldStateCode.t)[@ns.namedArgLoc ]) -> float =
            "allocationSize"[@@mel.send ]
        external lift :
          t ->
            value:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              ShieldStateCode.t = "lift"[@@mel.send ]
        external lower :
          t ->
            value:((ShieldStateCode.t)[@ns.namedArgLoc ]) ->
              UniffiByteArray.t = "lower"[@@mel.send ]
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
and AnonymousInterface4:
  sig
    type nonrec t
    external read :
      t -> from:((RustBuffer.t)[@ns.namedArgLoc ]) -> ShieldStateCode.t =
        "read"[@@mel.send ]
    external write :
      t ->
        value:((ShieldStateCode.t)[@ns.namedArgLoc ]) ->
          into:((RustBuffer.t)[@ns.namedArgLoc ]) -> unit = "write"[@@mel.send ]
    external allocationSize :
      t -> value:((ShieldStateCode.t)[@ns.namedArgLoc ]) -> float =
        "allocationSize"[@@mel.send ]
    external lift :
      t -> value:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> ShieldStateCode.t
        = "lift"[@@mel.send ]
    external lower :
      t -> value:((ShieldStateCode.t)[@ns.namedArgLoc ]) -> UniffiByteArray.t
        = "lower"[@@mel.send ]
  end
and ShieldStateCode:
  sig
    type nonrec t =
      | AuthenticityNotGuaranteed [@as 0]
      | UnknownDevice [@as 1]
      | UnsignedDevice [@as 2]
      | UnverifiedIdentity [@as 3]
      | SentInClear [@as 4]
      | VerificationViolation [@as 5]
    module AuthenticityNotGuaranteed : sig type nonrec t = t end
    module UnknownDevice : sig type nonrec t = t end
    module UnsignedDevice : sig type nonrec t = t end
    module UnverifiedIdentity : sig type nonrec t = t end
    module SentInClear : sig type nonrec t = t end
    module VerificationViolation : sig type nonrec t = t end
  end
external uniffiEnsureInitialized : unit -> unit = "uniffiEnsureInitialized"
[@@mel.module "matrix_sdk_common"][@@val ]
external _default : AnonymousInterface2.t Readonly.t = "default"[@@mel.module
                                                                  "matrix_sdk_common"]
[@@val ]
