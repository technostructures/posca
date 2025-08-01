[@@@uncurried ]
[@@@warning "-27-32-33-44"]
open Ts2ocaml
module UniffiByteArray = Uniffi_bindgen_react_native.Export.UniffiByteArray
module RustBuffer = Uniffi_bindgen_react_native.Export.RustBuffer
module rec AnonymousInterface1:
  sig
    module rec AnonymousInterface12:
      sig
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
    and AnonymousInterface14:
      sig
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
    and AnonymousInterface16:
      sig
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
    and AnonymousInterface18:
      sig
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
    and AnonymousInterface20:
      sig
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
    and AnonymousInterface22:
      sig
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
    and AnonymousInterface24:
      sig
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
and AnonymousInterface12:
  sig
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
and AnonymousInterface14:
  sig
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
and AnonymousInterface16:
  sig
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
and AnonymousInterface18:
  sig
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
and AnonymousInterface20:
  sig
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
and AnonymousInterface22:
  sig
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
and AnonymousInterface24:
  sig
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
and AnonymousInterface3:
  sig
    module rec AnonymousInterface1:
      sig
        module rec AnonymousInterface12:
          sig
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
        and AnonymousInterface14:
          sig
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
        and AnonymousInterface16:
          sig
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
        and AnonymousInterface18:
          sig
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
        and AnonymousInterface20:
          sig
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
        and AnonymousInterface22:
          sig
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
        and AnonymousInterface24:
          sig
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
    and AnonymousInterface12:
      sig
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
    and AnonymousInterface14:
      sig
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
    and AnonymousInterface16:
      sig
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
    and AnonymousInterface18:
      sig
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
    and AnonymousInterface20:
      sig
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
    and AnonymousInterface22:
      sig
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
    and AnonymousInterface24:
      sig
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
and AnonymousInterface39:
  sig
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
and CollectStrategy:
  sig
    type nonrec t =
      | AllDevices [@as 0]
      | ErrorOnVerifiedUserProblem [@as 1]
      | IdentityBasedStrategy [@as 2]
      | OnlyTrustedDevices [@as 3]
    module AllDevices : sig type nonrec t = t end
    module ErrorOnVerifiedUserProblem : sig type nonrec t = t end
    module IdentityBasedStrategy : sig type nonrec t = t end
    module OnlyTrustedDevices : sig type nonrec t = t end
  end
and DecryptionSettings:
  sig
    module AnonymousInterface40 :
    sig
      type nonrec t
      external get_senderDeviceTrustRequirement :
        t -> TrustRequirement.t = "senderDeviceTrustRequirement"[@@get ]
      external set_senderDeviceTrustRequirement :
        t -> TrustRequirement.t -> unit = "senderDeviceTrustRequirement"
      [@@set ]
      external make :
        senderDeviceTrustRequirement:((TrustRequirement.t)[@ns.namedArgLoc ])
          -> t = ""[@@obj ]
    end
    type nonrec t = AnonymousInterface40.t
  end
and IdentityState:
  sig
    type nonrec t =
      | Verified [@as 0]
      | Pinned [@as 1]
      | PinViolation [@as 2]
      | VerificationViolation [@as 3]
    module Verified : sig type nonrec t = t end
    module Pinned : sig type nonrec t = t end
    module PinViolation : sig type nonrec t = t end
    module VerificationViolation : sig type nonrec t = t end
  end
and LocalTrust:
  sig
    type nonrec t =
      | Verified [@as 0]
      | BlackListed [@as 1]
      | Ignored [@as 2]
      | Unset [@as 3]
    module Verified : sig type nonrec t = t end
    module BlackListed : sig type nonrec t = t end
    module Ignored : sig type nonrec t = t end
    module Unset : sig type nonrec t = t end
  end
and LoginQrCodeDecodeError:
  sig
    module rec AnonymousInterface10:
      sig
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
    and AnonymousInterface26:
      sig
        module AnonymousInterface4 :
        sig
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
        type nonrec t
        val make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface4.t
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
    and AnonymousInterface28:
      sig
        module AnonymousInterface5 :
        sig
          type nonrec t
          external tag :
            t -> LoginQrCodeDecodeError_Tags.InvalidMode.t = "tag"[@@get ]
          external get_name : t -> string = "name"[@@get ]
          external set_name : t -> string -> unit = "name"[@@set ]
          external get_message : t -> string = "message"[@@get ]
          external set_message : t -> string -> unit = "message"[@@set ]
          external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                    nullable]
          external set_stack : t -> string option -> unit = "stack"[@@set ]
          external make :
            tag:((LoginQrCodeDecodeError_Tags.InvalidMode.t)[@ns.namedArgLoc
                                                              ])
              ->
              name:((string)[@ns.namedArgLoc ]) ->
                message:((string)[@ns.namedArgLoc ]) ->
                  ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
        end
        type nonrec t
        val make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface5.t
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
    and AnonymousInterface30:
      sig
        module AnonymousInterface6 :
        sig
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
        type nonrec t
        val make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface6.t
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
    and AnonymousInterface32:
      sig
        module AnonymousInterface7 :
        sig
          type nonrec t
          external tag :
            t -> LoginQrCodeDecodeError_Tags.InvalidVersion.t = "tag"
          [@@get ]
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
        type nonrec t
        val make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface7.t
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
    and AnonymousInterface34:
      sig
        module AnonymousInterface8 :
        sig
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
        type nonrec t
        val make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface8.t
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
    and AnonymousInterface36:
      sig
        module AnonymousInterface9 :
        sig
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
            tag:((LoginQrCodeDecodeError_Tags.NotUtf8.t)[@ns.namedArgLoc ])
              ->
              name:((string)[@ns.namedArgLoc ]) ->
                message:((string)[@ns.namedArgLoc ]) ->
                  ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
        end
        type nonrec t
        val make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface9.t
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
    and AnonymousInterface38:
      sig
        module AnonymousInterface10 :
        sig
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
            tag:((LoginQrCodeDecodeError_Tags.UrlParse.t)[@ns.namedArgLoc ])
              ->
              name:((string)[@ns.namedArgLoc ]) ->
                message:((string)[@ns.namedArgLoc ]) ->
                  ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
        end
        type nonrec t
        val make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface10.t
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
    and AnonymousInterface4:
      sig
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
    and AnonymousInterface5:
      sig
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
    and AnonymousInterface6:
      sig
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
    and AnonymousInterface7:
      sig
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
    and AnonymousInterface8:
      sig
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
    and AnonymousInterface9:
      sig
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
and LoginQrCodeDecodeError_Tags:
  sig
    type nonrec t =
      | NotEnoughData [@as "NotEnoughData"]
      | NotUtf8 [@as "NotUtf8"]
      | UrlParse [@as "UrlParse"]
      | InvalidMode [@as "InvalidMode"]
      | InvalidVersion [@as "InvalidVersion"]
      | Base64 [@as "Base64"]
      | InvalidPrefix [@as "InvalidPrefix"]
    module NotEnoughData : sig type nonrec t = t end
    module NotUtf8 : sig type nonrec t = t end
    module UrlParse : sig type nonrec t = t end
    module InvalidMode : sig type nonrec t = t end
    module InvalidVersion : sig type nonrec t = t end
    module Base64 : sig type nonrec t = t end
    module InvalidPrefix : sig type nonrec t = t end
  end
and SignatureState:
  sig
    type nonrec t =
      | Missing [@as 0]
      | Invalid [@as 1]
      | ValidButNotTrusted [@as 2]
      | ValidAndTrusted [@as 3]
    module Missing : sig type nonrec t = t end
    module Invalid : sig type nonrec t = t end
    module ValidButNotTrusted : sig type nonrec t = t end
    module ValidAndTrusted : sig type nonrec t = t end
  end
and TrustRequirement:
  sig
    type nonrec t =
      | Untrusted [@as 0]
      | CrossSignedOrLegacy [@as 1]
      | CrossSigned [@as 2]
    module Untrusted : sig type nonrec t = t end
    module CrossSignedOrLegacy : sig type nonrec t = t end
    module CrossSigned : sig type nonrec t = t end
  end
and UtdCause:
  sig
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
    module Unknown : sig type nonrec t = t end
    module SentBeforeWeJoined : sig type nonrec t = t end
    module VerificationViolation : sig type nonrec t = t end
    module UnsignedDevice : sig type nonrec t = t end
    module UnknownDevice : sig type nonrec t = t end
    module HistoricalMessageAndBackupIsDisabled : sig type nonrec t = t end
    module WithheldForUnverifiedOrInsecureDevice : sig type nonrec t = t end
    module WithheldBySender : sig type nonrec t = t end
    module HistoricalMessageAndDeviceIsUnverified : sig type nonrec t = t end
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
