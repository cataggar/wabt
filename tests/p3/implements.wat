;; WASI 0.3.1/0.3.3 plain-named implements imports/exports + @external-id.
(module
  (import "users" "get" (func $u (param i32) (result i32)))
  (import "catalog" "get" (func $c (param i32) (result i32)))
  (func (export "merged#get") (param i32) (result i32)
    (i32.add (call $u (local.get 0)) (call $c (local.get 0))))
)
