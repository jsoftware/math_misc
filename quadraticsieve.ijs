  
NB. pollard rho factorization method.  faster than qs for small N (y) use extended integer as y
rho =: 3 : 0
  if. 0 = 2 | y do. 2x ; y % 2x return. end.
  if. 1 p: y do. y ; 1x return. end.   NB. Check if N is already prime
  c =. 1x
  while. 1 do.
    f =. y&| @ (c&+) @ *:
    x =. 2x
    n =. 2x
    d =. 1x
    while. d = 1x do.
      x =. f x
      n =. f f n
      d =. y +. | x - n
    end.
    if. d < y do. d ; y % d return. end.
    c =. c + 1x
  end.
)

NB. Pollard's p-1 in J (Stage 1)
NB. Usage: pm1 1000000007x * 1125899906842597x  (with smoothness bound B = 50000)

pm1 =: 3 : 0
  50000 pm1 y
:
  B =. x
  N =. y
  if. 0 = 2 | N do. 2x ; N <.@% 2x return. end.
  primes =. p: i. p:^:_1 B
  a =. 2x
  NB. Process primes in small chunks so GMP modular exponentiation stays tight
  for_p. primes do.
    pk =. p
    while. (pk * p) <: B do. pk =. pk * p end.
    a =. N | a ^ x: pk
  end.
  g =. N +. <: a
  if. (g > 1) *. (g < N) do. g ; N <.@% g else. 'No smooth p-1 factor found; try larger B' end.
)

NB. Usage: timespacex 'qs 26388279066623x * 35184372088891x'

ceil_sqrt =: >.@%: 

gf2_nullspace =: 3 : 0
  A =. (2 | y) ,. = i. # y
  'rows cols' =. $ 2 | y
  r =. 0
  for_c. i. cols do.
    piv =. r + (r }. c {"1 A) i. 1
    if. piv < rows do.
      if. piv ~: r do. A =. (< piv , r) C. A end.
      mask =. (c {"1 A) *. (r ~: i. rows)
      A =. 2 | A +"1 (mask */ r { A)
      if. rows = r =. >: r do. break. end.
    end.
  end.
  cols }."1 r }. A
)

qs =: 3 : 0
  if. 0 = 2 | y do. 2 ; y <.@% 2 return. end.
  if. 1 p: y do. y ; 1 return. end.
  if. y < 10^10x do. rho y return. end.
  primes =. p: i. p:^:_1 >. 200 >. ^ 0.58 * %: (* ^.) ^. y
  odd_p =. }. primes
  Bp =. 2 , odd_p #~ 1 = odd_p | (y |~ odd_p) ^ (<.@-: <: odd_p)
  if. 1 e. small =. 0 = Bp | y do. f =. {. small # Bp 
			   f ; y <.@% f return. end.
  B =. _1x , x: Bp
  maxB =. {: Bp
  thresh =. 0.55 * ^. maxB
  x0 =. >.@%: y
  len =. 32768
  x_start =. x0 - len * >. 0.5 * (10 + # B) ^ 1.5 % len

  pks =. 0 $ 0
  lps =. 0.0 $ 0
  roots_box =. 0 $ a:
  for_p. Bp do.
    lp =. ^. p
    pk =. p
    while. pk <: maxB do.
      r0 =. pk | x_start
      ym =. pk | y
      rs =. I. 0 = pk | (*: pk | r0 + i. pk) - ym
      pks =. pks , pk
      lps =. lps , lp
      roots_box =. roots_box , < rs
      pk =. pk * p
    end.
  end.

  target =. 10 + # B
  s_xs =. 0 $ 0x
  s_exps =. (0 , # B) $ 0
  x_cur =. x_start

  while. (# s_xs) < target do.
    NB. Fast float log initialization (handle sign flip cleanly if chunk crosses x0)
    base =. | (x_cur * x_cur) - y
    slope =. ^ (^. 2 * x_cur) - ^. base
    sgn =. _1 ^ (x_cur < x0)
    logs =. (^. base) + ^. | 1 + (sgn * slope) * i. len

    for_k. i. # pks do.
      pk =. k { pks
      lp =. k { lps
      for_r. k {:: roots_box do.
        idx =. r + pk * i. >. (len - r) % pk
        logs =. ((idx { logs) - lp) idx } logs
      end.
      roots_box =. (< pk | (k {:: roots_box) - len) k } roots_box
    end.

    cand =. I. logs < thresh
    if. # cand do.
      cand_xs =. x_cur + x: cand
      c_raw =. (cand_xs * cand_xs) - y
      neg =. c_raw < 0
      c_vals =. | c_raw
      c_exps =. neg (< a: ; 0) } ((# cand) , (# B)) $ 0
      for_i. 1 + I. +./"1 (0 = (}. B) |/ c_vals) do.
        p =. i { B
        cnt =. (# c_vals) $ 0
        while. # hit =. I. 0 = p | c_vals do.
          c_vals =. ((hit { c_vals) <.@% p) hit } c_vals
          cnt =. (1 + hit { cnt) hit } cnt
        end.
        c_exps =. cnt (< a: ; i) } c_exps
      end.
      smooth =. I. 1 = c_vals
      if. # smooth do.
        s_xs =. s_xs , smooth { cand_xs
        s_exps =. s_exps , smooth { c_exps
      end.
    end.
    x_cur =. x_cur + len
  end.

  deps =. gf2_nullspace s_exps
  deps =. deps #~ +./"1 deps
  if. # deps do.
    Xs =. y | deps ([: */ #)"1 s_xs
    Ys =. y | */"1 B ^"1 x: <.@-: deps +/ .* s_exps
    gs =. y +. | Xs - Ys
    valid =. gs #~ (gs > 1) *. (gs < y)
    if. # valid do. ({. valid) ; y <.@% {. valid return. end.
  end.
  'No factor found in nullspace'
)


NB. Attempts Single Large Prime (SLP) relation pairing optimization.  Results not better on test inputs.  supposed to break even at 90bits N and gain over qs at higher sizes.
qs2 =: 3 : 0
  if. 0 = 2 | y do. 2 ; y <.@% 2 return. end.
  if. 1 p: y do. y ; 1 return. end.

  primes =. p: i. p:^:_1 >. 200 >. ^ 0.58 * %: (* ^.) ^. y
  odd_p =. }. primes
  Bp =. 2 , odd_p #~ 1 = odd_p | (y |~ odd_p) ^ (<.@-: <: odd_p)
  B =. _1x , x: Bp
  maxB =. {: Bp
  lp_bound =. 9 * maxB                                  NB. Max allowed single large prime L

  x0 =. >.@%: y
  len =. 32768
  x_start =. x0 - len * >. 0.5 * (10 + # B) ^ 1.5 % len

  pks =. 0 $ 0
  lps =. 0.0 $ 0
  roots_box =. 0 $ a:
  for_p. Bp do.
    lp =. ^. p
    pk =. p
    while. pk <: maxB do.
      r0 =. pk | x_start
      ym =. pk | y
      rs =. I. 0 = pk | (*: pk | r0 + i. pk) - ym
      pks =. pks , pk
      lps =. lps , lp
      roots_box =. roots_box , < rs
      pk =. pk * p
    end.
  end.

  target =. 10 + # B
  s_xs =. 0 $ 0x
  s_exps =. (0 , # B) $ 0
  s_L =. 0 $ 1x                                          NB. Extra L^2 factor for paired relations

  p_xs =. 0 $ 0x                                         NB. Partial relation storage (1 large prime L)
  p_exps =. (0 , # B) $ 0
  p_L =. 0 $ 0x

  thresh =. ^. lp_bound
  x_cur =. x_start

  while. (# s_xs) < target do.
    base =. | (x_cur * x_cur) - y
    slope =. ^ (^. 2 * x_cur) - ^. base
    sgn =. _1 ^ (x_cur < x0)
    logs =. (^. base) + ^. | 1 + (sgn * slope) * i. len

    for_k. i. # pks do.
      pk =. k { pks
      lp =. k { lps
      for_r. k {:: roots_box do.
        idx =. r + pk * i. >. (len - r) % pk
        logs =. ((idx { logs) - lp) idx } logs
      end.
      roots_box =. (< pk | (k {:: roots_box) - len) k } roots_box
    end.

    cand =. I. logs < thresh
    if. # cand do.
      cand_xs =. x_cur + x: cand
      c_raw =. (cand_xs * cand_xs) - y
      neg =. c_raw < 0
      c_vals =. | c_raw
      c_exps =. neg (< a: ; 0) } ((# cand) , (# B)) $ 0
      for_i. 1 + I. +./"1 (0 = (}. B) |/ c_vals) do.
        p =. i { B
        cnt =. (# c_vals) $ 0
        while. # hit =. I. 0 = p | c_vals do.
          c_vals =. ((hit { c_vals) <.@% p) hit } c_vals
          cnt =. (1 + hit { cnt) hit } cnt
        end.
        c_exps =. cnt (< a: ; i) } c_exps
      end.

      NB. 1. Harvest full smooth relations (c_vals = 1)
      smooth =. I. 1 = c_vals
      if. # smooth do.
        s_xs =. s_xs , smooth { cand_xs
        s_exps =. s_exps , smooth { c_exps
        s_L =. s_L , (# smooth) $ 1x
      end.

      NB. 2. Harvest & pair Single Large Prime partials (1 < c_vals <= lp_bound)
       part =. I. (c_vals > 1) *. (c_vals <: lp_bound)
      if. # part do.
        Ls =. _1 x: part { c_vals
        pxs =. part { cand_xs
        pes =. part { c_exps
        m =. p_L i. Ls
        hit =. I. m < # p_L
        if. # hit do.
          mh =. hit { m
          s_xs =. s_xs , y | (hit { pxs) * (mh { p_xs)
          s_exps =. s_exps , (hit { pes) + (mh { p_exps)
          s_L =. s_L , x: hit { Ls
        end.
        miss =. I. m = # p_L
        if. # miss do.
          p_xs =. p_xs , miss { pxs
          p_exps =. p_exps , miss { pes
          p_L =. p_L , miss { Ls
        end.
      end.

    end.
    x_cur =. x_cur + len
  end.

  deps =. gf2_nullspace s_exps
  deps =. deps #~ +./"1 deps
  if. # deps do.
    Xs =. y | deps ([: */ #)"1 s_xs
    Ls =. y | deps ([: */ #)"1 s_L
    Ys =. y | Ls * */"1 B ^"1 x: <.@-: deps +/ .* s_exps
    gs =. y +. | Xs - Ys
    valid =. gs #~ (gs > 1) *. (gs < y)
    if. # valid do. ({. valid) ; y <.@% {. valid return. end.
  end.
  'No factor found in nullspace'
)
