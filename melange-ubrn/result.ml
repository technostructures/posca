[@@@uncurried ]
[@@@warning "-27-32-33-44"]

open Ts2ocaml
module UniffiByteArray = Ffi_types.UniffiByteArray
module UniffiReferenceHolder = Callbacks.UniffiReferenceHolder
module UniffiRustCallStatus = Rust_call.UniffiRustCallStatus
module UniffiResult =
  struct
    type nonrec 'T t =
      (UniffiRustCallStatus.t, 'T UniffiReferenceHolder.t) Union.t2
    external ready : unit -> 'T t = "ready"[@@scope "UniffiResult"][@@val ]
    external writeError :
      result:(('T t)[@ns.namedArgLoc ]) ->
        code:((float)[@ns.namedArgLoc ]) ->
          buf:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> 'T t = "writeError"
    [@@scope "UniffiResult"][@@val ]
    external writeSuccess :
      result:(('T t)[@ns.namedArgLoc ]) ->
        obj:(('T)[@ns.namedArgLoc ]) -> 'T t = "writeSuccess"[@@scope
                                                               "UniffiResult"]
    [@@val ]
    external success : 'T -> 'T t = "success"[@@scope "UniffiResult"]
    [@@val ]
  end
