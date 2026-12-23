  ;; ── reactor-shape trap stub ──────────────────────────────────
  ;;
  ;; Stand-in for the `__main_module__._start` import of the
  ;; command shape. Only `$run` calls it, and the reactor footer
  ;; omits `$run`, so it is unreachable at runtime.
  (func $main_start (type $void)
    unreachable)
