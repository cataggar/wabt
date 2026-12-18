;; WASI 0.3.3 experimental `wasi:http/filter@0.3.3` world (`filter-handler` + `filter-action`).
(module
  (import "[task-return]wasi:http/filter-handler@0.3.3#handle-request" "task-return"
    (func $ret_req (param i32 i32 i32 i64 i32 i32 i32 i32)))
  (import "[task-return]wasi:http/filter-handler@0.3.3#handle-response" "task-return"
    (func $ret_resp (param i32 i32 i32 i64 i32 i32 i32 i32)))
  (memory (export "memory") 1)
  (func (export "cabi_realloc") (param i32 i32 i32 i32) (result i32) (i32.const 0))
  (func (export "wasi:http/filter-handler@0.3.3#handle-request") (param $req i32)
    ;; result::ok(filter-action::forward($req))
    (call $ret_req
      (i32.const 0) (i32.const 0) (local.get $req) (i64.const 0)
      (i32.const 0) (i32.const 0) (i32.const 0) (i32.const 0)))
  (func (export "wasi:http/filter-handler@0.3.3#handle-response") (param $resp i32)
    ;; result::ok($resp)
    (call $ret_resp
      (i32.const 0) (local.get $resp) (i32.const 0) (i64.const 0)
      (i32.const 0) (i32.const 0) (i32.const 0) (i32.const 0)))
)
