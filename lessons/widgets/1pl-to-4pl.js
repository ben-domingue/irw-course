// Widget helpers for the lesson "From the 1PL to the 4PL". Pure functions only; the
// plotting is in the lesson's OJS cells. Shared math comes from irt.js.
import {logistic, p2pl, grid, p4pl} from "./irt.js";

// Log-likelihood of a response pattern under the 4PL family (slopes a, lower
// asymptotes c, upper asymptotes u; null means 1, 0 and 1 for every item).
export function loglik4(theta, x, b, a = null, c = null, u = null) {
  let ll = 0;
  for (let i = 0; i < x.length; i++) {
    const p = p4pl(theta, b[i], a ? a[i] : 1, c ? c[i] : 0, u ? u[i] : 1);
    ll += x[i] ? Math.log(p) : Math.log(1 - p);
  }
  return ll;
}

// Maximum-likelihood theta under the 4PL family, by grid search on [lo, hi]. A
// maximum on the edge of the grid only says the likelihood is still rising there,
// so the search is repeated on [-40, 40]. A maximum on that edge too is returned as
// -Infinity or +Infinity: the likelihood keeps rising toward its limit, and no
// finite value maximizes it.
export function mle4(x, b, a = null, c = null, u = null, lo = -6, hi = 6) {
  const search = (l, h, n) => {
    const g = grid(l, h, n);
    let k = 0, bestll = -Infinity;
    for (let i = 0; i < g.length; i++) {
      const ll = loglik4(g[i], x, b, a, c, u);
      if (ll > bestll + 1e-12) { bestll = ll; k = i; }
    }
    return {k, g};
  };
  const {k, g} = search(lo, hi, 2401);
  if (k > 0 && k < g.length - 1) return g[k];
  const w = search(-40, 40, 16001), best = loglik4(w.g[w.k], x, b, a, c, u);
  if (loglik4(-40, x, b, a, c, u) >= best - 1e-9) return -Infinity;
  if (loglik4(40, x, b, a, c, u) >= best - 1e-9) return Infinity;
  return w.g[w.k];
}

