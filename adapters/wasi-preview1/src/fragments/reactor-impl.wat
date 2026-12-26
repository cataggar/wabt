  ;; ── reactor-shape trap stubs ─────────────────────────────────
  ;;
  ;; `$main_start` is referenced from `$run` in command shape; the
  ;; reactor footer omits `$run`, so this stub is unreachable at
  ;; runtime. Defined for symbol-resolution symmetry with the
  ;; command shape.
  (func $main_start (type $void)
    unreachable)
