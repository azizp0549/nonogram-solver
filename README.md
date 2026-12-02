# Nonogram Solver — make.fun `nonogram-solver-01-run-20261202`

Exact line solving (kit engine, vendored verbatim as `nonogram.mjs`) +
root probing + depth-first search on the residual, with a probe-at-depth
stage for the 60–70 tier. Deterministic: all budgets are counted in line
solves (work), never in wall-clock time; no `Date`, no `Math.random`.

- `main.ts` — the entry. Reads `/input/<id>/puzzle.txt`, writes
  `/output/<id>/solution.txt` (`#` filled, `.` empty, one row per line).
  Every instance is always answered, even when unsolved (best partial grid).
- `nonogram.mjs` — the kit's own solver module, verbatim with its header
  (MIT starter kit; the kit's line solver / prober / verifier).
- `LICENSE` — MIT, committed by `makefun init`.
- `.github/submit/` — submit/finish scripts for the GitHub Actions fallback
  (login `--wait 840`, entry commit on branch `submission`, fresh agent
  wallet + `.makefun/owner.json` generated in the runner).
- `.github/workflows/submit.yml` — the submit/finish workflow (downloads the
  make.fun CLI from the public kit tarball; no Surge pack needed).

Build: `makefun init --competition nonogram-solver-01-run-20261202`
(anchor: drand round 34469822, wallet
`cWagxQcto5cuMPKuQrj7wujR29SXKQ4PtXau9U5Upim`).
