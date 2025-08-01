[@@@warning "-27"]
type nonrec never = {
  absurd: 'a . 'a }[@@unboxed ]
module Never =
  struct type nonrec t = never
         external absurd : t -> 'a = "%identity" end
type any =
  | Any: 'a -> any [@@unboxed ]
module Any =
  struct
    type nonrec t = any
    external upcast : 'a -> t = "%identity"
    external unsafeCast : t -> 'a = "%identity"
  end
type unknown =
  | Unknown: 'a -> unknown [@@unboxed ]
module Unknown =
  struct
    type nonrec t = unknown
    external upcast : 'a -> t = "%identity"
    external unsafeCast : t -> 'a = "%identity"
  end
type nonrec true_ = bool
type nonrec false_ = bool
type nonrec intrinsic = private string
type nonrec object' = Js.Types.obj_val
type nonrec function' = Js.Types.function_val
type nonrec data_view = Js.arrayBuffer
type nonrec abort_signal
module Union =
  struct
    type nonrec +'cases container
    external return1 : 't1 -> [> `U1 of 't1 ] container = "%identity"
    external return2 : 't2 -> [> `U2 of 't2 ] container = "%identity"
    external return3 : 't3 -> [> `U3 of 't3 ] container = "%identity"
    external return4 : 't4 -> [> `U4 of 't4 ] container = "%identity"
    external return5 : 't5 -> [> `U5 of 't5 ] container = "%identity"
    external return6 : 't6 -> [> `U6 of 't6 ] container = "%identity"
    external return7 : 't7 -> [> `U7 of 't7 ] container = "%identity"
    external return8 : 't8 -> [> `U8 of 't8 ] container = "%identity"
    external getUnsafe1 : [> `U1 of 't1 ] container -> 't1 = "%identity"
    external getUnsafe2 : [> `U2 of 't2 ] container -> 't2 = "%identity"
    external getUnsafe3 : [> `U3 of 't3 ] container -> 't3 = "%identity"
    external getUnsafe4 : [> `U4 of 't4 ] container -> 't4 = "%identity"
    external getUnsafe5 : [> `U5 of 't5 ] container -> 't5 = "%identity"
    external getUnsafe6 : [> `U6 of 't6 ] container -> 't6 = "%identity"
    external getUnsafe7 : [> `U7 of 't7 ] container -> 't7 = "%identity"
    external getUnsafe8 : [> `U8 of 't8 ] container -> 't8 = "%identity"
    type nonrec ('t1, 't2) t2 = [ `U1 of 't1  | `U2 of 't2 ] container
    type nonrec ('t1, 't2, 't3) t3 =
      [ `U1 of 't1  | `U2 of 't2  | `U3 of 't3 ] container
    type nonrec ('t1, 't2, 't3, 't4) t4 =
      [ `U1 of 't1  | `U2 of 't2  | `U3 of 't3  | `U4 of 't4 ] container
    type nonrec ('t1, 't2, 't3, 't4, 't5) t5 =
      [ `U1 of 't1  | `U2 of 't2  | `U3 of 't3  | `U4 of 't4  | `U5 of 't5 ]
        container
    type nonrec ('t1, 't2, 't3, 't4, 't5, 't6) t6 =
      [ `U1 of 't1  | `U2 of 't2  | `U3 of 't3  | `U4 of 't4  | `U5 of 't5 
      | `U6 of 't6 ] container
    type nonrec ('t1, 't2, 't3, 't4, 't5, 't6, 't7) t7 =
      [ `U1 of 't1  | `U2 of 't2  | `U3 of 't3  | `U4 of 't4  | `U5 of 't5 
      | `U6 of 't6  | `U7 of 't7 ] container
    type nonrec ('t1, 't2, 't3, 't4, 't5, 't6, 't7, 't8) t8 =
      [ `U1 of 't1  | `U2 of 't2  | `U3 of 't3  | `U4 of 't4  | `U5 of 't5 
      | `U6 of 't6  | `U7 of 't7  | `U8 of 't8 ] container
  end
module Intersection =
  struct
    type nonrec -'cases container
    external get1 : [> `I1 of 't1 ] container -> 't1 = "%identity"
    external get2 : [> `I2 of 't2 ] container -> 't2 = "%identity"
    external get3 : [> `I3 of 't3 ] container -> 't3 = "%identity"
    external get4 : [> `I4 of 't4 ] container -> 't4 = "%identity"
    external get5 : [> `I5 of 't5 ] container -> 't5 = "%identity"
    external get6 : [> `I6 of 't6 ] container -> 't6 = "%identity"
    external get7 : [> `I7 of 't7 ] container -> 't7 = "%identity"
    external get8 : [> `I8 of 't8 ] container -> 't8 = "%identity"
    type nonrec ('t1, 't2) t2 = [ `I1 of 't1  | `I2 of 't2 ] container
    type nonrec ('t1, 't2, 't3) t3 =
      [ `I1 of 't1  | `I2 of 't2  | `I3 of 't3 ] container
    type nonrec ('t1, 't2, 't3, 't4) t4 =
      [ `I1 of 't1  | `I2 of 't2  | `I3 of 't3  | `I4 of 't4 ] container
    type nonrec ('t1, 't2, 't3, 't4, 't5) t5 =
      [ `I1 of 't1  | `I2 of 't2  | `I3 of 't3  | `I4 of 't4  | `I5 of 't5 ]
        container
    type nonrec ('t1, 't2, 't3, 't4, 't5, 't6) t6 =
      [ `I1 of 't1  | `I2 of 't2  | `I3 of 't3  | `I4 of 't4  | `I5 of 't5 
      | `I6 of 't6 ] container
    type nonrec ('t1, 't2, 't3, 't4, 't5, 't6, 't7) t7 =
      [ `I1 of 't1  | `I2 of 't2  | `I3 of 't3  | `I4 of 't4  | `I5 of 't5 
      | `I6 of 't6  | `I7 of 't7 ] container
    type nonrec ('t1, 't2, 't3, 't4, 't5, 't6, 't7, 't8) t8 =
      [ `I1 of 't1  | `I2 of 't2  | `I3 of 't3  | `I4 of 't4  | `I5 of 't5 
      | `I6 of 't6  | `I7 of 't7  | `I8 of 't8 ] container
  end
type nonrec -'tags intf
module Primitive =
  struct
    type nonrec 'other cases =
      [ `Null  | `Undefined  | `String of string  | `Number of float 
      | `Boolean of bool  | `Symbol of Js.Types.symbol  | `BigInt of Js.Types.bigint_val
      | `Other of 'other ]
    type nonrec +'cases t
    let (return : ([< 'other cases] as 'cases) -> 'cases t) =
      fun x ->
        [%raw
          {js|(function (x) {
    switch (x) {
      case 'null' | 'Null': return null;
      case 'undefined' | 'Undefined': return;
      default: return x.VAL;
    }
  })(x)|js}]
    let (null : [> `Null ] t) = [%raw {js|null|js}]
    let (undefined : [> `Undefined ] t) = [%raw {js|undefined|js}]
    external string : string -> [> `String of string ] t = "%identity"
    external number : float -> [> `Number of float ] t = "%identity"
    external boolean : bool -> [> `Boolean of bool ] t = "%identity"
    external symbol : Js.Types.symbol -> [> `Symbol of Js.Types.symbol ] t = "%identity"
    external bigint : Js.Types.bigint_val -> [> `BigInt of Js.Types.bigint_val ] t = "%identity"
    external other : 'a -> [> `Other of 'a ] t = "%identity"
    external fromNull : 'a Js.Nullable.t -> [> `Null  | `Other of 'a ] t = "%identity"
    external toNull : [< `Null  | `Other of 'a ] t -> 'a Js.Nullable.t = "%identity"
    external fromUndefined :
      'a Js.Undefined.t -> [> `Undefined  | `Other of 'a ] t = "%identity"
    external toUndefined :
      [< `Undefined  | `Other of 'a ] t -> 'a Js.Undefined.t = "%identity"
    external fromNullable :
      'a Js.Nullable.t -> [> `Null  | `Undefined  | `Other of 'a ] t = "%identity"
    external toNullable :
      [< `Null  | `Undefined  | `Other of 'a ] t -> 'a Js.Nullable.t = "%identity"
    let (classify : ([< 'other cases] as 'cases) t -> 'cases) =
      fun x ->
        match Js.Types.classify x with
        | JSNull -> Obj.magic `Null
        | JSUndefined -> Obj.magic `Undefined
        | JSTrue -> Obj.magic (`Boolean true)
        | JSFalse -> Obj.magic (`Boolean false)
        | JSString s -> Obj.magic (`String s)
        | JSNumber n -> Obj.magic (`Number n)
        | JSSymbol s -> Obj.magic (`Symbol s)
        | JSBigInt i -> Obj.magic (`BigInt i)
        | JSObject _ | JSFunction _ -> Obj.magic (`Other (Obj.magic x))
  end
module Newable =
  struct
    type nonrec 't t0
    type nonrec ('arg1, 't) t1
    type nonrec ('args, 't) tn[@@ocaml.doc
                                {js|`'args` must be a tuple type.|js}]
    let apply0 (f0 : 't t0) = ([%raw {js|new f0()|js}] : 't)
    let apply1 (f1 : ('arg1, 't) t1) (arg1 : 'arg1) =
      ([%raw {js|new f1(arg1)|js}] : 't)
    let applyN (fn : ('args, 't) tn) (args : 'args) =
      ([%raw {js|new fn(...args)|js}] : 't)
  end
module Variadic =
  struct
    type nonrec ('variadic, 't) t0[@@ocaml.doc
                                    {js|`'variadic` is expected to be array or some other iterable type.|js}]
    type nonrec ('arg1, 'variadic, 't) t1[@@ocaml.doc
                                           {js|`'variadic` is expected to be array or some other iterable type.|js}]
    type nonrec ('args, 'variadic, 't) tn[@@ocaml.doc
                                           {js|`'args` must be a tuple type. `'variadic` is expected to be array or some other iterable type.|js}]
    let (make0 : ('variadic -> 't) -> ('variadic, 't) t0) =
      fun f -> [%raw {js|(function(...args) { return f(args); })|js}]
      [@@ocaml.doc
        {js|`'variadic` is expected to be array or some other iterable type.|js}]
    let (make1 : ('arg1 -> 'variadic -> 't) -> ('arg1, 'variadic, 't) t1) =
      fun f ->
        [%raw {js|(function(arg1, ...args) { return f(arg1, args); })|js}]
      [@@ocaml.doc
        {js|`'variadic` is expected to be array or some other iterable type.|js}]
    let (make2 :
      ('arg1 -> 'arg2 -> 'variadic -> 't) ->
        (('arg1 * 'arg2), 'variadic, 't) tn)
      =
      fun f ->
        [%raw
          {js|(function(arg1, arg2, ...args) { return f(arg1, arg2, args); })|js}]
      [@@ocaml.doc
        {js|`'variadic` is expected to be array or some other iterable type.|js}]
    let (make3 :
      ('arg1 -> 'arg2 -> 'arg3 -> 'variadic -> 't) ->
        (('arg1 * 'arg2 * 'arg3), 'variadic, 't) tn)
      =
      fun f ->
        [%raw
          {js|(function(arg1, arg2, arg3, ...args) { return f(arg1, arg2, arg3, args); })|js}]
      [@@ocaml.doc
        {js|`'variadic` is expected to be array or some other iterable type.|js}]
    let (make4 :
      ('arg1 -> 'arg2 -> 'arg3 -> 'arg4 -> 'variadic -> 't) ->
        (('arg1 * 'arg2 * 'arg3 * 'arg4), 'variadic, 't) tn)
      =
      fun f ->
        [%raw
          {js|(function(arg1, arg2, arg3, arg4, ...args) { return f(arg1, arg2, arg3, arg4, args); })|js}]
      [@@ocaml.doc
        {js|`'variadic` is expected to be array or some other iterable type.|js}]
    let (make5 :
      ('arg1 -> 'arg2 -> 'arg3 -> 'arg4 -> 'arg5 -> 'variadic -> 't) ->
        (('arg1 * 'arg2 * 'arg3 * 'arg4 * 'arg5), 'variadic, 't) tn)
      =
      fun f ->
        [%raw
          {js|(function(arg1, arg2, arg3, arg4, arg5, ...args) { return f(arg1, arg2, arg3, arg4, arg5, args); })|js}]
      [@@ocaml.doc
        {js|`'variadic` is expected to be array or some other iterable type.|js}]
    let (make6 :
      ('arg1 -> 'arg2 -> 'arg3 -> 'arg4 -> 'arg5 -> 'arg6 -> 'variadic -> 't)
        ->
        (('arg1 * 'arg2 * 'arg3 * 'arg4 * 'arg5 * 'arg6), 'variadic, 't) tn)
      =
      fun f ->
        [%raw
          {js|(function(arg1, arg2, arg3, arg4, arg5, arg6, ...args) { return f(arg1, arg2, arg3, arg4, arg5, arg6, args); })|js}]
      [@@ocaml.doc
        {js|`'variadic` is expected to be array or some other iterable type.|js}]
    let (make7 :
      ('arg1 ->
         'arg2 ->
           'arg3 -> 'arg4 -> 'arg5 -> 'arg6 -> 'arg7 -> 'variadic -> 't)
        ->
        (('arg1 * 'arg2 * 'arg3 * 'arg4 * 'arg5 * 'arg6 * 'arg7), 'variadic,
          't) tn)
      =
      fun f ->
        [%raw
          {js|(function(arg1, arg2, arg3, arg4, arg5, arg6, arg7, ...args) { return f(arg1, arg2, arg3, arg4, arg5, arg6, arg7, args); })|js}]
      [@@ocaml.doc
        {js|`'variadic` is expected to be array or some other iterable type.|js}]
    let (makeN :
      ('args -> 'variadic -> 't) -> int -> ('args, 'variadic, 't) tn) =
      fun f ->
        fun n ->
          [%raw
            {js|(function(...args) { return f(args.slice(0, n), args.slice(n)); })|js}]
      [@@ocaml.doc
        {js|`'args` must be a tuple type. `'variadic` is expected to be array or some other iterable type.|js}]
    let apply0 (f0 : ('variadic, 't) t0) (variadic : 'variadic) =
      ([%raw {js|f0(...variadic)|js}] : 't)
    let apply1 (f1 : ('arg1, 'variadic, 't) t1) (arg1 : 'arg1)
      (variadic : 'variadic) = ([%raw {js|f1(arg1, ...variadic)|js}] : 
      't)
    let applyN (fn : ('args, 'variadic, 't) tn) (args : 'args)
      (variadic : 'variadic) = ([%raw {js|fn(...args, ...variadic)|js}] : 
      't)
  end
module NewableVariadic =
  struct
    type nonrec ('variadic, 't) t0[@@ocaml.doc
                                    {js|`'variadic` is expected to be array or some other iterable type.|js}]
    type nonrec ('arg1, 'variadic, 't) t1[@@ocaml.doc
                                           {js|`'variadic` is expected to be array or some other iterable type.|js}]
    type nonrec ('args, 'variadic, 't) tn[@@ocaml.doc
                                           {js|`'args` must be a tuple type. `'variadic` is expected to be array or some other iterable type.|js}]
    let apply0 (f0 : ('variadic, 't) t0) (variadic : 'variadic) =
      ([%raw {js|new f0(...variadic)|js}] : 't)
    let apply1 (f1 : ('arg1, 'variadic, 't) t1) (arg1 : 'arg1)
      (variadic : 'variadic) =
      ([%raw {js|new f1(arg1, ...variadic)|js}] : 't)
    let applyN (fn : ('args, 'variadic, 't) tn) (args : 'args)
      (variadic : 'variadic) =
      ([%raw {js|new fn(...args, ...variadic)|js}] : 't)
  end
module Partial = struct type nonrec 'a t = 'a end
module Required = struct type nonrec 'a t = 'a end
module Readonly = struct type nonrec 'a t = 'a end
module Pick = struct type nonrec ('a, 'keys) t = 'a end
module Record = struct type nonrec ('keys, 'a) t = 'a Js.Dict.t end
module Exclude = struct type nonrec ('a, 'b) t = 'a end
module Extract = struct type nonrec ('a, 'b) t = 'a end
module Omit = struct type nonrec ('a, 'keys) t = 'a end
module NonNullable = struct type nonrec 'a t = 'a end
module Parameters = struct type nonrec 'a t end
module ConstructorParameters = struct type nonrec 'a t end
module ReturnType = struct type nonrec 'a t end
module InstanceType = struct type nonrec 'a t end
module ThisParameterType = struct type nonrec 'a t end
module OmitThisParameter = struct type nonrec 'a t end
module ThisType = struct type nonrec 'a t end
module Uppercase = struct type nonrec 's t = private intrinsic end
module Lowercase = struct type nonrec 's t = private intrinsic end
module Capitalize = struct type nonrec 's t = private intrinsic end
module Uncapitalize = struct type nonrec 's t = private intrinsic end
module Experimental =
  struct
    module Variant =
      struct
        let box (it : 't) (tag : string) =
          ([%raw {js|{ [tag]: it[tag], _0: it }|js}] : 'Variant)
        let unbox (it : 'Variant) = ([%raw {js|it._0|js}] : 't)
      end
  end
